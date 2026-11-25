import TrafficSpec.Core.Runtime.Manifest
namespace TrafficSpec.Tests.AtomIds
open TrafficSpec

/-- The atom ids a rule reads, by a traversal that keeps the visited rules per path: the reference
    `Rule.atomIds` is held equal to, same ids in the same order. -/
def atomIdsReference (rules : List Rule) (r : Rule) : List String :=
  let rec go (fuel : Nat) (seen : List String) (r : Rule) : List String :=
    match fuel with
    | 0 => formulaAtomIds r.formulas
    | fuel + 1 =>
      let sets := r.formulas.any fun φ => !(Formula.ruleSets φ).isEmpty
      formulaAtomIds r.formulas ++ ((r.composes ++ (if sets then rules.map (·.id) else [])).flatMap fun id =>
        if seen.contains id then [] else
        match rules.find? (·.id == id) with
        | some r' => go fuel (id :: seen) r'
        | none => [])
  (go rules.length [r.id] r).eraseDups

-- Synthetic libraries; the ids are test labels. A rule reads the classes `cs` of its subject,
-- composes the rules `deps` and, when `reader`, reads a rule-set operator.
def mk (id : String) (cs : List String) (deps : List String := []) (reader : Bool := false) : Rule :=
  let reads := cs.map fun c => Formula.atom c [.var "x"] []
  let calls := deps.map fun d => Formula.rule d [("x", "x")]
  let sets := if reader then [Formula.requiredBy .halt "x"] else []
  { id := id, laws := [], binders := [⟨"x", .atom "ru_motor_vehicle" [.var "x"] []⟩]
    applicability := .tt, obligation := (reads ++ calls ++ sets).foldr .and .tt }

def chain : List Rule := [mk "c1" ["ru_truck"] ["c2"], mk "c2" ["ru_bus"] ["c3"], mk "c3" ["ru_pedestrian"]]
def diamond : List Rule :=
  [mk "d0" ["ru_truck"] ["d1", "d2"], mk "d1" ["ru_bus"] ["d3"], mk "d2" ["ru_bicycle"] ["d3"], mk "d3" ["ru_pedestrian"]]
def cycle : List Rule :=
  [mk "y1" ["ru_truck"] ["y2"], mk "y2" ["ru_bus"] ["y1", "y3"], mk "y3" ["ru_bicycle"] ["y3"]]
def missing : List Rule := [mk "m1" ["ru_truck"] ["absent", "m2"], mk "m2" ["ru_bus"] ["absent"]]
def duplicate : List Rule := [mk "u1" ["ru_truck"] ["u2"], mk "u2" ["ru_bus"], mk "u2" ["ru_bicycle"]]
def plain : List Rule := chain ++ diamond ++ missing
def readers (k : Nat) : List Rule :=
  (List.range k).map fun i => mk s!"s{i}" [if i % 2 == 0 then "ru_emergency_vehicle" else "ru_bicycle"]
    (if i == 0 then [] else [s!"s{i - 1}"]) true
def mixed (k : Nat) : List Rule := plain ++ readers k ++ cycle ++ [mk "late" ["ru_pedestrian"] ["c1"]]
def outside : Rule := mk "outside" ["ru_bicycle"] ["d1", "c1"] true

def agrees (lib : List Rule) (extra : List Rule := []) : Bool :=
  (lib ++ extra).all fun r => Rule.atomIds lib r == atomIdsReference lib r

#guard Rule.atomIds chain (mk "c1" ["ru_truck"] ["c2"]) = ["ru.motor_vehicle", "ru.truck", "ru.bus", "ru.pedestrian"]
#guard Rule.atomIds diamond (mk "d0" ["ru_truck"] ["d1", "d2"]) =
  ["ru.motor_vehicle", "ru.truck", "ru.bus", "ru.pedestrian", "ru.bicycle"]
#guard Rule.atomIds [] (mk "c1" ["ru_truck"] ["c2"]) = ["ru.motor_vehicle", "ru.truck"]
#guard agrees chain && agrees diamond && agrees cycle && agrees missing && agrees duplicate
#guard agrees [] [mk "c1" ["ru_truck"] ["c2"], outside]
#guard (List.range 5).all fun k => agrees (readers k) [outside] && agrees (mixed k) [outside]
#guard (List.range 3).all fun k => agrees (readers k ++ [outside]) && agrees ([outside] ++ mixed k)

end TrafficSpec.Tests.AtomIds
