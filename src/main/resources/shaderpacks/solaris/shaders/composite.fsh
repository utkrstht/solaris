#version 120

varying vec2 texCoord;
uniform sampler2D gcolor;

void main() {
    vec3 color = texture2D(gcolor, texCoord).rgb;
    
    float a = 2.51;
    float b = 0.03;
    float c = 2.43;
    float d = 0.59;
    float e = 0.14;
    color = clamp((color * (a * color + b)) / (color * (c * color + d) + e), 0.0, 1.0);
    
    float gray = dot(color, vec3(0.299, 0.587, 0.114));
    color = mix(vec3(gray), color, 1.15);

    gl_FragData[0] = vec4(color, 1.0);
}
