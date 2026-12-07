/-
  Witnesses for NRS_484B_777_3.

  Geometry (all figures the witness's own): a roadway (region 10) the rectangle x ∈ [-50, 150] m,
  y ∈ [-10, 10] m; for `idle`, a bicycle lane (region 20) set aside inside it, y ∈ [-2, 4] m; for
  `branch_1`, a shoulder (region 30) only, y ∈ [20, 30] m. Every rider heads east, half-length
  0.9 m, half-width 0.3 m, half-height 0.6 m, at 5 m/s (x advancing 5 m per 1 s step, three
  instants), unless stated at rest (speed 0, fixed x, one instant).
  Riders 1 m apart across their headings have a lateral body gap of 0.4 m (well under the 1.0 m
  rank gap); riders 2 m apart a gap of 1.4 m (well over it). A rider 20 m behind shares no length
  of its projection with the others.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_777_3
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_777_3

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def halfBody : Q × Q × Q := (cm 90, cm 30, cm 60)

/-- A rider heading east at 5 m/s, at x = x0 + 5k at instant k. -/
def rider (track : TrackId) (cls : RoadUserClass) (k : Nat) (x0 y : Int) : RoadUser :=
  Build.user track [cls] (m (x0 + 5 * Int.ofNat k), m y) Build.east (Units.metresPerSecond 5) halfBody

/-- A rider at rest facing east. -/
def standing (track : TrackId) (cls : RoadUserClass) (x0 y : Int) : RoadUser :=
  Build.user track [cls] (m x0, m y) Build.east (Units.metresPerSecond 0) halfBody

def roadway : Structure := Build.rect 10 .roadway (m (-50)) (m (-10)) (m 150) (m 10)
def bikeLane : Structure := Build.rect 20 .bicycleLaneOrPath (m (-50)) (m (-2)) (m 150) (m 4)
def shoulder : Structure := Build.rect 30 .shoulder (m (-50)) (m 20) (m 150) (m 30)

def movingTrace (users : Nat → List RoadUser) (structures : List Structure) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) (users k) structures []

/-- `forbid` (violated): Three bicycles ride side by side in one rank in a lane of a roadway, close together across their headings. -/
def forbidTrace : Trace :=
  movingTrace (fun k => [rider 1 .bicycle k 0 0, rider 2 .bicycle k 0 1, rider 3 .bicycle k 0 2])
    [roadway]

/-- `permit` (compliant): Two bicycles ride side by side on the roadway, a third well behind them. -/
def permitTrace : Trace :=
  movingTrace (fun k => [rider 1 .bicycle k 0 0, rider 2 .bicycle k 0 1, rider 3 .bicycle k (-20) 0])
    [roadway]

/-- `idle` (not_applicable): Three bicycles ride side by side on a bicycle path. -/
def idleTrace : Trace :=
  movingTrace (fun k => [rider 1 .bicycle k 0 0, rider 2 .bicycle k 0 1, rider 3 .bicycle k 0 2])
    [roadway, bikeLane]

/-- `blind` (unknown): As in forbid, but the longitudinal overlap between the riders is not observed. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (not_applicable): three bicycles abreast on a shoulder, off the roadway. -/
def branch1Trace : Trace :=
  movingTrace (fun k => [rider 1 .bicycle k 0 22, rider 2 .bicycle k 0 23, rider 3 .bicycle k 0 24])
    [roadway, shoulder]

/-- `branch_2` (not_applicable): three bicycles side by side on the roadway, all at rest. -/
def branch2Trace : Trace :=
  Build.trace 1 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [standing 1 .bicycle 0 0, standing 2 .bicycle 0 1, standing 3 .bicycle 0 2]
      [roadway] []

/-- `branch_3` (compliant): the subject and a second bicycle ride side by side; a third bicycle
    stands at rest beside them at that instant. -/
def branch3Trace : Trace :=
  Build.trace 1 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [rider 1 .bicycle 0 0 0, rider 2 .bicycle 0 0 1, standing 3 .bicycle 0 2]
      [roadway] []

/-- `branch_4` (compliant): two bicycles ride side by side with a motorcycle riding in the rank. -/
def branch4Trace : Trace :=
  movingTrace (fun k => [rider 1 .bicycle k 0 0, rider 2 .bicycle k 0 1, rider 3 .motorcycle k 0 2])
    [roadway]

/-- `branch_5` (violated): an electric bicycle, an electric scooter and a bicycle ride abreast. -/
def branch5Trace : Trace :=
  movingTrace (fun k => [rider 1 .electricBicycle k 0 0, rider 2 .electricScooter k 0 1,
      rider 3 .bicycle k 0 2])
    [roadway]

/-- `branch_6` (violated): an electric scooter, a bicycle and an electric bicycle ride abreast. -/
def branch6Trace : Trace :=
  movingTrace (fun k => [rider 1 .electricScooter k 0 0, rider 2 .electricBicycle k 0 1,
      rider 3 .bicycle k 0 2])
    [roadway]

/-- `branch_7` (violated): the subject rides in the middle of a rank of three bicycles, the outer
    two too far apart to be abreast of each other. -/
def branch7Trace : Trace :=
  movingTrace (fun k => [rider 1 .bicycle k 0 1, rider 2 .bicycle k 0 0, rider 3 .bicycle k 0 2])
    [roadway]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_777_3"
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
  , witness "blind" blindTrace (.unknown []) ["rel.longitudinal_overlap", "kin.extent", "rel.surface_gap"]
  , witness "branch_1" branch1Trace .notApplicable
  , witness "branch_2" branch2Trace .notApplicable
  , witness "branch_3" branch3Trace .compliant
  , witness "branch_4" branch4Trace .compliant
  , witness "branch_5" branch5Trace .violated
  , witness "branch_6" branch6Trace .violated
  , witness "branch_7" branch7Trace .violated ]

end TrafficSpecWitness.NRS_484B_777_3
