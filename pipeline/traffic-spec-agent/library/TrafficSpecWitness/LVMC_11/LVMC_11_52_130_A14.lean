/-
  Witnesses for LVMC_11_52_130_A14.

  Geometry (world frame, +x east, +y north; figures are the witnesses' own):
  - roadway 10: x 0–60, y 0–10; travel lane 11: x 0–60, y 0–8; bicycle lane 12 (on the roadway):
    x 0–60, y 8–10. A separate bicycle path 13: x 0–60, y 20–23 (branch_1 only).
  - s (track 1) is a passenger car, half-extents 2.25 × 0.90 × 0.75 m. Halted on the bicycle lane it
    stands at (55, 9) facing east: footprint x 52.75–57.25, y 8.1–9.9, so it overlaps the bicycle lane
    and the roadway and not the travel lane; its front is 2.75 m from x = 60 (well inside
    p.stop_point_tolerance = 5 m).
  - Marks at the east end (only in the scenes that need them): stop line 14 x 59.5–60 on the bicycle
    lane (2.25 m away), crosswalk 15 x 60–63 (2.75 m), railway crossing 16 x 60–64 (2.75 m),
    intersection 20 x 60–80 (2.75 m).
  - Conflict: a car (track 2) at (61, 9) facing east, its rear 1.5 m from s's front (gap below
    p.queue_standstill_gap = 4 m), directly ahead.
  - Three observations one second apart. Moving bodies travel 5–10 m/s, far above
    p.halt_speed_tolerance = 0.1 m/s.
  - The library of a `requiredBy` is one small member rule: a road user halts for an emergency
    vehicle sounding its siren (a case requiring a halt), which holds only in branch_4.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_130_A14
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_130_A14

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The member rule the `requiredBy` of s5 ranges over in these witnesses: a road user halts while
    another, an emergency vehicle, sounds its siren. -/
def memberYield : Rule :=
  { id := "W_HALT_FOR_EMERGENCY"
    laws := []
    binders := [ { name := "x", cls := .tt } ]
    applicability :=
      .existsUser "e"
        (.and (.not (.same (.var "x") (.var "e")))
          (.and (.atom "ru_emergency_vehicle" [.var "e"] [])
            (.atom "sig_siren" [.var "e"] [])))
    obligation := .tt
    cases :=
      [ { name := "halt_for_emergency"
          kind := .requires .halt
          shown := .derived "drv_motion_at_rest" [.var "x"] [.param "p.halt_speed_tolerance"] } ] }

-- Structures
def roadway : Structure := Build.rect 10 .roadway (m 0) (m 0) (m 60) (m 10)
def travelLane : Structure := Build.rect 11 .lane (m 0) (m 0) (m 60) (m 8)
def bikeLane : Structure := Build.rect 12 .bicycleLaneOrPath (m 0) (m 8) (m 60) (m 10)
def bikePath : Structure := Build.rect 13 .bicycleLaneOrPath (m 0) (m 20) (m 60) (m 23)
def stopLine : Structure :=
  { Build.rect 14 .stopLine (cm 5950) (m 8) (m 60) (m 10) with
    entranceOf := [12], entranceObserved := true }
def crosswalk : Structure :=
  { Build.rect 15 .crosswalk (m 60) (m 0) (m 63) (m 10) with
    entranceOf := [12], entranceObserved := true }
def railCrossing : Structure := Build.rect 16 .railwayCrossing (m 60) (m 0) (m 64) (m 10)
def driveway : Structure := Build.rect 17 .drivewayOrAlleyEntrance (m 25) (m 10) (m 35) (m 20)
def intersection : Structure := Build.rect 20 .intersection (m 60) (m 0) (m 80) (m 10)
/-- The bicycle lane recorded as the directed approach to intersection 20. -/
def bikeLaneApproach : Structure := { bikeLane with lane := some { entersIntersection := some 20 } }

def base : List Structure := [roadway, travelLane, bikeLane]

-- Road users
def car (track : TrackId) (pos : Vec) (heading : Vec) (speed : Q) : RoadUser :=
  Build.withSignals (Build.user track [.motorVehicle] pos heading speed (cm 225, cm 90, cm 75))
    fun g => { g with doorsOpen := some [] }

/-- s halted on the bicycle lane, doors closed. -/
def sHalted : RoadUser := car 1 (m 55, m 9) Build.east Q.zero

/-- A scene repeated over three observations one second apart. -/
def still (users : List RoadUser) (structs : List Structure) (devs : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => Build.scene t (some 1) users structs devs

/-- `forbid` (violated): s, a vehicle, at rest with its footprint on a bicycle lane that is part of the roadway (it overlaps both regions); no other road user in the scene; no device or officer governs the lane; no rule requires it to halt: violated -/
def forbidTrace : Trace := still [sHalted] base []

/-- `permit` (compliant): s crosses the bicycle lane to reach a driveway at a speed well above p.halt_speed_tolerance: compliant -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 1 (m 30, m (6 + 5 * (k : Int))) Build.north (Units.metresPerSecond 5) ]
      (base ++ [driveway])
      []

