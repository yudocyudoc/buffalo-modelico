import matplotlib;matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import FancyArrowPatch,Rectangle,Polygon,Circle
AZ,RO,GR,TI,VE="#1f4e79","#c0392b","#6b6b6b","#222","#2e7d4f"
def lienzo(w,h,a,b):
    f,x=plt.subplots(figsize=(w,h));x.set_xlim(-3,a+3);x.set_ylim(0,b);x.axis("off");f.patch.set_facecolor("white");return f,x
# 1. causal
f,ax=lienzo(11,6.4,110,64)
N=dict(stock=(50,38,"Leche utilizable\n[L]"),ped=(18,38,"Pedido\n[L/día]"),cam=(18,16,"En camino\n[L]"),rec=(50,16,"Recepción\n[L/día]"),cad=(84,16,"Caducidad\n[L/día]"),uso=(84,38,"Uso de leche\n[L/día]"),beb=(84,57,"Bebidas vendidas\n[bebidas/día]"),cafe=(50,57,"Café en existencia\n[kg]"),fac=(18,57,"Factor común de\npunto y tope [1]"))
for x,y,t in N.values():ax.text(x,y,t,ha="center",va="center",fontsize=11,color=TI,bbox=dict(boxstyle="round,pad=.35",fc="white",ec="#bbb"))
def fl(a,b,s,rad=0,col=GR,p=None,ini=None,fin=None,dem=False):
    A,B=ini or N[a][:2],fin or N[b][:2];ax.add_patch(FancyArrowPatch(A,B,connectionstyle=f"arc3,rad={rad}",arrowstyle="-|>,head_width=4,head_length=7",lw=1.7,color=col,shrinkA=0,shrinkB=0))
    if s:ax.text(*p,s,fontsize=15,weight="bold",color=AZ if s=="+" else RO,ha="center",va="center")
    if dem:m=((A[0]+B[0])/2,(A[1]+B[1])/2);ax.plot([m[0]-2,m[0]+2],[m[1]+.8]*2,color=TI,lw=2);ax.plot([m[0]-2,m[0]+2],[m[1]-.8]*2,color=TI,lw=2)
fl("stock","ped","−",ini=(39.5,38),fin=(26,38),p=(28.5,40.6));fl("ped","cam","+",ini=(18,33.5),fin=(18,20.5),p=(20.8,22.5));fl("cam","rec","+",ini=(26.5,16),fin=(41,16),p=(38.5,18.6),dem=True);fl("rec","stock","+",ini=(50,20.5),fin=(50,33.5),p=(52.8,31.5))
fl("stock","cad","+",ini=(61,33.5),fin=(81,20.5),p=(81.5,23.8),dem=True);fl("cad","stock","−",ini=(75.5,19.5),fin=(55.5,32.5),p=(55.5,28.3))
fl("stock","uso","+",ini=(61,39),fin=(75,39),p=(73,41.6));fl("uso","stock","−",ini=(75,36.4),fin=(61,36.4),p=(63,33.9));fl("beb","uso","+",ini=(84,52.5),fin=(84,42.5),p=(86.8,44.8));fl("stock","beb","+",ini=(57,42.5),fin=(74,53.5),p=(70.5,54));fl("beb","cafe","−",ini=(73,58.5),fin=(62,58.5),p=(64,61));fl("fac","ped","+",ini=(18,52.5),fin=(18,42.5),p=(20.8,44.8));fl("fac","cafe","+",ini=(28,57),fin=(38.5,57),p=(36.5,59.6))
for x,y,t,c in ((34,27,"B1\nreponer",AZ),(63,21,"B2\ncaducar",RO),(68,45.3,"B3\nusar",VE)):ax.text(x,y,t,ha="center",va="center",fontsize=10.5,color=c,weight="bold")
ax.text(3,4,"‖ demora. La trampa: con un tope alto, B2 vacía la leche antes de que B1 la vea baja y pida.",fontsize=11,color=TI);f.savefig("causal.png",dpi=105,bbox_inches="tight",pad_inches=.1);plt.close(f)
# 2. niveles y flujos
f,ax=lienzo(11.6,5,116,50)
def nivel(x,y,t,s,w=18):ax.add_patch(Rectangle((x,y),w,9,fc="#e8eff6",ec=AZ,lw=2));ax.text(x+w/2,y+5.7,t,ha="center",va="center",fontsize=11.5,weight="bold",color=TI);ax.text(x+w/2,y+2.5,s,ha="center",va="center",fontsize=9,color="#444")
def nube(x,y):[ax.add_patch(Circle((x+a,y+b),1.7,fc="#eee",ec="#999",lw=.8)) for a,b in ((-1.6,0),(1.6,0),(0,1.3),(0,-1))]
def tubo(a,b,t,s="",up=True):
    ax.annotate("",xy=b,xytext=a,arrowprops=dict(arrowstyle="-|>,head_width=.5,head_length=.8",lw=4.5,color=AZ,shrinkA=0,shrinkB=0));m=((a[0]+b[0])/2,(a[1]+b[1])/2);h=a[1]==b[1]
    if h:P=[[(m[0]-1.4,m[1]+1.5),(m[0]+1.4,m[1]+1.5),m],[(m[0]-1.4,m[1]-1.5),(m[0]+1.4,m[1]-1.5),m]]
    else:P=[[(m[0]-1.5,m[1]+1.4),(m[0]-1.5,m[1]-1.4),m],[(m[0]+1.5,m[1]+1.4),(m[0]+1.5,m[1]-1.4),m]]
    for q in P:ax.add_patch(Polygon(q,fc="white",ec=AZ,lw=1.5,zorder=5))
    if h:ax.text(m[0],m[1]+(3.6 if up else -3.6),t,ha="center",va="center",fontsize=10.5,color=AZ,weight="bold");ax.text(m[0],m[1]+(6 if up else -6),s,ha="center",va="center",fontsize=8.8,color="#444")
    else:ax.text(m[0]+2.6,m[1]+1,t,ha="left",va="center",fontsize=10.5,color=AZ,weight="bold");ax.text(m[0]+2.6,m[1]-1.4,s,ha="left",va="center",fontsize=8.8,color="#444")
y=26;nube(3,y+4.5);nivel(16,y,"En camino","pedido, no recibido");nivel(49,y,"De hoy","llegó esta mañana");nivel(82,y,"De ayer","último día útil");nube(113,y+4.5)
tubo((6.5,y+4.5),(15.6,y+4.5),"pide","al cerrar");tubo((34.3,y+4.5),(48.6,y+4.5),"recibe","al abrir, 1 o 2 días después");tubo((67.3,y+4.5),(81.6,y+4.5),"envejece","al abrir");tubo((100.3,y+4.5),(109.5,y+4.5),"caduca","al abrir")
nube(58,7);nube(91,7);tubo((58,y-.3),(58,10.3),"se usa","si ya no hay de ayer");tubo((91,y-.3),(91,10.3),"se usa primero","mientras está abierto")
ax.text(2,45.5,"Una línea así para la leche y otra para la avena. El café y los vasos no caducan: un solo nivel.",fontsize=10.5,color=TI);ax.text(2,7,"Regla: si al cerrar\nlo que hay + en camino ≤ punto × factor,\npide hasta tope × factor",fontsize=10,color=TI,va="center");f.savefig("niveles.png",dpi=105,bbox_inches="tight",pad_inches=.1);print("ok")
