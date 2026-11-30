# Upper-bound table for one-class-plus-one-foreign shapes, per n mod 12.
from math import sqrt, gcd
C = {0:.25,4:.25,6:.25,10:.25,2:(2-sqrt(3))/2,8:(2-sqrt(3))/2,1:3-2*sqrt(2),9:3-2*sqrt(2),
     3:1/8,7:1/8,5:5-2*sqrt(6),11:7-4*sqrt(3)}
cap=lambda F,e: e/(1+sqrt(F*e))**2
def etabar(r):  # r mod 48, coprime to 6
    m=(r-1)%16; v=4 if m==0 else (m & -m).bit_length()-1
    e=2.0**(1-v)
    if (r-1)%3==0: e/=3
    return max(e,1/11)
units=[c for c in range(48) if gcd(c,6)==1]
bad=0
for i in range(12):
    best=0;arg=None
    for n in range(i,48,12):
        for F in range(1,8):
            for c in units:
                r=(n-F*c)%48
                if gcd(r,6)!=1: continue
                val=cap(F,etabar(r))
                if val>best+1e-15: best,arg=val,(n,F,c,r)
    ok=best<=C[i]+1e-12
    bad+= not ok
    print(i, f"{best:.6f}", f"{C[i]:.6f}", "OK" if ok else "EXCEEDS", arg)
print("F>=8 bound", cap(8,1), "< min C", min(C.values()))
print("bad",bad)
