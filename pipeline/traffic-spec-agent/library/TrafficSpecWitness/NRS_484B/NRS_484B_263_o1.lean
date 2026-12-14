/-
  Witnesses for NRS_484B_263_o1.

  Geometry (every figure here is the witness's own and appears nowhere in the rule). All traffic
  heads east (+x). Regions, as axis-aligned rectangles over x ∈ [-500, 500]:
    10  controlled-access region, y ∈ [-4, 8] (through lanes and the entrance/exit lane)
    11  through lane (right),     y ∈ [0, 4]
    12  through lane (left),      y ∈ [4, 8]
    13  ramp lane (acceleration lane in forbid/permit/blind/branch_1, exit lane in branch_2),
        y ∈ [-4, 0]; absent in idle.
  Bodies: half-length 2 m, half-width 1 m, half-height 75 cm. Three instants, 1 s apart; occupancy
  derived from the footprints. s (track 1) moves laterally between lanes between instants 0 and 1,
  so its footprint at instant 1 (centre y = 0) overlaps both lane 11 and lane 13: the entry is at
  instant 1.
  forbid: s 20 m/s from lane 13 into lane 11; v (track 2) in lane 11, 20 m behind at 30 m/s, 1 m to
    the side: closest approach 1 m in 2 s (bounds 5 s, 2.5 m).
  permit: as forbid, v 200 m behind: closest approach in 20 s.
  idle: s from lane 12 into lane 11, no ramp lane.
  blind: forbid with st.ramp_lane unobserved.
  branch_1: forbid without v.
  branch_2: s 20 m/s from lane 11 into exit lane 13; v in lane 13, 8 m behind at 26 m/s, 0.5 m to the
    side: closest approach 0.5 m in about 1.33 s.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_263_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_263_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def ext : Q × Q × Q := (m 2, m 1, cm 75)

def car (track : TrackId) (x y : Q) (speed : Q) : RoadUser :=
  Build.user track [.motorVehicle] (x, y) Build.east speed ext

def caRegion : Structure := Build.rect 10 .controlledAccess (m (-500)) (m (-4)) (m 500) (m 8)
def throughRight : Structure := Build.rect 11 .lane (m (-500)) (m 0) (m 500) (m 4)
def throughLeft : Structure := Build.rect 12 .lane (m (-500)) (m 4) (m 500) (m 8)
def rampLane : Structure := Build.rect 13 .rampLane (m (-500)) (m (-4)) (m 500) (m 0)

def withRamp : List Structure := [caRegion, throughRight, throughLeft, rampLane]

/-- s from the ramp lane (y = -2) into the right through lane (y = 2), entry at instant 1 (y = 0). -/
def sMerge (k : Nat) : RoadUser :=
  let y := match k with | 0 => m (-2) | 1 => m 0 | _ => m 2
  car 1 (m (20 * k)) y (Units.metresPerSecond 20)

/-- `forbid` (violated): s on an acceleration (ramp) lane of a controlled-access highway moves into the adjacent through lane at 20 m/s while a vehicle in that lane, 20 m behind at 30 m/s, closes with closest approach 1 m in 2 s. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sMerge k
      , car 2 (m (30 * k - 30)) (m 1) (Units.metresPerSecond 30) ]
      withRamp
      [ ]

/-- `permit` (compliant): Same, but the nearest vehicle in the through lane is 200 m behind: no approach within the critical gap. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sMerge k
      , car 2 (m (30 * k - 210)) (m 1) (Units.metresPerSecond 30) ]
      withRamp
      [ ]

/-- `idle` (not_applicable): s changes between two through lanes of the controlled-access highway; neither is a ramp lane. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    let y := match k with | 0 => m 6 | 1 => m 4 | _ => m 2
    Build.scene t (some 1)
      [ car 1 (m (20 * k)) y (Units.metresPerSecond 20) ]
      [caRegion, throughRight, throughLeft]
      [ ]

/-- `blind` (unknown): As forbid, but whether the lane s leaves is a ramp lane is not observed, so whether s is entering the highway is unknown. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): No other road user is present; s merges from the ramp lane: the duty binds the subject alone and is met. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sMerge k ]
      withRamp
      [ ]

/-- `branch_2` (violated): s moves from the right through lane into the exit lane while a vehicle already in the exit lane, 8 m behind at a closing speed of 6 m/s, has closest approach 0.5 m in 1.3 s. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    let y := match k with | 0 => m 2 | 1 => m 0 | _ => m (-2)
    Build.scene t (some 1)
      [ car 1 (m (20 * k)) y (Units.metresPerSecond 20)
      , car 2 (m (26 * k - 14)) (cm (-50)) (Units.metresPerSecond 26) ]
      withRamp
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_263_o1"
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
  , witness "blind" blindTrace (.unknown []) ["st.ramp_lane"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .violated ]

end TrafficSpecWitness.NRS_484B_263_o1
