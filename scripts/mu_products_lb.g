# mu_products_lb.g -- LOWER bounds on mu* for n = 11..19 over a restricted list: transitive groups of degree n and direct
# products of two transitive groups on a + b = n points, each also intersected with A_n.  Oliver test as in
# oliver_class_list.g.  Reports, per n, best least orbit on pairs and triples (S_n and A_n) and on arcs (S_n and A_n).
# NS (the degrees) and MAXPART (largest part allowed in a product) are set by the caller; the runs used
# NS = [11..15], MAXPART = n, and NS = [16..19], MAXPART = 12.  With TRANS := false the transitive groups are replaced
# by the list EXTRA (used at 16 and 18, where the transitive lists are too long for a 10-minute run).
# usage: gap -q -c "NS:=[11..15];; MAXPART:=99;;" mu_products_lb.g > ../outputs/mu_products_lb.txt
Read(Filename(DirectoryCurrent(), "oliver_class_list_lib.g"));
MinOrb := function(H, X, act) return Minimum(List(Orbits(H, X, act), Length)); end;
Shift := function(G, k) return Group(List(GeneratorsOfGroup(G), g -> PermList(Concatenation([1..k], ListPerm(g, NrMovedPoints(G)+0) + k)))); end;
for n in NS do
  P := Combinations([1..n],2); Ar := Arrangements([1..n],2); T := Combinations([1..n],3); A := AlternatingGroup(n);
  best := rec(SP := 0, AP := 0, SA := 0, AA := 0, ST := 0, AT := 0);
  if IsBound(TRANS) and TRANS = false then cands := ShallowCopy(EXTRA); else
  cands := Filtered(List([1..NrTransitiveGroups(n)], i -> TransitiveGroup(n,i)), IsSolvable);   # Oliver groups are soluble
  fi;
  for a in [1..QuoInt(n,2)] do
    b := n - a;
    if b > MAXPART then continue; fi;
    for i in [1..NrTransitiveGroups(a)] do for j in [1..NrTransitiveGroups(b)] do
      Ga := TransitiveGroup(a,i); Gb := TransitiveGroup(b,j);
      if not (IsSolvable(Ga) and IsSolvable(Gb)) then continue; fi;
      gb := List(GeneratorsOfGroup(Gb), g -> PermList(Concatenation([1..a], List([1..b], x -> x^g + a))));
      Add(cands, Group(Concatenation(GeneratorsOfGroup(Ga), gb, [()])));
    od; od;
  od;
  for G in cands do
    for H in Set([G, Intersection(G, A)]) do
      if OliverData(H) = fail then continue; fi;
      p := MinOrb(H,P,OnSets); ar := MinOrb(H,Ar,OnTuples); t := MinOrb(H,T,OnSets);
      best.SP := Maximum(best.SP,p); best.SA := Maximum(best.SA,ar); best.ST := Maximum(best.ST,t);
      if IsSubgroup(A,H) then best.AP := Maximum(best.AP,p); best.AA := Maximum(best.AA,ar); best.AT := Maximum(best.AT,t); fi;
    od;
  od;
  Print("n=",n," cands=",Length(cands)," pairs S ",best.SP," A ",best.AP," /",Length(P),"  arcs S ",best.SA," A ",best.AA," /",Length(Ar),"  triples S ",best.ST," A ",best.AT," /",Length(T),"\n");
od;
QUIT;