/-- `idle` (not_applicable): s at rest on a travel lane, overlapping no bicycle lane or path, alone: not_applicable -/
def idleTrace : Trace := still [car 1 (m 55, m 4) Build.east Q.zero] base []

/-- `blind` (unknown): s at rest beside a bicycle lane, but the source does not record which regions its footprint overlaps: unknown -/
def blindTrace : Trace := still [car 1 (m 55, m 8) Build.east Q.zero] base []

/-- `branch_1` (not_applicable): s at rest on a separate bicycle path away from the roadway, its footprint overlapping no roadway region: not_applicable -/
def branch_1Trace : Trace := still [car 1 (m 55, cm 2150) Build.east Q.zero] (base ++ [bikePath]) []

/-- `purpose_standing_or_parking_halt` (violated): s at rest with doors closed on a bicycle lane of the roadway, alone: violated -/
def purpose_standing_or_parking_haltTrace : Trace := still [sHalted] base []

/-- `purpose_standing_or_parking_move` (compliant): the same scene, s moving along the bicycle lane at a speed well above p.halt_speed_tolerance: compliant -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 1 (m (20 + 10 * (k : Int)), m 9) Build.east (Units.metresPerSecond 10) ]
      base
      []

/-- `branch_2` (violated): s at rest on the bicycle lane with its curb door open (stopped, not
    standing): violated. -/
def branch_2Trace : Trace :=
  still [Build.withSignals sHalted fun g => { g with doorsOpen := some [.curb] }] base []

/-- `branch_3` (not_applicable): s halted 1.5 m behind a car directly in its path ahead: the halt
    avoids conflict with other traffic. -/
def branch_3Trace : Trace := still [sHalted, car 2 (m 61, m 9) Build.east Q.zero] base []

/-- `branch_4` (not_applicable): an emergency vehicle sounding its siren passes behind in the travel
    lane; the member rule requires s to halt (in compliance with law). -/
def branch_4Trace : Trace :=
  let ev : RoadUser :=
    Build.withSignals
      (Build.user 2 [.emergencyVehicle, .motorVehicle] (m 30, m 4) Build.east
        (Units.metresPerSecond 10) (cm 250, cm 100, cm 120))
      fun g => { g with siren := some true }
  still [sHalted, ev] base []

/-- `branch_5` (not_applicable): a police officer directing stop governs the bicycle lane s is on. -/
def branch_5Trace : Trace :=
  still [sHalted] base
    [ { Build.device 30 .humanDirection [12] with
        humanRole := some .policeOfficer, humanIndication := some .stop } ]

/-- `branch_6` (not_applicable): a stop sign governs the bicycle lane; s halted 2.25 m before the
    stop line marking the lane's entrance. -/
def branch_6Trace : Trace := still [sHalted] (base ++ [stopLine]) [Build.sign 31 .stopSign [12]]

/-- `branch_7` (not_applicable): a traffic signal showing circular red governs the bicycle lane; s
    halted 2.75 m before the crosswalk marking the lane's entrance. -/
def branch_7Trace : Trace :=
  still [sHalted] (base ++ [crosswalk]) [Build.signal 32 [12] [.circularRed]]

/-- `branch_8` (not_applicable): a stop sign governs the bicycle lane, recorded as the approach to
    intersection 20; s halted 2.75 m before the intersection, no line or crosswalk. -/
def branch_8Trace : Trace :=
  still [sHalted] [roadway, travelLane, bikeLaneApproach, intersection] [Build.sign 31 .stopSign [12]]

/-- `branch_9` (not_applicable): a railway signal governing the bicycle lane flashes (gate up); s
    halted 2.75 m before the railway crossing. -/
def branch_9Trace : Trace :=
  still [sHalted] (base ++ [railCrossing])
    [ { Build.device 33 .railwaySignalOrGate [12] with railLights := some .flashing, gate := some .up } ]

/-- `branch_10` (not_applicable): a railway gate governing the bicycle lane is down (lights dark); s
    halted 2.75 m before the railway crossing. -/
def branch_10Trace : Trace :=
  still [sHalted] (base ++ [railCrossing])
    [ { Build.device 33 .railwaySignalOrGate [12] with railLights := some .dark, gate := some .down } ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_52_130_A14"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [memberYield] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .notApplicable
  , witness "branch_7" branch_7Trace .notApplicable
  , witness "branch_8" branch_8Trace .notApplicable
  , witness "branch_9" branch_9Trace .notApplicable
  , witness "branch_10" branch_10Trace .notApplicable ]

end TrafficSpecWitness.LVMC_11_52_130_A14
