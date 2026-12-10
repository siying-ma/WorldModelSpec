/-
  Witnesses for LVMC_11_52_130_A13.

  Geometry (world frame, +x east, +y north; every figure is the witness's own):
  - The curb lane 10 runs east, y ∈ [0, 4], x ∈ [0, 100], and enters no intersection; the curb is
    its south edge y = 0. s (track 1, a motor vehicle, 5 m × 2 m) stands at (50, 1) heading east:
    its body covers x ∈ [47.5, 52.5], y ∈ [0, 2].
  - The roadside device of the `forbid`-like scenes stands at (50, −5): 5 m south of s's body
    (30 ft is 9.144 m). In `idle` it stands at (103, −5), about 50.7 m from the body.
  - `permit` and `branch_5`: lane 10 is cut at x = 60 and enters intersection 30
    (x ∈ [60, 80]); its stop line 31 covers x ∈ [58, 58.3] and is recorded as marking lane 10.
    s stands at (55, 1), its front 0.5 m short of the line; the roadside head (or stop sign) stands
    at (61, −3), about 4.6 m from the body.
  - `branch_6`, `branch_7`: a railway crossing 60 covers x ∈ [55, 57], 2.5 m ahead of s's body;
    the roadside railway signal stands at (56, −4), about 5.3 m from it, and governs lane 10.
  - `purpose_*`: a stop sign at (50, −4) governs the cross street (lane 11, x ∈ [60, 64], y ≥ 4,
    southbound); s stands at (50, 1) for 20 s, or creeps east from x = 40 at 0.6 m/s.
  The rule-set operator `requiredBy` ranges, in every witness, over one small member rule: a halt
  required where a flagger's stop direction governs a travel region the road user occupies.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_130_A13
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_130_A13

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The member rule `requiredBy` ranges over: a halt at a flagger's stop direction. -/
def memberFlaggerStop : Rule :=
  { id := "WITNESS_MEMBER_FLAGGER_STOP"
    laws := []
    binders := [ { name := "s", cls := .tt } ]
    applicability :=
      .existsDevice (.lit "human_direction") "f"
        (.and (.atom "dev_human_direction_role" [.var "f", .lit "flagger"] [])
          (.and (.atom "dev_human_direction_indication" [.var "f", .lit "stop"] [])
            (.existsRegion (.lit "travel_region") "r"
              (.and (.atom "dev_governs" [.var "f", .var "r"] [])
                (.atom "rel_occupies" [.var "s", .var "r"] [])))))
    obligation := .cmp (.measure "kin_speed" [.var "s"]) .le (.param "p.halt_speed_tolerance")
    cases :=
      [ { name := "halt_for_flagger", kind := .requires .halt
          shown := .cmp (.measure "kin_speed" [.var "s"]) .le (.param "p.halt_speed_tolerance") } ] }

def halfBody : Q × Q × Q := (cm 250, m 1, m 1)

/-- s, a motor vehicle heading east on the curb lane. -/
def sAt (x : Q) (speed : Q) : RoadUser := Build.user 1 [.motorVehicle] (x, m 1) Build.east speed halfBody

/-- The curb lane, entering no intersection. -/
def curbLane : Structure :=
  Build.lane 10 [(m 0, m 0), (m 100, m 0), (m 100, m 4), (m 0, m 4)] Build.east (entersNone := true)

def roadsideAt (dv : Device) (p : Vec) : Device :=
  { dv with position := some p, mounting := some .roadside }

def speedSign (p : Vec) : Device :=
  roadsideAt (Build.speedLimit 20 [10] (Units.mph 35) .maximum) p

def signPos : Vec := (m 50, m (-5))

/-- A scene of s halted at the curb beside the given devices and other users. -/
def curbScene (t : Timestamp) (others : List RoadUser) (devices : List Device) : Scene :=
  Build.scene t (some 1) (sAt (m 50) Q.zero :: others) [curbLane] devices

/-- `forbid` (violated): s halts at the curb 5 m from a roadside speed limit sign; no road user near it, no officer, no device directing it to halt. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => curbScene t [] [speedSign signPos]

/-- The approach into intersection 30, with its stop line, and s halted 0.5 m short of it. -/
def approachLane : Structure :=
  Build.lane 10 [(m 0, m 0), (m 60, m 0), (m 60, m 4), (m 0, m 4)] Build.east (enters := some 30)
def junction : Structure := Build.rect 30 .intersection (m 60) (m (-10)) (m 80) (m 14)
def stopLine : Structure :=
  { Build.rect 31 .stopLine (m 58) (m 0) (cm 5830) (m 4) with
    entranceOf := [10], entranceObserved := true, markedBy := some .pavement }

def approachScene (t : Timestamp) (devices : List Device) : Scene :=
  Build.scene t (some 1) [Build.user 1 [.motorVehicle] (m 55, m 1) Build.east Q.zero halfBody]
    [approachLane, junction, stopLine] devices

/-- `permit` (compliant): s halts at the stop line of its lane, which a roadside traffic signal head 6 m away governs and which shows circular_red. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    approachScene t [roadsideAt (Build.signal 40 [10] [.circularRed]) (m 61, m (-3))]

/-- `idle` (not_applicable): s halts at the curb 50 m from every device. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => curbScene t [] [speedSign (m 103, m (-5))]

/-- `blind` (unknown): as forbid, the sign's mounting is not recorded. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    curbScene t [] [{ speedSign signPos with mounting := none }]

/-- `branch_1` (compliant): as forbid, but a stopped vehicle lies directly in s's path 2 m ahead. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    curbScene t [Build.user 2 [.motorVehicle] (m 57, m 1) Build.east Q.zero halfBody] [speedSign signPos]

/-- `branch_2` (compliant): as forbid, but a vehicle closes on s from behind at 5 m/s, its centre
    reaching s's within 2 s (h4, the closest-approach limb). -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 200) fun k t =>
    curbScene t
      [Build.user 2 [.motorVehicle] (Q.add (m 40) (Q.ofInt (Int.ofNat k)), m 1) Build.east (m 5) halfBody]
      [speedSign signPos]

/-- A person directing traffic, governing the curb lane. -/
def director (id : DeviceId) (role : HumanRole) : Device :=
  { Build.device id .humanDirection [10] with humanRole := some role, humanIndication := some .stop }

/-- `branch_3` (compliant): as forbid, but a flagger directs s's lane to stop: the member rule
    requires the halt (h5). -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    curbScene t [] [speedSign signPos, director 50 .flagger]

/-- `branch_4` (compliant): as forbid, but a police officer directs s's lane to stop (h6 a). -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    curbScene t [] [speedSign signPos, director 50 .policeOfficer]

/-- `branch_5` (compliant): as permit, but a roadside stop sign governs s's lane (h6 b, stop sign). -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    approachScene t [roadsideAt (Build.sign 41 .stopSign [10]) (m 61, m (-3))]

def crossing : Structure := Build.rect 60 .railwayCrossing (m 55) (m (-2)) (m 57) (m 6)

def railSignal (lights : RailLights) (gate : GateState) : Device :=
  { roadsideAt (Build.device 61 .railwaySignalOrGate [10]) (m 56, m (-4)) with
    railLights := some lights, gate := some gate }

def railScene (t : Timestamp) (dv : Device) : Scene :=
  Build.scene t (some 1) [sAt (m 50) Q.zero] [curbLane, crossing] [dv]

/-- `branch_6` (compliant): s halts 2.5 m short of a railway crossing whose roadside signal,
    governing s's lane, flashes its lights (h6 c, lights). -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => railScene t (railSignal .flashing .up)

/-- `branch_7` (compliant): as branch_6, the lights dark and the gate down (h6 c, gate). -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => railScene t (railSignal .dark .down)

/-- As forbid, with the roadside device 5 m from s of another control-device kind. -/
def kindTrace (k : DeviceKind) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    curbScene t [] [roadsideAt (Build.device 70 k [10]) signPos]

/-- `purpose_standing_or_parking_halt` (violated): s comes to a halt at the curb 4 m from a roadside stop sign that governs the cross street, no road user near it, and stays at rest for 20 s. -/
def crossStreet : Structure :=
  Build.lane 11 [(m 60, m 4), (m 64, m 4), (m 64, m 40), (m 60, m 40)] Build.south (entersNone := true)

def purposeScene (t : Timestamp) (s : RoadUser) : Scene :=
  Build.scene t (some 1) [s] [curbLane, crossStreet]
    [roadsideAt (Build.sign 42 .stopSign [11]) (m 50, m (-4))]

def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 21 0 (Units.seconds 1) fun _k t => purposeScene t (sAt (m 50) Q.zero)

/-- `purpose_standing_or_parking_move` (compliant): same situation, s creeps past the sign at 0.6 m/s without coming to rest and drives on. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 21 0 (Units.seconds 1) fun k t =>
    purposeScene t (sAt (Q.add (m 40) (Q.mul (cm 60) (Q.ofInt (Int.ofNat k)))) (cm 60))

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
    setMembers := [memberFlaggerStop] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.mounting"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  -- branch_8 … branch_15 (violated): as forbid, the roadside device of each remaining kind.
  , witness "branch_8" (kindTrace .pedestrianSignal) .violated
  , witness "branch_9" (kindTrace .laneControlSignal) .violated
  , witness "branch_10" (kindTrace .speedLimitBeacon) .violated
  , witness "branch_11" (kindTrace .crossingWarningSignal) .violated
  , witness "branch_12" (kindTrace .yieldSign) .violated
  , witness "branch_13" (kindTrace .regulatorySign) .violated
  , witness "branch_14" (kindTrace .zoneSign) .violated
  , witness "branch_15" (kindTrace .temporaryTrafficControl) .violated ]

end TrafficSpecWitness.LVMC_11_52_130_A13
