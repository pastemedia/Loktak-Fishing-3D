shader_type spatial;
render_mode cull_disabled;
uniform sampler2D boards:source_color,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D bumps:repeat_enable,filter_linear_mipmap_anisotropic;
varying vec3 p;
varying vec3 local_n;
void vertex(){p=VERTEX;local_n=NORMAL;}
void fragment(){
 bool crossbeam=abs(local_n.y)>.9&&p.y>.28;
 vec2 uv=crossbeam?vec2(p.z*.87,p.x*.47):vec2((p.y+abs(p.x)*.72)*1.26,p.z*.4+p.y*.41);
 uv+=vec2(floor(p.z*4.)*.287,0.)*float(crossbeam);
 vec3 grain=texture(boards,uv).rgb;
 vec3 map=texture(bumps,uv).rgb*2.-1.;
 vec3 wood=grain*mix(vec3(.46,.35,.27),COLOR.rgb*vec3(3.,3.3,3.6),.72);
 float edge=1.-smoothstep(.73,1.,abs(p.x)/max(.02,.59*(1.-p.z*p.z/9.61)));
 float ao=mix(.52,1.,smoothstep(.02,.32,p.y))*(.74+.26*edge);
 float frame=abs(fract((p.z+3.1)/.775+.5)-.5);
 ao*=1.-.41*exp(-frame*12.)*smoothstep(.14,.39,abs(p.x));
 float wet=1.-smoothstep(.04,.24,p.y+grain.g*.21);
 ALBEDO=wood*ao*mix(1.55,.74,wet);
 NORMAL=normalize(NORMAL+vec3(map.xy*.46,0.));
 ROUGHNESS=mix(.73,.31,wet);
 SPECULAR=.37;
}
