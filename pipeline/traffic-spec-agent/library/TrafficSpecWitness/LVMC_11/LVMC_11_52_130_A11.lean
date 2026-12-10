/-
  Witnesses for LVMC_11_52_130_A11.

  Geometry (world frame, +x east): lane 1 runs east over x ∈ [-50, 0], y ∈ [0, 4]; intersection 2
  is the rectangle x ∈ [0, 20], y ∈ [-10, 14]. The subject (track 1, a motor vehicle, half-extents
  2.5 m × 1 m) halts centred at (-4, 2): its front is 1.5 m from the intersection (within 15 ft =
  4.572 m), its body inside lane 1 only. Marks: stop line 3 over x ∈ [-1, -0.7] (0.5 m ahead of the
  body) and crosswalk 4 over x ∈ [-1, 0], each recorded as marking lane 1's entrance; railway
  crossing 5 over x ∈ [-10, -8] (1.5 m behind the body). All marks within the 5 m stop-point
  tolerance. Idle: the subject halts at (-40, 2), 37.5 m from the junction. Moving witnesses: 2 m/s,
  sampled every 0.5 s from x = -5 to -3. Queue: vehicle 2 at rest centred at (3, 2), 2 m ahead of
  the subject's body (queue standstill gap 4 m). Devices: stop sign 10, signal heads 11, police or
  flagger 12, railway signal or gate 13, each governing lane 1. Every figure here is the witness's
  own and appears nowhere in the rule.

  `requiredBy` ranges over one small member rule written here: a halt is required where a flagger
  directing stop governs a travel region the road user occupies (only branch_8 engages it).
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_130_A11
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_130_A11

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The member of the rule set `requiredBy` reads: a flagger directing stop over a travel region
    the road user occupies requires it to halt. -/
def flaggerHaltRule : Rule :=
  { id := "WITNESS_LVMC_11_52_130_A11_FLAGGER_HALT"
    laws := []
    binders := [ { name := "x", cls := .tt } ]
    applicability :=
      .existsDevice (.lit "human_direction") "d"
        (.and (.atom "dev_human_direction_role" [.var "d", .lit "flagger"] [])
          (.and (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] [])
            (.existsRegion (.lit "travel_region") "c"
              (.and (.atom "dev_governs" [.var "d", .var "c"] [])
                (.atom "rel_occupies" [.var "x", .var "c"] [])))))
    obligation := .derived "drv_motion_at_rest" [.var "x"] [.param "p.halt_speed_tolerance"]
    cases :=
      [ { name := "halt_for_flagger"
          kind := .requires .halt
          shown := .derived "drv_motion_at_rest" [.var "x"] [.param "p.halt_speed_tolerance"] } ] }

-- Structures
def laneL (enters : Option RegionId := none) : Structure :=
  Build.lane 1 [(m (-50), m 0), (m 0, m 0), (m 0, m 4), (m (-50), m 4)] Build.east (enters := enters)
def junction : Structure := Build.rect 2 .intersection (m 0) (m (-10)) (m 20) (m 14)
def stopLine : Structure :=
  { Build.rect 3 .stopLine (cm (-100)) (m 0) (cm (-70)) (m 4) with
    entranceOf := [1], entranceObserved := true }
def crosswalk : Structure :=
  { Build.rect 4 .crosswalk (m (-1)) (m (-2)) (m 0) (m 6) with
    entranceOf := [1], entranceObserved := true }
def railCrossing : Structure := Build.rect 5 .railwayCrossing (m (-10)) (m 0) (m (-8)) (m 4)

-- Devices
def stopSign : Device := Build.sign 10 .stopSign [1]
def redSignal : Device := Build.signal 11 [1] [.circularRed]
def flashingRedSignal : Device := Build.signal 11 [1] [.flashingRed]
def officer (role : HumanRole) : Device :=
  { Build.device 12 .humanDirection [1] with humanRole := some role, humanIndication := some .stop }
def railDevice (lights : RailLights) (gate : GateState) : Device :=
  { Build.device 13 .railwaySignalOrGate [1] with railLights := some lights, gate := some gate }

-- Road users
def ego (x : Q) (speed : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (x, m 2) Build.east speed (cm 250, m 1, cm 75)
def egoDoorsClosed (x : Q) (speed : Q) : RoadUser :=
  Build.withSignals (ego x speed) fun sg => { sg with doorsOpen := some [] }
def leader : RoadUser :=
  Build.user 2 [.motorVehicle] (m 3, m 2) Build.east Q.zero (cm 250, m 1, cm 75)

/-- The subject at rest at (-4, 2) for 3 s, with the given other users, structures and devices. -/
def haltTrace (users : List RoadUser) (structures : List Structure) (devices : List Device)
    (subject : RoadUser := ego (m (-4)) Q.zero) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) (subject :: users) structures devices

