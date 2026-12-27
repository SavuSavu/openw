shader_type spatial;
uniform vec4 lacquer:source_color;
varying vec3 local;
void vertex(){local=VERTEX;}
void fragment(){
 vec2 uv=vec2(local.x+local.z,local.y);
 float grain=fract(52.982*fract(dot(floor(uv*380.),vec2(.06711,.00584))));
 float fade=1.-smoothstep(.002,.007,length(fwidth(uv)));
 float grainOffset=(grain-.5)*fade;
 float spray=1.-smoothstep(.08,.75,abs(abs(local.z)-1.4));
 float dirt=(1.-smoothstep(.18,.52+spray*.25,local.y+grainOffset*.09))*.34;
 float edge=(1.-smoothstep(0.,.018,abs(local.y-.48)))*smoothstep(1.95,2.2,abs(local.z));
 float chips=edge*step(.33,grainOffset);
 ALBEDO=mix(lacquer.rgb*(1.+grainOffset*.03),vec3(.195,.143,.093),dirt);
 ALBEDO=mix(ALBEDO,vec3(.3),chips*.7);
 ROUGHNESS=.25+grainOffset*.065+dirt*.62+.05*sin(uv.x*9.);
 METALLIC=.09+chips*.36;
 SPECULAR=.42;
}
