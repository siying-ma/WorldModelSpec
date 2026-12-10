/-
  Witnesses for LVMC_11_52_130_A5.

  Geometry (the witness's own figures, appearing nowhere in the rule). The curb lane (region 10)
  runs east along y ∈ [0, 4] m, from x = −50 m to x = 30 m (to x = 4 m where it enters the
  intersection 40 in `branch_8`); its north edge y = 4 is the curb. The sidewalk elevator (region
  20, an obstruction of kind sidewalk_elevator_or_chute) is the rectangle x ∈ [0, 2], y ∈ [4.9, 6.9].
  The subject s (track 1, a motor vehicle, half extents 2.25 × 0.9 × 0.75 m) stands with its
  reference point at (1, 2) heading east: its body covers x ∈ [−1.25, 3.25], y ∈ [1.1, 2.9], so it is
  abreast of the elevator (gap along the lane zero) and 2.0 m from its outline. Instants are 1 s
  apart (0.1 s in `branch_3`), three per trace.

  Every witness carries one small set member, `flaggerRule`: a rule with a case requiring a halt
  where a flagger directs a stop over a region s occupies, so that `requiredBy .halt` is decided
  (false everywhere but `branch_4`) without reading the library.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_130_A5
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_130_A5

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def ext : Q × Q × Q := (cm 225, cm 90, cm 75)

/-- The curb lane, heading east, from x = −50 m to `x1`. -/
def curbLane (x1 : Q) (enters : Option RegionId := none) : Structure :=
  Build.lane 10 [(m (-50), m 0), (x1, m 0), (x1, m 4), (m (-50), m 4)] Build.east (enters := enters)

def lane : Structure := curbLane (m 30)

/-- The sidewalk elevator. -/
def elevator : Structure :=
  { Build.rect 20 .obstruction (m 0) (cm 490) (m 2) (cm 690) with
    obstructionKind := some .sidewalkElevatorOrChute }

/-- s at rest at (x, 2) heading east. -/
def sAt (x : Q) : RoadUser := Build.user 1 [.motorVehicle] (x, m 2) Build.east Q.zero ext

def sHalted : RoadUser := sAt (m 1)

def sceneWith (t : Timestamp) (users : List RoadUser) (structures : List Structure)
    (devices : List Device) : Scene :=
  Build.scene t (some 1) users structures devices

def staticTrace (users : List RoadUser) (structures : List Structure) (devices : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => sceneWith t users structures devices

/-- The set member: a flagger's stop direction over a region s occupies requires a halt. -/
def flaggerStop : Formula :=
  .existsDevice (.lit "human_direction") "h"
    (.and (.atom "dev_human_direction_role" [.var "h", .lit "flagger"] [])
      (.and (.atom "dev_human_direction_indication" [.var "h", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "dev_governs" [.var "h", .var "r"] [])
            (.atom "rel_occupies" [.var "s", .var "r"] [])))))

def halted : Formula := .cmp (.measure "kin_speed" [.var "s"]) .le (.param "p.halt_speed_tolerance")

def flaggerRule : Rule :=
  { id := "WITNESS_FLAGGER_STOP"
    laws := ["WITNESS-FLAGGER-STOP"]
    binders := [{ name := "s", cls := .tt }]
    applicability := .tt
    obligation := .implies flaggerStop halted
    cases := [{ name := "flagger_stop", kind := .requires .halt, shown := halted, when := flaggerStop }] }

/-- `forbid` (violated): s is at rest in the curb lane abreast of a sidewalk elevator 2 m from its body (region gap along the lane zero); no other road user, device or police officer is in the scene. -/
def forbidTrace : Trace := staticTrace [sHalted] [lane, elevator] []

/-- `permit` (compliant): s drives past the sidewalk elevator without halting: at 10 m/s, at
    x = −10, 0, 10 m (abreast of the elevator at the middle instant, outside the place otherwise). -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneWith t
      [Build.user 1 [.motorVehicle] (m (-10 + 10 * (k : Int)), m 2) Build.east (Units.metresPerSecond 10) ext]
      [lane, elevator] []

/-- `idle` (not_applicable): s is at rest in the curb lane 10 m along the lane from the sidewalk elevator (body x ∈ [12, 16.5]). -/
def idleTrace : Trace := staticTrace [sAt (cm 1425)] [lane, elevator] []

/-- `blind` (unknown): s is at rest in the curb lane near a sidewalk elevator whose outline is not recorded; no other road user, device or officer. -/
def blindTrace : Trace := staticTrace [sHalted] [lane, elevator] []

/-- `purpose_standing_or_parking_halt` (violated): The situation of forbid: s at rest at the place the paragraph lists, no exception holding. -/
def purpose_standing_or_parking_haltTrace : Trace := forbidTrace

/-- `purpose_standing_or_parking_move` (compliant): The same scene as purpose_standing_or_parking_halt, every other road user and device unchanged, but s moves through the place at a speed above p.halt_speed_tolerance. -/
def purpose_standing_or_parking_moveTrace : Trace := permitTrace

/-- `branch_1` (violated): s is at rest in the curb lane with its body 1 m along the lane beyond the
    elevator's end (body x ∈ [3, 7.5], within five feet on its side), about 2.2 m from its outline. -/
def branch_1Trace : Trace := staticTrace [sAt (cm 525)] [lane, elevator] []

/-- `branch_2` (compliant): s is held by a stopped car 2 m ahead of it in the lane (s4, queue gap). -/
def branch_2Trace : Trace :=
  staticTrace [sHalted, Build.user 2 [.motorVehicle] (cm 750, m 2) Build.east Q.zero ext] [lane, elevator] []

/-- `branch_3` (compliant): a car in s's path 9 m or more ahead drives toward s at 5 m/s, closing to
    centre distance zero within about 2.9 s (s4, conflict by closest approach). -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 100) fun k t =>
    sceneWith t
      [sHalted, Build.user 2 [.motorVehicle] (cm (1550 - 50 * (k : Int)), m 2) Build.west (Units.metresPerSecond 5) ext]
      [lane, elevator] []

