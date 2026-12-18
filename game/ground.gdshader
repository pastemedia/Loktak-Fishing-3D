shader_type spatial;
render_mode cull_disabled;
uniform sampler2D noise_tex:repeat_enable,filter_linear_mipmap;
varying vec3 world;
void vertex(){
 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
 vec2 q=world.xz+world.y*vec2(.28,.43);
 float grove=texture(noise_tex,q*.0017).r;
 float leaves=texture(noise_tex,q*.019).r;
 float twig=texture(noise_tex,q*.067).r;
 float sunlit=smoothstep(.21,.86,.42*grove+.43*leaves+.15*twig);
 vec3 tint=mix(vec3(.19,.32,.24),vec3(1.12,1.04,.67),sunlit);
 float field=smoothstep(.47,.63,grove)*smoothstep(.35,.52,leaves);
 vec3 grass=mix(vec3(.044,.112,.016),vec3(.19,.26,.048),field);
 vec3 land=mix(grass,COLOR.rgb*.78,smoothstep(.8,2.6,world.y));
 ALBEDO=land*tint*(.65+.66*twig)*mix(.25,1.,smoothstep(.03,.61,world.y));
 ROUGHNESS=.94;
 SPECULAR=.13;
}