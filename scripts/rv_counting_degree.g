# rv_counting_degree.g -- for every transitive group of degree NN: generators and representatives of the conjugacy
# classes of elements of prime-power order, 0-based, one line per group:  id|order|generators|cyclic p-subgroup generators.
# Input for rv_counting_degree.py.  usage: gap -q -c 'NN:=15;; FILE:="t15.txt";;' rv_counting_degree.g
out := OutputTextFile(FILE, false); SetPrintFormattingStatus(out, false);
for i in [1..NrTransitiveGroups(NN)] do
  G := TransitiveGroup(NN, i);
  cyc := Filtered(List(ConjugacyClasses(G), Representative), g -> Order(g) > 1 and IsPrimePowerInt(Order(g)));
  AppendTo(out, i, "|", Size(G), "|", List(GeneratorsOfGroup(G), g -> ListPerm(g, NN) - 1), "|", List(cyc, g -> ListPerm(g, NN) - 1), "\n");
od;
CloseStream(out); QUIT;
