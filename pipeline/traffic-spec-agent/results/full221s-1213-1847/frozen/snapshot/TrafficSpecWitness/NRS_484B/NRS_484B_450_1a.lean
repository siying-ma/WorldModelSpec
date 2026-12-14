/-
  Witnesses for NRS_484B_450_1a.

  Two layouts, every figure the witness's own:

  Layout A (a driveway crossing a sidewalk): sidewalk 10 the strip y ∈ [0, 3] m, x ∈ [-50, 50] m;
  driveway entrance 11 south of it (x ∈ [-3, 3], y ∈ [-10, 0]); roadway 12 north of it
  (y ∈ [3, 10]). The subject (track 1, a passenger car, half-extents 2.25 × 0.9 × 0.75 m) heads
  north out of the driveway; at rest at (0, 0.5) its footprint (y ∈ [-1.75, 2.75]) lies across the
  sidewalk and off the roadway.

  Layout B (an approach to an intersection beside a sidewalk): eastbound lane 20 (y ∈ [3, 6.5],
  x ≤ 0) entering intersection 21 (x ∈ [0, 20], y ∈ [0, 20]); sidewalk 10 the strip y ∈ [0, 3],
  x ∈ [-50, 0]. The subject at rest at (-4, 3.5) heading east straddles the sidewalk and the lane
  (footprint x ∈ [-6.25, -1.75], y ∈ [2.6, 4.4]), 1.75 m short of the intersection. A stop line 22
  or a crosswalk 23 recorded as marking lane 20's entrance lies just ahead of it (0.75 m, 0.25 m)
  or set back behind it (5.25 m, more than the 5 m stop-point tolerance).

  The run's reading: halt tolerance 0.1 m/s (at rest 0, moving 2 m/s); standstill gap 4 m (a
  pedestrian 1.95 m ahead, or 8.95 m); conflict horizon 3 s and clearance 2.5 m (a pedestrian
  walking at 1.5 m/s past the car's front, closest centre approach 1 m within 1.7–2.7 s).

  The rule reads `requiredBy .halt`: every witness ranges it over one small member rule, a halt
  required at a flagger's `stop` direction governing a travel region the road user occupies.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_450_1a
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_450_1a

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The set member `requiredBy` ranges over: a halt required at a flagger's `stop` direction. -/
def flaggerStopRule : Rule :=
  { id := "W_flagger_stop"
    laws := []
    binders := [ { name := "x", cls := .tt } ]
    applicability :=
      .existsDevice (.lit "human_direction") "d"
        (.and (.atom "dev_human_direction_role" [.var "d", .lit "flagger"] [])
          (.and (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] [])
            (.existsRegion (.lit "travel_region") "r"
              (.and (.atom "rel_occupies" [.var "x", .var "r"] [])
                    (.atom "dev_governs" [.var "d", .var "r"] [])))))
    obligation := .derived "drv_motion_at_rest" [.var "x"] [.param "p.halt_speed_tolerance"]
    cases :=
      [ { name := "flagger_stop", kind := .requires .halt
          shown := .derived "drv_motion_at_rest" [.var "x"] [.param "p.halt_speed_tolerance"] } ] }

def car (pos : Vec) (heading : Vec) (speed : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] pos heading speed (cm 225, cm 90, cm 75)

def ped (pos : Vec) (heading : Vec) (speed : Q) : RoadUser :=
  Build.user 2 [.pedestrian] pos heading speed (cm 30, cm 30, cm 90)

-- Layout A
def sidewalkA : Structure := Build.rect 10 .sidewalk (m (-50)) (m 0) (m 50) (m 3)
def drivewayA : Structure := Build.rect 11 .drivewayOrAlleyEntrance (m (-3)) (m (-10)) (m 3) (m 0)
def roadwayA : Structure := Build.rect 12 .roadway (m (-50)) (m 3) (m 50) (m 10)
def layoutA : List Structure := [sidewalkA, drivewayA, roadwayA]

def carAtRestA : RoadUser := car (m 0, cm 50) Build.north Q.zero

