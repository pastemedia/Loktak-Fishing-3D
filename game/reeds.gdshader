shader_type spatial;
render_mode cull_disabled;
varying float tip;
void vertex(){
 tip=VERTEX.y;
 vec3 w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 VERTEX.x+=tip*tip*.11*sin(dot(w.xz,vec2(.8,.57))+TIME*1.46);
 VERTEX.z+=tip*tip*.045*cos(w.z+TIME*2.4);
}
void fragment(){
 ALBEDO=COLOR.rgb*(.16+smoothstep(0.,.87,tip)*.92);
 ROUGHNESS=.9;
}
