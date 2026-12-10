/-
  Witnesses for LVMC_11_52_130_A13.

  Geometry (the witness's own figures; none appears in the rule). World frame +x east, +y north.
  s (track 1) is a car heading east, half-extents 2.5 m × 1 m × 0.75 m (body 5 m long, 2 m wide).
  - Open-road scenes (forbid, blind, idle, purpose pair, kind branches, queue/conflict branches):
    s at (0, 0); a roadside device at (0, 5) lies 4 m from its body (30 ft = 9.144 m); in `idle` the
    only roadside device is at (0, 41), 40 m away, and an overhead lane control signal at (0, 6).
  - Lane scenes (branch_1, branch_4 … branch_8): lane 100 runs east from x = −50 to x = 0 between
    y = −2 and y = 2 and enters intersection 103 (x 0 … 10); s at (−4, 0), body x −6.5 … −1.5.
    Stop line 101 (x −1 … −0.5) and crosswalk 102 (x −1 … 2) are recorded as marking lane 100's
    entrance; both lie 0.5 m ahead of s's body (stop-point tolerance 5 m). Roadside devices at
    (−4, 5) (4 m) or (−4, 7) (6 m).
  - Scenes are 3 instants 1 s apart unless stated; the conflict branch is one instant.
  The rule reads `requiredBy`; every witness carries one small member rule (a flagger's stop
  directing a halt on a travel region s occupies), so its verdict does not depend on the library.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_130_A13
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_130_A13

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (cm 250, m 1, cm 75)

/-- s, heading east at `(x, y)` with speed `v`. -/
def subj (x y : Q) (v : Q) : RoadUser := Build.user 1 [.motorVehicle] (x, y) Build.east v carExtent

/-- A device placed at `(x, y)`, mounted as given. -/
def placed (d : Device) (x y : Q) (mnt : DeviceMounting := .roadside) : Device :=
  { d with position := some (x, y), mounting := some mnt }

/-- A roadside maximum speed limit sign. -/
def speedSign (id : DeviceId) (x y : Q) : Device :=
  placed (Build.speedLimit id [] (Units.mph 25) .maximum) x y

def lane100 : Structure :=
  Build.lane 100 [(m (-50), m (-2)), (m 0, m (-2)), (m 0, m 2), (m (-50), m 2)] Build.east
    (enters := some 103)
def junction103 : Structure := Build.rect 103 .intersection (m 0) (m (-12)) (m 12) (m 12)
def stopLine101 : Structure :=
  { Build.rect 101 .stopLine (cm (-100)) (m (-2)) (cm (-50)) (m 2) with
      entranceOf := [100], entranceObserved := true, markedBy := some .pavement }
def crosswalk102 : Structure :=
  { Build.rect 102 .crosswalk (cm (-100)) (m (-2)) (m 2) (m 2) with
      entranceOf := [100], entranceObserved := true, marked := some true }

/-- A person directing traffic on lane 100. -/
def director (id : DeviceId) (role : HumanRole) (ind : HumanIndication) : Device :=
  { Build.device id .humanDirection [100] none with humanRole := some role, humanIndication := some ind }

/-- s alone at rest at the origin, with the given devices. -/
def aloneAtRest (devs : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [subj (m 0) (m 0) Q.zero] [] devs

/-- s at rest on lane 100 at (−4, 0), with the given extra structures and devices. -/
def onLaneAtRest (extra : List Structure) (devs : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [subj (m (-4)) (m 0) Q.zero] ([lane100, junction103] ++ extra) devs

/-- `forbid` (violated): s, a car, is at rest beside the curb with a roadside speed limit sign 4 m from its body; no other road user, governing device or officer is in the scene. -/
def forbidTrace : Trace := aloneAtRest [speedSign 10 (m 0) (m 5)]

/-- `permit` (compliant): s moves past a roadside stop sign at 8 m/s, 3 m from it. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [subj (m (8 * (k : Int) - 8)) (m 0) (Units.metresPerSecond 8)]
      []
      [placed (Build.sign 11 .stopSign []) (m 0) (m 4)]

/-- `idle` (not_applicable): s is at rest 40 m from every roadside device; an overhead lane control signal is 5 m from it. -/
def idleTrace : Trace :=
  aloneAtRest [speedSign 10 (m 0) (m 41),
               placed (Build.device 21 .laneControlSignal [] none) (m 0) (m 6) .overhead]

/-- `blind` (unknown): s is alone, 4 m from a roadside speed limit sign, its speed not observed. -/
def blindTrace : Trace := aloneAtRest [speedSign 10 (m 0) (m 5)]

/-- `branch_1` (compliant): s is at rest at the stop line of its lane, 6 m from the roadside signal head that governs the lane and displays circular_red. -/
def branch_1Trace : Trace :=
  onLaneAtRest [stopLine101] [placed (Build.signal 12 [100] [.circularRed]) (m (-4)) (m 7)]

/-- `branch_2` (compliant): s is at rest 2.5 m behind a halted car directly in its path, 4 m from a roadside speed limit sign. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [subj (m 0) (m 0) Q.zero, Build.user 2 [.motorVehicle] (cm 750, m 0) Build.east Q.zero carExtent]
      [] [speedSign 10 (m 0) (m 5)]

/-- `branch_3` (compliant): s is at rest 4 m from a roadside speed limit sign; a car 7 m behind closes on it at 3 m/s (closest approach in 2.3 s, centres 0 m apart). -/
def branch_3Trace : Trace :=
  Build.trace 1 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [subj (m 0) (m 0) Q.zero,
       Build.user 2 [.motorVehicle] (m (-7), m 0) Build.east (Units.metresPerSecond 3) carExtent]
      [] [speedSign 10 (m 0) (m 5)]

/-- `branch_4` (compliant): s is at rest on its lane 4 m from a roadside speed limit sign, halted by a flagger's stop direction governing the lane (a rule of the set requires the halt). -/
def branch_4Trace : Trace :=
  onLaneAtRest [] [speedSign 10 (m (-4)) (m 5), director 13 .flagger .stop]

/-- `branch_5` (compliant): s is at rest on its lane 4 m from a roadside speed limit sign, a police officer directing stop on the lane. -/
def branch_5Trace : Trace :=
  onLaneAtRest [] [speedSign 10 (m (-4)) (m 5), director 13 .policeOfficer .stop]

/-- `branch_6` (compliant): s is at rest at the crosswalk marking its lane's entrance, 4 m from the roadside stop sign governing the lane. -/
def branch_6Trace : Trace :=
  onLaneAtRest [crosswalk102] [placed (Build.sign 11 .stopSign [100]) (m (-4)) (m 5)]

/-- `branch_7` (compliant): s is at rest on a lane governed by a roadside railway signal 4 m away, lights flashing, gate up. -/
def branch_7Trace : Trace :=
  onLaneAtRest [] [{ placed (Build.device 14 .railwaySignalOrGate [100] none) (m (-4)) (m 5) with
                      railLights := some .flashing, gate := some .up }]

/-- `branch_8` (compliant): s is at rest on a lane governed by a roadside railway gate 4 m away, lights dark, gate down. -/
def branch_8Trace : Trace :=
  onLaneAtRest [] [{ placed (Build.device 14 .railwaySignalOrGate [100] none) (m (-4)) (m 5) with
                      railLights := some .dark, gate := some .down }]

/-- s alone at rest 4 m from a roadside device of kind `k` that governs nothing. -/
def nearKindTrace (k : DeviceKind) : Trace :=
  aloneAtRest [placed (Build.device 20 k [] none) (m 0) (m 5)]

/-- `branch_15` (not_applicable): s is at rest 4 m from an overhead signal head, no roadside device near. -/
def branch_15Trace : Trace :=
  aloneAtRest [placed (Build.signal 20 [] [.circularGreen]) (m 0) (m 5) .overhead]

/-- `purpose_standing_or_parking_halt` (violated): s is alone, at rest 4 m from a roadside speed limit sign. -/
def purpose_standing_or_parking_haltTrace : Trace := aloneAtRest [speedSign 10 (m 0) (m 5)]

/-- `purpose_standing_or_parking_move` (compliant): The same scene, s moving at 3 m/s. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [subj (m (3 * (k : Int) - 3)) (m 0) (Units.metresPerSecond 3)]
      [] [speedSign 10 (m 0) (m 5)]

/-- The member rule the `requiredBy` of the rule ranges over in these witnesses: a flagger's stop
    direction governing a travel region the road user occupies requires it to halt. -/
def flaggerHalt : Formula := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"]
def flaggerStopRule : Rule :=
  { id := "W_FLAGGER_STOP"
    laws := ["W-FLAGGER-STOP"]
    binders := [{ name := "s", cls := .tt }]
    applicability :=
      .existsDevice (.lit "human_direction") "h"
        (.and (.atom "dev_human_direction_role" [.var "h", .lit "flagger"] [])
        (.and (.atom "dev_human_direction_indication" [.var "h", .lit "stop"] [])
          (.existsRegion (.lit "travel_region") "c"
            (.and (.atom "dev_governs" [.var "h", .var "c"] [])
                  (.atom "rel_occupies" [.var "s", .var "c"] [])))))
    obligation := flaggerHalt
    cases := [{ name := "flagger_stop", kind := .requires .halt, shown := flaggerHalt }] }

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_52_130_A13"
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
  , witness "branch_1" branch_1Trace .compliant
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  -- branch_2: queued behind a halted car in s's path (s4, path-ahead limb)
  , witness "branch_2" branch_2Trace .compliant
  -- branch_3: a car closing on s (s4, closest-approach limb)
  , witness "branch_3" branch_3Trace .compliant
  -- branch_4: a rule of the set requires the halt (s5)
  , witness "branch_4" branch_4Trace .compliant
  -- branch_5: a police officer's stop (s6)
  , witness "branch_5" branch_5Trace .compliant
  -- branch_6: stop sign, halt at the crosswalk (s7)
  , witness "branch_6" branch_6Trace .compliant
  -- branch_7: railway lights flashing (s7)
  , witness "branch_7" branch_7Trace .compliant
  -- branch_8: railway gate down (s7)
  , witness "branch_8" branch_8Trace .compliant
  -- branch_9 … branch_14: at rest near a roadside device of each remaining kind of s9 (violated)
  , witness "branch_9" (nearKindTrace .pedestrianSignal) .violated
  , witness "branch_10" (nearKindTrace .yieldSign) .violated
  , witness "branch_11" (nearKindTrace .regulatorySign) .violated
  , witness "branch_12" (nearKindTrace .zoneSign) .violated
  , witness "branch_13" (nearKindTrace .crossingWarningSignal) .violated
  , witness "branch_14" (nearKindTrace .speedLimitBeacon) .violated
  -- branch_15: an overhead signal head is no device at the side of the roadway (s10)
  , witness "branch_15" branch_15Trace .notApplicable ]

end TrafficSpecWitness.LVMC_11_52_130_A13
