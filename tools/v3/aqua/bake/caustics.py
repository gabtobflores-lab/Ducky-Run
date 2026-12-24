# the light net under a rippled surface, as a tile without seams: rays are sent straight down through a periodic swell, bent by its slope, and gathered where they land
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter
R=512;M=6;N=R*M;rs=np.random.RandomState(7);yy,xx=np.meshgrid(np.arange(N)/N,np.arange(N)/N,indexing='ij')
gx=np.zeros((N,N));gy=np.zeros((N,N))
W=[]
for i in range(-9,10):
    for j in range(-9,10):
        k=np.hypot(i,j)
        if k<2.6 or k>9.3 or (j<0 or (j==0 and i<0)):continue
        W.append((i,j,rs.rand()*6.2832,rs.normal()*np.exp(-((k-5.)/2.6)**2)/k**1.15))
for i,j,p,a in W:
    c=np.cos(2*np.pi*(i*xx+j*yy)+p)*a;gx+=c*i;gy+=c*j
s=np.sqrt((gx**2+gy**2).mean());gx/=s;gy/=s
out=[]
for D in (.0135,.0150,.0165):                                    # red, green, blue bend a little differently
    X=((xx+gx*D)%1*R).astype(int)%R;Y=((yy+gy*D)%1*R).astype(int)%R;h=np.bincount((Y*R+X).ravel(),minlength=R*R).reshape(R,R)/M/M
    h=gaussian_filter(h,.8,mode='wrap')*.8+gaussian_filter(h,3.2,mode='wrap')*.2;out.append(h)
c=np.stack(out,-1);print(c.min(),c.mean(),np.percentile(c,[50,90,99,99.9]))
c=np.clip(c/5.,0,1)**.5
im=Image.fromarray((c*255+.5).astype('uint8'));im.save('cau.png');im.resize((256,256),1).save('cau256.webp',quality=82)
t=np.concatenate([np.concatenate([c,c],1)]*2,0);Image.fromarray((np.clip(t**2*1.6,0,1)*255).astype('uint8')).resize((700,700),1).save('cau2.jpg')
