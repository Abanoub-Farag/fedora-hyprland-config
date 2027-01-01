#version 300 es
precision highp float;

in vec2 v_texcoord;
uniform sampler2D tex;
out vec4 fragColor;

// --- Mac Retina (Display P3) Color Tuning ---
const vec3 VIB_RGB_BALANCE = vec3(1.05, 1.02, 1.00); // توازن لوني يبرز دفء وحيوية ألوان P3
const float VIB_VIBRANCE = 0.38;        // رفع التشبع الذكي للألوان الباهتة دون حرق الألوان القوية
const vec3 VIB_coeffVibrance = VIB_RGB_BALANCE * -VIB_VIBRANCE;

const float S_CURVE = 0.15;             // قوة منحنى التباين الحقيقي (بدون قص أطراف الألوان)
const float SHADOW_CLARITY = 0.96;      // تفتيح دقيق للظلال لرؤية كل التفاصيل بوضوح
const float SATURATION = 1.06;          // تشبع نهائي غني ومشرق

void main() {
    vec4 pixColor = texture(tex, v_texcoord);
    vec3 color = pixColor.rgb;

    // 1. Shadow Clarity: إظهار التفاصيل في المناطق الداكنة بدلاً من طمسها (Black Crush)
    color = pow(max(color, vec3(0.0)), vec3(SHADOW_CLARITY));

    // 2. True S-Curve Contrast: تباين ناعم يحافظ على 100% من تفاصيل الظلال والإضاءة
    vec3 sCurve = color * color * (3.0 - 2.0 * color);
    color = mix(color, sCurve, S_CURVE);

    // 3. Vibrance: خوارزمية SweetFX معدلة لطابع ألوان Mac
    const vec3 VIB_coefLuma = vec3(0.212656, 0.715158, 0.072186);
    float luma = dot(VIB_coefLuma, color);

    float max_color = max(color.r, max(color.g, color.b));
    float min_color = min(color.r, min(color.g, color.b));
    float color_saturation = max_color - min_color;

    vec3 p_col = (sign(VIB_coeffVibrance) * color_saturation - 1.0) * VIB_coeffVibrance + 1.0;
    vec3 adjustedColor = mix(vec3(luma), color, p_col);

    // 4. Fine Saturation: إعادة حساب الإضاءة ثم تعزيز التشبع النهائي بدقة
    luma = dot(VIB_coefLuma, adjustedColor);
    adjustedColor = mix(vec3(luma), adjustedColor, SATURATION);

    fragColor = vec4(clamp(adjustedColor, 0.0, 1.0), pixColor.a);
}
