shader_type sky;
uniform float height_km=0.;
float hash(vec2 p){return fract(sin(dot(p,vec2(41.17,93.1)))*17417.);}
void sky(){
 vec3 d=EYEDIR;
 float h=height_km;
 float night=smoothstep(8.,85.,h);
 float rim=d.y+.035+min(.68,sqrt(h)*.015)+d.x*d.x*.12*night;
 vec2 uv=d.xy/(abs(d.z)+.1);
 vec2 p=uv*370.;
 float star=step(.997,hash(floor(p)))*(1.-smoothstep(.0,.45,length(fract(p)-.5)));
 vec3 space=vec3(.004,.008,.035)+star*2.;
 float moon=length(uv-vec2(.34,.14));
 space+=vec3(.49,.65,.87)*(1.-smoothstep(.051,.052,moon))*smoothstep(.0,.09,length(uv-vec2(.37,.13)));
 vec3 air=mix(vec3(.64,.86,1.),vec3(.035,.26,.7),smoothstep(.0,.34,rim));
 vec3 col=mix(air,space,night);
 float sun=length(uv-vec2(-.28,.17));
 col+=vec3(1.,.83,.56)*(.008/(sun+.001)+4.*(1.-smoothstep(.018,.02,sun)));
 vec2 a=uv*vec2(22.,110.)+vec2(h*.06,h*.4);
 float clouds=sin(a.x+sin(2.*a.y))+sin(a.y+sin(a.x*3.))+sin(a.x*.6+a.y*.7);
 col=mix(col,vec3(1.),smoothstep(1.,2.8,clouds)*.65*(1.-night));
 vec3 sea=mix(vec3(.014,.11,.26),vec3(.35,.61,.8),smoothstep(.25,2.8,clouds));
 COLOR=mix(sea,col,smoothstep(-.012,.003,rim))+vec3(.1,.48,1.)*exp(-abs(rim)*58.)*night;
}
