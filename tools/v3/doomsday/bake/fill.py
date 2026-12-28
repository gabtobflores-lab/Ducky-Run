"""Writes where everything lies on the sheets (atlas.json, dust.json) into sky.glsl, life.glsl and pass.glsl, between their two ATLAS marks: python3 fill.py <folder with atlas.json and dust.json> <folder of the shaders>"""
import json,sys
A=json.load(open(sys.argv[1]+'/atlas.json')); D=json.load(open(sys.argv[1]+'/dust.json')); aw,ah=A['A']; pw,ph=A['P']; lw,lh=A['L']; t=A['t']; K=A['K']; out=sys.argv[2]
def r(n,W,H): x,y,w,h=t[n]; return 'vec4(%.5f,%.5f,%.5f,%.5f)'%(x/W,y/H,w/W,h/H)
C='/*ATLAS*/const vec4 TW=%s,TB=vec4(%s),'%(r('TW',aw,ah),','.join('%.5f'%q for q in A['TB']))+','.join('%s=%s'%(n,r(n,pw,ph) if n in ('SK','MI','B0','B1') else r(n,lw,lh)) for n in ('AM','TA','TF','DP','FI','FA','SK','SA','MI','MA','A0','A1','B0','B1'))+';const float KC=%.2f,KA=%.2f,KF=%.2f,KS=%.2f,AK=%.2f,BK=%.2f,CW=%.5f,DH=%d.;const vec3 AC=vec3(%s);const vec2 DS=vec2(%d.,%d.);/*ATLAS*/'%(K['KC'],K['KA'],K['KF'],K['KS'],K['AK'],K['BK'],1250/aw,D['sh'],','.join('%.4f'%q for q in A['AC'][0]),*D['size'])
for n in ('sky','life','pass'): p=out+'/'+n+'.glsl'; a,_,b=open(p).read().split('/*ATLAS*/'); open(p,'w').write(a+C+b)
