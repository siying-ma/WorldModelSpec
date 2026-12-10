/-
  Witnesses for NRS_484B_267_1b_o1.

  Geometry (every figure the witness's own): a highway (region 10) running east, x from -200 m to
  300 m, y from -3 m to 7.3 m; two lanes of the same direction (east): the left lane 11 (y 3.5 m to
  7 m, ordinal 1 of 2, right neighbour 12) and the right lane 12 (y 0 to 3.5 m, ordinal 2 of 2, left
  neighbour 11); the right road edge 13 (y -0.3 m to 0) and the left road edge 14 (y 7 m to 7.3 m),
  both on the highway; a paved shoulder 15 (y -3 m to -0.3 m, direction east) beyond the right edge.

  Instants k = 0 … 10, one second apart. s (track 1, a motor vehicle, half 2 m × 0.8 m) starts at
  (0, 5.25) in the left lane at 10 m/s. e (track 2, half 2.5 m × 1 m) runs in the left lane behind s
  at 14 m/s until k = 4, then at 10 m/s; it is 28 m behind at k = 0 and 24 m behind at k = 1, so
  their centres meet in 6 s (within the 8 s horizon, at distance 0 < 5 m). e's red flashing
  front lamp is lit from k = 1: the immediate approach rises at k = 1. Where s pulls over it moves
  across at k = 2, 3 and holds its final position from k = 4 (stopping there where it stops),
  three seconds after the rise, well within the 8 s. While s crosses toward the shoulder or stops
  skewed (branch_7, branch_9, branch_10) it heads (3, -1) at k = 2, 3, so no observation of the
  crossing reaches the position through a lane.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_267_1b_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_267_1b_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def highway : Structure := Build.rect 10 .highway (m (-200)) (m (-3)) (m 300) (cm 730)
def laneLeft : Structure :=
  Build.lane 11 [(m (-200), cm 350), (m 300, cm 350), (m 300, m 7), (m (-200), m 7)] Build.east
    none (some 12) (some 1) (some 2)
def laneRight : Structure :=
  Build.lane 12 [(m (-200), m 0), (m 300, m 0), (m 300, cm 350), (m (-200), cm 350)] Build.east
    (some 11) none (some 2) (some 2)
def edgeRight : Structure := { Build.rect 13 .roadEdge (m (-200)) (cm (-30)) (m 300) (m 0) with ways := some [10] }
def edgeLeft : Structure := { Build.rect 14 .roadEdge (m (-200)) (m 7) (m 300) (cm 730) with ways := some [10] }
def shoulder : Structure :=
  { Build.rect 15 .shoulder (m (-200)) (m (-3)) (m 300) (cm (-30)) with
      lane := some { direction := some Build.east }, paved := some true }
def intersection : Structure := Build.rect 16 .intersection (m 32) (m (-3)) (m 48) (cm 730)

def baseStructures : List Structure := [highway, laneLeft, laneRight, edgeRight, edgeLeft, shoulder]

def redFront : WarningLamp := { colour := .red, mode := .flashing, facing := .front }

/-- s's x: 10 m/s throughout, or until k = 4 where it stops. -/
def sX (k : Nat) (stops : Bool) : Q :=
  m (Int.ofNat (if stops then 10 * min k 4 else 10 * k))

/-- s's y: 5.25 m until k = 1, a third and two thirds of the way at k = 2, 3, the target from k = 4. -/
def sY (k : Nat) (target : Q) : Q :=
  let start := cm 525
  let d := Q.sub target start
  if k ≤ 1 then start
  else if k = 2 then Q.add start (Q.mul d (Units.ratio 1 3))
  else if k = 3 then Q.add start (Q.mul d (Units.ratio 2 3))
  else target

/-- e's x: 14 m/s until k = 4, then 10 m/s; `dx` shifts it. -/
def eX (k : Nat) (dx : Int) : Q :=
  m (Int.ofNat (14 * min k 4 + 10 * (k - 4)) - 28 + dx)

structure Setup where
  eClasses : List RoadUserClass := [.emergencyVehicle, .motorVehicle]
  eEmergency : Option EmergencyKind := some .police
  eOfficial : Option OfficialKind := none
  lampOn : Bool := true
  eDx : Int := 0
  eY : Q := cm 525
  target : Q := cm 525
  heading : Vec := Build.east
  crossHeading : Vec := Build.east
  stops : Bool := false
  extra : List Structure := []
  devices : List Device := []

def mkTrace (c : Setup) : Trace :=
  Build.trace 11 0 (Units.seconds 1) fun k t =>
    let s := Build.user 1 [.motorVehicle] (sX k c.stops, sY k c.target)
      (if 4 ≤ k then c.heading else if 2 ≤ k then c.crossHeading else Build.east)
      (if c.stops = true ∧ 4 ≤ k then Q.zero else Units.metresPerSecond 10) (m 2, cm 80, cm 75)
    let e0 := Build.user 2 c.eClasses (eX k c.eDx, c.eY) Build.east
      (if k < 4 then Units.metresPerSecond 14 else Units.metresPerSecond 10) (cm 250, m 1, m 1)
    let e := { e0 with
      emergencyKind := c.eEmergency
      officialKind := c.eOfficial
      sig := { e0.sig with warningLamps := some (if c.lampOn = true ∧ 1 ≤ k then [redFront] else []) } }
    Build.scene t (some 1) [s, e] (baseStructures ++ c.extra) c.devices

/-- `forbid` (violated): Authorized emergency vehicle e (aggregate member) with a red flashing front warning lamp comes up behind s in the same lane; their closest approach falls within p.siren_warning_horizon below p.siren_warning_clearance from t=0. s stays in the left lane of a two-lane one-direction road through p.pull_over_time. -/
def forbidTrace : Trace := mkTrace {}

/-- `permit` (compliant): Same; within p.pull_over_time s moves into the right lane, its reference point within p.pull_over_edge_offset of the right road edge, heading along the lane, overlapping no intersection. -/
def permitTrace : Trace := mkTrace { target := cm 120, stops := true }

/-- `idle` (not_applicable): e approaches as in forbid but shows no lit warning lamp. -/
def idleTrace : Trace := mkTrace { lampOn := false }

/-- `blind` (unknown): As forbid, but e's warning lamps are unobserved (sig.warning_lamp absent): whether the duty arises is unknown. -/
def blindTrace : Trace := mkTrace {}

/-- `branch_1` (not_applicable): As forbid, but a police officer's direction governs s's lane. -/
def branch_1Trace : Trace :=
  mkTrace { devices := [{ Build.device 20 .humanDirection [11] with
                          humanRole := some .policeOfficer, humanIndication := some .proceed }] }

/-- `branch_2` (violated): e is an official vehicle of a regulatory agency (not an emergency vehicle); s stays. -/
def branch_2Trace : Trace :=
  mkTrace { eClasses := [.officialVehicle, .motorVehicle], eEmergency := none,
            eOfficial := some .regulatoryAgency }

/-- `branch_3` (not_applicable): e 76 m further back: no closest approach within the horizon. -/
def branch_3Trace : Trace := mkTrace { eDx := -76 }

/-- `branch_4` (not_applicable): e runs 8 m to the left of s's line: closest approach not below the clearance. -/
def branch_4Trace : Trace := mkTrace { eY := cm 1325 }

/-- `branch_5` (violated): s moves to the centre of the right lane, 1.75 m from the edge. -/
def branch_5Trace : Trace := mkTrace { target := cm 175, stops := true }

/-- `branch_6` (violated): s moves to the left side of the left lane, 1 m from the left edge: not the right-hand edge. -/
def branch_6Trace : Trace := mkTrace { target := m 6 }

/-- `branch_7` (violated): s stops near the right edge in the right lane but skewed, heading (3, -1). -/
def branch_7Trace : Trace :=
  mkTrace { target := cm 140, stops := true, heading := (m 3, m (-1)), crossHeading := (m 3, m (-1)) }

/-- `branch_8` (violated): s stops near the right edge in the right lane, inside an intersection. -/
def branch_8Trace : Trace := mkTrace { target := cm 120, stops := true, extra := [intersection] }

/-- `branch_9` (compliant): s pulls onto the shoulder, 1 m beyond the right edge, heading along it. -/
def branch_9Trace : Trace := mkTrace { target := cm (-130), stops := true, crossHeading := (m 3, m (-1)) }

/-- `branch_10` (violated): s stops on the shoulder, 1.2 m beyond the right edge, skewed, heading (3, -1). -/
def branch_10Trace : Trace :=
  mkTrace { target := cm (-150), stops := true, heading := (m 3, m (-1)), crossHeading := (m 3, m (-1)) }

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_267_1b_o1"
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
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .violated
  , witness "branch_8" branch_8Trace .violated
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .violated ]

end TrafficSpecWitness.NRS_484B_267_1b_o1
