shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_always;
#include "res://light.gdshaderinc"
uniform sampler2D noise_tex:repeat_enable,filter_linear_mipmap;
uniform sampler2D scene:hint_screen_texture,filter_linear,repeat_disable;
uniform float aerial;
uniform vec2 bob;
uniform vec4 wake;
uniform vec3 blade;

uniform vec2 shoal;
varying vec3 world;
void vertex(){
 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
float rings(float l,float rate){
 float wave=fract(TIME*rate);
 return (1.-wave)*smoothstep(.0,.08,wave)*exp(-abs(l-wave*2.2)*21.);
}
void fragment(){
 vec2 p=world.xz;
 vec3 d=normalize(world-CAMERA_POSITION_WORLD);
 float t=TIME;
 vec2 a=p*vec2(.044,.018)+vec2(.006,.011)*t;
 vec2 b=p*vec2(.015,.032)-vec2(.007,.002)*t;
 vec2 n=vec2(texture(noise_tex,a).r+texture(noise_tex,b*2.).r,texture(noise_tex,b).r+texture(noise_tex,a*2.4).r)-1.;
 vec2 fine=p*vec2(.164,.058)+vec2(t*.017,t*.028);
 float capillary=texture(noise_tex,fine).r-.5;
 float swells=sin(p.x*11.+p.y*3.+t*2.4+capillary*6.)*.3+sin(p.x*19.-p.y*6.-t*3.2+capillary*5.)*.22;
 float fade=smoothstep(.013,.24,-d.y);
 n+=vec2(swells*.32+capillary*.38,swells*.17+capillary*.22)*fade;
 float breeze=.5+.5*sin(dot(p,vec2(.067,.103))+TIME*.38);
 n*=(.24+.26*fade)*(.64+.48*breeze+rain*.76);
 float l=distance(p,bob);
 n+=.35*vec2(sin(l*28.-t*7.))*exp(-1.2*l);
 if(rain>.0)n+=rain*.42*(texture(noise_tex,p*.4+t*.1).rr-.5);
 vec2 delta=p-wake.xy;
 float stern=dot(delta,vec2(sin(wake.z),cos(wake.z)));
 float side=abs(dot(delta,vec2(cos(wake.z),-sin(wake.z))));
 float tail=side-.405-max(0.,stern)*.24;
 float dip=distance(p,blade.xy);
 n+=blade.z*exp(-dip*3.)*sin(dip*35.-TIME*8.);
 float wave=exp(-abs(tail)*3.)*smoothstep(-3.,0.,stern)*(1.-smoothstep(0.,9.,stern))*wake.w*.18;
 n+=wave*sin(tail*17.-t*5.);
 vec3 r=reflect(d,normalize(vec3(n.x*.23,1.,n.y*.17)));
 float s=max(dot(r,sun),0.);
 vec3 sky=environment_ray(r,.65);
 vec3 deep=mix(vec3(.006,.024,.061),vec3(.003,.072,.17),noon)*(.12+.88*day);
 float fresnel=pow(clamp(1.+d.y,0.,1.),3.9);
 vec3 c=mix(deep,sky,min(.98,.26+.70*fresnel+.13*noon));
 vec2 distortion=n*vec2(.013,.036)*smoothstep(0.,.045,-d.y);
 vec3 mirror=texture(scene,clamp(SCREEN_UV+distortion,vec2(.001),vec2(.999))).rgb;
 float shade=1.-smoothstep(.025,.47,dot(mirror,vec3(.25,.65,.1)));
 c=mix(c,mirror,.024+.87*shade*max(.15,fresnel)*(.36+.64*day));
 c+=mix(vec3(.18,.23,.33),vec3(1.,.59,.22),day)*(.12*pow(s,26.)+.39*pow(s,680.)+5.6*pow(s,4400.))*(1.-shade*.8);
 c=mix(c,mix(deep,sky,.15+.19*fresnel),.63*aerial);
 c*=mix(vec3(1.),vec3(.76,.91,1.03),noon*(1.-rain));
 float bubbles=rings(distance(p,shoal),.57)+rings(distance(p,shoal+vec2(.27,.6)),.83);
 ALBEDO=c+vec3(.11)*blade.z*rings(dip*2.9+n.x*.21,1.53)+vec3(.5)*wave*abs(n.x)+vec3(.85,1.,.94)*(.54*rings(l,.81)+bubbles*.88);
 ALPHA=1.;
}
