/-
  Witnesses for NRS_484B_450_1g.

  Geometry (the witness's own figures, none of them in the rule): an east–west road ending at an
  intersection X (region 40, x 22..42 m). Lane 10 is eastbound (y 0..4 m, x −60..22 m, direction
  east) and is recorded as entering X; lane 11 is westbound (y 4..8 m, direction west). The subject
  s (track 1) is a car, half-extent 2.5 × 1 × 0.75 m, heading east in lane 10 at y = 2 m. The
  roadside signal head H (device 1) stands at (5, −1) on the south side, governing lane 10, showing
  circular green. At s's reference point (0, 2) its body (x −2.5..2.5) is about 3.2 m from H
  (30 ft = 9.144 m) and H lies 5 m ahead along the lane. Near-side scenes put s at x = 13 m (front
  at 15.5 m), a stop line (region 31, x 17..17.3 m) or crosswalk (region 41, x 17..20 m) 1.5 m ahead
  of its front, X 6.5 m ahead (beyond the 5 m stop-point tolerance), and the head at (19, −1).

  The member rule of `requiredBy halt` is a small rule of this file: a halt required where a flagger
  directing stop governs a travel region the road user occupies.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_450_1g
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_450_1g

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The set `requiredBy halt` ranges over here: a flagger directing stop requires a halt. -/
def memberFlagger : Rule :=
  { id := "W_NRS_484B_450_1g_flagger_stop"
    laws := []
    binders := [ { name := "s", cls := .tt } ]
    applicability :=
      .existsRegion (.lit "travel_region") "r"
        (.and (.atom "rel_occupies" [.var "s", .var "r"] [])
          (.existsDevice (.lit "human_direction") "h"
            (.and (.atom "dev_governs" [.var "h", .var "r"] [])
              (.and (.atom "dev_human_direction_role" [.var "h", .lit "flagger"] [])
                    (.atom "dev_human_direction_indication" [.var "h", .lit "stop"] [])))))
    obligation := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"]
    cases := [ { name := "directed_stop", kind := .requires .halt,
                 shown := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"] } ] }

def carExt : Q × Q × Q := (cm 250, m 1, cm 75)
def pedExt : Q × Q × Q := (cm 30, cm 30, cm 90)

def car (track : TrackId) (x : Q) (speed : Q) : RoadUser :=
  Build.user track [.motorVehicle] (x, m 2) Build.east speed carExt

def laneE : Structure := Build.lane 10 [(m (-60), m 0), (m 22, m 0), (m 22, m 4), (m (-60), m 4)] Build.east (enters := some 40)
def laneW : Structure := Build.lane 11 [(m (-60), m 4), (m 22, m 4), (m 22, m 8), (m (-60), m 8)] Build.west
def isect : Structure := Build.rect 40 .intersection (m 22) (m (-10)) (m 42) (m 18)
def stopLine (marks : List RegionId) : Structure :=
  { Build.rect 31 .stopLine (m 17) (m 0) (cm 1730) (m 8) with
    markedBy := some .pavement, entranceOf := marks, entranceObserved := true }
def crosswalk : Structure :=
  { Build.rect 41 .crosswalk (m 17) (m 0) (m 20) (m 8) with
    marked := some true, entranceOf := [10], entranceObserved := true }
/-- A roadway written without lane regions, carrying its own direction, entering X. -/
def roadwayNoLanes : Structure :=
  { Build.rect 30 .roadway (m (-60)) (m 0) (m 22) (m 8) with
    lane := some { direction := some Build.east, entersIntersection := some 40 } }

def baseStructures : List Structure := [laneE, laneW, isect]

/-- A roadside traffic signal head. -/
def head (id : DeviceId) (governs : List RegionId) (pos : Vec) (shows : List SignalIndication) : Device :=
  { Build.signal id governs shows with position := some pos, mounting := some .roadside }

def headH : Device := head 1 [10] (m 5, m (-1)) [.circularGreen]

def stTrace (users : List RoadUser) (structures : List Structure) (devices : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => Build.scene t (some 1) users structures devices

/-- `forbid` (violated): s, a car, stands in its lane 5 m short of a roadside traffic signal head that governs that lane and lies ahead along the lane direction; no other road user is in the scene, no officer directs it, and no stop sign or red indication governs its lane: the duty binds s alone and it is violated. -/
def forbidTrace : Trace := stTrace [car 1 (m 0) (m 0)] baseStructures [headH]

/-- `permit` (compliant): The same scene with s moving at 10 m/s past the head's position: within 30 feet upon the approach but not at rest. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [car 1 (m (-5 + 10 * (k : Int))) (Units.metresPerSecond 10)] baseStructures [headH]

/-- `idle` (not_applicable): s stands 40 m short of the nearest signal head: not within 30 feet of any signal. -/
def idleTrace : Trace := stTrace [car 1 (m (-35)) (m 0)] baseStructures [headH]

/-- `blind` (unknown): As in forbid, but the source does not record the head's mounting: whether it is located at the side of the highway is unknown. -/
def blindTrace : Trace := forbidTrace

/-- `purpose_standing_or_parking_halt` (violated): The forbid situation: s comes to rest in its lane within 30 feet upon the approach to the roadside head governing that lane and stays there, no exception holding: it stands at the place, violated. -/
def purpose_standing_or_parking_haltTrace : Trace := forbidTrace

/-- `purpose_standing_or_parking_move` (compliant): The same situation with s creeping forward past the head, faster than the halt tolerance: it neither stops, stands nor parks there. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [car 1 (m (k : Int)) (Units.metresPerSecond 1)] baseStructures [headH]

/-- `branch_1` (compliant): s stands at the stop line marking its lane's entrance into an intersection, the near-side roadside head 6 m ahead displaying circular_red and governing that lane: halted in compliance with the device. -/
def branch_1Trace : Trace :=
  stTrace [car 1 (m 13) (m 0)] (baseStructures ++ [stopLine [10]]) [head 1 [10] (m 19, m (-1)) [.circularRed]]

/-- `branch_2` (compliant): s stands within 30 feet upon the approach, 2 m behind a halted car directly in its path ahead: halted to avoid conflict with other traffic. -/
def branch_2Trace : Trace := stTrace [car 1 (m 0) (m 0), car 2 (m 7) (m 0)] baseStructures [headH]

/-- `branch_3` (not_applicable): s stands 5 m past the roadside head governing its lane, the head lying behind it along its lane's direction: not upon the approach to it. -/
def branch_3Trace : Trace := stTrace [car 1 (m 10) (m 0)] baseStructures [headH]

/-- `branch_4` (not_applicable): s stands in its lane 5 m short of a roadside traffic signal head lying ahead along the lane's direction, but the head governs only a lane of the other direction of travel, not s's lane, and no other head is in the scene: s is not upon the approach to it. -/
def branch_4Trace : Trace := stTrace [car 1 (m 0) (m 0)] baseStructures [head 1 [11] (m 5, m 9) [.circularGreen]]

/-- `branch_5` (compliant): as in forbid, with a flagger directing stop governing s's lane: a halt
    some rule requires (in compliance with law), though a flagger is no police officer. -/
def branch_5Trace : Trace :=
  stTrace [car 1 (m 0) (m 0)] baseStructures
    [headH, { Build.device 5 .humanDirection [10] (some (m 9, m 2)) with
                humanRole := some .flagger, humanIndication := some .stop }]

/-- `branch_6` (compliant): as in forbid, with a police officer directing stop governing s's lane. -/
def branch_6Trace : Trace :=
  stTrace [car 1 (m 0) (m 0)] baseStructures
    [headH, { Build.device 5 .humanDirection [10] (some (m 9, m 2)) with
                humanRole := some .policeOfficer, humanIndication := some .stop }]

/-- `branch_7` (violated): s stands on a roadway written without lanes (no lane occupied), 5 m short
    of a roadside head governing that roadway and lying ahead along its direction. -/
def branch_7Trace : Trace :=
  stTrace [car 1 (m 0) (m 0)] [roadwayNoLanes, isect] [head 1 [30] (m 5, m (-1)) [.circularGreen]]

/-- `branch_8` (violated): as in forbid, but the roadside head is a railway crossing signal. -/
def branch_8Trace : Trace :=
  stTrace [car 1 (m 0) (m 0)] baseStructures
    [{ Build.device 6 .railwaySignalOrGate [10] (some (m 5, m (-1))) with
         mounting := some .roadside, railLights := some .dark, gate := some .up }]

/-- `branch_9` (compliant): s stands as in forbid while a pedestrian walks north on a course meeting
    s's centre within the conflict horizon, not in its path ahead: halted to avoid conflict. -/
def branch_9Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [car 1 (m 0) (m 0),
       Build.user 2 [.pedestrian] (m 0, m (-3 + (k : Int))) Build.north (m 2) pedExt]
      baseStructures [headH]

/-- `branch_10` (violated): s stands as in forbid, a halted car 8 m ahead in its path: too far to
    hold it in place. -/
def branch_10Trace : Trace := stTrace [car 1 (m 0) (m 0), car 2 (m 13) (m 0)] baseStructures [headH]

/-- `branch_11` (compliant): s stands 1.5 m short of the stop line of its lane, a stop sign governing
    the lane; the signal head ahead is dark. -/
def branch_11Trace : Trace :=
  stTrace [car 1 (m 13) (m 0)] (baseStructures ++ [stopLine [10]])
    [head 1 [10] (m 19, m (-1)) [.dark], Build.sign 7 .stopSign [10]]

/-- `branch_12` (compliant): s stands 1.5 m short of the crosswalk marking its lane's entrance, the
    head showing circular red; no stop line. -/
def branch_12Trace : Trace :=
  stTrace [car 1 (m 13) (m 0)] (baseStructures ++ [crosswalk]) [head 1 [10] (m 19, m (-1)) [.circularRed]]

/-- `branch_13` (compliant): s stands 3.5 m short of the intersection, no stop line or crosswalk,
    the head showing circular red. -/
def branch_13Trace : Trace :=
  stTrace [car 1 (m 16) (m 0)] baseStructures [head 1 [10] (m 21, m (-1)) [.circularRed]]

/-- `branch_14` (violated): s stands with its front inside the intersection, the head governing its
    lane ahead showing circular red: a halt in the intersection is none the device instructs. -/
def branch_14Trace : Trace :=
  stTrace [car 1 (m 22) (m 0)] baseStructures [head 1 [10] (m 27, m (-1)) [.circularRed]]

/-- `branch_15` (compliant): s stands 1.5 m short of the stop line marking the entrance of a roadway
    written without lanes, the head governing it showing circular red. -/
def branch_15Trace : Trace :=
  stTrace [car 1 (m 13) (m 0)] [roadwayNoLanes, isect, stopLine [30]] [head 1 [30] (m 19, m (-1)) [.circularRed]]

/-- A roadway written with lane regions beneath lanes 10 and 11: it designates no direction and
    carries no record of the intersection it enters. -/
def roadwayUnder : Structure := Build.rect 30 .roadway (m (-60)) (m 0) (m 22) (m 8)

/-- `branch_16` (not_applicable): as in branch_3 (s 5 m past the head), with the roadway beneath
    s's lane also recorded as governed by the head: the lane s occupies is the carrier, the roadway
    beneath it is never read, and the head lies behind s along the lane. -/
def branch_16Trace : Trace :=
  stTrace [car 1 (m 10) (m 0)] (baseStructures ++ [roadwayUnder]) [head 1 [10, 30] (m 5, m (-1)) [.circularGreen]]

/-- `branch_17` (violated): s stands 1.5 m short of a stop line recorded as marking only the roadway
    beneath its lane, the head governing lane and roadway showing circular red: s approaches X
    through its lane, which the line does not mark and which is 6.5 m short of X, so no device
    instructs the halt there. -/
def branch_17Trace : Trace :=
  stTrace [car 1 (m 13) (m 0)] (baseStructures ++ [roadwayUnder, stopLine [30]])
    [head 1 [10, 30] (m 19, m (-1)) [.circularRed]]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_450_1g"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [memberFlagger] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.mounting"]
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .violated
  , witness "branch_8" branch_8Trace .violated
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .violated
  , witness "branch_11" branch_11Trace .compliant
  , witness "branch_12" branch_12Trace .compliant
  , witness "branch_13" branch_13Trace .compliant
  , witness "branch_14" branch_14Trace .violated
  , witness "branch_15" branch_15Trace .compliant
  , witness "branch_16" branch_16Trace .notApplicable
  , witness "branch_17" branch_17Trace .violated ]

end TrafficSpecWitness.NRS_484B_450_1g
