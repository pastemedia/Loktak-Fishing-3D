shader_type spatial;
render_mode cull_disabled;
uniform sampler2D hide:source_color,filter_linear_mipmap,repeat_enable;
varying vec3 p;
void vertex(){p=VERTEX;}
void fragment(){
 vec2 uv=vec2(p.x-p.z*.54,p.y+p.z*.46)*3.7;
 vec3 grain=texture(hide,uv).rgb;
 float pores=texture(hide,uv*2.58).r;
 float textile=sin(uv.x*382.)*sin(uv.y*391.);
 vec3 leather=COLOR.rgb*(.66+grain.r*2.2+textile*.07);
 ALBEDO=leather;
 ROUGHNESS=clamp(.87-pores*.72,.36,.91);
 NORMAL=normalize(NORMAL+vec3((grain.r-.31)*.42,(pores-.28)*.41,0.));
}
