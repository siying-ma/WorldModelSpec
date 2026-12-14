/-
  Witnesses for NRS_484B_450_1m.

  Geometry (metres, +x east, +y north): a bridge (region 10, elevated_structure) covers
  x 0..100, y -2..10; an eastbound lane (region 11) runs on it over x 0..100, y 0..4. Where the
  lane is an approach, it enters an intersection (region 12) at x 100..120, y -10..14; its stop
  line (13) is x 99..100, its crosswalk (14) x 98..100, each recorded as marking lane 11's entrance.
  A westbound lane (15, x 120..200, y 4..8) on the far side enters the same intersection, marked by
  stop line 16 and crosswalk 17 (branch_7 only). The idle scene has a plain roadway (30) and no
  bridge.

  s (track 1) is a passenger car, half-extents 2.5 x 1 x 0.75 m, heading east at y = 2. Halted, it
  stands at x = 50 mid-bridge, or at x = 95 (front at 97.5) near the lane's entrance: 1.5 m from
  the stop line, 0.5 m from the crosswalk, 2.5 m from the intersection, all within the 5 m
  stop-point tolerance, and outside the intersection. Moving, it goes 10 m/s (far above the
  0.1 m/s halt tolerance) from x = 20. The queued car (track 2) stands at x = 57, a 2 m surface gap
  ahead of s (within the 4 m standstill gap); the approaching car (track 2, branch_5) comes from
  x = 22 at 10 m/s behind s, reaching s's centre within 3 s (horizon 3 s, clearance 2.5 m).
  Every trace has three observations one second apart.

  The library a `requiredBy` reads is the one small member rule below (a flagger's stop direction
  requires a halt), so no witness depends on the library.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_450_1m
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_450_1m

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The member rule `requiredBy .halt` ranges over: a flagger's direction to stop governing a
    travel region the road user occupies requires it to halt. -/
def memberFlaggerStop : Rule :=
  { id := "member_flagger_stop"
    laws := []
    binders := [ { name := "s", cls := .tt } ]
    applicability :=
      .existsRegion (.lit "travel_region") "r"
        (.and (.atom "rel_occupies" [.var "s", .var "r"] [])
          (.existsDevice (.lit "human_direction") "d"
            (.and (.atom "dev_governs" [.var "d", .var "r"] [])
              (.and (.atom "dev_human_direction_role" [.var "d", .lit "flagger"] [])
                (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] [])))))
    obligation := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"]
    cases :=
      [ { name := "halt_for_flagger", kind := .requires .halt
          shown := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"] } ] }

def car : Q × Q × Q := (cm 250, m 1, cm 75)

/-- s halted mid-bridge. -/
def sHalted : RoadUser := Build.user 1 [.motorVehicle] (m 50, m 2) Build.east Q.zero car
/-- s halted near the lane's entrance. -/
def sHaltedNearEntrance : RoadUser := Build.user 1 [.motorVehicle] (m 95, m 2) Build.east Q.zero car
/-- s driving east across the bridge. -/
def sMoving (k : Nat) : RoadUser :=
  Build.user 1 [.motorVehicle] (m (20 + 10 * (k : Int)), m 2) Build.east (Units.metresPerSecond 10) car

def bridge : Structure := Build.rect 10 .elevatedStructure (m 0) (m (-2)) (m 100) (m 10)
def laneBoundary : List Vec := [(m 0, m 0), (m 100, m 0), (m 100, m 4), (m 0, m 4)]
/-- The bridge lane, recorded as entering no intersection. -/
def laneNoEntry : Structure := Build.lane 11 laneBoundary Build.east (entersNone := true)
/-- The bridge lane as an approach to intersection 12. -/
def laneApproach : Structure := Build.lane 11 laneBoundary Build.east (enters := some 12)
def intersection : Structure := Build.rect 12 .intersection (m 100) (m (-10)) (m 120) (m 14)
def stopLine : Structure :=
  { Build.rect 13 .stopLine (m 99) (m 0) (m 100) (m 4) with entranceOf := [11], entranceObserved := true }
def crosswalk : Structure :=
  { Build.rect 14 .crosswalk (m 98) (m 0) (m 100) (m 4) with entranceOf := [11], entranceObserved := true }
def farLane : Structure :=
  Build.lane 15 [(m 120, m 4), (m 200, m 4), (m 200, m 8), (m 120, m 8)] Build.west (enters := some 12)
def farStopLine : Structure :=
  { Build.rect 16 .stopLine (m 120) (m 4) (m 121) (m 8) with entranceOf := [15], entranceObserved := true }
def farCrosswalk : Structure :=
  { Build.rect 17 .crosswalk (m 121) (m 4) (m 123) (m 8) with entranceOf := [15], entranceObserved := true }

def humanDirection (role : HumanRole) : Device :=
  { Build.device 20 .humanDirection [11] with humanRole := some role, humanIndication := some .stop }

/-- The bridge alone, s's lane entering no intersection, no device. -/
def bridgeTrace (sAt : Nat → RoadUser) (others : Nat → List RoadUser := fun _ => [])
    (devices : List Device := []) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) (sAt k :: others k) [bridge, laneNoEntry] devices

/-- The bridge lane as an approach to the intersection, with the given marks and devices. -/
def approachTrace (marks : List Structure) (devices : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sHaltedNearEntrance] ([bridge, laneApproach, intersection] ++ marks) devices

/-- `forbid` (violated): s, a passenger car, is at rest on a bridge (st.elevated_structure); no other road user is in the scene, no officer's direction or device governs its lane. -/
def forbidTrace : Trace := bridgeTrace (fun _ => sHalted)

/-- `permit` (compliant): s drives across the bridge at a steady speed above p.halt_speed_tolerance. -/
def permitTrace : Trace := bridgeTrace sMoving

/-- `idle` (not_applicable): s is at rest on a roadway on which no elevated structure lies. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sHalted] [Build.rect 30 .roadway (m 0) (m 0) (m 100) (m 8)] []

