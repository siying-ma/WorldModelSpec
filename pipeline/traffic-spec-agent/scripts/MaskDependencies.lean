/-
  What a manifest must mask beside an atom for Core to leave that atom unknown, and which other masks
  leave it unknown, derived by evaluating Core and printed as JSON: `lake env lean --run
  MaskDependencies.lean`, from `library/`.

  Every name Core evaluates (`Semantics.evalAtomE`, `Semantics.evalMeasure`: the atom ids' own names
  and the names of both tables) is read on every argument list of road users alone that
  `Semantics.atomArgSorts` admits, over probe scenes: two road users with every kinematic observed in
  one lane, the second behind the first heading the same way or ahead heading the other way, each
  scene with the measured relations supplied and without them. A name with a region or device
  argument is not read: what a mask leaves of it turns on the kind of the region or device a scene
  binds there, which no probe can choose for every scene. An instance is a name, its arguments and a
  scene on which it is decided with nothing masked. A set of atoms blanks an atom when every instance
  of the atom's names is unknown, for an absent atom, under `Mask.scene` of each member.

  Output (stdout): `{"entries": [{"atom": a, "computed": c, "sufficient": [[x, …], …], "cascade":
  [x, …]}, …], "probed": [a, …], "unprobed": [n, …]}`: an entry for every atom that masking alone does
  not blank (`computed`: Core computes it from other atoms) or that another mask leaves unknown on
  some instance (`cascade`: Core then reports the atom's own absence). `sufficient` lists, for a
  computed atom, the minimal sets of at most three atoms that blank it together with it, drawn from its
  cascade and from the atoms a measured relation carries. `probed` are the atoms with an instance,
  `unprobed` the names of an atom with none.
-/
import Lean.Data.Json
import TrafficSpec.Core.Evidence.Builders

open Lean TrafficSpec
open TrafficSpec.Primitives (DArg)

namespace MaskDependencies

def q (n : Int) : Q := Q.ofInt n

def observed (u : RoadUser) : RoadUser :=
  Build.withKin u fun k =>
    { k with accelLongitudinal := some (q 1), yawRate := some (q 0), steerAngle := some (q 0), pathLength := some (q 5),
             engineRunning := some true, parkingBrake := some false, gear := some 1, throttle := some (q 0),
             serviceBrake := some (q 0) }

def first : RoadUser := observed (Build.user 1 [.motorVehicle] (q 0, q 0) Build.east (q 10) (q 2, q 1, q 1))
def second (x : Int) (h : Vec) : RoadUser := observed (Build.user 2 [.motorVehicle] (q x, q 0) h (q 5) (q 2, q 1, q 1))

def structures : List Structure :=
  [Build.lane 10 [(q (-50), q (-5)), (q 50, q (-5)), (q 50, q 5), (q (-50), q 5)] Build.east none none (some 1) (some 1) (some [])]

def measured (a b : TrackId) : MeasuredRelation :=
  Build.relation a b fun m =>
    { m with centreDistance := some (q 10), surfaceGap := some (q 6, q 0), aAheadOfB := some true,
             longitudinalOverlap := some (q (-6)), oncoming := some false, sameDirection := some true,
             bearing := some (q (-10), q 0), contact := some false, visible := some true }

def scenes : List Scene :=
  [(-10, Build.east), (10, Build.west)].flatMap fun (x, h) =>
    let s := Build.scene 0 (some 1) [first, second x h] structures []
    [Build.withRelations s [measured 1 2, measured 2 1], s]

/-- The atoms a measured relation carries: those whose mask changes a fully measured relation. -/
def relationAtoms : List String :=
  let m := measured 1 2
  atomIds.filter fun id => (repr (Mask.relation id m)).pretty != (repr m).pretty

inductive Out
  | decided | blank | invalid
  deriving DecidableEq

def eval (s : Scene) (n : String) (args : List DArg) : Out :=
  let absent : UnknownReason → Bool := fun w => match w with | .absentAtom _ => true | _ => false
  let measure : Out := match Semantics.evalMeasure s n args with
    | .ok _ => .decided
    | .error w => if absent w then .blank else .invalid
  match Semantics.evalAtomE s n args [q 0] with
  | .ok r => match r.v with
    | .u => if !r.why.isEmpty && r.why.all absent then .blank else .invalid
    | _ => .decided
  | .error w => if absent w then .blank else measure

def literals : List String :=
  ["x", "y", "longitudinal", "lateral", "ahead", "behind", "left", "right", "length", "width", "height", "ordinal", "count"]

def choices : Option EntityKind → List DArg
  | some .track => [.v 1, .v 2]
  | some .region | some .device => []
  | none => literals.map .s

def product : List (List DArg) → List (List DArg)
  | [] => [[]]
  | c :: cs => c.flatMap fun a => (product cs).map (a :: ·)

/-- The argument lists of a name: every prefix of its sorts, the road users distinct. -/
def argLists (sorts : List (Option EntityKind)) : List (List DArg) :=
  (List.range (sorts.length + 1)).flatMap fun k =>
    (product ((sorts.take k).map choices)).filter fun as =>
      let ts := as.filterMap fun a => match a with | .v t => some t | _ => none
      ts.eraseDups.length == ts.length

def names : List String :=
  (atomIds.map Semantics.defName ++ Semantics.evalAtomE.boolAtomNames ++ Semantics.evalMeasure.measureNames).eraseDups

/-- An instance: a name, its arguments and the index of a scene that decides it unmasked. -/
structure Inst where
  name : String
  args : List DArg
  scene : Nat

def instances (n : String) : List Inst :=
  match Semantics.atomArgSorts n with
  | none => []
  | some sorts => (argLists sorts).flatMap fun as =>
      (List.range scenes.length).filterMap fun i =>
        if eval scenes[i]! n as == .decided then some ⟨n, as, i⟩ else none

def maskAll (ms : List String) (s : Scene) : Scene := ms.foldl (fun acc id => Mask.scene id acc) s

def blanks (ms : List String) (is : List Inst) : Bool :=
  let masked := (scenes.map (maskAll ms)).toArray
  is.all fun i => eval masked[i.scene]! i.name i.args == .blank

/-- Each atom with the probe scenes under its mask alone. -/
def maskedAlone : List (String × Array Scene) :=
  atomIds.map fun x => (x, (scenes.map (Mask.scene x)).toArray)

def blanksSome (masked : Array Scene) (is : List Inst) : Bool :=
  is.any fun i => eval masked[i.scene]! i.name i.args == .blank

def subsets : Nat → List String → List (List String)
  | 0, _ => [[]]
  | _, [] => [[]]
  | k + 1, x :: xs => (subsets k xs).map (x :: ·) ++ subsets (k + 1) xs

def main : IO UInt32 := do
  let read := names.filterMap fun n => (atomIdOf n).map fun id => (n, id, instances n)
  let byAtom : List (String × List Inst) := atomIds.filterMap fun id =>
    let is := (read.filter (·.2.1 == id)).flatMap (·.2.2)
    if is.isEmpty then none else some (id, is)
  let unprobed := (read.filter (·.2.2.isEmpty)).map (·.1)
  let alone := maskedAlone
  let entries := byAtom.filterMap fun (a, is) =>
    let cascade := (alone.filter fun (x, ss) => x != a && blanksSome ss is).map (·.1)
    let computed := !blanks [a] is
    let pool := (cascade ++ relationAtoms).eraseDups.filter (· != a)
    let cands := ((subsets 3 pool).filter (!·.isEmpty)).mergeSort (fun s t => s.length ≤ t.length)
    let sufficient := if !computed then [] else
      cands.foldl (fun acc s =>
        if acc.any (fun t => t.all s.contains) then acc
        else if blanks (a :: s) is then acc ++ [s] else acc) []
    if computed || !cascade.isEmpty then
      some (Json.mkObj [("atom", a), ("computed", computed),
        ("sufficient", Json.arr (sufficient.map fun s => Json.arr (s.map Json.str).toArray).toArray),
        ("cascade", Json.arr (cascade.map Json.str).toArray)])
    else none
  IO.println (Json.mkObj [("entries", Json.arr entries.toArray),
    ("probed", Json.arr (byAtom.map fun (a, _) => Json.str a).toArray),
    ("unprobed", Json.arr (unprobed.map Json.str).toArray)]).compress
  return 0

end MaskDependencies

def main : IO UInt32 := MaskDependencies.main
