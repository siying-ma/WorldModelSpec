/-
  Witnesses for NRS_484B_450_1a.

  Layout A (an east-west street): lane 10 (x −50…50 m, y −3.5…0, eastbound), sidewalk 11
  (y 0…3), driveway 12 (x −3…3, y 3…10) beyond the sidewalk. No intersection.
  Layout B (a northbound approach): lane 30 (x −3.5…0, y −50…0, northbound, entering intersection
  33), sidewalk 31 beside it (x 0…3, y −50…0), intersection 33 (x −20…20, y 0…20), stop line 34
  (x −3.5…0, y −1…−0.5) recorded as marking the entrance of lane 30.
  The subject (track 1) is a passenger car, half-extents 2.25 × 0.9 × 0.75 m.
  - on the sidewalk only: centre (0, 1.5) heading east, footprint y 0.6…2.4;
  - straddling lane and sidewalk (layout A): centre (0, 0) heading east, footprint y −0.9…0.9;
  - at the stop line (layout B): centre (0, −4) heading north, footprint x −0.9…0.9,
    y −6.25…−1.75 (lane and sidewalk), 0.75 m short of the stop line.
  Against the reading: halt tolerance 0.1 m/s (rest is 0, moving is 2–3 m/s); queue gap 4 m
  (branch_1 gap 1 m, branch_3 gap 7.45 m, branch_4 gaps ≥ 5.85 m); conflict horizon 3 s and
  clearance 2.5 m (branch_4: head-on cyclist reaching the car's centre in 1.8–2.8 s);
  stop-point tolerance 5 m (0.75 m).
  Every figure here is the witness's own and appears nowhere in the rule.

  `requiredBy` ranges over one small member rule written here: a flagger's stop direction
  governing a travel region the road user overlaps requires it to halt.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_450_1a
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_450_1a

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The member rule `requiredBy` ranges over in these witnesses. -/
def flaggerStop : Formula :=
  .existsDevice (.lit "human_direction") "f"
    (.and (.atom "dev_human_direction_role" [.var "f", .lit "flagger"] [])
      (.and (.atom "dev_human_direction_indication" [.var "f", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "rf"
          (.and (.atom "dev_governs" [.var "f", .var "rf"] [])
                (.atom "rel_occupies" [.var "s", .var "rf"] [])))))

def memberAtRest : Formula :=
  .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"]

def flaggerHalt : Rule :=
  { id := "WITNESS_flagger_stop_halt"
    laws := []
    binders := [ { name := "s", cls := .tt } ]
    applicability := .tt
    obligation := .implies flaggerStop memberAtRest
    cases := [ { name := "flagger_stop", kind := .requires .halt, shown := memberAtRest,
                 when := flaggerStop } ] }

def carExt : Q × Q × Q := (cm 225, cm 90, cm 75)
/-- The subject car, its doors observed closed. -/
def car (pos : Vec) (h : Vec) (v : Q) : RoadUser :=
  Build.withSignals (Build.user 1 [.motorVehicle] pos h v carExt) fun g => { g with doorsOpen := some [] }

-- Layout A
def laneA : Structure := Build.lane 10 [(m (-50), cm (-350)), (m 50, cm (-350)), (m 50, m 0), (m (-50), m 0)] Build.east
def sidewalkA : Structure := Build.rect 11 .sidewalk (m (-50)) (m 0) (m 50) (m 3)
def drivewayA : Structure := Build.rect 12 .drivewayOrAlleyEntrance (m (-3)) (m 3) (m 3) (m 10)
def layoutA : List Structure := [laneA, sidewalkA, drivewayA]

-- Layout B
def laneB : Structure :=
  Build.lane 30 [(cm (-350), m (-50)), (m 0, m (-50)), (m 0, m 0), (cm (-350), m 0)] Build.north
    (enters := some 33)
def sidewalkB : Structure := Build.rect 31 .sidewalk (m 0) (m (-50)) (m 3) (m 0)
def intersectionB : Structure := Build.rect 33 .intersection (m (-20)) (m 0) (m 20) (m 20)
def stopLineB : Structure :=
  { Build.rect 34 .stopLine (cm (-350)) (m (-1)) (m 0) (cm (-50)) with
    entranceOf := [30], entranceObserved := true, markedBy := some .pavement }
def layoutB : List Structure := [laneB, sidewalkB, intersectionB, stopLineB]

def onSidewalkCar : RoadUser := car (m 0, cm 150) Build.east Q.zero
def straddleCar : RoadUser := car (m 0, m 0) Build.east Q.zero
def stopLineCar : RoadUser := car (m 0, m (-4)) Build.north Q.zero

/-- `forbid` (violated): s, a passenger car, at rest for 30 s with its footprint overlapping a sidewalk; no other road user, no device, no officer. -/
def forbidTrace : Trace :=
  Build.trace 31 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [onSidewalkCar] layoutA []

/-- `permit` (compliant): s crosses the sidewalk at a driveway at 3 m/s without halting. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [car (m 0, Q.mul (cm 150) (Q.ofInt k)) Build.north (Units.metresPerSecond 3)] layoutA []

/-- `idle` (not_applicable): s at rest in a roadway lane, its footprint overlapping no sidewalk. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car (m 0, cm (-175)) Build.east Q.zero] layoutA []

/-- `blind` (unknown): s's footprint overlaps the sidewalk and its speed is not observed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [onSidewalkCar] layoutA []

/-- `branch_1` (compliant): s at rest on the sidewalk at a driveway crossing while a pedestrian walks across directly in its path ahead 1 m from its front. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ car (m 0, cm 150) Build.north Q.zero
      , Build.user 2 [.pedestrian] (Q.add (cm (-60)) (Q.mul (cm 60) (Q.ofInt k)), cm 505) Build.east
          (Units.micrometresPerSecond 1200000) (cm 30, cm 30, cm 90) ]
      layoutA []

