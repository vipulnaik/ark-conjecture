"""mu_from_class_list.py -- max over the Oliver classes in an oliver_classes_*.txt file of the least orbit on pairs, arcs and triples.
usage: python3 mu_from_class_list.py FILE N"""
import sys, itertools, ast
F, N = sys.argv[1], int(sys.argv[2])
X = {'pairs': list(itertools.combinations(range(N), 2)), 'arcs': list(itertools.permutations(range(N), 2)),
     'triples': list(itertools.combinations(range(N), 3))}
def minorb(gens, xs, ordered):
    idx = {x: i for i, x in enumerate(xs)}; seen = [False] * len(xs); m = len(xs)
    for s in range(len(xs)):
        if seen[s]: continue
        seen[s] = True; st = [s]; c = 1
        while st:
            x = xs[st.pop()]
            for g in gens:
                y = tuple(g[v] for v in x)
                if not ordered: y = tuple(sorted(y))
                j = idx[y]
                if not seen[j]: seen[j] = True; st.append(j); c += 1
        m = min(m, c)
    return m
best = {k: 0 for k in X}
for line in open(F):
    gens = [g + list(range(len(g), N)) for g in ast.literal_eval(line.strip().split('|')[3])]
    for k, xs in X.items(): best[k] = max(best[k], minorb(gens, xs, k == 'arcs'))
print(F, ' '.join(f'{k} {best[k]}/{len(X[k])}' for k in X))
