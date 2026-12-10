/-
  Witnesses for NRS_484B_500.

  Geometry (the witness's own figures, none of them in the rule): one eastbound lane (region 10)
  from x = 0 to x = 50 m, y = −2 … 2 m, entering an intersection (region 20, x = 50 … 70 m); a
  pavement stop line (region 30, x = 48 … 49 m) recorded as marking the entrance of lane 10. A
  zone sign (device 40) of kind hazardous_place, end not set, governs lane 10. The subject s
  (track 1) is a motor vehicle 4 m long and 2 m wide, heading east; at rest it stands with its
  centre at x = 20 m (26 m short of the stop line, far beyond the 5 m stop-point tolerance).
  Three instants 1 s apart unless stated.
  - branch_1: a second car (track 2) at rest at x = 26 m: 2 m body gap, under the 4 m queue gap.
  - branch_3 / branch_8: s at rest at x = 44 m, its front 2 m short of the stop line, lane 10
    governed by a red signal head (branch_3) or a stop sign (branch_8).
  - branch_4: a second car approaching s from behind at 8 m/s, instants 0.5 s apart: closest
    approach of the centres (0 m) within 2.25 s at most, under the 3 s horizon.
  - branch_5: a police officer directing stop governs lane 10.
  - branch_6 / branch_7: a level-crossing device governing lane 10, lights flashing with gate up
    (branch_6) or lights dark with gate down (branch_7).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_500
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_500

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def laneL : Structure :=
  Build.lane 10 [(m 0, m (-2)), (m 50, m (-2)), (m 50, m 2), (m 0, m 2)] Build.east
    (enters := some 20)
def junction : Structure := Build.rect 20 .intersection (m 50) (m (-10)) (m 70) (m 10)
def stopLine : Structure :=
  { Build.rect 30 .stopLine (m 48) (m (-2)) (m 49) (m 2) with
    entranceOf := [10], entranceObserved := true, position := some (cm 4850, m 0),
    markedBy := some .pavement }
def structures : List Structure := [laneL, junction, stopLine]

def hazardSign : Device := Build.zoneSign 40 [10] .hazardousPlace false

def car (track : TrackId) (x : Q) (speed : Q) : RoadUser :=
  Build.user track [.motorVehicle] (x, m 0) Build.east speed (m 2, m 1, cm 75)

/-- s at rest at x = 20 m. -/
def sHalted : RoadUser := car 1 (m 20) Q.zero

def haltTrace (users : List RoadUser) (devices : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) users structures devices

/-- s driving east at 8 m/s from x = 10 m. -/
def moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [car 1 (m (10 + 8 * (k : Int))) (Units.metresPerSecond 8)]
      structures [hazardSign]

/-- `forbid` (violated): s, a vehicle, is at rest with its doors closed, its footprint overlapping a lane governed by a hazardous_place zone sign whose end attribute is not set; no other road user is in the scene. -/
def forbidTrace : Trace :=
  haltTrace [Build.withSignals sHalted fun g => { g with doorsOpen := some [] }] [hazardSign]

/-- `permit` (compliant): As forbid, but s moves through the lane at 8 m/s. -/
def permitTrace : Trace := moveTrace

/-- `idle` (not_applicable): s is at rest in a lane that no hazardous_place zone sign governs. -/
def idleTrace : Trace := haltTrace [sHalted] []

/-- `blind` (unknown): As forbid, but what the zone sign governs is not observed. -/
def blindTrace : Trace := forbidTrace

/-- `purpose_standing_or_parking_halt` (violated): s, a vehicle, is at rest with its doors closed in a lane governed by a hazardous_place zone sign whose end attribute is not set; no other road user is in the scene. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car 1 (m 20) Q.zero] structures [hazardSign]

/-- `purpose_standing_or_parking_move` (compliant): As purpose_standing_or_parking_halt, but s drives through the lane at 8 m/s. -/
def purpose_standing_or_parking_moveTrace : Trace := moveTrace

/-- `purpose_device_instruction_on` (violated): As purpose_standing_or_parking_halt: the hazardous_place zone sign is erected and governs the lane s overlaps. -/
def purpose_device_instruction_onTrace : Trace := haltTrace [sHalted] [hazardSign]

/-- `purpose_device_instruction_off` (not_applicable): As purpose_standing_or_parking_halt, but no hazardous_place zone sign governs the lane s overlaps. -/
def purpose_device_instruction_offTrace : Trace := haltTrace [sHalted] []

/-- `branch_1` (compliant): As forbid, but another vehicle at rest lies in s's path ahead 2.0 m from its body: s is held in a queue. -/
def branch_1Trace : Trace := haltTrace [sHalted, car 2 (m 26) Q.zero] [hazardSign]

/-- `branch_2` (violated): As forbid, but s's curb door is open while a passenger alights: any halting is a stop. -/
def branch_2Trace : Trace :=
  haltTrace [Build.withSignals sHalted fun g => { g with doorsOpen := some [.curb] }] [hazardSign]

/-- `branch_3` (compliant): As forbid, but s is at rest 2 m short of the stop line marking the entrance of its lane into an intersection, the lane governed by a traffic signal head displaying circular_red. -/
def branch_3Trace : Trace :=
  haltTrace [car 1 (m 44) Q.zero] [hazardSign, Build.signal 41 [10] [.circularRed]]

/-- `branch_4` (compliant): another vehicle approaches the halted s from behind at 8 m/s, its
    centre closing on s's within the conflict horizon: s halts to avoid conflict. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [sHalted, car 2 (m (2 + 4 * (k : Int))) (Units.metresPerSecond 8)] structures [hazardSign]

/-- `branch_5` (compliant): a police officer directing stop governs the lane s halts in. -/
def branch_5Trace : Trace :=
  haltTrace [sHalted]
    [hazardSign, { Build.device 42 .humanDirection [10] with
                   humanRole := some .policeOfficer, humanIndication := some .stop }]

/-- `branch_6` (compliant): a level-crossing device with lights flashing (gate up) governs the lane s halts in. -/
def branch_6Trace : Trace :=
  haltTrace [sHalted]
    [hazardSign, { Build.device 43 .railwaySignalOrGate [10] with
                   railLights := some .flashing, gate := some .up }]

/-- `branch_7` (compliant): a level-crossing device with lights dark and gate down governs the lane s halts in. -/
def branch_7Trace : Trace :=
  haltTrace [sHalted]
    [hazardSign, { Build.device 43 .railwaySignalOrGate [10] with
                   railLights := some .dark, gate := some .down }]

/-- `branch_8` (compliant): as branch_3, but the lane is governed by a stop sign instead of a signal. -/
def branch_8Trace : Trace :=
  haltTrace [car 1 (m 44) Q.zero] [hazardSign, Build.sign 44 .stopSign [10]]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_500"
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
  , witness "blind" blindTrace (.unknown []) ["dev.governs"]
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant ]

end TrafficSpecWitness.NRS_484B_500
