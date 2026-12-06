# oliver_class_list.g -- conjugacy classes of Oliver subgroups (OliverData readings) of S_n / A_n, with generators as 0-based images,
# one line each: order|exact|top primes|generators.  Input for ocr_small.py and ocr_check.py.
# usage: gap -q oliver_class_list.g   (writes to the files named in the Dump calls at the end)
SizeScreen([4096,24]);;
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
Dump := function(S, file)
  local out, H, d, gens;
  out := OutputTextFile(file, false); SetPrintFormattingStatus(out, false);
  for H in List(ConjugacyClassesSubgroups(S), Representative) do
    d := OliverData(H); if d = fail then continue; fi;
    gens := GeneratorsOfGroup(H); if gens = [] then gens := [()]; fi;
    AppendTo(out, Size(H), "|", d[1], "|", d[2], "|", List(gens, g -> ListPerm(g, LargestMovedPoint(S)) - 1), "\n");
  od;
  CloseStream(out);
end;

for x in [["S5", SymmetricGroup(5)], ["A5", AlternatingGroup(5)], ["S6", SymmetricGroup(6)], ["A6", AlternatingGroup(6)], ["S10", SymmetricGroup(10)], ["A10", AlternatingGroup(10)]] do   # S10 about 10 minutes, A10 about 20
  Dump(x[2], Concatenation("../outputs/oliver_classes_", x[1], ".txt"));
od;
QUIT;
