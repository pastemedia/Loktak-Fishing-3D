shader_type spatial;
render_mode cull_disabled;
uniform int species;
uniform float motion=1.;
varying vec3 p;
void vertex(){
 p=VERTEX;
 float t=TIME*6.1+p.x*3.8;
 VERTEX.z+=motion*(.18*smoothstep(.05,1.15,-p.x)*sin(t)+.015*sin(t+1.));
}
void fragment(){
 vec3 c=pow(max(COLOR.rgb,vec3(.001)),vec3(2.05));
 float grit=fract(sin(dot(floor(p.xy*247.),vec2(12.99,78.23)))*43758.54);
 float grain=.48*sin(p.x*61.+sin(p.y*41.))+.23*sin(p.y*77.+p.x*23.)+.29*grit;
 c*=.91+.122*grain;
 float side=abs(p.z);
 float body=smoothstep(.028,.066,side)*(1.-smoothstep(.278,.43,p.x))*smoothstep(-.74,-.6,p.x);
 float line=p.y-.019+.015*p.x*p.x;
 vec2 q=vec2(p.x,line)*vec2(27.,39.);
 if(species==3)q*=.72;
 if(species==4 || species==5)q*=1.44;
 float stripe=sin(24.*p.x+sin(p.y*17.)+.45*sin(p.x*63.)+grain*.83);
 if(species==4 || species==6)c*=1.-body*.56*smoothstep(.04,.81,stripe)*smoothstep(-.115,.02,line);
 if(species==5){
  vec2 fleck=vec2(p.x*12.,p.y*18.);
  fleck.x+=.5*floor(fleck.y);
  c*=1.-body*.72*(1.-smoothstep(.12,.29,length(fract(fleck)-.5)));
 }
 q.x+=.5*mod(floor(q.y),2.);
 vec2 cell=fract(q)-.5;
 float arc=cell.x-.63*cell.y*cell.y;
 float edge=1.-smoothstep(.025,.13,abs(arc+.27));
 float gleam=1.-smoothstep(.0,.19,abs(arc+.13));
 float scales=species==7?0.:body*(1.-smoothstep(.25,.72,abs(line)*2.));
 c*=1.+scales*(.29*gleam-.31*edge+.13*grain);
 float side_band=exp(-abs(line-.065)*13.)*body;
 c+=vec3(.014,.032,.044)*side_band;
 float dorsal=smoothstep(.025,.21,p.y);
 c*=1.-.23*dorsal;
 float gill=exp(-abs(p.x-.37-p.y*p.y*1.08)*22.);
 c*=1.-.29*gill;
 c*=mix(.54,1.,motion);
 c*=1.-.22*body*(1.-smoothstep(.002,.008,abs(line)));
 vec3 n=normalize(NORMAL);
 float sheen=pow(max(dot(n,normalize(vec3(.18,.48,.88))),0.),13.);
 float film=pow(1.-abs(dot(n,VIEW)),2.);
 ALBEDO=c;
 float streak=pow(max(dot(n,normalize(vec3(.06,.35,.935))),0.),48.);
 EMISSION=.23*c+vec3(.071,.115,.135)*sheen*(.44+gleam*scales)+body*film*vec3(.044,.076,.089)+vec3(.1,.102,.09)*streak*(.51+.49*grit);
 METALLIC=.13*body;
 ROUGHNESS=.23+.17*edge*scales;
 SPECULAR=mix(.23,.52,motion);
}
