#!/bin/bash
# ocr_integral_batch.sh -- integral homology and |pi_1| (simpcomp, GAP) for chiral n = 6 solutions: one RESULT line each.
# usage: ocr_integral_batch.sh SOLUTIONS.jsonl "i j k ..."   (needs GAP with simpcomp on PATH as gap, or set GAP=...)
GAP=${GAP:-gap}; D=$(cd "$(dirname "$0")" && pwd); T=$(mktemp -d)
for i in $2; do
  python3 "$D/ocr_facets.py" "$1" $i A > $T/fac_$i.g
  printf 'LoadPackage("simpcomp");; SCInfoLevel(0);; SizeScreen([4096,24]);; Read("%s");; K := SCFromFacets(F);; h := SCHomology(K);; g := SCFundamentalGroup(SCFromFacets(SCSkel(K, 2)));; Print("RESULT %s ", h, " pi1order ", Size(g), "\\n"); QUIT;\n' $T/fac_$i.g $i > $T/int_$i.g
  timeout 900 $GAP -q -o 4g $T/int_$i.g 2>&1 | grep RESULT
done
