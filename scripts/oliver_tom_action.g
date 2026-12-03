# oliver_tom_action.g -- Oliver classes of S_n (table of marks), with their orbits on a chosen ground set.
#   RunTomAction(n, action, file), action one of "pairs" (2-subsets, OnSets), "arcs" (ordered pairs of distinct
#   points, OnTuples) or "triples" (3-subsets, OnSets).  Same Oliver filter and line format as oliver_tom_1214.g:
#     order | transitive | exact | top primes | nontrivial-top primes | orbits on the ground set
#   With action "pairs" the lines equal RunTom's.  Used by forcing_gen.py.
# With SYM := "A" the table of marks of A_n is used instead (Oliver subgroups of A_n up to A_n-conjugacy), for
# chiral properties.
# usage: set NN, ACT, FILE (and optionally SYM), then  gap -q -A oliver_tom_action.g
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
GroundSet := function(n, action)
  if action = "pairs" then return [Combinations([1..n], 2), OnSets];
  elif action = "arcs" then return [Arrangements([1..n], 2), OnTuples];
  elif action = "triples" then return [Combinations([1..n], 3), OnSets];
  fi;
  Error("unknown action");
end;
RunTomAction := function(n, action, file)
  local t, k, H, d, out, c, gs;
  t := TableOfMarks(Concatenation(SYM, String(n))); gs := GroundSet(n, action);
  out := OutputTextFile(file, false); SetPrintFormattingStatus(out, false); c := 0;
  for k in [1..Length(OrdersTom(t))] do
    H := RepresentativeTom(t, k); d := OliverData(H);
    if d <> fail then
      AppendTo(out, String(Size(H)), "|", String(IsTransitive(H,[1..n])), "|",
        ReplacedString(String(d[1])," ",""), "|", ReplacedString(String(d[2])," ",""), "|",
        ReplacedString(String(d[3])," ",""), "|",
        ReplacedString(String(OrbitsDomain(H, gs[1], gs[2]))," ",""), "\n");
      c := c + 1;
    fi;
  od;
  CloseStream(out); Print(SYM, n, " ", action, ": ", c, " Oliver classes\n");
end;
if not IsBound(SYM) then SYM := "S"; fi;
RunTomAction(NN, ACT, FILE);
QUIT;
