/-
  Witnesses for LVMC_11_52_130_A6.

  Geometry (world frame, +x east, +y north; every figure is the witness's own):
  - lane 10: an eastbound lane, x ∈ [-50, 6], y ∈ [0, 4];
  - sidewalk 20: x ∈ [-50, 6], y ∈ [4, 7], between the lane and the property line (y = 7);
  - the subject (track 1) is a motor vehicle of half-extents 2.5 × 1 × 0.75 m. Parked at (0, 3.5)
    heading east its body spans y ∈ [2.5, 4.5]: two wheels on the sidewalk, the others in the lane.
    At (0, 2) it lies in the lane alone (y ∈ [1, 3]).
  - Halted bodies have speed 0 (the run's halt tolerance is 0.1 m/s); moving ones 3 m/s.
  - Branches place a pedestrian 0.2 m ahead of the subject's front (standstill gap 4 m), a stop
    line or crosswalk 2.5 m ahead of its front, or an intersection 3.5 m ahead of it (stop-point
    tolerance 5 m); far marks lie 23 m away and more.
  Each trace has three scenes, one second apart. The rule looks back at nothing.

  The rule reads `requiredBy .halt`: every witness names one small member rule — a vehicle
  occupying a driveway entrance must halt (the halt before driving onto the sidewalk) — whose case
  holds only in `branch_3`, the one scene with a driveway entrance.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_130_A6
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_130_A6

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The member rule the rule-set operator ranges over in these witnesses: a vehicle in a driveway
    entrance is required to halt (before driving onto the sidewalk). -/
def haltMember : Rule :=
  { id := "WITNESS_DRIVEWAY_HALT"
    laws := []
    binders := [ { name := "s", cls := .tt } ]
    applicability :=
      .existsRegion (.lit "driveway_or_alley_entrance") "e" (.atom "rel_occupies" [.var "s", .var "e"] [])
    obligation := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"]
    cases :=
      [ { name := "halt", kind := .requires .halt
          shown := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"] } ] }

/-- The subject: a motor vehicle, doors closed. -/
def subj (pos : Vec) (h : Vec) (speed : Q) : RoadUser :=
  Build.withSignals (Build.user 1 [.motorVehicle] pos h speed (cm 250, m 1, cm 75))
    (fun g => { g with doorsOpen := some [] })

def laneL : Structure := Build.lane 10 [(m (-50), m 0), (m 6, m 0), (m 6, m 4), (m (-50), m 4)] Build.east
def sidewalk : Structure := Build.rect 20 .sidewalk (m (-50)) (m 4) (m 6) (m 7)

/-- The subject parked across the lane edge, two wheels on the sidewalk. -/
def parked : RoadUser := subj (m 0, cm 350) Build.east Q.zero

/-- `forbid` (violated): The subject, a vehicle, is at rest with two wheels on the sidewalk (its footprint overlaps a sidewalk region); no other road user, device or officer is in the scene: violated on the subject alone. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [parked] [laneL, sidewalk] []

/-- `permit` (compliant): The subject crosses the sidewalk area at a driveway at a speed well above the halt tolerance, its footprint overlapping the sidewalk. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [subj (m 0, Q.add (cm 600) (m (-(k : Int)))) Build.south (Units.metresPerSecond 1)]
      [laneL, sidewalk] []

/-- `idle` (not_applicable): The subject is at rest in the curb lane, its footprint overlapping no sidewalk. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [subj (m 0, m 2) Build.east Q.zero] [laneL, sidewalk] []

/-- `blind` (unknown): The subject is at rest at the edge of the roadway, but the source does not observe its occupancy of regions. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [parked] [laneL, sidewalk] []

/-- The highway, the whole public way: lane and sidewalk. -/
def highway : Structure := Build.rect 5 .highway (m (-50)) (m 0) (m 6) (m 7)

/-- `branch_1` (not_applicable): The subject, emerging from a driveway, is at rest across the sidewalk while a pedestrian walks on the sidewalk directly in its path ahead within the standstill gap. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subj (m 0, cm 750) Build.south Q.zero
      , Build.user 2 [.pedestrian] (m ((k : Int) - 1), cm 450) Build.east (Units.metresPerSecond 1) (cm 30, cm 30, cm 90) ]
      [highway, laneL, sidewalk] []

/-- `branch_2` (not_applicable): The subject is at rest overlapping the sidewalk; a police officer governing the travel region it occupies directs stop. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [parked] [laneL, sidewalk]
      [ { Build.device 50 .humanDirection [10] with
            humanRole := some .policeOfficer, humanIndication := some .stop } ]

/-- `branch_3` (not_applicable): the subject, at rest in a driveway entrance across the sidewalk, is
    required by another rule to halt there (in compliance with law). -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [subj (m 0, cm 750) Build.south Q.zero]
      [laneL, sidewalk, Build.rect 30 .drivewayOrAlleyEntrance (m (-3)) (m 7) (m 3) (m 12)] []

/-- A stop line 2.5 m ahead of the parked subject's front, marking lane 10's entrance. -/
def stopLineL : Structure :=
  { Build.rect 40 .stopLine (m 5) (m 0) (cm 550) (m 4) with entranceOf := [10], entranceObserved := true }

/-- `branch_4` (not_applicable): the subject, two wheels on the sidewalk, is halted 2.5 m before a
    stop line marking the entrance of the lane it occupies, which a stop sign governs. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [parked] [laneL, sidewalk, stopLineL] [Build.sign 51 .stopSign [10]]

/-- `branch_5` (not_applicable): the subject, two wheels on the sidewalk, is halted 2.5 m before a
    crosswalk marking its lane's entrance, the signal governing its lane showing circular red. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [parked]
      [ laneL, sidewalk
      , { Build.rect 41 .crosswalk (m 5) (m 0) (m 8) (m 4) with entranceOf := [10], entranceObserved := true } ]
      [Build.signal 52 [10] [.circularRed]]

/-- The lane entering intersection 60; the intersection; the far lane 11 entering it from the east,
    with its own stop line and crosswalk. -/
def laneLEnters : Structure :=
  Build.lane 10 [(m (-50), m 0), (m 6, m 0), (m 6, m 4), (m (-50), m 4)] Build.east (enters := some 60)
def intersection : Structure := Build.rect 60 .intersection (m 6) (m (-4)) (m 26) (m 4)
def laneFar : Structure :=
  Build.lane 11 [(m 26, m (-4)), (m 80, m (-4)), (m 80, m 0), (m 26, m 0)] Build.west (enters := some 60)
def stopLineFar : Structure :=
  { Build.rect 42 .stopLine (m 30) (m (-4)) (m 31) (m 0) with entranceOf := [11], entranceObserved := true }
def crosswalkFar : Structure :=
  { Build.rect 43 .crosswalk (m 26) (m (-4)) (m 29) (m 0) with entranceOf := [11], entranceObserved := true }

/-- `branch_6` (not_applicable): the subject, two wheels on the sidewalk, is halted 3.5 m before the
    intersection its lane enters, the lane governed by a stop sign and marked by no stop line or
    crosswalk (those in the scene mark the far lane). -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [parked]
      [laneLEnters, sidewalk, intersection, laneFar, stopLineFar, crosswalkFar]
      [Build.sign 53 .stopSign [10]]

/-- The railway crossing ahead of the subject, which it does not occupy. -/
def crossing : Structure := Build.rect 70 .railwayCrossing (m 10) (m 0) (m 14) (m 4)

/-- `branch_7` (not_applicable): the subject, two wheels on the sidewalk, is halted before a railway
    crossing whose signal, governing its lane, flashes (gate up). -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [parked] [laneL, sidewalk, crossing]
      [ { Build.device 54 .railwaySignalOrGate [10] with railLights := some .flashing, gate := some .up } ]

/-- `branch_8` (not_applicable): as branch_7, the lights dark but the gate down. -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [parked] [laneL, sidewalk, crossing]
      [ { Build.device 54 .railwaySignalOrGate [10] with railLights := some .dark, gate := some .down } ]

/-- `purpose_standing_or_parking_halt` (violated): The situation of the forbid scenario: the subject is at rest with its doors closed at the place the rule names, no other road user, device or officer in the scene and no exception holding. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [parked] [laneL, sidewalk] []

/-- `purpose_standing_or_parking_move` (compliant): The same scene and place as purpose_standing_or_parking_halt, but the subject moves through the place at a speed well above the halt tolerance: it neither stands nor parks there. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [subj (m (3 * (k : Int) - 3), cm 350) Build.east (Units.metresPerSecond 3)]
      [laneL, sidewalk] []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_52_130_A6"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [haltMember] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .notApplicable
  , witness "branch_7" branch_7Trace .notApplicable
  , witness "branch_8" branch_8Trace .notApplicable
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.LVMC_11_52_130_A6
