#version 460 core
#include <flutter/runtime_effect.glsl>

uniform float u_time;
uniform vec2 u_resolution;

out vec4 fragColor;

void main() {
    // Get the pixel coordinates normalized to [0, 1]
    vec2 uv = FlutterFragCoord().xy / u_resolution.xy;
    
    // Create a slow, elegant flowing gradient effect
    // Base colors from the design system: Deep Green and Darker Green
    vec3 color1 = vec3(0.009, 0.208, 0.153); // #003527
    vec3 color2 = vec3(0.004, 0.08, 0.06);   // Darker variant
    
    float noise = sin(uv.x * 3.0 + u_time * 0.5) * cos(uv.y * 2.0 + u_time * 0.3);
    noise += sin(uv.y * 5.0 - u_time * 0.2) * 0.5;
    
    vec3 finalColor = mix(color1, color2, noise * 0.5 + 0.5);
    
    // Add a very subtle 'golden' shimmer
    float shimmer = pow(max(0.0, sin(uv.x * 10.0 + uv.y * 10.0 + u_time)), 20.0);
    finalColor += vec3(0.83, 0.68, 0.21) * shimmer * 0.05;
    
    fragColor = vec4(finalColor, 1.0);
}