/-- `blind` (unknown): s is on the bridge, alone in the scene, and its speed is not observed. -/
def blindTrace : Trace := bridgeTrace (fun _ => sHalted)

/-- `branch_1` (compliant): s is at rest on the bridge directly behind a halted car in its path ahead, the surface gap within p.queue_standstill_gap. -/
def branch_1Trace : Trace :=
  bridgeTrace (fun _ => sHalted)
    (fun _ => [Build.user 2 [.motorVehicle] (m 57, m 2) Build.east Q.zero car])

/-- `branch_2` (compliant): s is at rest on the bridge while a police officer's direction with indication stop governs the lane s occupies. -/
def branch_2Trace : Trace :=
  bridgeTrace (fun _ => sHalted) (devices := [humanDirection .policeOfficer])

/-- `branch_3` (compliant): s is at rest on a bridge lane entering an intersection whose signal head shows circular_red, its body within p.stop_point_tolerance of the stop line recorded as marking that lane's entrance. -/
def branch_3Trace : Trace := approachTrace [stopLine] [Build.signal 21 [11] [.circularRed]]

/-- `branch_4` (compliant): s is at rest on the bridge as a flagger's stop direction, which the
    member rule makes a required halt, governs its lane (in compliance with law, e2). -/
def branch_4Trace : Trace :=
  bridgeTrace (fun _ => sHalted) (devices := [humanDirection .flagger])

/-- `branch_5` (compliant): s is at rest on the bridge while a car closes on it from behind at
    10 m/s, reaching it within the conflict horizon (e1, closest approach). -/
def branch_5Trace : Trace :=
  bridgeTrace (fun _ => sHalted)
    (fun k => [Build.user 2 [.motorVehicle] (m (22 + 10 * (k : Int)), m 2) Build.east
      (Units.metresPerSecond 10) car])

/-- `branch_6` (compliant): s is at rest on the bridge lane at the crosswalk marking its entrance
    into an intersection a stop sign governs through the lane. -/
def branch_6Trace : Trace := approachTrace [crosswalk] [Build.sign 21 .stopSign [11]]

/-- `branch_7` (compliant): s is at rest on the bridge lane within the tolerance of the
    intersection, whose signal head shows circular_red and governs the intersection itself; every
    stop line and crosswalk of the scene marks another carrier's entrance, none lane 11's. -/
def branch_7Trace : Trace :=
  approachTrace [farLane, farStopLine, farCrosswalk] [Build.signal 21 [12] [.circularRed]]

/-- `branch_8` (compliant): s is at rest on the bridge lane at its stop line, a stop sign governing
    the intersection itself. -/
def branch_8Trace : Trace := approachTrace [stopLine] [Build.sign 21 .stopSign [12]]

/-- `branch_9` (compliant): the bridge carriageway is a roadway (18, x 0..100, y 0..8) recorded as a
    directed approach segment entering the intersection; s occupies it and a lane (19, y 0..4)
    recorded as entering no intersection, while the lane that does enter it (23, y 4..8) is not
    occupied, so the roadway is s's approach carrier (the lane-first guard). A signal head showing
    circular_red governs the roadway; its stop line (13) is recorded as marking the roadway's
    entrance, 1.5 m ahead of s. -/
def branch_9Trace : Trace :=
  let roadway : Structure :=
    { Build.rect 18 .roadway (m 0) (m 0) (m 100) (m 8) with
        lane := some { direction := some Build.east, entersIntersection := some 12 } }
  let laneA : Structure := Build.lane 19 laneBoundary Build.east (entersNone := true)
  let laneB : Structure :=
    Build.lane 23 [(m 0, m 4), (m 100, m 4), (m 100, m 8), (m 0, m 8)] Build.east (enters := some 12)
  let line : Structure := { stopLine with entranceOf := [18] }
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sHaltedNearEntrance]
      [bridge, roadway, laneA, laneB, intersection, line] [Build.signal 21 [18] [.circularRed]]

/-- `purpose_standing_or_parking_halt` (violated): The external situation of the forbid scenario, alone in the scene: s is at rest at the place the rule governs. -/
def purpose_standing_or_parking_haltTrace : Trace := bridgeTrace (fun _ => sHalted)

/-- `purpose_standing_or_parking_move` (compliant): The same scene as purpose_standing_or_parking_halt, s moving through the place at a speed above p.halt_speed_tolerance. -/
def purpose_standing_or_parking_moveTrace : Trace := bridgeTrace sMoving

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_450_1m"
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
  , witness "blind" blindTrace (.unknown []) ["kin.speed"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.NRS_484B_450_1m
