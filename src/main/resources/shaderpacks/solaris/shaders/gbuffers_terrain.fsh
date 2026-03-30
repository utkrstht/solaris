#version 120

uniform sampler2D texture;
uniform sampler2D lightmap;
uniform float viewHeight;
uniform float viewWidth;
uniform mat4 gbufferModelViewInverse;
uniform int heldItemId;
uniform sampler2D DiffuseSampler;
uniform sampler2D DiffuseDepthSampler;
uniform mat4 ProjMat;
uniform vec2 InSize;
uniform vec2 OutSize;

varying vec2 texCoord;
varying vec2 lmCoord;
varying vec4 color;
varying vec3 normal;
varying float playerHeight;
varying vec3 viewPos;

void applyFog(inout vec4 color, vec3 viewPos) {
    float fogFactor = clamp(exp(-pow(length(viewPos) * 0.02, 2.0)), 0.0, 1.0);
    vec4 fogColor = vec4(0.5, 0.6, 0.7, 1.0);
    color = mix(fogColor, color, fogFactor);
}

void main() {
    vec4 tex = texture2D(texture, texCoord);

    if (color.a > 0.01) {
        tex *= color;
    }

    vec3 blockLight = texture2D(lightmap, vec2(lmCoord.x, 0.0)).rgb;
    vec3 skyLight   = texture2D(lightmap, vec2(0.0, lmCoord.y)).rgb;

    skyLight *= 0.5; 

    blockLight *= vec3(0.9, 0.5, 0.1); 

    float distToPlayer = length(viewPos);

    float handLight = exp(-distToPlayer * 0.25);

    vec3 viewDir = normalize(viewPos);
    float forwardFactor = clamp(dot(viewDir, vec3(0.0, 0.0, -1.0)), 0.0, 1.0);
    handLight *= forwardFactor;

    vec3 torchColor = vec3(0.0);

    if (heldItemId == 50 || heldItemId == 76 || heldItemId == 463 || heldItemId == 124 || heldItemId == 89) {
        torchColor = vec3(1.0, 0.6, 0.3) * handLight * 0.65;
    }

    vec3 finalLight = min(blockLight + skyLight + torchColor, vec3(1.0));

    vec3 outColor = tex.rgb * finalLight;

    vec4 fogColor = vec4(outColor, tex.a);
    applyFog(fogColor, viewPos);

    gl_FragData[0] = fogColor;

}