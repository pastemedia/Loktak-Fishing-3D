shader_type spatial;
render_mode cull_disabled,unshaded;
uniform sampler2D noise_tex:repeat_enable,filter_linear_mipmap;
uniform float day;
varying vec3 p;
uniform sampler2D profiles:repeat_disable,filter_linear;
void vertex(){
 if(VERTEX.y>0.){
  float r=length(VERTEX.xz);
  float layer=round((r-410.)/275.);
  float n=mod(round(atan(VERTEX.z,VERTEX.x)*720./TAU)+720.,720.);
  vec2 grid=clamp(MODEL_MATRIX[3].xz/2000.+vec2(4.,8.),vec2(0.),vec2(8.,12.));
  vec2 uv=(grid+vec2(floor(n*.5)*9.,layer*13.)+.5)/vec2(3240.,39.);
  float h=textureLod(profiles,uv,0.).r;
  if(mod(n,2.)>.5){
   uv.x=(mod(floor(n*.5)+1.,360.)*9.+grid.x+.5)/3240.;
   h=mix(h,textureLod(profiles,uv,0.).r,.5);
  }
  VERTEX.y=(h*.255+.0012*sin(n*2.5)+.001*sin(n*.64))*r*1.3;
 }
 p=VERTEX;
}
void fragment(){
 vec2 q=vec2(atan(p.z,p.x)*4.,p.y*.006);
 float ridge=texture(noise_tex,q+vec2(p.y*.005,0.)).r;
 float trees=texture(noise_tex,q*8.).r;
 vec3 distant=mix(vec3(.027,.057,.081),vec3(.129,.151,.17),smoothstep(380.,1100.,length(p)));
 vec3 c=distant*(.56+ridge*.6+trees*.23);
 ALBEDO=(c+vec3(.119,.084,.058)*exp(-max(p.y,0.)*.145))*(.03+.97*day);
}
