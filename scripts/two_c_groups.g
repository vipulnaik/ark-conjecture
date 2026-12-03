# two_c_groups.g -- the three groups of burnside-ring-view.md 7.5 with Z_p replaced by the field F_c, c = p^a,
# on [2c] = {0,1} x F_c (point (e,x) -> 1 + e*c + index of x).  For each c prints, per group: order, whether some
# prime r has G/O_r(G) cyclic (p-by-cyclic), and the sorted orbital sizes on pairs.
#   U1 = Z_2 x (F_c : squares): diagonal translations, class swap, multiplication by lam^2 on both classes.
#   U2 = (F_c)^2 : <g>, g(e,x) = (e+1, nu_e x) with nu_0 = lam, nu_1 = 1 (so g^2 multiplies by lam on each class).
#   U3 = C_2 wr C_c: fibres {0,1} x {x} indexed by 0..c-1 cyclically; swap inside fibre 0, rotate the fibres.
# usage: gap -q two_c_groups.g
Chk := function(c)
  local F, els, n, pt, mk, lam, bas, U1, U2, U3, res, G, pc, i;
  F := GF(c); els := Elements(F); n := 2*c; lam := PrimitiveRoot(F); bas := Basis(F);
  pt := function(e, x) return 1 + (e mod 2)*c + (Position(els, x) - 1); end;
  mk := f -> PermList(List([0..n-1], j -> f(QuoInt(j, c), els[(j mod c) + 1])));
  U1 := Group(Concatenation(List(bas, b -> mk(function(e,x) return pt(e, x + b); end)),
          [mk(function(e,x) return pt(e+1, x); end), mk(function(e,x) return pt(e, lam^2 * x); end)]));
  U2 := Group(Concatenation(List(bas, b -> mk(function(e,x) if e = 0 then return pt(e, x + b); else return pt(e, x); fi; end)),
          List(bas, b -> mk(function(e,x) if e = 1 then return pt(e, x + b); else return pt(e, x); fi; end)),
          [mk(function(e,x) if e = 0 then return pt(1, lam * x); else return pt(0, x); fi; end)]));
  U3 := Group(PermList(List([0..n-1], function(j) local e, i; e := QuoInt(j, c); i := j mod c;
                       if i = 0 then return (1-e)*c + 1; else return j + 1; fi; end)),
              PermList(List([0..n-1], function(j) local e, i; e := QuoInt(j, c); i := j mod c;
                       return e*c + ((i + 1) mod c) + 1; end)));
  res := [c, c mod 4];
  for G in [U1, U2, U3] do
    pc := ForAny(PrimeDivisors(Size(G)), r -> IsCyclic(G / PCore(G, r)));
    Add(res, [Size(G), pc, SortedList(List(OrbitsDomain(G, Combinations([1..n], 2), OnSets), Length))]);
  od;
  return res;
end;
for c in [3, 7, 9, 11, 27, 49] do Print(Chk(c), "\n"); od;
QUIT;
