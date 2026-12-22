import numpy as np,sys
from PIL import Image
def tone(v,g=.42):
    v=v.astype(np.float32)*g; l=v.max(-1,keepdims=True); v=v*(l/(l+.45))**.75*1.35; v=v+.10*np.maximum(v.sum(-1,keepdims=True)-2.4,0); return np.clip(1-np.exp(-v),0,1)
if __name__=='__main__':
    z=np.load(sys.argv[1]+'/raw.npz');A=z['A'];ks=[int(k) for k in sys.argv[3].split(',')]
    Image.fromarray(np.concatenate([(tone(A[k])**(1/1.8)*255).astype(np.uint8) for k in ks],1)).save(sys.argv[2])