-- Layout B
def sidewalkB : Structure := Build.rect 10 .sidewalk (m (-50)) (m 0) (m 0) (m 3)
def laneB : Structure :=
  Build.lane 20 [(m (-50), m 3), (m 0, m 3), (m 0, cm 650), (m (-50), cm 650)] Build.east
    (enters := some 21)
def intersectionB : Structure := Build.rect 21 .intersection (m 0) (m 0) (m 20) (m 20)
def stopLineAt (x0 x1 : Q) : Structure :=
  { Build.rect 22 .stopLine x0 (m 3) x1 (cm 650) with
    entranceOf := [20], entranceObserved := true, markedBy := some .pavement }
def crosswalkAt (x0 x1 : Q) : Structure :=
  { Build.rect 23 .crosswalk x0 (m 3) x1 (cm 650) with
    entranceOf := [20], entranceObserved := true, marked := some true }
def layoutB : List Structure := [sidewalkB, laneB, intersectionB]

def carAtRestB : RoadUser := car (m (-4), cm 350) Build.east Q.zero

def humanDirection (role : HumanRole) : Device :=
  { Build.device 30 .humanDirection [20] with
    humanRole := some role, humanIndication := some .stop }

/-- A static scene repeated over three instants, one second apart. -/
def still (users : List RoadUser) (structures : List Structure) (devices : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) users structures devices

/-- `forbid` (violated): s, a passenger car, is at rest with its footprint on a sidewalk; no other road user and no directing device is in the scene. -/
def forbidTrace : Trace := still [carAtRestA] layoutA []

/-- `permit` (compliant): s drives across the sidewalk at a driveway without halting. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (m 0, m (-2 + 2 * (k : Int))) Build.north (Units.metresPerSecond 2) ]
      layoutA
      [ ]

/-- `idle` (not_applicable): s is at rest on the roadway, its footprint off every sidewalk. -/
def idleTrace : Trace := still [car (m 0, m 7) Build.east Q.zero] layoutA []

/-- `blind` (unknown): s's footprint is on a sidewalk while its speed is not observed. -/
def blindTrace : Trace := still [carAtRestA] layoutA []

/-- `branch_1` (not_applicable): s, leaving a driveway, is at rest across the sidewalk with a pedestrian in its path ahead within the standstill gap (halt to avoid conflict). -/
def branch_1Trace : Trace := still [carAtRestA, ped (m 0, m 5) Build.west Q.zero] layoutA []

/-- `branch_2` (not_applicable): s at rest across the sidewalk while a pedestrian walks along the
    sidewalk toward the car's front, not in its path ahead, its centre approaching s's within the
    conflict clearance inside the horizon (halt to avoid conflict, approaching limb). -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ carAtRestA
      , ped (cm (400 - 75 * (k : Int)), cm 150) Build.west (Units.micrometresPerSecond 1500000) ]
      layoutA
      [ ]

/-- `branch_3` (violated): s at rest across the sidewalk, a pedestrian standing in its path ahead
    but far beyond the standstill gap: no conflict excuses the halt. -/
def branch_3Trace : Trace := still [carAtRestA, ped (m 0, m 12) Build.west Q.zero] layoutA []

/-- `branch_4` (not_applicable): s at rest straddling the sidewalk and a lane a flagger directs
    with `stop`: the member rule requires the halt (in compliance with law). -/
def branch_4Trace : Trace := still [carAtRestB] layoutB [humanDirection .flagger]

/-- `branch_5` (not_applicable): s at rest straddling the sidewalk and a lane a police officer
    directs with `stop` (directions of a police officer). -/
def branch_5Trace : Trace := still [carAtRestB] layoutB [humanDirection .policeOfficer]

/-- `branch_6` (not_applicable): s at rest straddling the sidewalk and a stop-sign approach lane,
    0.75 m short of the stop line marking it (halt in compliance with the stop sign). -/
def branch_6Trace : Trace :=
  still [carAtRestB] (layoutB ++ [stopLineAt (m (-1)) (cm (-70))]) [Build.sign 32 .stopSign [20]]

/-- `branch_7` (not_applicable): s at rest straddling the sidewalk and an approach lane whose head
    shows circular red, 0.25 m short of the crosswalk marking it (halt in compliance with the signal). -/
