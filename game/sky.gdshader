shader_type sky;
#include "res://light.gdshaderinc"
void sky(){
 vec3 d=EYEDIR;
 float h=max(d.y,0.);
 float s=max(dot(d,sun),0.);
 vec3 c=environment_ray(d,0.);
 vec2 star=floor(d.xz/(h+.03)*180.);
 float sparkle=fract(sin(dot(star,vec2(13.1,43.8)))*8743.43);
 c+=step(.998,sparkle)*smoothstep(.03,.46,h)*(1.-day)*.48;
 COLOR=c+mix(vec3(.86,.94,1.),vec3(2.,1.72,1.13),day)*smoothstep(.99986,.99991,s);
}
