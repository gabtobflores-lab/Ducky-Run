# packs the key frames for the game: webp pictures (light, squeezed to 0..1 and square-rooted) and one small grey picture of where the gas goes between them
import numpy as np,sys,io,os,json
from PIL import Image
from scipy.ndimage import gaussian_filter
from tone import tone
D,O,Q=sys.argv[1],sys.argv[2],int(sys.argv[3]); os.makedirs(O,exist_ok=True); z=np.load(D+'/raw.npz'); A=z['A']; K=len(A); tot=0; SC=.09
def fill(m):
    w=m[...,2:]; ref=w.max()*.004+1e-12; s=[1.0,2.5,6,14]; out=None
    for q in s[::-1]:
        W=gaussian_filter(w[...,0],q,mode='constant'); d=np.stack([gaussian_filter(m[...,c],q,mode='constant') for c in (0,1)],-1)/(W[...,None]+1e-15); a=(W/(W+ref))[...,None]; out=d*a if out is None else out*(1-a)+d*a
    return out
rows=[]
for k in range(K):
    c=tone(A[k].astype(np.float32)); im=Image.fromarray((np.sqrt(c)*255+.5).astype(np.uint8)); f='%s/k%02d.webp'%(O,k); im.save(f,quality=Q,method=6); tot+=os.path.getsize(f)
    F=fill(z['MF'][k]) if k<K-1 else np.zeros((64,64,2)); B=fill(z['MB'][k]) if k else np.zeros((64,64,2)); rows.append(np.concatenate([F[...,0],F[...,1],B[...,0],B[...,1]],1))
m=np.concatenate(rows,0); print('largest move',np.abs(m).max(),'typical',np.sqrt((m**2).mean())); g=np.clip(m/SC*.5+.5,0,1); Image.fromarray((g*255+.5).astype(np.uint8),'L').save(O+'/flow.webp',quality=92,method=6); print(K,'frames',tot//1024,'KB; flow',os.path.getsize(O+'/flow.webp')//1024,'KB',g.shape)
