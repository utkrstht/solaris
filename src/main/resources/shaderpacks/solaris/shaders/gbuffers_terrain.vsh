#version 120

varying vec2 texCoord;
varying vec2 lmCoord;
varying vec4 color;
varying vec3 normal;
varying float playerHeight;
varying vec3 viewPos; // New: View-space position

uniform mat4 gbufferModelViewInverse;
uniform float frameTimeCounter;
attribute vec4 mc_Entity;

// Simple wave function for plants
float wave(float time, float offset) {
    return sin(time * 2.0 + offset) * 0.15 + cos(time * 1.5 + offset * 0.5) * 0.05;
}

void main() {
    texCoord = gl_MultiTexCoord0.st;
    lmCoord  = (gl_TextureMatrix[1] * gl_MultiTexCoord1).xy;
    color    = gl_Color;
    normal   = normalize(gl_NormalMatrix * gl_Normal);
    
    vec4 position = gl_ModelViewMatrix * gl_Vertex;
    viewPos = position.xyz; // Store for distance-based lighting/fog
    
    // Pass current vertex world Y
    vec4 worldPos = gbufferModelViewInverse * position;
    playerHeight = worldPos.y;
    
    bool isFoliage = (mc_Entity.x >= 10001.0 && mc_Entity.x <= 10005.0);
    

    if (isFoliage) { 
        float speed = frameTimeCounter * 1.5; // Reduced speed slightly for stability
        // Use a more stable height factor that doesn't rely on floor/fract
        // This targets the top half of the block regardless of absolute world position
        float heightFactor = clamp(gl_Vertex.y - floor(gl_Vertex.y), 0.0, 1.0);
        
        position.x += sin(speed + worldPos.x * 0.2 + worldPos.z * 0.2) * 0.08 * heightFactor;
        position.z += cos(speed * 0.8 + worldPos.x * 0.25 + worldPos.z * 0.25) * 0.05 * heightFactor;
    }
    
    gl_Position = gl_ProjectionMatrix * position;
}
