/-
  Witnesses for NRS_484B_560_7a.

  Geometry (the witness's own figures, appearing nowhere in the rule): an eastbound lane (region 20)
  x ∈ [-60, 60], y ∈ [0, 4]; a railroad crossing (region 10) x ∈ [0, 5], y ∈ [-2, 6] across it.
  The subject (track 1) is a motor vehicle 5 m long and 2 m wide (half-extents 2.5, 1, 0.75) driving
  east along y = 2; observations are 1 s apart. 15 ft is 4.572 m: a subject whose rear is 7.5 m or
  more past the crossing's far edge has completely crossed, one 2.5 m past has not.
  - forbid: s enters the crossing and stands at x = 1 (body over the crossing) behind a car
    (track 2) standing at x = 10, beyond the tracks; nothing approaches, no device.
  - permit: s crosses at 5 m/s and stands with its centre at x = 17.5 (rear 10 m past the crossing).
  - idle: the lane alone, s drives and stands.
  - blind: s stands at x = -4 (front 1.5 m short of the crossing); occupancy is masked.
  - branch_1: s stands at x = 1 while a car (track 3) drives south along x = 2 at 5 m/s from
    y = 12, then y = 7 (closest approach of centres 1 m, in 2 s and 1 s); s then drives on and
    completes the crossing.
  - branch_2/3/4: forbid with a police officer directing stop / a stop sign / a red signal head
    governing the lane s occupies.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_560_7a
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_560_7a

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mps (n : Int) : Q := Units.metresPerSecond n

-- Binders ↦ tracks: s ↦ 1

def crossing : Structure :=
  { Build.rect 10 .railwayCrossing (m 0) (m (-2)) (m 5) (m 6) with crossingKind := some .railroad }

def laneE : Structure :=
  Build.lane 20 [(m (-60), m 0), (m 60, m 0), (m 60, m 4), (m (-60), m 4)] Build.east

def car : Q × Q × Q := (cm 250, m 1, cm 75)

/-- The subject at centre x (cm) on y = 2, heading east at the speed given. -/
def subj (xcm : Int) (v : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (cm xcm, m 2) Build.east v car

/-- A trace of 1 s steps from the users of each step. -/
def mk (steps : List (List RoadUser)) (structs : List Structure) (devs : List Device) : Trace :=
  Build.trace steps.length 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) (steps.getD k []) structs devs

/-- The car standing ahead of s beyond the tracks. -/
def ahead : RoadUser := Build.user 2 [.motorVehicle] (m 10, m 2) Build.east Q.zero car

def forbidSteps : List (List RoadUser) :=
  [ [subj (-1500) (mps 5), ahead]
  , [subj (-1000) (mps 5), ahead]
  , [subj (-500) (mps 5), ahead]
  , [subj 0 (mps 2), ahead]
  , [subj 100 Q.zero, ahead]
  , [subj 100 Q.zero, ahead] ]

/-- `forbid` (violated): s enters a railroad crossing and comes to rest with its body on the crossing behind a car standing at rest directly ahead of it beyond the tracks; no road user approaches it and no device governs its lane. -/
def forbidTrace : Trace := mk forbidSteps [laneE, crossing] []

/-- `permit` (compliant): s drives across the railroad crossing without halting and comes to rest 10 m (more than 15 ft) past it. -/
def permitTrace : Trace :=
  mk [ [subj (-1500) (mps 5)], [subj (-1000) (mps 5)], [subj (-500) (mps 5)], [subj 0 (mps 5)]
     , [subj 500 (mps 5)], [subj 1000 (mps 5)], [subj 1500 (mps 5)]
     , [subj 1750 Q.zero], [subj 1750 Q.zero] ]
    [laneE, crossing] []

/-- `idle` (not_applicable): s drives and halts on a road with no railroad crossing. -/
def idleTrace : Trace :=
  mk [ [subj (-1500) (mps 5)], [subj (-1000) (mps 5)], [subj (-500) (mps 2)]
     , [subj (-400) Q.zero], [subj (-400) Q.zero] ]
    [laneE] []

/-- `blind` (unknown): s comes to rest next to a railroad crossing but whether its footprint overlapped the crossing at any observation is not observed. -/
def blindTrace : Trace :=
  mk [ [subj (-2000) (mps 5)], [subj (-1500) (mps 5)], [subj (-1000) (mps 5)]
     , [subj (-600) (mps 2)], [subj (-400) Q.zero], [subj (-400) Q.zero] ]
    [laneE, crossing] []

/-- The cross-street car driving south along x = 2. -/
def crossCar (ycm : Int) (v : Q) : RoadUser :=
  Build.user 3 [.motorVehicle] (m 2, cm ycm) Build.south v car

/-- `branch_1` (compliant): s comes to rest on the crossing while a cross-street vehicle approaches it within the conflict horizon to below the conflict clearance, then moves on and completes the crossing. -/
def branch_1Trace : Trace :=
  mk [ [subj (-1500) (mps 5)], [subj (-1000) (mps 5)], [subj (-500) (mps 5)], [subj 0 (mps 2)]
     , [subj 100 Q.zero, crossCar 1200 (mps 5)]
     , [subj 100 Q.zero, crossCar 700 (mps 5)]
     , [subj 600 (mps 5), crossCar 700 Q.zero]
     , [subj 1100 (mps 5), crossCar 700 Q.zero]
     , [subj 1600 (mps 5), crossCar 700 Q.zero]
     , [subj 1800 Q.zero, crossCar 700 Q.zero] ]
    [laneE, crossing] []

def officer : Device :=
  { Build.device 30 .humanDirection [20] with
      humanRole := some .policeOfficer, humanIndication := some .stop }

/-- `branch_2` (compliant): forbid's halt, with a police officer directing stop to the lane s occupies. -/
def branch_2Trace : Trace := mk forbidSteps [laneE, crossing] [officer]

/-- `branch_3` (compliant): forbid's halt, with a stop sign governing the lane s occupies. -/
def branch_3Trace : Trace := mk forbidSteps [laneE, crossing] [Build.sign 31 .stopSign [20]]

/-- `branch_4` (compliant): forbid's halt, with a signal head showing circular red governing the lane s occupies. -/
def branch_4Trace : Trace := mk forbidSteps [laneE, crossing] [Build.signal 32 [20] [.circularRed]]

/-- A witness over `n` observations 1 s apart; its window is every one of them. -/
def witness (name : String) (τ : Trace) (n : Nat) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_560_7a"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, (Int.ofNat n - 1) * 1000)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace 6 .violated
  , witness "permit" permitTrace 9 .compliant
  , witness "idle" idleTrace 5 .notApplicable
  , witness "blind" blindTrace 6 (.unknown []) ["rel.occupies"]
  , witness "branch_1" branch_1Trace 10 .compliant
  , witness "branch_2" branch_2Trace 6 .compliant
  , witness "branch_3" branch_3Trace 6 .compliant
  , witness "branch_4" branch_4Trace 6 .compliant ]

end TrafficSpecWitness.NRS_484B_560_7a