def branch_7Trace : Trace :=
  still [carAtRestB] (layoutB ++ [crosswalkAt (cm (-150)) (m 0)]) [Build.signal 31 [20] [.circularRed]]

/-- `branch_8` (not_applicable): s at rest straddling the sidewalk and a stop-sign approach lane
    with no stop line or crosswalk recorded, 1.75 m short of the intersection. -/
def branch_8Trace : Trace := still [carAtRestB] layoutB [Build.sign 32 .stopSign [20]]

/-- `branch_9` (violated): as `branch_8`, but a stop line set back 5.25 m behind s marks the lane:
    s is at rest past it, not at the halting place, so the stop sign excuses nothing. -/
def branch_9Trace : Trace :=
  still [carAtRestB] (layoutB ++ [stopLineAt (cm (-1180)) (cm (-1150))]) [Build.sign 32 .stopSign [20]]

/-- `branch_10` (violated): a red head governs the lane, a crosswalk set back 5.25 m behind s marks
    it: s is at rest past it, not at the halting place, so the signal excuses nothing. -/
def branch_10Trace : Trace :=
  still [carAtRestB] (layoutB ++ [crosswalkAt (m (-14)) (cm (-1150))]) [Build.signal 31 [20] [.circularRed]]

-- Layout C: roadway segment 24 (y ∈ [3, 10], x ≤ 0) recorded as an approach to intersection 21;
-- on it lane 25 (y ∈ [3, 6.5]) entering 21 and lane 26 (y ∈ [6.5, 10]) entering intersection 27
-- (x ∈ [-70, -50]); sidewalk 28 north of it (y ∈ [10, 13]). The subject at rest at (-4, 10.5)
-- straddles the sidewalk and lane 26 (footprint y ∈ [9.6, 11.4]), 1.75 m short of 21.
def roadwayC : Structure :=
  { Build.rect 24 .roadway (m (-50)) (m 3) (m 0) (m 10) with
    lane := some { direction := some Build.east, entersIntersection := some 21 } }
def laneC1 : Structure :=
  Build.lane 25 [(m (-50), m 3), (m 0, m 3), (m 0, cm 650), (m (-50), cm 650)] Build.east
    (enters := some 21)
def laneC2 : Structure :=
  Build.lane 26 [(m (-50), cm 650), (m 0, cm 650), (m 0, m 10), (m (-50), m 10)] Build.west
    (enters := some 27)
def intersectionC2 : Structure := Build.rect 27 .intersection (m (-70)) (m 0) (m (-50)) (m 20)
def sidewalkC : Structure := Build.rect 28 .sidewalk (m (-50)) (m 10) (m 0) (m 13)

/-- `branch_11` (not_applicable): s at rest straddling the sidewalk and a lane that enters another
    intersection, on a roadway segment recorded as the stop-sign-governed approach to intersection
    21, no lane it occupies entering 21: the roadway is its approach carrier and s halts 1.75 m short
    of 21 (halt in compliance with the stop sign, through the lane-first guard). -/
def branch_11Trace : Trace :=
  still [car (m (-4), cm 1050) Build.east Q.zero]
    [roadwayC, laneC1, laneC2, intersectionB, intersectionC2, sidewalkC]
    [Build.sign 32 .stopSign [24]]

/-- `purpose_standing_or_parking_halt` (violated): The forbid scene: s at rest on the sidewalk, no exception holding. -/
def purpose_standing_or_parking_haltTrace : Trace := forbidTrace

/-- `purpose_standing_or_parking_move` (compliant): The same situation with s moving across the sidewalk. -/
def purpose_standing_or_parking_moveTrace : Trace := permitTrace

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_450_1a"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [flaggerStopRule] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.speed"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .notApplicable
  , witness "branch_7" branch_7Trace .notApplicable
  , witness "branch_8" branch_8Trace .notApplicable
  , witness "branch_9" branch_9Trace .violated
  , witness "branch_10" branch_10Trace .violated
  , witness "branch_11" branch_11Trace .notApplicable
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.NRS_484B_450_1a
