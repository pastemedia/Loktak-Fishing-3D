shader_type spatial;
render_mode cull_disabled;
uniform sampler2D leaves:source_color,filter_linear_mipmap;
uniform sampler2D cutout:filter_linear_mipmap;
varying float height;
void vertex(){
 vec3 w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 height=VERTEX.y;
 VERTEX.x+=.043*sin(w.x*.6+w.z*.32+TIME*1.15)*UV.y;
}
void fragment(){
 float coverage=texture(cutout,UV).r;
 if(coverage<.34)discard;
 vec3 leaf=texture(leaves,UV).rgb*COLOR.rgb;
 ALBEDO=leaf*mix(.46,1.28,smoothstep(2.,7.,height));
 EMISSION=leaf*.08;
 ROUGHNESS=.76;
}
