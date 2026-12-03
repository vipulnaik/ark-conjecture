# swap_2hom_survey.g -- see outputs/swap_2hom_survey.txt.  usage: gap -q -o 8g swap_2hom_survey.g (edit the Surv(p) calls at the end)
LoadPackage("tomlib");; LoadPackage("transgrp");;
OupperQ := function(Q, q)
  local rs, S;
  if Size(Q) = 1 then return Q; fi;
  rs := Filtered(PrimeDivisors(Size(Q)), r -> r <> q);
  S := Subgroup(Q, Concatenation(List(rs, r -> GeneratorsOfGroup(SylowSubgroup(Q, r)))));
  return NormalClosure(Q, S);
end;
# exact: some p with G/O_p(G) cyclic.  qs: top primes of Oliver readings (O^q(G/O_p) cyclic).
# ntq: primes q for which some reading has a NONTRIVIAL q-top (O^q(G/O_p) cyclic and proper).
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
Surv := function(p)
  local c, A, Hs, H, W, out, half, gens, n, d, cnt;
  c := p^2; n := 2*c;
  A := AffineActionByMatrixGroup(GL(2,p));
  Hs := Filtered(List(ConjugacyClassesSubgroups(A), Representative), H -> Length(OrbitsDomain(H, Combinations([1..c],2), OnSets)) = 1);
  Print("p = ", p, ": ", Length(Hs), " 2-homogeneous subgroups of AGL(2,p)\n");
  half := PermList(Concatenation([c+1..n], [1..c]));
  for H in Hs do
    gens := List(GeneratorsOfGroup(H), g -> PermList(Concatenation(List([1..c], i -> i^g), [c+1..n])));
    W := Group(Concatenation(gens, [half]));
    # subgroups of H wr C2 that swap the halves and are 2-homogeneous on each half: check all, up to conjugacy, if small enough
    cnt := 0;
    for d in List(ConjugacyClassesSubgroups(W), Representative) do
      if not half in d and ForAll(GeneratorsOfGroup(d), g -> ForAll([1..c], i -> i^g <= c)) then continue; fi;   # must swap
      if Length(OrbitsDomain(Stabilizer(d, [1..c], OnSets), Combinations([1..c],2), OnSets)) <> 1 then continue; fi;
      if OliverData(d) <> fail then cnt := cnt + 1; Print("   Oliver swapping 2-hom: |H| = ", Size(H), " ", StructureDescription(H), "  |G| = ", Size(d), " readings ", OliverData(d), "\n"); fi;
    od;
    Print(" H order ", Size(H), " ", StructureDescription(H), ": ", cnt, " Oliver swapping subgroups with 2-homogeneous halves\n");
  od;
end;
Surv(3); Surv(5);
QUIT;
