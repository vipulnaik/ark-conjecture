# check_readings18.g -- the Oliver readings of the five n = 18 core groups (burnside 7.9, hand proof), shown structurally:
# for each group, its normal p-cores O_2, O_3 and whether G/O_p is cyclic (exact reading) or a q-group (reading mod q).
# Rebuilds the groups with field_family.g's constructions at p = 3.  usage: gap -q -o 4g check_readings18.g > ../outputs/check_readings18.txt
SizeScreen([4096, 24]);; LoadPackage("tomlib");; LoadPackage("transgrp");;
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
EmitP := function(out, n, H, d)
  AppendTo(out, String(Size(H)), "|", String(IsTransitive(H,[1..n])), "|",
    ReplacedString(String(d[1])," ",""), "|", ReplacedString(String(d[2])," ",""), "|",
    ReplacedString(String(d[3])," ",""), "|",
    ReplacedString(String(OrbitsDomain(H, Combinations([1..n],2), OnSets))," ",""), "\n");
end;
# targeted field family on {0,1} x F_p^2: the shapes in the n = 18 minimal core, for general p
Fam3 := function(p, file, maxmods)
  local c, n, Valuation, A, out, cnt, add, pt, aff, T, U, F, fr, x, Heis, AGL1, AGaL1, Hs, H, emb, half, Mf, mods, M, vecperm, z, w;
  Valuation := function(m, r) local v; v := 0; while m mod r = 0 do m := m/r; v := v+1; od; return v; end;
  c := p^2; n := 2*c; out := OutputTextFile(file, false); SetPrintFormattingStatus(out, false); cnt := 0;
  add := function(G, tag) local d; d := OliverData(G); if d = fail then Print("  not Oliver: ", tag, "\n"); return; fi;
    EmitP(out, n, G, d); cnt := cnt + 1; Print("  ", tag, " order ", Size(G), "\n"); end;
  F := GF(p^2); pt := Elements(F);                       # points of F_q, numbered 1..q
  aff := f -> PermList(List(pt, y -> Position(pt, f(y))));
  T := [aff(y -> y + One(F)), aff(y -> y + PrimitiveRoot(F)^1)];
  z := PrimitiveRoot(F);
  AGL1 := Group(Concatenation(T, [aff(y -> z*y)]));
  AGaL1 := Group(Concatenation(GeneratorsOfGroup(AGL1), [aff(y -> y^p)]));
  # Heisenberg: translations plus the unipotent shear (a,b) -> (a, a+b) in an F_p-basis {1, w} of F_q
  w := z;
  U := aff(function(y) local co; co := Coefficients(Basis(F, [One(F), w]), y); return co[1]*One(F) + (co[1]+co[2])*w; end);
  Heis := Group(Concatenation(T, [U]));
  # 2-parts: translations by the Sylow 2-subgroup of F_q^* (and the Frobenius), which keep the wreath with C2 Oliver
  x := (p^2 - 1) / 2^Valuation(p^2 - 1, 2);
  Hs := [["Cp^2", Group(T)], ["Heis", Heis], ["AGL(1,q)", AGL1], ["AGammaL(1,q)", AGaL1]];
  if x > 1 then
    Append(Hs, [["Cp^2:2-part", Group(Concatenation(T, [aff(y -> z^x*y)]))],
                ["Cp^2:(2-part.Frob)", Group(Concatenation(T, [aff(y -> z^x*y), aff(y -> y^p)]))]]);
  fi;
  half := PermList(Concatenation([c+1..n], [1..c]));
  for x in Hs do
    H := x[2]; Print(x[1], " order ", Size(H), "\n");
    emb := List(GeneratorsOfGroup(H), g -> PermList(Concatenation(List([1..c], i -> i^g), List([1..c], i -> (i^g) + c))));
    add(Group(Concatenation(emb, [half])), Concatenation(x[1], " x C2"));
    add(Group(Concatenation(List(GeneratorsOfGroup(H), g -> PermList(Concatenation(List([1..c], i -> i^g), [c+1..n]))), emb, [half])),
        Concatenation(x[1], " wr C2"));
    if x[1] = "Heis" or (x[1] = "Cp^2" and p = 3) then
      Mf := GModuleByMats(List(GeneratorsOfGroup(H), g -> PermutationMat(g, c, GF(2))), GF(2));
      mods := MTX.BasesSubmodules(Mf); Print("  ", Length(mods), " submodules\n");
      if Length(mods) > maxmods then mods := Filtered(mods, m -> Length(m) <= 6 or Length(m) >= c - 1); fi;
      for M in mods do
        if Length(M) = 0 then continue; fi;
        vecperm := List(M, v -> Product(Filtered([1..c], i -> not IsZero(v[i])), i -> (i, i+c)));
        add(Group(Concatenation(vecperm, emb)), Concatenation("2^", String(Length(M)), ":", x[1]));
        add(Group(Concatenation(vecperm, emb, [half])), Concatenation("2^", String(Length(M)), ":", x[1], " +half"));
      od;
    fi;
  od;
  CloseStream(out); Print("targeted family p = ", p, ": ", cnt, " Oliver groups\n");
end;
WANT := [[54,[9,18,18,54,54]],[108,[9,18,18,108]],[1728,[9,36,108]],[10368,[72,81]],[288,[9,72,72]]];
FOUND := [];
EmitP := function(out, n, G, d) local L, P, Q, x;
  L := SortedList(List(OrbitsDomain(G, Combinations([1..n],2), OnSets), Length));
  x := [Size(G), L];
  if x in WANT and not x in FOUND then Add(FOUND, x);
    for P in [PCore(G,2), PCore(G,3)] do
      if Size(P) = 1 then continue; fi;
      Q := G/P;
      Print(Size(G), " ", L, ": normal ", Collected(Factors(Size(P))), "-subgroup P = O_p, |G/P| = ", Size(Q),
        ", G/P cyclic: ", IsCyclic(Q), ", G/P a q-group: ", Set(Factors(Size(Q))), "\n");
    od;
  fi; end;
Fam3(3, "/dev/null", 10^6);
QUIT;
