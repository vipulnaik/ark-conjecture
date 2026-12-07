# mu_small_settings.g -- exact max-min mu* (max over Oliver subgroups of the least orbit on coordinates) for
# pairs, arcs (ordered pairs) and triples, under S_n and A_n, n = 3..9, from full subgroup class lists.
# Oliver test as in oliver_class_list.g.  usage: gap -q mu_small_settings.g > ../outputs/mu_small_settings.txt
Read(Filename(DirectoryCurrent(), "oliver_class_list_lib.g"));   # run from scripts/
MinOrb := function(H, X, act) return Minimum(List(Orbits(H, X, act), Length)); end;
for n in [3..9] do
  for sym in ["S","A"] do
    S := SymmetricGroup(n); if sym = "A" then S := AlternatingGroup(n); fi;
    P := Combinations([1..n],2); Ar := Arrangements([1..n],2); T := Combinations([1..n],3);
    best := [0,0,0];
    for H in List(ConjugacyClassesSubgroups(S), Representative) do
      if OliverData(H) = fail then continue; fi;
      m := [MinOrb(H,P,OnSets), MinOrb(H,Ar,OnTuples), MinOrb(H,T,OnSets)];
      best := List([1..3], i -> Maximum(best[i], m[i]));
    od;
    Print(sym, n, " pairs ", best[1], "/", Length(P), " arcs ", best[2], "/", Length(Ar), " triples ", best[3], "/", Length(T), "\n");
  od;
od;
QUIT;
