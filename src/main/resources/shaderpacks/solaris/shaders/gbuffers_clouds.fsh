#version 120

varying vec4 color;
varying vec2 texCoord;

uniform sampler2D texture;

void main() {
    vec4 tex = texture2D(texture, texCoord) * color;
    gl_FragData[0] = tex;
}
