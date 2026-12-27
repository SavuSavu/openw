shader_type spatial;
uniform sampler2D grit:repeat_enable,filter_linear_mipmap;
void fragment(){
 vec2 uv=(UV-0.5)*1700.;
 float micro=texture(grit,uv*0.52).r;
 float patch=texture(grit,uv*0.041).r;
 float wash=texture(grit,uv*0.012).r;
 float edge=smoothstep(8.7,10.6,min(abs(mod(uv.x+50.,100.)-50.),abs(mod(uv.y+50.,100.)-50.))+patch*.6);
 float lane=min(abs(mod(uv.x+50.,100.)-50.),abs(mod(uv.y+50.,100.)-50.));
 float tracks=(1.-smoothstep(.0,.22,abs(abs(lane-4.)-.82)));
 ALBEDO=vec3(.078,.088,.103)*(.62+.40*micro+.25*patch+.14*wash-.07*tracks)+edge*vec3(.047,.031,.013);
 ROUGHNESS=clamp(.65+.2*patch-.09*tracks+.14*edge,.45,.98);
 SPECULAR=.27;
}
