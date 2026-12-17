shader_type spatial;
render_mode cull_disabled;
varying vec3 p;
void vertex(){p=VERTEX;}
void fragment(){
 vec2 uv=p.xz/vec2(.561,.612)+.5;
 vec2 q=floor(uv*vec2(34.,39.));
 vec2 tile=abs(mod(q,14.)-7.);
 float edge=min(min(uv.x,1.-uv.x),min(uv.y,1.-uv.y));
 vec3 cream=vec3(.56,.44,.315);
 vec3 dye=mod(floor(q.x/14.)+floor(q.y/14.),2.)<1.?vec3(.23,.036,.038):vec3(.018,.113,.078);
 float d=tile.x+tile.y;
 vec3 c=(d<2.|| (d>=4.&&d<=6.))?dye:cream;
 if(edge<.047)c=vec3(.26,.137,.068);
 float weave=sin(p.x*890.)*sin(p.z*915.);
 ALBEDO=c*(.94+weave*.23);
 ROUGHNESS=.94;
}
