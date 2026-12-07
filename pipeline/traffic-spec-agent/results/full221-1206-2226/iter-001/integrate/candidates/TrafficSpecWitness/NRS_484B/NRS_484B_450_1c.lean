/-
  Witnesses for NRS_484B_450_1c.

  Geometry (every figure here is the witness's own and appears nowhere in the rule):
  - the intersection X (region 1): the square (-10,-10)–(10,10);
  - a mid-block lane L (region 4), x 0..4, y -60..-20, direction north, entering no intersection;
  - for the device branches: an approach lane C (region 3), x 0..4, y 10..15, direction north,
    entering a second intersection X2 (region 2), the square (-10,15)–(10,35); a pavement stop line
    S (region 5), x 0..4, y 14.5..15, recorded as marking C's entrance.
  - s (track 1) is a passenger car, half-extents 2.5 m × 1 m × 0.75 m, heading north. At rest it
    stands at (2,0) inside X, or at (2,9) where its body spans X and C, its front 3 m short of S.
  - Scenes are one second apart.
  The rule-set operator `requiredBy` ranges over one small member rule (`member`): a vehicle must
  halt while a traffic signal governing a travel region its footprint overlaps shows circular_red.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_450_1c
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_450_1c

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The library `requiredBy` reads in these witnesses: a halt required at a steady red signal. -/
def member : Rule :=
  { id := "member_halt_at_red"
    laws := []
    binders := [ { name := "s", cls := .atom "ru_aggregate" [.var "s", .lit "DEF-NRS-484A-320::vehicle"] [] } ]
    applicability :=
      .existsDevice (.lit "traffic_signal") "d"
        (.and (.atom "dev_traffic_signal_shows" [.var "d", .lit "circular_red"] [])
          (.existsRegion (.lit "travel_region") "r"
            (.and (.atom "dev_governs" [.var "d", .var "r"] [])
                  (.atom "rel_occupies" [.var "s", .var "r"] []))))
    obligation := .tt
    cases :=
      [ { name := "halt_at_red", kind := .requires .halt
          shown := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"] } ] }

def carExt : Q × Q × Q := (cm 250, m 1, cm 75)

/-- s at a position, heading north, at a speed, its doors observed closed. -/
def car (pos : Vec) (speed : Q) : RoadUser :=
  Build.withSignals (Build.user 1 [.motorVehicle] pos Build.north speed carExt)
    fun g => { g with doorsOpen := some [] }

def xRegion : Structure := Build.rect 1 .intersection (m (-10)) (m (-10)) (m 10) (m 10)
def x2Region : Structure := Build.rect 2 .intersection (m (-10)) (m 15) (m 10) (m 35)
def cLane : Structure :=
  Build.lane 3 [(m 0, m 10), (m 4, m 10), (m 4, m 15), (m 0, m 15)] Build.north (enters := some 2)
def stopLine : Structure :=
  { Build.rect 5 .stopLine (m 0) (cm 1450) (m 4) (m 15) with
      entranceOf := [3], entranceObserved := true, markedBy := some .pavement }
def midLane : Structure :=
  Build.lane 4 [(m 0, m (-60)), (m 4, m (-60)), (m 4, m (-20)), (m 0, m (-20))] Build.north
    (entersNone := true)

/-- The plain scene: s and other users at the intersection X, with devices. -/
def atX (t : Timestamp) (users : List RoadUser) (devices : List Device) : Scene :=
  Build.scene t (some 1) users [xRegion] devices

/-- The approach scene: s at rest across X and C, short of the stop line of C into X2. -/
def atApproach (t : Timestamp) (devices : List Device) : Scene :=
  Build.scene t (some 1) [car (m 2, m 9) Q.zero] [xRegion, x2Region, cLane, stopLine] devices

/-- `forbid` (violated): s, a passenger car, at rest for 20 s with its footprint overlapping an intersection; no other road user, no device, no officer. -/
def forbidTrace : Trace :=
  Build.trace 21 0 (Units.seconds 1) fun _k t => atX t [car (m 2, m 0) Q.zero] []

/-- `permit` (compliant): s drives through the intersection at 8 m/s without halting. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    atX t [car (m 2, m (-8 + 8 * (k : Int))) (Units.metresPerSecond 8)] []

/-- `idle` (not_applicable): s at rest in a lane mid-block, its footprint overlapping no intersection. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car (m 2, m (-40)) Q.zero] [xRegion, midLane] []

/-- `blind` (unknown): s's footprint overlaps the intersection and its speed is not observed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => atX t [car (m 2, m 0) Q.zero] []

/-- `branch_1` (compliant): s at rest within the intersection behind vehicle t at rest directly in its path ahead with a 2 m surface gap (a queue that has not cleared). -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    atX t [car (m 2, m 0) Q.zero,
           Build.user 2 [.motorVehicle] (m 2, m 7) Build.north Q.zero carExt] []

/-- `branch_2` (compliant): s at rest within the intersection while a police officer's direction with indication stop governs the intersection. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    atX t [car (m 2, m 0) Q.zero]
      [{ Build.device 40 .humanDirection [1] with
           humanRole := some .policeOfficer, humanIndication := some .stop }]

/-- `branch_3` (compliant): s at rest within the intersection while car t, 16 m to its east and
    coming west at 6 m/s, approaches its centre within the horizon to a near-zero centre distance. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    atX t [car (m 2, m 0) Q.zero,
           Build.user 2 [.motorVehicle] (m (18 - 6 * (k : Int)), m 0) Build.west
             (Units.metresPerSecond 6) carExt] []

/-- `branch_4` (compliant): s at rest within the intersection while a signal governing it shows
    circular_red: the member rule requires the halt (`requiredBy`). -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    atX t [car (m 2, m 0) Q.zero] [Build.signal 60 [1] [.circularRed]]

/-- `branch_5` (compliant): s at rest across X and the approach C, 3 m short of C's stop line into
    X2, C governed by a stop sign. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => atApproach t [Build.sign 70 .stopSign [3]]

/-- `branch_6` (compliant): the same halt, C governed by a signal head showing flashing_red. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => atApproach t [Build.signal 61 [3] [.flashingRed]]

/-- `branch_7` (compliant): s at rest within the intersection, governed by a railway signal with
    lights flashing and its gate up. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    atX t [car (m 2, m 0) Q.zero]
      [{ Build.device 50 .railwaySignalOrGate [1] with railLights := some .flashing, gate := some .up }]

/-- `branch_8` (compliant): the same, the railway lights dark and the gate down. -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    atX t [car (m 2, m 0) Q.zero]
      [{ Build.device 50 .railwaySignalOrGate [1] with railLights := some .dark, gate := some .down }]

/-- `purpose_standing_or_parking_halt` (violated): s's footprint overlaps the intersection, no other road user, no device: s at rest. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => atX t [car (m 2, m 0) Q.zero] []

/-- `purpose_standing_or_parking_move` (compliant): The same scene; s moves through the intersection at 3 m/s. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    atX t [car (m 2, m (-3 + 3 * (k : Int))) (Units.metresPerSecond 3)] []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_450_1c"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [member] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.speed"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.NRS_484B_450_1c
