#version 120

varying vec2 texCoord;
varying vec2 lmCoord;
varying vec4 color;
varying vec3 viewPos;

uniform sampler2D texture;
uniform sampler2D lightmap;
uniform vec4 entityColor;

uniform int heldItemId;

void main() {
    vec4 tex = texture2D(texture, texCoord);

    bool isOverlay = entityColor.a > 0.001;

    if (!isOverlay && color.a > 0.01) {
        tex *= color;
    }

    vec3 skyLight = texture2D(lightmap, vec2(0.0, lmCoord.y)).rgb * 0.45;
    vec3 blockLight = texture2D(lightmap, vec2(lmCoord.x, 0.0)).rgb * 0.8;

    float dist = length(viewPos);
    float handLight = exp(-dist * 0.25);

    vec3 viewDir = normalize(viewPos);
    float forwardFactor = clamp(dot(viewDir, vec3(0.0, 0.0, -1.0)), 0.0, 1.0);
    handLight *= forwardFactor;

    vec3 torchColor = vec3(0.0);
    if (heldItemId > 0) {
        torchColor = vec3(1.0, 0.6, 0.3) * handLight * 0.65;
    }

    vec3 finalLight = blockLight + skyLight + torchColor;
    finalLight = min(finalLight, vec3(1.0));

    vec3 baseColor = tex.rgb;
    if (entityColor.a > 0.0) {
        vec3 glintColor = vec3(0.8, 0.5, 1.0);
        baseColor = mix(baseColor, glintColor, entityColor.a * 0.5);
    }

    vec3 damageColor = entityColor.rgb * entityColor.a;
    vec3 outColor = mix(baseColor, damageColor, entityColor.a) * finalLight * 0.88;

    if (entityColor.a > 0.001) {
        outColor = tex.rgb;
    }

    if (tex.a < 0.01) discard;

    gl_FragData[0] = vec4(outColor, tex.a);
}
