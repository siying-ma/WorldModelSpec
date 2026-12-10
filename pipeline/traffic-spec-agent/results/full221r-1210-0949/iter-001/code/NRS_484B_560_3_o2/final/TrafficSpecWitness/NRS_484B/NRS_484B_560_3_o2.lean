/-
  Witnesses for NRS_484B_560_3_o2.

  Geometry (the witness's own figures; none appears in the rule). A highway (region 1) runs east–west
  from x = -100 m to x = 100 m. Three lanes lie on it: eastbound 11 (y -3.5..0) and 12 (y -7..-3.5),
  westbound 13 (y 0..3.5); the four-lane variants add westbound 14 (y 3.5..7). A railroad crossing
  (region 5) spans x 0..10 m across the highway. A police officer (device 20) directs traffic to
  stop: the set member `officerStop` requires a halt of every road user while an officer indicates
  stop.

  The car (track 1, half-extents 2.5 × 0.9 m) waits in lane 12 at x = -6 m: its body ends 3.5 m
  short of the crossing, well inside the 30 m reach. The truck (track 2, half-extents 7 × 1.25 m)
  waits in lane 11 at x = -8 m, its body 1 m short of the crossing. Their projections on the car's
  heading share 5 m; the lateral gap between the bodies is 1.35 m (bound 3.7 m); both head east.
  Three observations, one second apart; every road user stands still except in `idle`.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_560_3_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_560_3_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def hwId : RegionId := 1
def rcId : RegionId := 5

def box (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

def paint (t : MarkingType) : Option (MarkingType × MarkingColour) := some (t, MarkingColour.white)
def unpainted : Option (MarkingType × MarkingColour) := some (MarkingType.none, MarkingColour.other)

/-- A lane on the highway, with its recorded markings. -/
def mkLane (id : RegionId) (y0 y1 : Q) (dir : Vec)
    (left right : Option (MarkingType × MarkingColour)) : Structure :=
  let base := Build.lane id (box (m (-100)) y0 (m 100) y1) dir
  { base with
    ways := some [hwId]
    lane := base.lane.map fun li => { li with markingLeft := left, markingRight := right } }

/-- The railroad crossing across a highway reaching from y0 to y1. -/
def crossing (y0 y1 : Q) : Structure :=
  { Build.rect rcId .railwayCrossing (m 0) y0 (m 10) y1 with crossingKind := some .railroad }

/-- The three-lane highway with the crossing, every lane painted on both sides. -/
def threeLane : List Structure :=
  [ Build.rect hwId .highway (m (-100)) (m (-7)) (m 100) (cm 350)
  , mkLane 11 (cm (-350)) (m 0) Build.east (paint .doubleSolid) (paint .broken)
  , mkLane 12 (m (-7)) (cm (-350)) Build.east (paint .broken) (paint .solid)
  , mkLane 13 (m 0) (cm 350) Build.west (paint .doubleSolid) (paint .solid)
  , crossing (m (-7)) (cm 350) ]

/-- The four-lane highway with the crossing, each lane's markings as given. -/
def fourLane (left right : Option (MarkingType × MarkingColour)) : List Structure :=
  [ Build.rect hwId .highway (m (-100)) (m (-7)) (m 100) (m 7)
  , mkLane 11 (cm (-350)) (m 0) Build.east left right
  , mkLane 12 (m (-7)) (cm (-350)) Build.east left right
  , mkLane 13 (m 0) (cm 350) Build.west left right
  , mkLane 14 (cm 350) (m 7) Build.west left right
  , crossing (m (-7)) (m 7) ]

def car : RoadUser :=
  Build.user 1 [.motorVehicle] (m (-6), cm (-525)) Build.east Q.zero (cm 250, cm 90, cm 75)

def truck : RoadUser :=
  Build.user 2 [.truck, .motorVehicle] (m (-8), cm (-175)) Build.east Q.zero (m 7, cm 125, m 2)

def officer : Device :=
  { Build.device 20 .humanDirection [] (some (m 12, m (-9))) with
    humanRole := some .policeOfficer, humanIndication := some .stop }

/-- The set member: a police officer indicating stop requires every road user to halt. -/
def officerStop : Rule :=
  { id := "witness_officer_stop"
    laws := []
    binders := [{ name := "s", cls := .tt }]
    applicability := .existsDevice (.lit "human_direction") "d"
      (.and (.atom "dev_human_direction_role" [.var "d", .lit "police_officer"] [])
            (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] []))
    obligation := .cmp (.measure "kin_speed" [.var "s"]) .le (.lit Q.zero .metrePerSecond)
    cases :=
      [ { name := "stop", kind := .requires .halt
          shown := .cmp (.measure "kin_speed" [.var "s"]) .le (.lit Q.zero .metrePerSecond) } ] }

/-- `forbid` (violated): On a highway with three marked lanes, two in the car's direction, a police officer directs vehicles to stop at a railroad crossing; the car pulls up abreast of a truck already waiting at the crossing. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car, truck] threeLane [officer]

/-- `permit` (compliant): As forbid, but the car is the only road user waiting: decided with s alone. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car] threeLane [officer]

/-- `idle` (not_applicable): The car drives over the crossing; no rule requires it to halt there. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m ((k : Int) * 10 - 5), cm (-525)) Build.east
          (Units.metresPerSecond 10) (cm 250, cm 90, cm 75) ]
      threeLane []

/-- `blind` (unknown): As forbid, but the overlap of the two bodies along the car's heading is not observed. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (not_applicable): As forbid, but the highway carries four marked lanes: the duty does not apply. Each lane's painted marking is on its left side. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car, truck] (fourLane (paint .broken) unpainted) [officer]

/-- `branch_2` (violated): As forbid, both vehicles pulled up on the crossing, whose outline is not recorded: only the occupancy places them at it. -/
def branch_2Trace : Trace :=
  let car2 := Build.user 1 [.motorVehicle] (m 5, cm (-525)) Build.east Q.zero (cm 250, cm 90, cm 75)
  let truck2 := Build.user 2 [.truck, .motorVehicle] (m 3, cm (-175)) Build.east Q.zero (m 7, cm 125, m 2)
  let rc : Structure := { id := rcId, kind := .railwayCrossing, crossingKind := some .railroad }
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car2, truck2] (threeLane.take 4 ++ [rc]) [officer]
      (occupies := some [(1, hwId), (1, 12), (1, rcId), (2, hwId), (2, 11), (2, rcId)])

/-- `branch_3` (not_applicable): As branch_1, but each lane's painted marking is on its right side. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car, truck] (fourLane unpainted (paint .solid)) [officer]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_560_3_o2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [officerStop] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["rel.longitudinal_overlap", "kin.extent", "rel.surface_gap"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .notApplicable ]

end TrafficSpecWitness.NRS_484B_560_3_o2
