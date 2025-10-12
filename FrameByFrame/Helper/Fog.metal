//
//  Fog.metal
//  FrameByFrame
//
//  Created by Sparsh Paliwal on 10/10/25.
//

#include <metal_stdlib>
using namespace metal;

float random (float2 st) {
    return fract(sin(dot(st.xy,
                         float2(12.9898,78.233)))*
        43758.5453123);
}

// Based on Morgan McGuire @morgan3d
// https://www.shadertoy.com/view/4dS3Wd
float noise (float2 st) {
    float2 i = floor(st);
    float2 f = fract(st);

    // Four corners in 2D of a tile
    float a = random(i);
    float b = random(i + float2(1.0, 0.0));
    float c = random(i + float2(0.0, 1.0));
    float d = random(i + float2(1.0, 1.0));

    float2 u = f * f * (3.0 - 2.0 * f);

    return mix(a, b, u.x) +
            (c - a)* u.y * (1.0 - u.x) +
            (d - b) * u.x * u.y;
}

float fbm (float2 st) {
    // Initial values
    float octaves = 6;
    float value = 0.0;
    float amplitude = .5;
//    float frequency = 0.;

    // Loop of octaves
    for (int i = 0; i < octaves; i++) {
        value += amplitude * noise(st);
        st *= 2.;
        amplitude *= .5;
    }
    return value;
}

[[ stitchable ]] half4 fog(float2 position, half4 currentColor, float2 size, float time) {
    // Creating a unit space from 0 to 1
    float2 uv = position / size;
    
    // Fixing aspect ratio, how wide is a unit x compared to unit y. To make them both equal multiplying the aspect ratio to unit x.
    uv.x *= size.x / size.y;
    
    uv.x += time/40;
    
    float3 color = float3(0.0);
    color += fbm(uv*3.0);

    return half4(half3(color), 1.0);
}

