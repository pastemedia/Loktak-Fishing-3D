shader_type spatial;
render_mode cull_disabled;
varying vec3 local_pos;
void vertex(){
 local_pos=VERTEX;
 float tail=smoothstep(.0,1.12,-VERTEX.x);
 VERTEX.z+=tail*.19*sin(TIME*7.+VERTEX.x*3.);
}
void fragment(){
 vec2 p=local_pos.xy*vec2(24.,29.);
 p.x+=.5*mod(floor(p.y),2.);
 float scale=length(fract(p)-.5);
 float glint=smoothstep(.28,.5,scale);
 float body=step(-.69,local_pos.x)*step(local_pos.x,.33)*step(.052,abs(local_pos.z));
 vec3 c=COLOR.rgb*(1.-.24*glint*body);
 float shine=pow(max(dot(normalize(NORMAL),normalize(vec3(.1,.58,.9))),0.),12.);
 ALBEDO=c;
 EMISSION=.26*c+vec3(.17,.21,.22)*shine*body;
 ROUGHNESS=.28;
}
