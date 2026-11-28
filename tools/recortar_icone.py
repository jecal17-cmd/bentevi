# Ferramenta da 0.5.1: tira o fundo de papel e a sombra dos ícones gerados no Nano Banana
# (imagens item_<id>.jpg na pasta atual) e salva em assets/art/items/<id>.png com até 256 px.
import numpy as np, cv2, sys, glob, os
from PIL import Image
import pathlib
OUT=str(pathlib.Path(__file__).resolve().parent.parent/'assets/art/items')+'/'
DOCS={'receita','atestado_branco','chavinha'}
FILL={'chave_escrivaninha'}
def cut(f):
    name=os.path.basename(f)[5:-4]
    rgb=np.asarray(Image.open(f).convert('RGB'))
    im=rgb.astype(np.float32); h,w,_=im.shape
    corners=np.concatenate([im[:40,:40].reshape(-1,3),im[:40,-40:].reshape(-1,3),im[-40:,:40].reshape(-1,3),im[-40:,-40:].reshape(-1,3)])
    d=np.linalg.norm(im-np.median(corners,axis=0),axis=2)
    fg=(d>30).astype(np.uint8)*255
    fg=cv2.dilate(fg,np.ones((25,25),np.uint8))
    # placa do papel sem o objeto (pega vinheta e variação do fundo)
    small=cv2.resize(rgb,(256,256),interpolation=cv2.INTER_AREA); ms=cv2.resize(fg,(256,256),interpolation=cv2.INTER_NEAREST)
    plate=cv2.inpaint(small,ms,9,cv2.INPAINT_TELEA)
    plate=cv2.GaussianBlur(cv2.resize(plate,(w,h),interpolation=cv2.INTER_CUBIC),(0,0),8).astype(np.float32)+1
    ratio=im/plate
    lum=ratio.mean(axis=2)
    chroma=np.abs(ratio-lum[...,None]).max(axis=2)/np.maximum(lum,1e-3)
    if name in DOCS:
        bgish=(np.linalg.norm(im-plate,axis=2)<(14 if name=='chavinha' else 26))
        soft=np.clip((np.linalg.norm(im-plate,axis=2)-10)/20,0,1)
    else:
        # sombra = mesma cor do papel, só mais escura
        bgish=(chroma<0.06)&(lum>0.5)
        soft=np.clip((chroma-0.03)/0.06,0,1)*np.clip((0.97-lum)/0.12,0,1)
        soft=np.maximum(soft,np.clip((0.5-lum)/0.1,0,1))
        soft=np.maximum(soft, ((chroma>=0.06)|(lum<=0.5)).astype(np.float32)*np.clip((1-lum)/0.08,0,1))
    n,lab=cv2.connectedComponents(bgish.astype(np.uint8))
    border=set(np.unique(np.concatenate([lab[0],lab[-1],lab[:,0],lab[:,-1]])))-{0}
    bgmask=np.isin(lab,list(border))
    if name in FILL:
        # a etiqueta de papel tem contorno aberto: fecha as frestas e preenche o miolo
        fgm=cv2.morphologyEx((~bgmask).astype(np.uint8),cv2.MORPH_CLOSE,np.ones((45,45),np.uint8))
        ff=fgm.copy(); m2=np.zeros((h+2,w+2),np.uint8); cv2.floodFill(ff,m2,(0,0),2)
        bgmask=(ff==2)
        # etiqueta: polígono convexo dos traços na área dela (x 520–870, y 270–515 na imagem de 1024)
        ys,xs=np.where(~bgmask[270:515,520:870])
        hull=cv2.convexHull(np.stack([xs+520,ys+270],1).astype(np.int32))
        tag=np.zeros((h,w),np.uint8); cv2.fillConvexPoly(tag,hull,1)
        bgmask=bgmask&(tag==0)
    alpha=np.where(bgmask,0.0,1.0)
    # borda suave: perto do fundo usa a medida contínua
    edge=cv2.dilate(bgmask.astype(np.uint8),np.ones((5,5),np.uint8)).astype(bool)&~bgmask
    alpha=np.where(edge,np.maximum(soft,0.35),alpha)
    alpha=cv2.GaussianBlur(alpha.astype(np.float32),(3,3),0)
    a8=(alpha*255).astype(np.uint8)
    ys,xs=np.where(a8>40); pad=6
    x0,x1=max(xs.min()-pad,0),min(xs.max()+pad,w); y0,y1=max(ys.min()-pad,0),min(ys.max()+pad,h)
    out=Image.fromarray(np.dstack([rgb,a8])[y0:y1,x0:x1],'RGBA')
    s=256/max(out.size); out=out.resize((round(out.size[0]*s),round(out.size[1]*s)),Image.LANCZOS)
    out.save(OUT+name+'.png')
for f in sorted(glob.glob('item_*.jpg')): cut(f)
names=['mao_pilao','atestados','chave_escrivaninha','atestado_branco','receita','apito','pinca','chave_porta','chavinha','camera']
s=Image.new('RGBA',(1300,560),(60,45,35,255))
for i,n in enumerate(names):
    im=Image.open(OUT+n+'.png'); s.alpha_composite(im,((i%5)*260,(i//5)*280))
s.convert('RGB').save('/tmp/thumbs/items.jpg')