/-- `branch_4` (compliant): a flagger directs stop over the lane; another rule requires the halt (s5). -/
def branch_4Trace : Trace :=
  staticTrace [sHalted] [lane, elevator]
    [{ Build.device 70 .humanDirection [10] with humanRole := some .flagger, humanIndication := some .stop }]

/-- `branch_5` (compliant): a police officer directs stop over the lane (s6). -/
def branch_5Trace : Trace :=
  staticTrace [sHalted] [lane, elevator]
    [{ Build.device 70 .humanDirection [10] with humanRole := some .policeOfficer, humanIndication := some .stop }]

/-- The stop line marking the lane's entrance, 0.75 m ahead of s's body. -/
def stopLine (carrier : RegionId) : Structure :=
  { Build.rect 30 .stopLine (m 4) (m 0) (cm 450) (m 4) with entranceOf := [carrier], entranceObserved := true }

/-- `branch_6` (compliant): a stop sign governs the lane and s halts 0.75 m before its stop line (s7 a). -/
def branch_6Trace : Trace :=
  staticTrace [sHalted] [lane, elevator, stopLine 10] [Build.sign 80 .stopSign [10]]

/-- `branch_7` (compliant): a signal head showing circular red governs the lane and s halts 1.75 m
    before the crosswalk marking the lane's entrance (s7 a). -/
def branch_7Trace : Trace :=
  staticTrace [sHalted]
    [lane, elevator,
     { Build.rect 31 .crosswalk (m 5) (m 0) (m 8) (m 4) with entranceOf := [10], entranceObserved := true }]
    [Build.signal 81 [10] [.circularRed]]

/-- `branch_8` (compliant): a red signal governs the lane, which enters the intersection 40 at
    x = 4 m with no stop line or crosswalk; s halts 0.75 m before the intersection (s7 a). -/
def branch_8Trace : Trace :=
  staticTrace [sHalted]
    [curbLane (m 4) (enters := some 40), elevator, Build.rect 40 .intersection (m 4) (m (-10)) (m 24) (m 14),
     -- the opposite approach, lane 13 (westbound, entering the intersection at x = 24 m), with a
     -- crosswalk and a stop line observed to mark only lane 13's entrance
     Build.lane 13 [(m 24, m (-10)), (m 60, m (-10)), (m 60, m (-6)), (m 24, m (-6))] Build.west (enters := some 40),
     { Build.rect 33 .crosswalk (m 24) (m (-10)) (m 27) (m (-6)) with entranceOf := [13], entranceObserved := true },
     { Build.rect 32 .stopLine (m 28) (m (-10)) (cm 2850) (m (-6)) with entranceOf := [13], entranceObserved := true }]
    [Build.signal 81 [10] [.circularRed]]

/-- The level crossing 4.75 m ahead of s's body. -/
def crossing : Structure := Build.rect 50 .railwayCrossing (m 8) (m 0) (m 12) (m 4)

/-- `branch_9` (compliant): the crossing lights flash over the lane and s halts before the crossing (s7 b). -/
def branch_9Trace : Trace :=
  staticTrace [sHalted] [lane, elevator, crossing]
    [{ Build.device 60 .railwaySignalOrGate [10] with railLights := some .flashing, gate := some .up }]

/-- `branch_10` (compliant): the crossing gate is down (lights dark) over the lane and s halts before the crossing (s7 b). -/
def branch_10Trace : Trace :=
  staticTrace [sHalted] [lane, elevator, crossing]
    [{ Build.device 60 .railwaySignalOrGate [10] with railLights := some .dark, gate := some .down }]

/-- A one-way roadway with no lane regions, heading east, in place of the lane. -/
def oneWay : Structure :=
  { Build.rect 11 .oneWayRoadway (m (-50)) (m 0) (m 30) (m 4) with lane := some { direction := some Build.east } }

/-- A lane of another roadway, 6 m south of the one-way roadway, which s does not occupy. -/
def farLane : Structure :=
  Build.lane 12 [(m (-50), m (-10)), (m 30, m (-10)), (m 30, m (-6)), (m (-50), m (-6))] Build.west

/-- `branch_11` (violated): s halts abreast of the elevator on a one-way roadway without lanes. -/
def branch_11Trace : Trace := staticTrace [sHalted] [oneWay, farLane, elevator] []

/-- `branch_12` (compliant): on the one-way roadway, a stop sign governs it and s halts before its stop line (s7 a). -/
def branch_12Trace : Trace :=
  staticTrace [sHalted] [oneWay, farLane, elevator, stopLine 11] [Build.sign 80 .stopSign [11]]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_52_130_A5"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [flaggerRule] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.region_geometry"]
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .compliant
  , witness "branch_11" branch_11Trace .violated
  , witness "branch_12" branch_12Trace .compliant ]

end TrafficSpecWitness.LVMC_11_52_130_A5