/-- `branch_2` (compliant): s at rest overlapping the sidewalk and a lane governed by a police officer's direction with indication stop. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [straddleCar] layoutA
      [ { Build.device 20 .humanDirection [10] with
          humanRole := some .policeOfficer, humanIndication := some .stop } ]

/-- `branch_3` (violated): s at rest on the sidewalk; a pedestrian stands in its path ahead 7.45 m
    from its front, beyond the queue gap, and nothing approaches. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ onSidewalkCar
      , Build.user 2 [.pedestrian] (m 10, cm 150) Build.west Q.zero (cm 30, cm 30, cm 90) ]
      layoutA []

/-- `branch_4` (compliant): s at rest on the sidewalk; a cyclist rides head-on toward it along the
    sidewalk at 5 m/s, reaching it within 1.8–2.8 s, its body more than 5 m away. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ onSidewalkCar
      , Build.user 2 [.bicycle] (Q.sub (m 14) (Q.mul (cm 250) (Q.ofInt k)), cm 150) Build.west
          (Units.metresPerSecond 5) (cm 90, cm 30, cm 60) ]
      layoutA []

/-- `branch_5` (compliant): s at rest straddling lane and sidewalk, the lane governed by a
    flagger's stop direction: the member rule requires the halt (in compliance with law). -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [straddleCar] layoutA
      [ { Build.device 21 .humanDirection [10] with
          humanRole := some .flagger, humanIndication := some .stop } ]

/-- `branch_6` (compliant): s at rest at the stop line of its approach lane, partly on the
    sidewalk, the lane governed by a stop sign. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [stopLineCar] layoutB [Build.sign 22 .stopSign [30]]

/-- `branch_7` (compliant): the same, the lane governed by a signal head showing circular red. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [stopLineCar] layoutB [Build.signal 23 [30] [.circularRed]]

/-- `branch_8` (compliant): s at rest straddling lane and sidewalk; a railway signal with lights
    flashing (gate up) governs the lane. -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [straddleCar] layoutA
      [ { Build.device 24 .railwaySignalOrGate [10] with
          railLights := some .flashing, gate := some .up } ]

/-- `branch_9` (compliant): the same, the gate down with its lights dark. -/
def branch_9Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [straddleCar] layoutA
      [ { Build.device 25 .railwaySignalOrGate [10] with
          railLights := some .dark, gate := some .down } ]

/-- `purpose_standing_or_parking_halt` (violated): s's footprint overlaps the sidewalk, no other road user, no device: s at rest. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun _k t =>
    Build.scene t (some 1) [car (m 0, cm 150) Build.north Q.zero] layoutA []

/-- `purpose_standing_or_parking_move` (compliant): The same scene; s moves across the sidewalk at 2 m/s. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [car (m 0, Q.add (cm 50) (Q.mul (m 1) (Q.ofInt k))) Build.north (Units.metresPerSecond 2)]
      layoutA []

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
    setMembers := [flaggerHalt] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.speed"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.NRS_484B_450_1a
