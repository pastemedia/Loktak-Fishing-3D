shader_type spatial;
render_mode cull_disabled;
varying vec3 p;
void vertex(){p=VERTEX;}
void fragment(){
 vec3 c=pow(COLOR.rgb,vec3(1.94));
 vec2 plane=vec2(abs(p.x)>.255?p.z:p.x,p.y);
 float fiber=sin(plane.y*1570.+.51*sin(plane.x*71.));
 float strip=sin(plane.x*98.)*sin(plane.y*211.);
 float wear=.79+.052*fiber+.12*strip+.05*sin(plane.x*216.);
 float edge=min(.265-abs(p.x),.345-abs(p.z));
 float occlusion=mix(.37,1.,smoothstep(.0,.112,max(edge,p.y*.62)));
 ALBEDO=c*wear*occlusion;
 ROUGHNESS=.77;
 SPECULAR=.18;
}
