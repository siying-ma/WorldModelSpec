# Specification dependency graphs

Export a run's raw concept and rule syntax in a separate checkout:

```sh
bash pipeline/theorem_proving/dag/build.sh <run-git-ref> <output-directory>
```

The output contains `dump.tsv`, with one `CONCEPT` or `RULE` JSON row per library
entry. From the repository root, generate dependency graphs and law summaries:

```sh
python pipeline/theorem_proving/dag/dag.py <output-directory>/dump.tsv pipeline/traffic-spec-agent/laws/audit_and_scripts/laws_meta.jsonl <output-directory>
python pipeline/theorem_proving/dag/law_graph.py <output-directory>/dump.tsv pipeline/traffic-spec-agent/laws/audit_and_scripts/laws_meta.jsonl <output-directory>
```

Graphviz (`dot`) renders the SVG views. `dag.py` writes `dag.json`, `report.txt`,
`skeleton.svg` and `composition.svg`. `law_graph.py` writes `law_graph.json`,
`law_graph_report.txt` and `law_pairs.json`.

Both scripts include binder classes and case `when` and `shown` formulas. Edges
record atom/primitive reads, concept calls and `.rule`, `.ruleApplies` and
`.ruleCase` composition. Law summaries follow composed rules transitively.
A missing dependency, cycle or unresolved rule-set operator leaves the DAG's
`proof_order` unset. The law graph refuses unresolved references and rule sets;
rule-set operators need the run's resolved member sets.

From `pipeline/traffic-spec-agent/`, audit the same raw export for reuse:

```sh
python -m scripts.diagnostics.dependency_reuse <output-directory>/dump.tsv --out <output-directory>/reuse.json
```

Structural matches are review candidates. A shared obligation alone does not
authorize replacing it with another rule's compliance: preserve applicability,
binder classes, parameter meanings and unknown behaviour. Use a concept for
shared observed content. Run the audit on each generated library before proving
it; an older export does not clear a new run.

Run graph regression tests without modifying historical artifacts:

```sh
python -m unittest discover -s pipeline/theorem_proving/dag -p test_graphs.py -q
```
