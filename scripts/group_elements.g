# group_elements.g -- write every element of TransitiveGroup(NN, II), 0-based images, one per line, for
# nonevasive_search.py --group, nonevasive_buildlab.py, rv_counting_level2.py and depth_verify.py (points mode).
# usage: gap -q -c 'NN:=15;; II:=26;; FILE:="grp_15_26.txt";;' group_elements.g
out := OutputTextFile(FILE, false); SetPrintFormattingStatus(out, false);
for g in Elements(TransitiveGroup(NN, II)) do AppendTo(out, ListPerm(g, NN) - 1, "\n"); od;
CloseStream(out); QUIT;
