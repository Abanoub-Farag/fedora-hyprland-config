#version 300 es
precision highp float;

in vec2 v_texcoord;
uniform sampler2D tex;
out vec4 fragColor;

const vec3 WARM_TINT = vec3(1.0, 0.88, 0.72); // تدرج دافئ طبيعي بدلاً من الأصفر الفاقع

void main() {
    vec4 pix = texture(tex, v_texcoord);
    float luma = dot(vec3(0.2126, 0.7152, 0.0722), pix.rgb);

    // تطبيق الدفء بالتناسب مع الإضاءة (الأسود يظل أسود، والأبيض يصبح مائل للدفء)
    vec3 warmed = mix(pix.rgb, pix.rgb * WARM_TINT, smoothstep(0.1, 0.9, luma));

    fragColor = vec4(warmed, pix.a);

