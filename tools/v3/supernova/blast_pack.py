# python3 blast_sim.py 126 78 vol.npz 5, then python3 blast_pack.py vol.npz . 55
# packs the simulated volume for the game: three moments of the gas (density), and, coarser, which layer of the star it came from and how much of the centre's light gets there
import numpy as np, sys
from PIL import Image
from scipy.ndimage import zoom, gaussian_filter, map_coordinates
d=np.load(sys.argv[1]); N=d['rho'].shape[0]; M=126; C=62
ax=(np.arange(N)+.5)/N*2-1; Z,Y,X=np.meshgrid(ax,ax,ax,indexing='ij'); r=np.sqrt(X*X+Y*Y+Z*Z); edge=np.clip((1.0-r)/.10,0,1)
def res(a,m): return a if a.shape[0]==m else np.clip(zoom(a,m/a.shape[0],order=1),0,None)
def tiles(a,cols):                                  # slices side by side, each with a border of one so that neighbours never bleed in
    m=a.shape[0]; t=m+2; rows=(m+cols-1)//cols; o=np.zeros((rows*t,cols*t),np.float32)
    for i in range(m): o[(i//cols)*t:(i//cols)*t+t,(i%cols)*t:(i%cols)*t+t]=np.pad(a[i],1,mode='edge')
    return o
den=[]; aux=[]
for kr,kl in (('r0','l0'),('r1','l1'),('rho','lay')):
    a=d[kr].astype(np.float32)*edge; l=d[kl].astype(np.float32); den.append(res(a,M)); 
    # light from the middle, dimmed by all the gas on its way
    g=res(a,C); e=(np.arange(C)+.5)/C*2-1; z,y,x=np.meshgrid(e,e,e,indexing='ij'); T=np.zeros_like(g); n=30
    for i in range(n): 
        u=(i+.5)/n; p=np.stack([(q*u+1)/2*C-.5 for q in (z,y,x)]); T+=map_coordinates(g,p,order=1,mode='nearest')
    L=np.exp(-T/n*np.sqrt(x*x+y*y+z*z)*5.2); aux+= [res(gaussian_filter(l*a,1.0)/(gaussian_filter(a,1.0)+.02),C),L]
D=np.stack([tiles(np.sqrt(np.clip(gaussian_filter(a,.62)/1.25,0,1)),16) for a in den],-1); A0=np.stack([tiles(a,8) for a in (aux[0],aux[2],aux[4])],-1); A1=np.stack([tiles(np.sqrt(np.clip(a,0,1)),8) for a in (aux[1],aux[3],aux[5])],-1)
import os; q=int(sys.argv[3]) if len(sys.argv)>3 else 55
for i in range(3):                                     # a gray picture for each moment: n_d0..2 the gas, n_a0..2 its layers and light side by side
    for n,a in ((f'n_d{i}',D[...,i]),(f'n_a{i}',np.concatenate([A0[...,i],A1[...,i]],1))): f=os.path.join(sys.argv[2],n+'.webp'); Image.fromarray((np.clip(a,0,1)*255+.5).astype('u1')).save(f,quality=q,method=6); print(n,os.path.getsize(f)//1024,'KB')
