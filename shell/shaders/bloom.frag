#version 440
// Light spreading from a click, inside a rounded box.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float radius;
    float progress;
    float pad;
    vec2 size;
    vec2 at;
    vec4 color;
};

void main() {
    vec2 p = qt_TexCoord0 * size;
    vec2 half_ = size * 0.5;
    float r = min(radius, min(half_.x, half_.y));
    vec2 q = abs(p - half_) - half_ + r;
    float inside = clamp(0.5 - (length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r), 0.0, 1.0);

    float grown = 1.0 - pow(1.0 - progress, 3.0);
    float reach = length(max(at, size - at)) * (0.25 + 1.15 * grown);
    float light = pow(clamp(1.0 - distance(p, at) / reach, 0.0, 1.0), 1.4) * (1.0 - progress);
    float a = color.a * light * inside * qt_Opacity;
    fragColor = vec4(color.rgb * a, a);
}
