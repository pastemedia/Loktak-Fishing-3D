// Equirectangular radiance is shared by the sky and reflected water rays.
uniform sampler2D sunrise:filter_linear_mipmap,repeat_enable;
uniform sampler2D midday:filter_linear_mipmap,repeat_enable;
uniform vec3 sun;
uniform vec3 horizon:source_color;
uniform vec3 top:source_color;
uniform float day;
uniform float noon;
uniform float rain;
uniform float azimuth;
vec3 environment_ray(vec3 ray, float lod){
 float h=max(0.,ray.y);
 float u=(atan(ray.z,ray.x)-azimuth)/TAU;
 float elevation=asin(clamp(h,0.,1.))/PI;
 vec3 dawn=textureLod(sunrise,vec2(.6128+u,.5-elevation*.89),lod).rgb;
 vec3 blue=textureLod(midday,vec2(.5947+u,.5-elevation),lod).rgb;
 // Retain the photographic clouds but let the directional light drive the solar disc.
 dawn=min(dawn,vec3(5.))*vec3(.55,.39,.29);
 blue=min(blue,vec3(3.))*.91;
 vec3 c=mix(dawn,blue,noon);
 c=c/(.71+c*.77);
 float s=max(dot(sun,ray),0.);
 c=mix(mix(horizon,top,1.-exp(-4.*h)),c,day);
 c=mix(c,vec3(dot(c,vec3(.21,.72,.07)))*vec3(.61,.70,.79),rain*.93);
 c+=mix(vec3(.09,.15,.26),vec3(1.,.55,.195),day)*(.145*pow(s,13.)+.54*pow(s,410.));
 return c;
}
