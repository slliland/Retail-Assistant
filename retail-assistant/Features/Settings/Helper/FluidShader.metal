//
//  FluidShader.metal
//  retail-assistant
//
//  Created by Yujian Song on 8/4/25.
//

#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>
using namespace metal;

// 2D pseudo-random and fbm functions (unchanged)
float random(float2 p)      { return fract(sin(dot(p, float2(12.9898,78.233))) * 43758.5); }
float noise(float2 p)       {
    float2 i = floor(p), f = fract(p);
    f = f*f*(3.0-2.0*f);
    return mix(mix(random(i), random(i+float2(1,0)), f.x),
               mix(random(i+float2(0,1)), random(i+float2(1,1)), f.x), f.y);
}
float fbm(float2 p) {
    float v=0, a=0.5;
    for(int i=0;i<6;i++){ v += a * noise(p); p *= 2; a *= 0.5; }
    return v;
}

// Main fluid jet layer effect
[[ stitchable ]]
half4 fluid(float2      position,
            SwiftUI::Layer layer,
            float4      bounds,
            float4      params,
            half4       jetColor)
{
    float time     = params.x;
    float progress = params.y;
    bool  isLeft   = params.z > 0.5;
    float2 uv      = position / bounds.zw;
    float2 src     = float2(isLeft ? 0.0 : 1.0, 1.0);
    float2 tgt     = float2(0.5, 0.3);
    float cone    = smoothstep(0.9,1.0,dot(normalize(uv-src),normalize(tgt-src)))
                  * smoothstep(1.0,0.4,distance(uv,src));
    float tipY    = mix(src.y,tgt.y,progress);
    cone         *= smoothstep(tipY+0.1, tipY-0.1, uv.y);
    float edge    = fbm(uv*8.0 + time*0.5) * 0.25;
    float shape   = smoothstep(0.4-edge, 0.45-edge, cone);
    if(shape < 0.01) return half4(0);
    float inner   = smoothstep(0.4, 0.6, fbm((uv - float2(0,time*0.8))*6.0 + float2(time,0)));
    half3 col     = jetColor.rgb * inner;
    return half4(col, shape * jetColor.a);
}