/-- The subject moving east at 2 m/s from x = -5 to -3. -/
def moveTrace (doorsClosed : Bool) : Trace :=
  Build.trace 3 0 (Units.ratio 1 2) fun k t =>
    let x := Q.add (m (-5)) (Q.ofInt (Int.ofNat k))
    let u := if doorsClosed then egoDoorsClosed x (Units.metresPerSecond 2)
             else ego x (Units.metresPerSecond 2)
    Build.scene t (some 1) [u] [laneL, junction] []

/-- `forbid` (violated): s, a vehicle, at rest on a lane with its body a few feet from an intersection region; no other road user in the scene; no device or officer governs its lane; no rule requires it to halt: violated -/
def forbidTrace : Trace := haltTrace [] [laneL, junction] []

/-- `permit` (compliant): s moves through the same place a few feet from the intersection at a speed well above p.halt_speed_tolerance: compliant -/
def permitTrace : Trace := moveTrace false

/-- `idle` (not_applicable): s at rest with its body far beyond fifteen feet from every intersection region, alone: not_applicable -/
def idleTrace : Trace := haltTrace [] [laneL, junction] [] (ego (m (-40)) Q.zero)

/-- `blind` (unknown): s at rest near an intersection whose boundary the source does not record, so the ground distance from s's body to it is unknown; no exception holds: unknown -/
def blindTrace : Trace := haltTrace [] [laneL, junction] []  -- the manifest masks st.region_geometry

/-- `branch_1` (not_applicable): s at rest at the stop line recorded as marking the entrance of its lane, which a stop sign governs, a few feet from the intersection: the device directs the halt there: not_applicable -/
def branch_1Trace : Trace := haltTrace [] [laneL, junction, stopLine] [stopSign]

/-- `branch_2` (not_applicable): s at rest a few feet from the intersection directly behind another vehicle at rest in its path ahead, the gap between the bodies within p.queue_standstill_gap: necessary to avoid conflict: not_applicable -/
def branch_2Trace : Trace := haltTrace [leader] [laneL, junction] []

/-- `branch_3` (not_applicable): a police officer directing stop governs s's lane: not_applicable -/
def branch_3Trace : Trace := haltTrace [] [laneL, junction] [officer .policeOfficer]

/-- `branch_4` (not_applicable): a signal head showing circular red governs s's lane, which enters the
    intersection s is within the stop-point tolerance of; no stop line or crosswalk: not_applicable -/
def branch_4Trace : Trace := haltTrace [] [laneL (some 2), junction] [redSignal]

/-- `branch_5` (not_applicable): a signal head flashing red governs s's lane; s halts at the
    crosswalk recorded as marking the lane's entrance: not_applicable -/
def branch_5Trace : Trace := haltTrace [] [laneL, junction, crosswalk] [flashingRedSignal]

/-- `branch_6` (not_applicable): a railway signal with flashing lights (gate up) governs s's lane;
    s halts within the tolerance of the railway crossing: not_applicable -/
def branch_6Trace : Trace := haltTrace [] [laneL, junction, railCrossing] [railDevice .flashing .up]

/-- `branch_7` (not_applicable): a railway gate down (lights dark) governs s's lane; s halts within
    the tolerance of the railway crossing: not_applicable -/
def branch_7Trace : Trace := haltTrace [] [laneL, junction, railCrossing] [railDevice .dark .down]

/-- `branch_8` (not_applicable): a flagger directing stop governs s's lane; the member rule requires
    the halt (in compliance with law); no police officer or device directs it: not_applicable -/
def branch_8Trace : Trace := haltTrace [] [laneL, junction] [officer .flagger]

/-- `branch_9` (not_applicable): a railway signal with flashing lights (gate up) governs s's lane;
    s halts at the stop line marking the lane's entrance; no railway crossing: not_applicable -/
def branch_9Trace : Trace := haltTrace [] [laneL, junction, stopLine] [railDevice .flashing .up]

/-- `branch_10` (not_applicable): a railway gate down (lights dark) governs s's lane; s halts at the
    stop line marking the lane's entrance; no railway crossing: not_applicable -/
def branch_10Trace : Trace := haltTrace [] [laneL, junction, stopLine] [railDevice .dark .down]

/-- `purpose_standing_or_parking_halt` (violated): s at rest with doors closed a few feet from an intersection region, alone, no device or officer governing its lane: violated -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.ratio 1 2) fun _k t =>
    Build.scene t (some 1) [egoDoorsClosed (m (-4)) Q.zero] [laneL, junction] []

/-- `purpose_standing_or_parking_move` (compliant): the same scene, s moving at a speed well above p.halt_speed_tolerance: compliant -/
def purpose_standing_or_parking_moveTrace : Trace := moveTrace true

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_52_130_A11"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [flaggerHaltRule] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.region_geometry"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .notApplicable
  , witness "branch_7" branch_7Trace .notApplicable
  , witness "branch_8" branch_8Trace .notApplicable
  , witness "branch_9" branch_9Trace .notApplicable
  , witness "branch_10" branch_10Trace .notApplicable
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.LVMC_11_52_130_A11
