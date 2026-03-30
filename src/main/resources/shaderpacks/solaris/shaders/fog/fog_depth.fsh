#version 150

in vec2 texCoord;
in vec2 oneTexel;

uniform sampler2D DiffuseSampler;
uniform sampler2D DiffuseDepthSampler;

out vec4 fragColor;

void main() {
    // change multiplication factor to adjust "fogginess" - smaller value makes the fog thicker ---------
    float fogginess = 300.0;

    // sample R channel of depth map (grayscale, doesn't matter)
    float depth = 1.0-(1.0-texture(DiffuseDepthSampler, texCoord).r) * fogginess;
    
    // normalize to 0.0-1.0 range
    float ndepth = min(max(depth, 0.0), 1.0);
    
    // crossfade between texture and depthmap with distance
    vec4 tex = texture(DiffuseSampler, texCoord);
    vec4 fog = vec4(0.85, 0.85, 0.95, 1.0);
    
    fragColor = vec4(mix(tex.rgb, fog.rgb, ndepth), tex.a);
}

void applyFog(inout vec4 color, vec3 viewPos) {
    float distance = length(viewPos);

    float fogFactor = clamp(exp(-pow(distance * 0.02, 2.0)), 0.0, 1.0);

    vec4 fogColor = vec4(0.5, 0.6, 0.7, 1.0); // Example fog color
    color.rgb = mix(fogColor.rgb, color.rgb, fogFactor);

}