# normalizer_index.g -- for every Oliver class of S_n (table of marks, same filter and order as oliver_tom_1214.g's RunTom),
# write  order | [N_{S_n}(H) : H] | orbitals on pairs  to FILE.  W = [N(H) : H] is the modulus of the Burnside-ring
# congruence at H: if every subgroup strictly above H has mark 1, the mark at H is = 1 mod W.
# usage: set NN and FILE, then  gap -q -A normalizer_index.g   (reads the OliverData function from oliver_tom_1214.g's header)
LoadPackage("tomlib");; LoadPackage("transgrp");;
OupperQ := function(Q, q)
  local rs, S;
  if Size(Q) = 1 then return Q; fi;
  rs := Filtered(PrimeDivisors(Size(Q)), r -> r <> q);
  S := Subgroup(Q, Concatenation(List(rs, r -> GeneratorsOfGroup(SylowSubgroup(Q, r)))));
  return NormalClosure(Q, S);
end;
OliverData := function(G)
  local ps, exact, qs, ntq, p, q, Q, O;
  ps := Set(Concatenation([2,3,5,7,11,13], PrimeDivisors(Maximum(2,Size(G)))));
  exact := false; qs := []; ntq := [];
  for p in ps do
    Q := Image(NaturalHomomorphismByNormalSubgroup(G, PCore(G,p)));
    if IsCyclic(Q) then exact := true; fi;
    for q in ps do
      O := OupperQ(Q,q);
      if IsCyclic(O) then AddSet(qs,q); if Size(O) < Size(Q) then AddSet(ntq,q); fi; fi;
    od;
  od;
  if not exact and qs = [] then return fail; fi;
  return [exact, qs, ntq];
end;
t := TableOfMarks(Concatenation("S", String(NN)));; S := SymmetricGroup(NN);;
out := OutputTextFile(FILE, false);; SetPrintFormattingStatus(out, false);;
for k in [1..Length(OrdersTom(t))] do
  H := RepresentativeTom(t, k); d := OliverData(H);
  if d <> fail then
    AppendTo(out, String(Size(H)), "|", String(Index(Normalizer(S, H), H)), "|",
      ReplacedString(String(OrbitsDomain(H, Combinations([1..NN],2), OnSets))," ",""), "\n");
  fi;
od;
CloseStream(out);
QUIT;
