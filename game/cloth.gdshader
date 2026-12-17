shader_type spatial;
render_mode cull_disabled;
uniform sampler2D weave:filter_linear_mipmap,repeat_enable;
varying vec3 p;
varying vec3 n;
void vertex(){p=VERTEX;n=NORMAL;}
void fragment(){
 vec3 c=COLOR.rgb;
 if(c.b>c.g*1.35 && c.r>c.b){
  vec2 uv=vec2(p.x+.27*p.z,p.y+.4*p.z);
  float texture_fiber=texture(weave,uv*2.5).r;
  float v=uv.x*62.+p.y*7.+3.*sin(p.y*10.+p.x*9.);
  float folds=sin(v)*.15+sin(1.81*v+2.)*.08;
  float crease=cos(112.*p.y+7.*sin(uv.x*14.))*.16;
  float detail=mix(crease,folds,smoothstep(.21,.36,p.y));
  float shade=.51+.54*abs(n.x)+.19*texture_fiber+detail;
  c*=shade;
  NORMAL=normalize(NORMAL+vec3(detail*.81,detail*.46,0.));
 }
 ALBEDO=c;
 ROUGHNESS=.89;
}
