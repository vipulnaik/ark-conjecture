# group_elements.g -- write every element of TransitiveGroup(NN, II), 0-based images, one per line, for
# nonevasive_search.py --group, nonevasive_buildlab.py, rv_counting_level2.py and depth_verify.py (points mode).
# Default output: ../outputs/groups/grp_NN_II.txt (run from scripts/); set FILE to override.
# usage: gap -q -c 'NN:=15;; II:=26;;' group_elements.g
if not IsBound(FILE) then FILE := Concatenation("../outputs/groups/grp_", String(NN), "_", String(II), ".txt"); fi;
out := OutputTextFile(FILE, false); SetPrintFormattingStatus(out, false);
for g in Elements(TransitiveGroup(NN, II)) do AppendTo(out, ListPerm(g, NN) - 1, "\n"); od;
CloseStream(out); QUIT;
