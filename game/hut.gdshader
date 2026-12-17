shader_type spatial;
render_mode cull_disabled;
uniform sampler2D wood:source_color,repeat_enable,filter_linear_mipmap;
uniform sampler2D bamboo:source_color,repeat_enable,filter_linear_mipmap;
uniform sampler2D iron:source_color,repeat_enable,filter_linear_mipmap;
varying vec3 p;
varying vec3 n;
void vertex(){p=VERTEX;n=NORMAL;}
void fragment(){
 vec2 q=vec2(abs(n.x)>.7?p.z:p.x,p.y);
 vec3 c=COLOR.rgb;
 float occlusion=.7+.3*smoothstep(0.,1.,p.y);
 if(p.y>3.02 && abs(n.y)>.68){
  c=texture(iron,p.xz*vec2(.33,.29)).rgb*1.24+vec3(.04,.054,.06);
  ROUGHNESS=.56;
  METALLIC=.26;
 }else if(p.y>.96&&p.y<3.16&&abs(p.z)<1.19&&max(abs(p.x),abs(p.z))<2.12){
  c=texture(bamboo,q*.68).rgb*.96;
  occlusion*=.37+.46*smoothstep(0.,1.2,3.13-p.y);
  ROUGHNESS=.94;
 }else{
  if(abs(n.y)>.84)q=p.xz;
  c*=texture(wood,q*.76).rgb*4.7;
  ROUGHNESS=.81;
 }
 ALBEDO=c*occlusion;
}
