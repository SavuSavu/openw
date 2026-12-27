shader_type spatial;
varying vec3 wp;
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 float t=wp.x+wp.z;
 float u=fract(t*.28);
 float id=floor(t*.28);
 float v=wp.y;
 float shade=fract(sin(id*73.14)*1222.123);
 float bars=step(.935,u)+step(v,.44)+step(abs(v-2.85),.045);
 vec3 tint=mix(vec3(.029,.081,.099),vec3(.11,.18,.21),shade);
 float blinds=.017*step(fract(v*5.),.5)*step(.72,shade);
 float seam=(1.-smoothstep(.0,.03,abs(u-.29)))*.025;
 float glow=step(.86,shade)*step(.5,v)*step(v,2.7);
 ALBEDO=mix(tint+blinds+seam+glow*vec3(.4,.2,.04),vec3(.18,.16,.13),min(1.,bars));
 ROUGHNESS=mix(.18+.21*shade,.79,min(1.,bars));
 SPECULAR=.43;
}
