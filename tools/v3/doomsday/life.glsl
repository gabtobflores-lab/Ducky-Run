/* Doomsday's last tower, in pieces: every bay of every storey is a body of its own, and where each one is was worked out beforehand as real physics (bake/sim/fall.py). Its face is the tower as it was filmed (city.webp), thrown
   back onto it from where the camera stood, so while it stands it is the picture, to the pixel; where it tears, its floors and rooms show. What it gives back is light, as its square root, times how much it covers */
varying vec3 r,n;varying vec4 q;varying vec2 k;   /* r: where this point was while the tower stood; n: which way it faces now; q: how torn, whether it is the outside, chance, how high it is now; k: where on its side */
uniform sampler2D art,lit;uniform vec4 ky,am,bl,fb; /* ky: the light at the end of the street; w: the fires. am: the light of the sky; w: how much of what has torn is gone. bl: a strike: its light; fb: the light of the burst at its foot */
/*ATLAS*/const vec4 TW=vec4(0.86800,0.00282,0.12785,0.66056),TB=vec4(0.41440,0.03750,0.14800,0.58625),AM=vec4(0.00195,0.00162,0.61035,0.57443),TA=vec4(0.61621,0.00162,0.09033,0.37945),TF=vec4(0.71045,0.00162,0.09033,0.37945),DP=vec4(0.61621,0.38430,0.25439,0.23948),FI=vec4(0.00195,0.57929,0.30518,0.28722),FA=vec4(0.31104,0.62540,0.48828,0.16586),SK=vec4(0.00382,0.00275,0.97710,0.54608),SA=vec4(0.80322,0.62540,0.12500,0.08010),MI=vec4(0.00382,0.55296,0.59637,0.22008),MA=vec4(0.00195,0.86893,0.30518,0.12945),A0=vec4(0.31104,0.86893,0.12207,0.12945),A1=vec4(0.43701,0.86893,0.12207,0.12945),B0=vec4(0.60782,0.55296,0.23855,0.22008),B1=vec4(0.00382,0.77717,0.23855,0.22008);const float KC=2.20,KA=0.30,KF=2.50,KS=2.00,AK=7.00,BK=1.00,CW=0.86386,DH=3454.;const vec4 WC=vec4(6.,402.,1030.,0.250);const vec2 WI=vec2(50.,84.);const vec3 AC=vec3(1.5062,0.8827,0.6713);const vec2 DS=vec2(2424.,3613.);/*ATLAS*/
const vec3 KEY=vec3(.02589,.98868,.14781);
float nz3(vec3 p){return vn(p.xy*1.7+p.z*1.31)*.6+vn(p.yz*3.1-p.x*2.17)*.4;}
void main(){vec3 N=normalize(n),c;float a=1.,e=nz3(r*.9+q.z*7.),fl=.8+.25*sin(t*7.+r.z*.7)*sin(t*3.1+r.x);
  if(q.y>.5){vec2 v=(vec2(.75*r.x/r.y/.78125+.5,.6-.75*(r.z-6.)/r.y)-TB.xy)/TB.zw;if(v.x<0.||v.y<0.||v.x>1.||v.y>1.)discard;vec4 o=texture2D(art,TW.xy+v*TW.zw);a=smoothstep(.12,.6,o.a);
    vec2 pn=floor((k*.5+.5)*vec2(3.,2.)+.001);a*=smoothstep(-.03,.03,h12(pn*17.3+q.z*911.)*.55+vn(r.xz*.16)*.45+.22-q.x*am.w);   /* whole panels of the front come off */
    if(a<.06)discard;float m=texture2D(lit,TA.xy+v*TA.zw).r,f=texture2D(lit,TF.xy+v*TF.zw).r;
    c=o.rgb*o.rgb*KC*ky.rgb+m*m*KA*1.5*vec3(.46,.80,1.12)*am.rgb+vec3(1.,.36,.075)*f*f*KF*ky.w*fl+bl.rgb*(.02+.10*m)+m*fb.rgb*.34*exp(-max(r.z,0.)*.034);}
  else{vec2 g=abs(k);float s=max(smoothstep(.74,.80,g.y),smoothstep(.84,.90,g.x)*.8),w=abs(N.z)>.7?1.:0.;s=mix(s,.75,w);if(q.z<2.&&e+.42<q.x*am.w*.8)discard;
    c=vec3(.30,.27,.25)*mix(.10,1.,s)*(.45+.9*e);c*=vec3(.62,.86,1.10)*am.rgb*(.10+.16*max(N.z,0.))+fb.rgb*.5*exp(-max(q.w,0.)*.034)+ky.rgb*vec3(1.5,.62,.24)*max(dot(N,KEY),0.)*.9+bl.rgb*.3;
    c+=vec3(1.,.30,.05)*ky.w*(1.-s)*smoothstep(.45,.8,e)*(exp(-abs(r.z-101.)*.13)+exp(-abs(r.z-58.)*.16))*.5*fl;}
  gl_FragColor=vec4(sqrt(clamp(c/KC,0.,1.))*a,a);}
