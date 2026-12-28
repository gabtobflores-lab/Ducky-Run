import OpenEXR, numpy as np, sys, os
from PIL import Image
from scipy.ndimage import gaussian_filter as gf, zoom
def rd(p, depth=False):
    v={}
    with OpenEXR.File(p) as f:
        for q in f.parts:
            for k,c in q.channels.items(): v[k]=np.array(c.pixels)
    k=[k for k in v if 'Depth' not in k and v[k].ndim==3 and v[k].shape[2]==4]; o=(v[k[0]] if k else np.stack([next(v[c] for c in v if c.split('.')[-1]==s and 'Depth' not in c) for s in 'RGBA'],-1)).astype('f4')
    if depth: z=next(q for k,q in v.items() if 'Depth' in k or k.split('.')[-1] in ('Z','V')); z=z if z.ndim==2 else z[...,0]; return o,np.minimum(z,1e5).astype('f4')
    return o
EYE,FOC,HOR=6.,.75,.60
def grid(w,h): X,Y=np.meshgrid((np.arange(w)+.5)/w-.5,.5-(np.arange(h)+.5)/h); return X*w/h,Y   # as in the shader: x, y in picture heights, 0 in the middle
def dirs(x,y): d=np.stack([x,np.full_like(x,FOC),y+.10],-1); return d/np.linalg.norm(d,axis=-1,keepdims=True)
KAZ,KEL=np.radians(1.5),np.radians(8.5); KEY=np.array([np.sin(KAZ)*np.cos(KEL),np.cos(KAZ)*np.cos(KEL),np.sin(KEL)])
def hg(c,g): return (1-g*g)/(1+g*g-2*g*c)**1.5
def haze(x,y):   # what the air itself glows like, looking that way
    d=dirs(x,y); c=np.clip(d@KEY,0,1); e=np.maximum(d[...,2],0)[...,None]; k=(c[...,None])
    return np.array([1.,.43,.135])*(1.9*k**60+1.0*k**14+.30*k**4)*np.exp(-e*1.5)+np.array([.040,.070,.090])*(1-.4*e)
def film(c,ex=1.):
    c=np.maximum(c*ex,0); l=c@np.array([.2126,.7152,.0722]); c=c*(2.51*c+.03)/(c*(2.43*c+.59)+.14); return np.clip(c,0,1)**(1/2.2)
def bloom(c,s): b=np.minimum(c,6.); return c*.86+.09*gf(b,(s,s,0))+.05*gf(b,(s*4,s*4,0))*np.array([1.,.8,.6])
if __name__=='__main__':
    k,z=rd('street_key.exr',True); a=rd('street_amb.exr'); f=rd('street_fire.exr'); h,w=z.shape; x,y=grid(w,h); al=k[...,3:]
    surf=k[...,:3]*1.+a[...,:3]*1.+f[...,:3]*1.; hz=haze(x,y); ky=(y+.10)/FOC; zz=np.where(al[...,0]>.5,z,3000.); hh=np.maximum(EYE+ky*zz,0); T=np.exp(-zz/330.*(.25+.75*np.exp(-hh/70.)))[...,None]
    sky=np.array([.055,.075,.095])*.8+haze(x,y)*.9
    c=(surf+sky*(1-al))*T+hz*(1-T); im=film(bloom(c,h/160),float(sys.argv[1]) if len(sys.argv)>1 else 1.)
    im=(im*255).astype('u1'); Image.fromarray(im).save('c.png'); m=int(h*.462/2); Image.fromarray(im[:,w//2-m:w//2+m]).resize((int(2*m*1200/h),1200),3).save('c_ph.png')
    s=film(surf,1.5); Image.fromarray((s*255).astype('u1')).resize((int(w*1200/h),1200),3).save('s.png')
