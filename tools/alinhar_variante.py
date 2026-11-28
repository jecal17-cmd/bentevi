# Ferramenta da 0.5.1: alinha cada variante gerada no Nano Banana à cena base (SIFT + afim),
# para que as áreas de toque continuem no mesmo lugar. Uso: rodar na pasta com as imagens recebidas.
import cv2, numpy as np, sys
import pathlib
ART=str(pathlib.Path(__file__).resolve().parent.parent/'assets/art')+'/'
pairs={'bilheteria_1924_mala_aberta':'bilheteria_1924','bilheteria_1924_gaveta_aberta':'bilheteria_1924',
 'espelho_1899':'espelho_1899','espelho_1899_sem_chave':'espelho_1899','espelho_1924_sem_recado':'espelho_1924',
 'espelho_1924_porta_aberta':'espelho_1924','salao_1924_velas':'salao_1924','salao_1924_caixao_aberto':'salao_1924'}
sift=cv2.SIFT_create(6000)
for var,base in pairs.items():
    B=cv2.imread(ART+base+'.jpg'); V=cv2.imread(var+'.jpg')
    gb=cv2.cvtColor(B,cv2.COLOR_BGR2GRAY); gv=cv2.cvtColor(V,cv2.COLOR_BGR2GRAY)
    kb,db=sift.detectAndCompute(gb,None); kv,dv=sift.detectAndCompute(gv,None)
    m=cv2.BFMatcher().knnMatch(dv,db,k=2)
    good=[a for a,b in m if a.distance<0.7*b.distance]
    src=np.float32([kv[g.queryIdx].pt for g in good]); dst=np.float32([kb[g.trainIdx].pt for g in good])
    M,inl=cv2.estimateAffine2D(src,dst,ransacReprojThreshold=4)
    n=int(inl.sum())
    err=np.linalg.norm((src[inl.ravel()==1]@M[:,:2].T+M[:,2])-dst[inl.ravel()==1],axis=1).mean()
    W=cv2.warpAffine(V,M,(1920,1080),flags=cv2.INTER_LANCZOS4,borderMode=cv2.BORDER_CONSTANT,borderValue=(255,0,255))
    mask=cv2.warpAffine(np.full(V.shape[:2],255,np.uint8),M,(1920,1080))
    cov=(mask>0).mean()
    # bordas vazias: medir em pixels
    cols=np.where((mask>0).all(axis=0))[0]; rows=np.where((mask>0).all(axis=1))[0]
    print(f"{var:32s} inl={n:4d} err={err:.2f} sx={np.hypot(*M[:,0]):.3f} sy={np.hypot(*M[:,1]):.3f} t=({M[0,2]:.0f},{M[1,2]:.0f}) cov={cov:.3f} full_x={cols.min()}-{cols.max()} full_y={rows.min()}-{rows.max()}")
    if err < 3 and cov > 0.99:
        out=cv2.warpAffine(V,M,(1920,1080),flags=cv2.INTER_LANCZOS4,borderMode=cv2.BORDER_REPLICATE)
        cv2.imwrite(ART+var+'.jpg',out,[cv2.IMWRITE_JPEG_QUALITY,90])
    else:
        print('  não alinhou bem; conferir à mão')
