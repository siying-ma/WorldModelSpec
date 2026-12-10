/-
  Witnesses for NRS_484B_267_2b.

  Geometry (the witness's own figures, none in the rule): one eastbound lane (region 10), the
  rectangle x ∈ [-50, 300] m, y ∈ [-2, 2] m. Every body rides the lane's centre line y = 0.
  Track 1 is s, a passenger car (half extents 2.25 × 0.9 × 0.75 m); track 2 is the other vehicle
  (half extents 3 × 1 × 1 m). Three scenes at t = 0, 1, 2 s.

  - forbid: ambulance at x = 25 + 5k m, 5 m/s east, flashing red front lamp; s at x = 15k m,
    15 m/s. Closing at 10 m/s from 25 m: closest approach (centre distance 0) at 2.5, 1.5, 0.5 s —
    inside the 3 s conflict horizon, 0 m below the 2.5 m conflict clearance: violated.
  - permit: ambulance at x = 12 + 5k m, 5 m/s; s at x = 7k m, 7 m/s. Closing at 2 m/s from 12 m:
    closest approach at 6, 5, 4 s — inside the 8 s siren-warning horizon (0 m < 5 m: applicable),
    beyond the 3 s conflict horizon (no conflict): compliant.
  - idle: as forbid, every warning lamp off (an empty lamp list): not applicable.
  - blind: as forbid, sig.warning_lamp masked: unknown.
  - branch_1: as forbid, a police officer (device 20) governing lane 10 directs `proceed`.
  - branch_2: as forbid, the other vehicle an official vehicle of a regulatory agency, not an
    emergency vehicle: violated (the official-vehicle limb of t2).
  - branch_3: the ambulance stands at x = 30 m (speed 0), visible from s, its driver giving a
    stop_or_slow hand signal, turn indicator off; s at 15 m/s from x = 0: closest approach at 2, 1,
    0 s: violated (preparing to move by hand signal, d3).
  - branch_4: as branch_3, no hand signal, turn indicator left: violated (d1's indicator).
  - branch_5: s stands at x = 0 (speed 0); the ambulance at x = 10 − 5k m comes west at 5 m/s
    toward it: closest approach at 2, 1, 0 s; s does not proceed: compliant (b0).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_267_2b
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_267_2b

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def laneR : Structure := Build.rect 10 .lane (m (-50)) (m (-2)) (m 300) (m 2)

def redFront : WarningLamp := { colour := .red, mode := .flashing, facing := .front }

/-- s, a passenger car on the lane centre line, heading east. -/
def car (x : Int) (v : Int) : RoadUser :=
  Build.user 1 [.motorVehicle] (m x, Q.zero) Build.east (Units.metresPerSecond v) (cm 225, cm 90, cm 75)

/-- An ambulance on the lane centre line. -/
def ambulance (x : Int) (h : Vec) (v : Int) (lamps : Option (List WarningLamp))
    (hand : HandSignal := .noSignal) (ind : TurnIndicatorState := .off) : RoadUser :=
  Build.withSignals
    { Build.user 2 [.motorVehicle, .emergencyVehicle] (m x, Q.zero) h (Units.metresPerSecond v)
        (m 3, m 1, m 1) with emergencyKind := some .ambulance }
    (fun g => { g with warningLamps := lamps, handSignal := some hand, turnIndicator := some ind })

/-- An official vehicle of a regulatory agency (no emergency vehicle). -/
def regulatory (x : Int) (v : Int) : RoadUser :=
  Build.withSignals
    { Build.user 2 [.motorVehicle, .officialVehicle] (m x, Q.zero) Build.east (Units.metresPerSecond v)
        (m 3, m 1, m 1) with officialKind := some .regulatoryAgency }
    (fun g => { g with warningLamps := some [redFront], handSignal := some .noSignal,
                       turnIndicator := some .off })

def officer : Device :=
  { Build.device 20 .humanDirection [10] (some (m 60, m 3)) with
      humanRole := some .policeOfficer, humanIndication := some .proceed }

def visibleRel : List MeasuredRelation :=
  [Build.relation 1 2 (fun r => { r with visible := some true })]

/-- `forbid` (violated): An ambulance carrying the authorized emergency vehicle aggregate moves ahead of s in s's lane with a lit flashing red front lamp; s, a passenger car, closes on it fast, so that within the conflict horizon its closest approach falls below the conflict clearance; no officer directs s. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (15 * (k : Int)) 15, ambulance (25 + 5 * (k : Int)) Build.east 5 (some [redFront]) ]
      [ laneR ]
      [ ]

/-- `permit` (compliant): Same scene; s slows as it approaches, so its closest approach to the ambulance within the siren-warning horizon is below the siren-warning clearance but within the conflict horizon stays above the conflict clearance. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (7 * (k : Int)) 7, ambulance (12 + 5 * (k : Int)) Build.east 5 (some [redFront]) ]
      [ laneR ]
      [ ]

/-- `idle` (not_applicable): The ambulance moves ahead of s with every warning lamp off; s closes on it. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (15 * (k : Int)) 15, ambulance (25 + 5 * (k : Int)) Build.east 5 (some []) ]
      [ laneR ]
      [ ]

/-- `blind` (unknown): As in forbid, but the ambulance's warning lamps are not observed by the source. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (15 * (k : Int)) 15, ambulance (25 + 5 * (k : Int)) Build.east 5 (some [redFront]) ]
      [ laneR ]
      [ ]

/-- `branch_1` (not_applicable): As in forbid, but a police officer governing s's lane directs s to proceed. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (15 * (k : Int)) 15, ambulance (25 + 5 * (k : Int)) Build.east 5 (some [redFront]) ]
      [ laneR ]
      [ officer ]

/-- `branch_2` (violated): as forbid, the vehicle ahead an official vehicle of a regulatory agency. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (15 * (k : Int)) 15, regulatory (25 + 5 * (k : Int)) 5 ]
      [ laneR ]
      [ ]

/-- `branch_3` (violated): the ambulance stands, visible from s, its driver giving a hand signal. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.withRelations
      (Build.scene t (some 1)
        [ car (15 * (k : Int)) 15, ambulance 30 Build.east 0 (some [redFront]) .stopOrSlow .off ]
        [ laneR ]
        [ ])
      visibleRel

/-- `branch_4` (violated): the ambulance stands, visible from s, its left turn indicator on. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.withRelations
      (Build.scene t (some 1)
        [ car (15 * (k : Int)) 15, ambulance 30 Build.east 0 (some [redFront]) .noSignal .left ]
        [ laneR ]
        [ ])
      visibleRel

/-- `branch_5` (compliant): s stands; the ambulance comes toward it; s does not proceed. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 0 0, ambulance (10 - 5 * (k : Int)) Build.west 5 (some [redFront]) ]
      [ laneR ]
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_267_2b"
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
  , witness "blind" blindTrace (.unknown []) ["sig.warning_lamp"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .compliant ]

end TrafficSpecWitness.NRS_484B_267_2b
