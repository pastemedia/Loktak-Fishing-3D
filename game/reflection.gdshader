shader_type spatial;
render_mode unshaded,cull_disabled;
varying float depth;
void vertex(){
 vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 depth=-p.y;
}
void fragment(){
 if(depth<0.)discard;
 ALBEDO=COLOR.rgb*vec3(.34,.46,.45);
}
