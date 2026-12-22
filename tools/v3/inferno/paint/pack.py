# the painted layers into one sheet (premultiplied by the browser), and their places for the shader
import numpy as np, cv2, sys
from PIL import Image
P=sys.argv[1]; K=np.load(P+'night.npy').shape[1]/1760; A=np.zeros((2048,2048,4),np.float32); D={}
def put(k,x0,x1,y0,y1,s,ax,ay):
    a=np.load(P+k+'.npy').astype(np.float32)
    if a.shape[2]==3: a=np.dstack([a,np.ones(a.shape[:2],np.float32)])
    c=a[round(y0*K):round(y1*K),round((x0+340)*K):round((x1+340)*K)].copy(); c[...,:3]*=c[...,3:]
    w,h=round((x1-x0)*s),round((y1-y0)*s); c=cv2.resize(c,(w,h),interpolation=cv2.INTER_AREA if s<=K else cv2.INTER_CUBIC); c=np.clip(c,0,1); al=c[...,3:]; c[...,:3]=np.where(al>.004,c[...,:3]/np.maximum(al,.004),0)
    assert ax+w<=2048 and ay+h<=2048,(k,ax+w,ay+h); assert A[ay:ay+h,ax:ax+w].max()==0,k; A[ay:ay+h,ax:ax+w]=c; D[k]=(x0,y0,x1,y1,ax,ay,s); print(k,w,h,'at',ax,ay)
put('mount',-200,1200,760,1700,.85,0,0); put('mass',490,1420,0,650,.7,1194,0); put('column',540,980,400,800,.85,1194,460); put('spill',316,640,700,915,.85,1572,460)
put('front',-340,1420,1424,2004,.8,0,803); put('mist',-340,1420,1270,1870,.35,1412,803); put('night',-340,1420,0,1700,.45,0,1272)
Image.fromarray((np.clip(A,0,1)*255+.5).astype(np.uint8),'RGBA').save(sys.argv[2],quality=int(sys.argv[3]),method=6,alpha_quality=88)
import os;print(os.path.getsize(sys.argv[2])//1024,'KB')
