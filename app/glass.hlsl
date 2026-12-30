// Heart glass.
//
// One full-screen triangle, one pixel shader, drawn only when something
// changes. The desktop behind the panel is captured once per open, mip-mapped
// and frosted into a small picture (blur), which the glass (ps) samples. Everything "liquid" happens at the rim: the background is
// refracted outward along the panel's SDF normal, red and blue split slightly,
// and a specular line follows a light that tracks the selection. The middle of
// the panel stays calm so text reads cleanly.

cbuffer Params : register(b0)
{
    float2 uSize;       // render target size, px
    float  uScale;      // DPI scale (1.0 = 96 dpi)
    float  uDark;       // 1 = dark theme
    float4 uShape;      // panel x, y, w, h (px)
    float4 uSel;        // selection droplet x, y, w, h (px)
    float4 uTint;       // rgb, strength
    float4 uBase;       // flat colour the app drew its content on; a = content bound
    float  uRadius;     // panel corner radius (px)
    float  uSelRadius;  // droplet corner radius (px)
    float  uSelAlpha;   // droplet visibility
    float  uOpacity;    // whole-panel fade
    float2 uLight;      // unit vector pointing toward the light
    float  uBackdrop;   // 1 when a captured backdrop is bound
    float  uLens;       // rim refraction distance (px at 1.0 scale)
    float2 uBackSize;   // backdrop texture size (px)
    float  uBlurLod;    // mip level used for the frost
    float  uShadow;     // shadow strength, 0..1
    float4 uClip;       // x: top of the list (px), y: pull toward uBase, 0..1; z: caret 0..1, w: 1 = glass only
    float4 uCaret;      // text caret x, y, w, h (px)
};

Texture2D    gBack : register(t0);   // blur: the capture; ps: the frosted picture
Texture2D    gContent : register(t1);
SamplerState gSamp : register(s0);

struct VSOut { float4 pos : SV_Position; };

VSOut vs(uint id : SV_VertexID)
{
    VSOut o;
    float2 uv = float2((id << 1) & 2, id & 2);
    o.pos = float4(uv * float2(2.0, -2.0) + float2(-1.0, 1.0), 0.0, 1.0);
    return o;
}

