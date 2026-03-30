#version 120

varying vec2 texCoord;
varying vec2 lmCoord;
varying vec4 color;
varying vec3 viewPos;

void main() {
    texCoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).st;
    lmCoord  = (gl_TextureMatrix[1] * gl_MultiTexCoord1).xy;
    color    = gl_Color;
    
    vec4 position = gl_ModelViewMatrix * gl_Vertex;
    viewPos = position.xyz;
    
    gl_Position = gl_ProjectionMatrix * position;
}
