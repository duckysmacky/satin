#version 440
// A piece of glass: shadow, backdrop, tint and rim in one pass. The item is larger than the glass by `reach`.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float radius;
    float reach;
    float shadow;
    vec2 size;         // of the whole item
    vec2 origin;       // of the item on the screen
    vec2 screen;
    float backdrop;    // 1: paint the wallpaper behind the tint
    float saturation;
    vec4 tintTop;
    vec4 tintBottom;
    vec4 rim;
    vec2 crop;         // the part of the wallpaper that is on the screen
};
layout(binding = 1) uniform sampler2D wallpaper;

float box(vec2 p, vec2 half_, float r) {
    vec2 q = abs(p) - half_ + r;
    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

// The wallpaper arrives as a tiny picture; bicubic sampling turns that into a smooth blur.
vec3 behind(vec2 uv) {
    vec2 res = vec2(textureSize(wallpaper, 0));
    vec2 p = uv * res - 0.5, f = fract(p);
    p -= f;
    vec2 w0 = (1.0 - f) * (1.0 - f) * (1.0 - f) / 6.0;
    vec2 w1 = (4.0 - 6.0 * f * f + 3.0 * f * f * f) / 6.0;
    vec2 w3 = f * f * f / 6.0;
    vec2 w2 = 1.0 - w0 - w1 - w3;
    vec2 s0 = w0 + w1, s1 = w2 + w3;
    vec2 a = (p - 0.5 + w1 / s0) / res, b = (p + 1.5 + w3 / s1) / res;
    vec3 c = mix(mix(texture(wallpaper, b).rgb, texture(wallpaper, vec2(a.x, b.y)).rgb, s0.x),
                 mix(texture(wallpaper, vec2(b.x, a.y)).rgb, texture(wallpaper, a).rgb, s0.x), s0.y);
    float l = dot(c, vec3(0.2126, 0.7152, 0.0722));
    return clamp(mix(vec3(l), c, saturation), 0.0, 1.0);
}

void main() {
    vec2 at = qt_TexCoord0 * size;
    vec2 half_ = size * 0.5 - reach;
    float r = min(radius, min(half_.x, half_.y));
    float d = box(at - size * 0.5, half_, r);
    float inside = clamp(0.5 - d, 0.0, 1.0);

    // A wide soft fall-off plus a tight contact shadow, a little lower than the glass.
    float ds = box(at - size * 0.5 - vec2(0.0, reach * 0.18), half_, r);
    float soft = pow(1.0 - clamp(ds / reach + 0.12, 0.0, 1.0), 3.0) * 0.62;
    float tight = pow(1.0 - clamp(ds / (reach * 0.22), 0.0, 1.0), 2.0) * 0.30;
    float sh = clamp((soft + tight) * shadow, 0.0, 1.0) * (1.0 - inside);

    float y = clamp((at.y - reach) / max(size.y - 2.0 * reach, 1.0), 0.0, 1.0);
    vec4 tint = mix(tintTop, tintBottom, y);
    vec4 glass = vec4(tint.rgb * tint.a, tint.a);
    if (backdrop > 0.5)
        glass = vec4(mix(behind(((origin + at) / screen - 0.5) * crop + 0.5), tint.rgb, tint.a), 1.0);

    float line = clamp(1.0 - abs(d + 0.5), 0.0, 1.0) * rim.a * mix(1.0, 0.3, y);
    glass = mix(glass, vec4(rim.rgb, 1.0), line);

    fragColor = (glass * inside + vec4(0.0, 0.0, 0.0, sh)) * qt_Opacity;
}
