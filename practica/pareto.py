#!/usr/bin/env python3
"""Optimos exactos de un problema de la ext3 (frente de Pareto prioridad perdida / combustible).
Uso: python3 pareto.py ext3/problemaN-prio.pddl   (necesita gcc; independiente de Metric-FF)"""
import sys, itertools, subprocess, tempfile, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from valida import lee
C = r"""
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
/* Para cada asignacion recurso->destino: BFS por rover sobre (base, estado de cada recurso: 0 espera,
   1 a bordo, 2 entregado). Coste = movimientos. Luego se reparten los recursos entre rovers. */
int B,R,N,adj[16][16],ini[8],fuel[8],org[10],ocu[10],dst[10],p3[11];
int main(){ scanf("%d %d %d",&B,&R,&N); int i,j,r;
 for(i=0;i<B;i++)for(j=0;j<B;j++)scanf("%d",&adj[i][j]);
 for(r=0;r<R;r++)scanf("%d %d",&ini[r],&fuel[r]);
 for(i=0;i<N;i++)scanf("%d %d",&org[i],&ocu[i]);
 p3[0]=1;for(i=0;i<N;i++)p3[i+1]=3*p3[i];
 int S=p3[N]*B,F=1<<N; short*d=malloc(2*S); int*q=malloc(4*S*4); int*cs=malloc(4*F*R); int*f=malloc(4*F),*g=malloc(4*F);
 int perd; while(scanf("%d",&perd)==1){ for(i=0;i<N;i++)scanf("%d",&dst[i]);
  for(r=0;r<R;r++){ int*c=cs+r*F; for(i=0;i<F;i++)c[i]=999; memset(d,-1,2*S);
   /* 0-1 BFS por capas: cargar/entregar cuesta 0, mover 1 */
   int h=2*S,t=2*S; q[t++]=ini[r]; d[ini[r]]=0; char*vis=calloc(S,1);
   while(h<t){ int u=q[h++]; if(vis[u])continue; vis[u]=1; int b=u%B,s=u/B,D=d[u],load=0,m=0;
    int st[10]; for(i=0;i<N;i++){st[i]=(s/p3[i])%3; if(st[i]==1)load+=ocu[i]; if(st[i]==2)m|=1<<i;}
    if(!load&&D<c[m])c[m]=D;
    for(i=0;i<N;i++){ int v=-1; if(st[i]==0&&org[i]==b&&load+ocu[i]<=2)v=u+p3[i]*B; if(st[i]==1&&dst[i]==b)v=u+p3[i]*B;
      if(v>=0&&(d[v]<0||d[v]>D)){d[v]=D;q[--h]=v;} }
    if(D<fuel[r])for(j=0;j<B;j++)if(adj[b][j]){int v=s*B+j; if(d[v]<0||d[v]>D+1){d[v]=D+1;q[t++]=v;}}
   } free(vis); }
  for(i=0;i<F;i++)f[i]=i?999:0;
  for(r=0;r<R;r++){ for(i=0;i<F;i++){ g[i]=999; for(int s=i;;s=(s-1)&i){int x=f[i^s]+cs[r*F+s]; if(x<g[i])g[i]=x; if(!s)break;} } memcpy(f,g,4*F);}
  printf("%d %d\n",perd,f[F-1]); } }
"""
def frente(prob):
    s, num, rec, _ = lee(prob)
    rec = sorted(rec); bas = sorted({b for h in s if h[0] == "camino" for b in h[1:]})
    rov = sorted(h[1] for h in s if h[0] == "estacionado"); I = {b: i for i, b in enumerate(bas)}
    pos = {h[1]: h[2] for h in s if h[0] in ("estacionado", "en")}
    kl = {h[1]: h[2] for h in s if h[0] == "es"}; pide = {h[1]: h[2:] for h in s if h[0] == "pide"}
    e = [f"{len(bas)} {len(rov)} {len(rec)}"]
    e += [" ".join(str(int(("camino", a, b) in s)) for b in bas) for a in bas]
    e += [f"{I[pos[r]]} {int(num['combustible', r])}" for r in rov]
    e += [f"{I[pos[c]]} {int(num['ocupa', c])}" for c in rec]
    mejor = {}
    por_k = {k: [c for c in rec if kl[c] == k] for k in sorted(set(kl.values()))}
    ops = [[list(zip(cs, p)) for p in itertools.permutations([q for q in sorted(pide) if pide[q][0] == k], len(cs))] for k, cs in por_k.items()]
    for combo in itertools.product(*ops):
        a = dict(x for g in combo for x in g); dst = tuple(I[pide[a[c]][1]] for c in rec)
        l = int(sum(3 - num["prioridad", a[c]] for c in rec)); mejor[dst] = min(l, mejor.get(dst, 99))
    e += [f"{l} " + " ".join(map(str, d)) for d, l in mejor.items()]
    with tempfile.TemporaryDirectory() as T:
        open(T + "/p.c", "w").write(C); subprocess.run(["gcc", "-O3", "-w", "-o", T + "/p", T + "/p.c"], check=True)
        out = subprocess.run([T + "/p"], input="\n".join(e), capture_output=True, text=True, check=True).stdout
    m = {}
    for x in out.splitlines():
        l, f = map(int, x.split()); m[l] = min(f, m.get(l, 999))
    fr, best = [], 999
    for l in sorted(m):
        if m[l] < best: best = m[l]; fr.append((l, best))
    return fr
if __name__ == "__main__":
    for p in sys.argv[1:]:
        fr = frente(p); print(p, "(prioridad perdida, combustible):", fr)
        for wp, wg in ((10, 1), (1, 1), (1, 10)):
            l, f = min(fr, key=lambda x: wp*x[0] + wg*x[1]); print(f"   pesos {wp}:{wg} -> optimo {wp*l+wg*f} (perdida {l}, combustible {f})")
