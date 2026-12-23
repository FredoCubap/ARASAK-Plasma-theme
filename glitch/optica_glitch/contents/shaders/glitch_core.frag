#version 140
#include "colormanagement.glsl"
in vec2 texcoord0;
out vec4 fragColor;
#define TEX texture
#define OUT fragColor
uniform sampler2D sampler;
uniform vec4 modulation;
uniform int textureHeight;
uniform float uPhase;   // 0..1 abre, 1..2 cierra
uniform float uLeft;    // contenido sin marco, en 0..1; solo se usa al abrir
uniform float uRight;
uniform float uTop;
uniform float uBottom;

const vec3 RED = vec3(0.894, 0.012, 0.078);   // #E40314

float hash(vec2 p) {
    return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

vec4 pick(vec2 uv) {
    if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0) return vec4(0.0);
    if (uPhase <= 1.0) {
        float y = 1.0 - uv.y;   // la textura viene boca abajo
        if (uv.x < uLeft || uv.x > uRight || y < uTop || y > uBottom) return vec4(0.0);
    }
    return TEX(sampler, uv);
}

void main() {
    vec2 uv = texcoord0;
    bool closing = uPhase > 1.0;
    float t = closing ? uPhase - 1.0 : uPhase;
    float force = closing ? smoothstep(0.0, 0.45, t) : (1.0 - t) * (1.0 - t);   // 1 = roto, 0 = quieto
    float squeeze = 1.0;

    if (closing) {   // apagado de tubo: se aplasta a una línea y la línea se encoge
        squeeze = max(1.0 - smoothstep(0.25, 0.8, t), 0.006);
        uv.y = 0.5 + (uv.y - 0.5) / squeeze;
        uv.x = 0.5 + (uv.x - 0.5) / max(1.0 - smoothstep(0.75, 1.0, t), 0.001);
    }

    // franjas de alto irregular que cambian de sitio unas pocas veces
    float step_ = floor(uPhase * 6.0);
    float y = texcoord0.y * float(textureHeight);
    float band = floor(y / 34.0) + floor(y / 13.0) * step(0.6, hash(vec2(floor(y / 34.0), step_)));
    float r = hash(vec2(band, step_));
    uv.x += (r - 0.5) * 0.16 * force * step(0.35, r);

    // separación de color
    float split = 0.012 * force;
    vec4 c = pick(uv);
    vec4 l = pick(uv - vec2(split, 0.0));
    c.r = max(c.r, l.r);
    c.a = max(c.a, l.a);

    if (!closing) {   // cada franja aparece en su momento
        c *= step(hash(vec2(band, 7.0)) * 0.55, t);
    }

    // destello: una sola subida, más fuerte en las franjas movidas
    float flash = closing ? smoothstep(0.35, 0.8, t) : force * 0.55 * step(0.35, r);
    c.rgb = mix(c.rgb, RED * c.a, flash);
    c.rgb *= 1.0 - 0.25 * force * step(0.5, fract(y / 4.0));   // líneas de barrido

    c = sourceEncodingToNitsInDestinationColorspace(c);
    c *= modulation;
    OUT = nitsToDestinationEncoding(c);
}
