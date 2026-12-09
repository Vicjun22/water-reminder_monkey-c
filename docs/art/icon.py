import zlib, struct, math, sys, os
ROOT = sys.argv[1]
# Geometry in unit box [0,1]: drop = circle (cx,cy,r) + apex
CX, CY, R, AY = 0.5, 0.62, 0.30, 0.06
WATER=(0x00,0xAA,0xFF); WHITE=(0xFF,0xFF,0xFF)
def classify(x,y):
    dx,dy=x-CX,y-CY; d=math.hypot(dx,dy)
    inside = d<=R
    if not inside and y<CY:
        # tangent cone from apex
        L=CY-AY; half=math.asin(R/L); t=(y-AY)/(L)  # along axis
        if y>=AY:
            ang=math.atan2(abs(x-CX), y-AY)
            ty=AY+L*math.cos(half)**2  # tangent point y
            if ang<=half and y<=ty: inside=True
    if not inside: return None
    # highlight: arc on left side
    a=math.degrees(math.atan2(dy,dx))  # screen angle, y down
    if 0.52*R<=d<=0.74*R and (a>=110 or a<=-165): return WHITE
    return WATER
def render(n, ss, mip):
    px=[]
    for j in range(n):
        row=[]
        for i in range(n):
            acc=[0,0,0]; cov=0
            for sj in range(ss):
                for si in range(ss):
                    c=classify((i+(si+.5)/ss)/n,(j+(sj+.5)/ss)/n)
                    if c: cov+=1; acc=[acc[k]+c[k] for k in range(3)]
            tot=ss*ss
            if cov==0: row.append((0,0,0,0)); continue
            col=[acc[k]/cov for k in range(3)]; a=cov/tot
            if mip:
                if a<0.5: row.append((0,0,0,0)); continue
                q=lambda v: min((0,0x55,0xAA,0xFF),key=lambda p:abs(p-v))
                # snap to water or white only (avoid odd mixes)
                c2=WHITE if sum((col[k]-WHITE[k])**2 for k in range(3))<sum((col[k]-WATER[k])**2 for k in range(3)) else WATER
                row.append(c2+(255,))
            else:
                row.append(tuple(int(round(v)) for v in col)+(int(round(a*255)),))
        px.append(row)
    return px
def png(path,px):
    n=len(px); raw=b''.join(b'\0'+bytes(v for p in r for v in p) for r in px)
    def ch(t,d): return struct.pack('>I',len(d))+t+d+struct.pack('>I',zlib.crc32(t+d)&0xffffffff)
    data=b'\x89PNG\r\n\x1a\n'+ch(b'IHDR',struct.pack('>IIBBBBB',n,n,8,6,0,0,0))+ch(b'IDAT',zlib.compress(raw,9))+ch(b'IEND',b'')
    os.makedirs(os.path.dirname(path),exist_ok=True); open(path,'wb').write(data)
XML='<drawables>\n    <bitmap id="LauncherIcon" filename="launcher_icon.png" />\n</drawables>\n'
for folder,n,mip in (('resources',40,True),('resources-fr265',60,False),('resources-vivoactive5',56,False),('resources-vivoactive6',54,False)):
    d=os.path.join(ROOT,folder,'drawables'); png(os.path.join(d,'launcher_icon.png'),render(n,8,mip))
    open(os.path.join(d,'drawables.xml'),'w',newline='\n').write(XML)
    if n==40:
        for r in render(n,8,mip): print(''.join('.' if p[3]==0 else ('o' if p[0]==255 and p[1]==255 else '#') for p in r))
