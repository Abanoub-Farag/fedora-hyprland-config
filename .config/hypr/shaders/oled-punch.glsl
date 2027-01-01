#version 300 es
precision highp float;

in vec2 v_texcoord;
uniform sampler2D tex;
out vec4 fragColor;

// --- Community Tuned AMOLED Profile ---
const float CONTRAST_CURVE   = 0.18;   // عمق تباين الـ S-Curve (يحاكي عمق الـ OLED)
const float BLACK_OFFSET     = 0.015;  // سحب تسريب إضاءة الـ IPS Backlight
const float VIBRANCE_POWER   = 0.30;   // تشبع ناعم للألوان الباهتة فقط
const float GAMMA_EXPONENT   = 0.95;   // تفتيح مدروس للـ Midtones للحفاظ على وضوح الخطوط

// معايير السطوع القياسية (ITU-R BT.709)
const vec3 LUMA_COEFF = vec3(0.2126, 0.7152, 0.0722);

// تطبيق S-Curve ناعم بواسطة دالة Smoothstep بدلاً من التباين الخطي الجاف
vec3 applyOledCurve(vec3 c, float strength) {
    vec3 curved = smoothstep(0.0, 1.0, c);
    return mix(c, curved, strength);
}

void main() {
    vec4 pix = texture(tex, v_texcoord);
    vec3 c = pix.rgb;

    // 1. قطع تسريب ضوء شاشات الـ IPS (Pure Dark Blacks)
    c = max(vec3(0.0), c - BLACK_OFFSET) / (1.0 - BLACK_OFFSET);

    // 2. تطبيق منحنى الـ OLED S-Curve لعمق الظلال وسطوع الهايلايت
    c = applyOledCurve(c, CONTRAST_CURVE);

    // 3. تصحيح طفيف للـ Gamma لمنع اختناق النصوص الداكنة
    c = pow(c, vec3(GAMMA_EXPONENT));

    // 4. خوارزمية Vibrance الذكية (تعزز الألوان الأقل تشبعاً وتترك المشبعة كما هي)
    float luma = dot(LUMA_COEFF, c);
    float maxCol = max(c.r, max(c.g, c.b));
    float minCol = min(c.r, min(c.g, c.b));
    float sat = maxCol - minCol;
    c = mix(vec3(luma), c, 1.0 + (VIBRANCE_POWER * (1.0 - sat)));

    fragColor = vec4(clamp(c, 0.0, 1.0), pix.a);
}