float sdRound(float2 p, float2 c, float2 h, float r)
{
    float2 q = abs(p - c) - h + r;
    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

// 9-tap tent over a mip level: a soft blur for the cost of nine fetches.
float3 frost(float2 px, float lod)
{
    float2 uv = px / uBackSize;
    float2 t = exp2(lod) * 0.9 / uBackSize;
    float3 s = gBack.SampleLevel(gSamp, uv, lod).rgb * 4.0;
    s += gBack.SampleLevel(gSamp, uv + float2( t.x, 0.0), lod).rgb * 2.0;
    s += gBack.SampleLevel(gSamp, uv + float2(-t.x, 0.0), lod).rgb * 2.0;
    s += gBack.SampleLevel(gSamp, uv + float2(0.0,  t.y), lod).rgb * 2.0;
    s += gBack.SampleLevel(gSamp, uv + float2(0.0, -t.y), lod).rgb * 2.0;
    s += gBack.SampleLevel(gSamp, uv + t, lod).rgb;
    s += gBack.SampleLevel(gSamp, uv - t, lod).rgb;
    s += gBack.SampleLevel(gSamp, uv + float2(t.x, -t.y), lod).rgb;
    s += gBack.SampleLevel(gSamp, uv + float2(-t.x, t.y), lod).rgb;
    return s / 16.0;
}

float luma(float3 c) { return dot(c, float3(0.2126, 0.7152, 0.0722)); }

// One frosted pixel stands for this many screen pixels each way. The frost is
// far softer than that, so nothing is lost, and the glass needs one fetch
// where it used to need nine.
static const float STEP = 8.0;

// The frost, with the brightness of the wider surroundings in alpha.
float4 blur(VSOut i) : SV_Target
{
    float2 px = i.pos.xy * STEP;
    return float4(frost(px, uBlurLod), luma(gBack.SampleLevel(gSamp, px / uBackSize, uBlurLod + 2.0).rgb));
}

float4 frosted(float2 px) { return gBack.SampleLevel(gSamp, px / (ceil(uBackSize / STEP) * STEP), 0.0); }

float hash(float2 p) { return frac(52.9829189 * frac(dot(p, float2(0.06711056, 0.00583715)))); }

float4 ps(VSOut i) : SV_Target
{
    float2 px = i.pos.xy;
    float2 c = uShape.xy + uShape.zw * 0.5;
    float2 h = uShape.zw * 0.5;
    float d = sdRound(px, c, h, uRadius);
    float cov = saturate(0.5 - d);

    // Soft ambient shadow plus a tight contact shadow, faded out well before
    // the edge of the window so it never shows a hard border.
    float shadow = 0.0;
    [branch] if (cov < 1.0)
    {
        float sd = max(sdRound(px - float2(0.0, 8.0 * uScale), c, h, uRadius), 0.0);
        float sigma = 13.0 * uScale;
        shadow = exp(-sd * sd / (2.0 * sigma * sigma)) * lerp(0.20, 0.42, uDark);
        shadow += exp(-max(d, 0.0) / (2.0 * uScale)) * lerp(0.10, 0.22, uDark);
        float edge = min(min(px.x, px.y), min(uSize.x - px.x, uSize.y - px.y));
        shadow *= smoothstep(0.0, 14.0 * uScale, edge);
        shadow *= uShadow * uOpacity * (1.0 - cov);
    }

    [branch] if (cov <= 0.0)
        return float4(0.0, 0.0, 0.0, shadow);

    float depth = max(-d, 0.0);
    float rimW = 18.0 * uScale;
    float t = saturate(1.0 - depth / rimW);
    float bend = t * t * t;

    // Outward normal from the SDF gradient; only the rim bends or shines.
    float2 n = 0.0;
    [branch] if (t > 0.0)
    {
        float2 e1 = float2(1.0, 0.0);
        n = float2(sdRound(px + e1.xy, c, h, uRadius) - sdRound(px - e1.xy, c, h, uRadius),
                   sdRound(px + e1.yx, c, h, uRadius) - sdRound(px - e1.yx, c, h, uRadius));
        n = n / max(length(n), 1e-4);
    }

    float3 col;
    if (uBackdrop > 0.5)
    {
        // Refraction: near the rim, sample the world from beyond the edge.
        float2 sp = px + n * bend * uLens * uScale;
        float4 back = frosted(sp);
        col = back.rgb;
        [branch] if (bend > 0.015)
        {
            float ca = bend * 1.1 * uScale;
            col.r = frosted(sp + n * ca).r;
            col.b = frosted(sp - n * ca).b;
        }

        // Vibrancy, then adapt to how bright the world is right behind this
        // pixel, so the text colour never has to change.
        col = lerp(luma(col).xxx, col, 1.12);
        float bg = back.a;
        if (uDark > 0.5)
            col *= lerp(0.80, 0.30, saturate((bg - 0.12) * 1.6));
        else
        {
            // Light glass brightens like a screen blend: what's behind still
            // tints the panel instead of being washed toward a flat grey.
            col = lerp(luma(col).xxx, col, 1.0);
            col = 1.0 - (1.0 - saturate(col)) * lerp(0.38, 0.55, saturate((bg - 0.35) * 1.6));
        }
        col = lerp(col, uTint.rgb, uTint.a);
        // Even out strong light/dark splits behind the panel, so text keeps
        // its contrast from one edge to the other.
        col = lerp(col, uBase.rgb, uClip.y * uBase.a);
    }
    else
    {
        col = uTint.rgb;
    }

    // Light: a crisp specular line on the rim that faces the light, a dimmer
    // bounce on the far side, and a faint glow inside the bevel.
    [branch] if (t > 0.0)
    {
        float facing = saturate(dot(n, uLight));
        float away = saturate(dot(n, -uLight));
        float line_ = 1.0 - smoothstep(0.0, 1.4 * uScale, abs(depth - 0.6 * uScale));
        float spec = line_ * (0.10 + 0.70 * facing * facing + 0.22 * away * away * away);
        col += spec * lerp(0.85, 0.55, uDark);
        col += bend * (0.035 + 0.09 * facing) * lerp(1.0, 0.8, uDark);
        if (uDark < 0.5)
        {
            // Light theme needs a hint of edge definition against white windows.
            float edge = 1.0 - smoothstep(0.0, 1.0 * uScale, depth);
            col = lerp(col, col * 0.72, edge * 0.45 * (1.0 - facing));
        }
    }

    [branch] if (uBase.a > 0.5 && uClip.w < 0.5)
    {
        float4 ct = gContent.Load(int3(int(px.x), int(px.y), 0));
        float2 sh = uSel.zw * 0.5;
        float2 sq = abs(px - uSel.xy - sh) - sh;
        if (uSelAlpha > 0.5 && max(sq.x, sq.y) < 0.0 && px.y >= uClip.x)
        {
            // Selected row: the app drew it on a flat accent rectangle, so
            // only the corners need cutting.
            float ds = sdRound(px, uSel.xy + sh, sh, uSelRadius);
            col = lerp(col, ct.rgb, saturate(0.5 - ds));
        }
        else
        {
            // Recover coverage from the flat base (smallest alpha that can
            // explain the pixel), then composite over the real glass. Copying
            // the pixel instead left halos wherever glass and base differ.
            float3 df = ct.rgb - uBase.rgb;
            float diff = max(max(abs(df.r), abs(df.g)), abs(df.b));
            [branch] if (diff > 0.5 / 255.0)
            {
                float3 room = df > 0.0 ? 1.0 - uBase.rgb : uBase.rgb;
                float3 need = abs(df) / max(room, 1e-3);
                float a = saturate(max(max(need.r, need.g), need.b));
                if (ct.a > 0.5) a = max(a, smoothstep(0.02, 0.10, diff)); // icons stay solid
                col = lerp(col, saturate(uBase.rgb + df / a), a);
            }
        }
    }

    // Caret: a rounded bar the app fades in and out without redrawing text.
    [branch] if (uClip.w < 0.5 && uClip.z > 0.0 && px.x < uCaret.x + uCaret.z + 1.0 && px.x > uCaret.x - 1.0 && uCaret.z > 0.0)
    {
        float2 half_ = uCaret.zw * 0.5;
        float cd = sdRound(px, uCaret.xy + half_, half_, half_.x);
        float3 ink = uDark > 0.5 ? float3(1.0, 1.0, 1.0) : float3(0.04, 0.05, 0.16);
        col = lerp(col, ink, saturate(0.5 - cd) * uClip.z * 0.92);
    }

    // Dither away banding in the blur.
    col += (hash(px) - 0.5) * (1.5 / 255.0);

    float alpha = cov * uOpacity;
    return float4(saturate(col) * alpha, alpha + shadow);
}

// What the app drew, over glass that was rendered before (gBack). Same
// result as ps for a panel at rest, for a fraction of the work: scrolling and
// moving the selection change the text, not the glass.
float4 over(VSOut i) : SV_Target
{
    float2 px = i.pos.xy;
    int3 at = int3(int(px.x), int(px.y), 0);
    float4 glass = gBack.Load(at);
    float3 ct = gContent.Load(at).rgb;
    float2 sh = uSel.zw * 0.5;
    float2 sq = abs(px - uSel.xy - sh) - sh;
    bool sel = uSelAlpha > 0.5 && max(sq.x, sq.y) < 0.0 && px.y >= uClip.x;
    float3 df = ct - uBase.rgb;
    float diff = max(max(abs(df.r), abs(df.g)), abs(df.b));
    bool caret = uClip.z > 0.0 && px.x < uCaret.x + uCaret.z + 1.0 && px.x > uCaret.x - 1.0 && uCaret.z > 0.0;
    [branch] if (!sel && !caret && diff <= 0.5 / 255.0)
        return glass;
    float2 half0 = uShape.zw * 0.5;
    float cov = saturate(0.5 - sdRound(px, uShape.xy + half0, half0, uRadius));
    float3 col = glass.rgb;
    if (sel)
    {
        float ds = sdRound(px, uSel.xy + sh, sh, uSelRadius);
        col = lerp(col, ct * cov, saturate(0.5 - ds));
    }
    else if (diff > 0.5 / 255.0)
    {
        float3 room = df > 0.0 ? 1.0 - uBase.rgb : uBase.rgb;
        float3 need = abs(df) / max(room, 1e-3);
        float a = saturate(max(max(need.r, need.g), need.b));
        if (gContent.Load(at).a > 0.5) a = max(a, smoothstep(0.02, 0.10, diff));
        col = lerp(col, saturate(uBase.rgb + df / a) * cov, a * cov);
    }
    if (caret)
    {
        float2 half_ = uCaret.zw * 0.5;
        float cd = sdRound(px, uCaret.xy + half_, half_, half_.x);
        float3 ink = uDark > 0.5 ? float3(1.0, 1.0, 1.0) : float3(0.04, 0.05, 0.16);
        col = lerp(col, ink, saturate(0.5 - cd) * uClip.z * 0.92);
    }
    return float4(col, glass.a);
}
