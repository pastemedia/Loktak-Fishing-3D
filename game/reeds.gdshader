shader_type spatial;
render_mode cull_disabled;
varying float tip;
varying float straw;
void vertex(){
 tip=VERTEX.y;
 vec3 w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 straw=smoothstep(.43,.94,sin(w.x*.58)*cos(w.z*.69)+.22*sin(w.z*4.));
 VERTEX.x+=tip*tip*.11*sin(dot(w.xz,vec2(.8,.57))+TIME*1.46);
 VERTEX.z+=tip*tip*.045*cos(w.z+TIME*2.4);
}
void fragment(){
 ALBEDO=mix(COLOR.rgb,vec3(.62,.43,.118),straw*.78)*(.19+smoothstep(0.,.87,tip)*1.09);
 ROUGHNESS=.9;
}
