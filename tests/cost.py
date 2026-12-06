#!/usr/bin/env python3
"""Cost, time and tokens per scenario, before vs after.
   python3 tests/cost.py [tests/usage.tsv]
usage.tsv: one row per agent run (scenario, arm, run, model, seconds,
tool_calls, input, output, cache_read, cache_write), from the API's usage fields.
"""
import csv, sys, collections

# USD per million tokens: Anthropic API price list, 2026-11-03.
# input, output, cache read. Cache write is assumed to be 1.25x input (5-minute
# cache); Haiku 5.5's cache-read price is assumed at the same 0.05x of input as
# Opus 5.5 and Sonnet 5.5. Edit these if your prices differ.
PRICE = {
    'claude-opus-5-5':   (4.00, 20.00, 0.20),
    'claude-sonnet-5-5': (2.00, 10.00, 0.10),
    'claude-haiku-5-5':  (0.10,  0.50, 0.005),
}
CACHE_WRITE = 1.25

def cost(r):
    i, o, cr = PRICE[r['model']]
    return (int(r['input']) * i + int(r['output']) * o + int(r['cache_read']) * cr
            + int(r['cache_write']) * i * CACHE_WRITE) / 1e6

rows = list(csv.DictReader(open(sys.argv[1] if len(sys.argv) > 1 else 'tests/usage.tsv'), delimiter='\t'))
print(f"{'scen':5} {'arm':6} {'model':18} {'sec':>6} {'tools':>5} {'tokens':>8} {'output':>7} {'cost $':>7}  run")
agg = collections.defaultdict(lambda: [0, 0, 0, 0.0, 0])
for r in rows:
    tok = sum(int(r[k]) for k in ('input', 'output', 'cache_read', 'cache_write'))
    c = cost(r)
    print(f"{r['scenario']:5} {r['arm']:6} {r['model']:18} {float(r['seconds']):6.1f} {r['tool_calls']:>5} {tok:8d} {r['output']:>7} {c:7.3f}  {r['run']}")
    a = agg[(r['scenario'], r['arm'])]; a[0] += float(r['seconds']); a[1] += tok; a[2] += int(r['output']); a[3] += c; a[4] += 1
print("\nTotals per scenario (all runs in that arm):")
for (s, arm), (sec, tok, out, c, n) in sorted(agg.items()):
    print(f"  {s:5} {arm:6} runs={n}  {sec:6.1f}s  {tok:8d} tokens  {out:6d} output  ${c:.3f}")
