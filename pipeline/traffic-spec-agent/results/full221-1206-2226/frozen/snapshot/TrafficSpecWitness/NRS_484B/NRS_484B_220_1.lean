/-
  Witnesses for NRS_484B_220_1.

  Geometry: a roadway region 10 (x 0 … 200 m, y 0 … 10 m). In `forbid`, `permit` and `blind` it is a
  one-way roadway whose designated direction is east, governed by regulatory sign 20 of code
  one_way (no restriction in its legend). In `idle` it is a two-way roadway (kind roadway, no sign).
  Car 1 (motor vehicle, half-extent 2 m × 1 m × 1 m) at y = 5 m, speed 10 m/s, sampled at 1 s:
  heading west in `forbid` (velocity component along the direction −10 m/s, far beyond 0.9 × 10 and
  the speed far above 0.1 m/s), east in `permit`, west in `idle` (on the two-way roadway) and in
  `blind` with its velocity masked. Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_220_1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_220_1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def halfExtent : Q × Q × Q := (m 2, m 1, m 1)
def speed : Q := Units.metresPerSecond 10

/-- The one-way roadway, designated eastbound. -/
def oneWay : Structure :=
  { Build.rect 10 .oneWayRoadway (m 0) (m 0) (m 200) (m 10) with
    lane := some { direction := some Build.east } }

/-- A two-way roadway at the same place. -/
def twoWay : Structure := Build.rect 10 .roadway (m 0) (m 0) (m 200) (m 10)

/-- The one_way regulatory sign governing the roadway. -/
def oneWaySign : Device :=
  { Build.sign 20 .regulatorySign [10] with code := some .oneWay, conditions := some {} }

/-- The car at instant `k`, moving along `h`, its x advancing by `step` metres per second. -/
def car (k : Nat) (h : Vec) (x0 step : Int) : RoadUser :=
  Build.user 1 [.motorVehicle] (m (x0 + step * (Int.ofNat k)), m 5) h speed halfExtent

/-- `forbid` (violated): A car on a one-way roadway governed by a one_way sign drives along it against the roadway's designated direction. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [ car k Build.west 150 (-10) ] [ oneWay ] [ oneWaySign ]

/-- `permit` (compliant): The same car drives along the one-way roadway in its designated direction. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [ car k Build.east 50 10 ] [ oneWay ] [ oneWaySign ]

/-- `idle` (not_applicable): The car drives on a two-way roadway; no one-way roadway is occupied. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [ car k Build.west 150 (-10) ] [ twoWay ] [ ]

/-- `blind` (unknown): The car is on the signed one-way roadway but its velocity is not observed: whether it moves against the direction is unknown. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [ car k Build.west 150 (-10) ] [ oneWay ] [ oneWaySign ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_220_1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.velocity"] ]

end TrafficSpecWitness.NRS_484B_220_1
