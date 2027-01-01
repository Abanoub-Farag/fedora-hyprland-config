#version 300 es
precision highp float;

in vec2 v_texcoord;
uniform sampler2D tex;
out vec4 fragColor;

const float VIBRANCE = 0.25;
const float SHARPEN_STRENGTH = 0.45; // قوة حدة النصوص والحواف

void main() {
    ivec2 size = textureSize(tex, 0);
    vec2 step = 1.0 / vec2(size);

    vec4 center = texture(tex, v_texcoord);
    vec4 top    = texture(tex, v_texcoord + vec2(0.0, step.y));
    vec4 bottom = texture(tex, v_texcoord - vec2(0.0, step.y));
    vec4 left   = texture(tex, v_texcoord - vec2(step.x, 0.0));
    vec4 right  = texture(tex, v_texcoord + vec2(step.x, 0.0));

    // فلتر Unsharp Masking للحدة
    vec4 edge = center * 4.0 - (top + bottom + left + right);
    vec3 sharpened = clamp(center.rgb + edge.rgb * SHARPEN_STRENGTH, 0.0, 1.0);

    // تطبيق الـ Vibrance
    float luma = dot(vec3(0.212656, 0.715158, 0.072186), sharpened);
    float max_color = max(sharpened.r, max(sharpened.g, sharpened.b));
    float min_color = min(sharpened.r, min(sharpened.g, sharpened.b));
    float color_sat = max_color - min_color;

    vec3 final_col = mix(vec3(luma), sharpened, 1.0 + (VIBRANCE * (1.0 - color_sat)));

    fragColor = vec4(clamp(final_col, 0.0, 1.0), center.a);
}
