/-
  Witnesses for NRS_484B_263_o2.

  Geometry (every figure is the witness's own): an eastbound controlled-access region 10, with a
  through lane 11 (y 0..4 m) and an entrance (ramp) lane 12 (y -4..0 m) beside it. The subject 1
  (a motor vehicle, half-extent 2 m × 1 m) drives east at 20 m/s; at t = 0 s it lies wholly in the
  ramp lane (centre y = -2 m), at t = 1 s it straddles both lanes (centre y = 0 m), so it entered
  the through lane at t = 1 s while still in the ramp lane. Occupancy is derived from the
  footprints. The other vehicle 2 drives east in the through lane at y = 1 m (1 m lateral offset).
  Reading: yield gap 5 s, conflict horizon 3 s, clearance 2.5 m, halt tolerance 0.1 m/s.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_263_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_263_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mps (n : Int) : Q := Units.metresPerSecond n

def carExt : Q × Q × Q := (m 2, m 1, m 1)

/-- The carriageway: controlled-access region `ca` over x ∈ [ca0, ca1], lanes over x ∈ [l0, l1]. -/
def roads (ca0 ca1 l0 l1 : Int) : List Structure :=
  [ Build.rect 10 .controlledAccess (m ca0) (m (-4)) (m ca1) (m 4)
  , Build.rect 11 .lane (m l0) (m 0) (m l1) (m 4)
  , Build.rect 12 .rampLane (m l0) (m (-4)) (m l1) (m 0) ]

def mainRoads : List Structure := roads (-200) 400 (-200) 400

/-- The subject: in the ramp lane at k = 0, straddling both lanes at k = 1, from x = x0. -/
def subj (x0 : Int) (k : Nat) (speed : Q) : RoadUser :=
  if k == 0 then Build.user 1 [.motorVehicle] (m x0, m (-2)) Build.east speed carExt
  else Build.user 1 [.motorVehicle] (m (x0 + 20), m 0) Build.east speed carExt

def car (x : Int) (speed : Q) : RoadUser :=
  Build.user 2 [.motorVehicle] (m x, m 1) Build.east speed carExt

/-- `forbid` (violated): s straddles the ramp lane and the through lane moving at 20 m/s while a vehicle in the through lane, 12 m behind at 30 m/s, closes with closest approach 1 m in 1.2 s. -/
def forbidTrace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subj 0 k (mps 20), car (if k == 0 then -22 else 8) (mps 30) ]
      mainRoads
      [ ]

/-- `permit` (compliant): s straddles the two lanes while the nearest through-lane vehicle is 150 m behind. -/
def permitTrace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subj 0 k (mps 20), car (if k == 0 then -160 else -130) (mps 30) ]
      mainRoads
      [ ]

/-- `idle` (not_applicable): s travels wholly within a through lane, overlapping no ramp lane. -/
def idleTrace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m (20 * k), m 2) Build.east (mps 20) carExt
      , car (if k == 0 then -22 else 8) (mps 30) ]
      mainRoads
      [ ]

/-- `blind` (unknown): As forbid, but the occupancy of the controlled-access region by the approaching vehicle is not observed. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): No other road user is present while s straddles the lanes: the duty binds the subject alone and is met. -/
def branch_1Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subj 0 k (mps 20) ]
      mainRoads
      [ ]

/-- `branch_2` (compliant): as forbid, but s is at rest (0 m/s) while the vehicle closes: it yields. -/
def branch_2Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subj 0 k (mps 0), car (if k == 0 then -22 else 8) (mps 30) ]
      mainRoads
      [ ]

/-- `branch_3` (compliant): the lanes end at x = 100 m; a vehicle stands at x = 103 m inside the
    controlled-access region but in no lane, 23 m ahead of s closing at 20 m/s: not approaching on
    the highway's lanes. -/
def branch_3Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subj 60 k (mps 20), Build.user 2 [.motorVehicle] (m 103, m 0) Build.east (mps 0) carExt ]
      (roads 0 200 0 100)
      [ ]

/-- `branch_4` (compliant): the controlled-access region ends at x = 100 m; a vehicle stands in the
    lanes at x = 103 m, outside it, 23 m ahead of s closing at 20 m/s. -/
def branch_4Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subj 60 k (mps 20), Build.user 2 [.motorVehicle] (m 103, m 0) Build.east (mps 0) carExt ]
      (roads 0 100 0 200)
      [ ]

/-- `branch_5` (compliant): a pedestrian (traffic, not a vehicle) stands in the through lane 15 m
    ahead of s, 1 m to the side: no vehicle approaches. -/
def branch_5Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subj 0 k (mps 20)
      , Build.user 2 [.pedestrian] (m 35, m 1) Build.west (mps 0) (cm 30, cm 30, m 1) ]
      mainRoads
      [ ]

/-- `branch_6` (violated): an exit: s, wholly in the through lane at t = 0 s (centre y = 2 m),
    straddles it and the exit lane at t = 1 s, moving at 20 m/s, while the vehicle closes from
    12 m behind at 30 m/s, 1 m to the side. -/
def branch_6Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m (20 * k), if k == 0 then m 2 else m 0) Build.east (mps 20) carExt
      , car (if k == 0 then -22 else 8) (mps 30) ]
      mainRoads
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_263_o2"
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
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .violated ]

end TrafficSpecWitness.NRS_484B_263_o2
