import TrafficSpec.Index
import TrafficSpec.Core.Language.Export
open TrafficSpec

def main : IO Unit := do
  for c in allConcepts do
    IO.println s!"CONCEPT\t{(Concept.toJson c).compress}"
  for r in allRules do
    IO.println s!"RULE\t{(Rule.toJson r).compress}"
