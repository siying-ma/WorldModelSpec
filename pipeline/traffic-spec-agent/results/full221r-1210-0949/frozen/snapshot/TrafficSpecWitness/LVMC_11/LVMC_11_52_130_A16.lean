/-
  Witnesses for LVMC_11_52_130_A16.

  Geometry (the witness's own figures; none appears in the rule): an east–west road on a bridge.
  - Bridge (elevated structure, region 10): x ∈ [0, 100], y ∈ [-6, 6].
  - Lane 11, eastbound: x ∈ [-50, 56], y ∈ [0, 4]; lane 12, westbound: x ∈ [-50, 150], y ∈ [-4, 0].
  - s (track 1): a car, half-extents 2.5 × 1 × 0.75 m, heading east at (50, 2): footprint
    x ∈ [47.5, 52.5], y ∈ [1, 3], on the bridge and in lane 11. Its front is at x = 52.5.
  - Stop line 13 (x ∈ [54, 54.5]) or crosswalk 14 (x ∈ [53.5, 56]) marking lane 11's entrance:
    1.5 m / 1 m ahead of s's front (within the 5 m stop-point tolerance).
  - Intersection 15: x ∈ [56, 76], y ∈ [-10, 10], 3.5 m ahead of s's front.
  - Railway crossing 16: x ∈ [60, 66], 7.5 m ahead of s's front (within the 30 m reach).
  - Idle: s at (-30, 2), off the bridge. Blind: s at rest on the bridge, occupancy masked.
  - Moving s: 10 m/s from x = 30, stays on the bridge.
  The rule's `requiredBy` ranges over one small member rule: its halt case holds nowhere, except in
  `branch_9`, where it holds everywhere.
  Speeds at rest are 0 (below 0.1 m/s); moving 10 m/s.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_130_A16
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_130_A16

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (cm 250, m 1, cm 75)

def box (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

def bridge : Structure := Build.rect 10 .elevatedStructure (m 0) (m (-6)) (m 100) (m 6)
def lane11 (enters : Option RegionId := none) : Structure :=
  Build.lane 11 (box (m (-50)) (m 0) (m 56) (m 4)) Build.east (enters := enters)
def lane12 : Structure := Build.lane 12 (box (m (-50)) (m (-4)) (m 150) (m 0)) Build.west
def stopLine (marks : List RegionId) (x0 x1 : Q) (y0 y1 : Q) : Structure :=
  { Build.rect 13 .stopLine x0 y0 x1 y1 with entranceOf := marks, entranceObserved := true }
def crosswalk (marks : List RegionId) (x0 x1 : Q) (y0 y1 : Q) : Structure :=
  { Build.rect 14 .crosswalk x0 y0 x1 y1 with entranceOf := marks, entranceObserved := true }
def intersection : Structure := Build.rect 15 .intersection (m 56) (m (-10)) (m 76) (m 10)
def railCrossing : Structure := Build.rect 16 .railwayCrossing (m 60) (m (-6)) (m 66) (m 6)

/-- s at rest at x. -/
def sAt (x : Q) : RoadUser := Build.user 1 [.motorVehicle] (x, m 2) Build.east Q.zero carExtent
/-- s moving east at 10 m/s, at x0 + 10 k. -/
def sMoving (k : Nat) : RoadUser :=
  Build.user 1 [.motorVehicle] (Q.add (m 30) (m (10 * k)), m 2) Build.east (Units.metresPerSecond 10) carExtent

/-- The base structures on the bridge. -/
def baseStructures : List Structure := [bridge, lane11, lane12]

/-- A trace of 3 instants 1 s apart from a scene generator. -/
def tr (f : Nat → List RoadUser) (structures : List Structure) (devices : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => Build.scene t (some 1) (f k) structures devices

/-- `forbid` (violated): s is at rest with its footprint on a bridge region (st.elevated_structure); no other road user is in the scene, and no device or police officer governs its lane. -/
def forbidTrace : Trace := tr (fun _ => [sAt (m 50)]) baseStructures []

/-- `permit` (compliant): s drives across the bridge at a steady speed above p.halt_speed_tolerance. -/
def permitTrace : Trace := tr (fun k => [sMoving k]) baseStructures []

/-- `idle` (not_applicable): s is at rest on a roadway whose footprint overlaps no elevated structure region. -/
def idleTrace : Trace := tr (fun _ => [sAt (m (-30))]) baseStructures []

/-- `blind` (unknown): s is at rest near a bridge; whether its footprint overlaps the structure region is not observed; no other road user, device or officer is present. -/
def blindTrace : Trace := tr (fun _ => [sAt (m 50)]) baseStructures []

/-- `purpose_standing_or_parking_halt` (violated): The situation of forbid: s at rest at the place the paragraph lists, no exception holding. -/
def purpose_standing_or_parking_haltTrace : Trace := tr (fun _ => [sAt (m 50)]) baseStructures []

/-- `purpose_standing_or_parking_move` (compliant): The same scene as purpose_standing_or_parking_halt, every other road user and device unchanged, but s moves through the place at a speed above p.halt_speed_tolerance. -/
def purpose_standing_or_parking_moveTrace : Trace := tr (fun k => [sMoving k]) baseStructures []

/-- `branch_1` (compliant): s is at rest on the bridge with a car at rest in its path ahead at a body gap below p.queue_standstill_gap: its halt is necessary to avoid conflict. -/
def branch_1Trace : Trace :=
  tr (fun _ => [sAt (m 50), Build.user 2 [.motorVehicle] (m 57, m 2) Build.east Q.zero carExtent])
    baseStructures []

/-- `branch_2` (compliant): s at rest; a car in its path ahead, 10 m and more away, drives towards
    it at 6 m/s, reaching it within the conflict horizon. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ sAt (m 50)
      , Build.user 2 [.motorVehicle] (Q.sub (m 65) (m (3 * k)), m 2) Build.west (Units.metresPerSecond 6) carExtent ]
      baseStructures []

/-- `branch_3` (compliant): s at rest 1.5 m before the stop line marking its lane's entrance; a
    stop sign governs its lane. -/
def branch_3Trace : Trace :=
  tr (fun _ => [sAt (m 50)])
    (baseStructures ++ [stopLine [11] (m 54) (cm 5450) (m 0) (m 4)])
    [Build.sign 20 .stopSign [11]]

/-- `branch_4` (compliant): s at rest 1 m before the crosswalk marking its lane's entrance; a
    signal head governing its lane shows circular red. -/
def branch_4Trace : Trace :=
  tr (fun _ => [sAt (m 50)])
    (baseStructures ++ [crosswalk [11] (cm 5350) (m 56) (m 0) (m 4)])
    [Build.signal 21 [11] [.circularRed]]

/-- `branch_5` (compliant): no stop line or crosswalk marks s's lane (both mark lane 12 only); the
    lane enters the intersection 3.5 m ahead of s; a signal head governing the lane shows circular
    yellow. -/
def branch_5Trace : Trace :=
  tr (fun _ => [sAt (m 50)])
    ([bridge, lane11 (some 15), lane12, intersection,
      stopLine [12] (m 77) (cm 7750) (m (-4)) (m 0), crosswalk [12] (m 78) (m 81) (m (-4)) (m 0)])
    [Build.signal 21 [11] [.circularYellow]]

/-- `branch_6` (compliant): s at rest 7.5 m before a railway crossing; the railway signal governing
    its lane flashes, its gate up. -/
def branch_6Trace : Trace :=
  tr (fun _ => [sAt (m 50)]) (baseStructures ++ [railCrossing])
    [{ Build.device 22 .railwaySignalOrGate [11] with railLights := some .flashing, gate := some .up }]

/-- `branch_7` (compliant): as branch_6, the lights dark and the gate down. -/
def branch_7Trace : Trace :=
  tr (fun _ => [sAt (m 50)]) (baseStructures ++ [railCrossing])
    [{ Build.device 22 .railwaySignalOrGate [11] with railLights := some .dark, gate := some .down }]

/-- `branch_8` (compliant): a police officer directing s's lane signals stop. -/
def branch_8Trace : Trace :=
  tr (fun _ => [sAt (m 50)]) baseStructures
    [{ Build.device 23 .humanDirection [11] with humanRole := some .policeOfficer, humanIndication := some .stop }]

/-- `branch_9` (compliant): the forbid scene, a rule of the set requiring s to halt there. -/
def branch_9Trace : Trace := tr (fun _ => [sAt (m 50)]) baseStructures []

/-- `branch_10` (compliant): s at rest on a roadway with no lane it occupies (one lane lies far
    off), 1.5 m before a stop line marking the roadway's entrance, a stop sign governing the
    roadway; an intersection lies ahead, unoccupied. -/
def branch_10Trace : Trace :=
  tr (fun _ => [sAt (m 50)])
    [ bridge
    , Build.rect 17 .roadway (m (-50)) (m (-4)) (m 56) (m 4)
    , Build.lane 18 (box (m (-50)) (m 20) (m 56) (m 24)) Build.east
    , intersection
    , stopLine [17] (m 54) (cm 5450) (m (-4)) (m 4) ]
    [Build.sign 20 .stopSign [17]]

/-- The member rule the `requiredBy` of the rule ranges over: a halt case holding where `holds`. -/
def haltMember (holds : Bool) : Rule :=
  { id := if holds then "W_LVMC_11_52_130_A16_HALT_REQUIRED" else "W_LVMC_11_52_130_A16_HALT_NOT_REQUIRED"
    laws := []
    binders := [{ name := "s", cls := .tt }]
    applicability := .tt
    obligation := .tt
    cases :=
      [ { name := "halt_required", kind := .requires .halt
          shown := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"]
          when := if holds then .tt else .ff } ] }

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") (lawRequires : Bool := false) : Scenario :=
  { name := name
    rule := "LVMC_11_52_130_A16"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [haltMember lawRequires] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"]
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant (lawRequires := true)
  , witness "branch_10" branch_10Trace .compliant ]

end TrafficSpecWitness.LVMC_11_52_130_A16
