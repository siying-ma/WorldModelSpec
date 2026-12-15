/-
  Witnesses for NRS_484B_450_1i.

  Geometry (world frame, +x east, +y north, metres):
  - railroad track 10: the outline of its rails, x ∈ [0, 2], y ∈ [-60, 60], kind railroad;
  - lane 20: eastbound, x ∈ [-100, 100], y ∈ [0, 4], no intersection in its scenes;
  - lane 22: eastbound, x ∈ [-100, 10], y ∈ [0, 4], entering intersection 50 (x ∈ [10, 24],
    y ∈ [-8, 8]); stop line 51 (x ∈ [-9, -8.7]) and crosswalk 52 (x ∈ [-9, -6]) each recorded as
    marking lane 22's entrance;
  - s (track 1): a car, half-extents 2.25 × 0.9 × 0.75 m, heading east at y = 2. Its centre at
    x = -8.25 puts its front 6 m from the rails, at -10.25 8 m, at -12.25 10 m;
  - u (track 2): another car of the same size.
  The reading: 50 ft = 15.24 m, p.halt_speed_tolerance 0.1 m/s, p.queue_standstill_gap 4 m,
  p.conflict_horizon 3 s, p.conflict_clearance 2.5 m, p.stop_point_tolerance 5 m.
  `in compliance with law` (s5) ranges over the witness's own set member: a rule requiring a halt
  where a railroad flagger directs stop on a travel region the road user occupies.
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_450_1i
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_450_1i

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (cm 225, cm 90, cm 75)

/-- A car at (x, y) heading `h` at speed `v`. -/
def car (track : TrackId) (x y : Q) (h : Vec) (v : Q) : RoadUser :=
  Build.user track [.motorVehicle] (x, y) h v carExtent

/-- s at rest, heading east at y = 2, its centre at `x`. -/
def sAt (x : Q) : RoadUser := car 1 x (m 2) Build.east Q.zero

def railroad : Structure :=
  { Build.rect 10 .railwayTrack (m 0) (m (-60)) (m 2) (m 60) with railwayKind := some .railroad }

def lane20 : Structure :=
  Build.lane 20 [(m (-100), m 0), (m 100, m 0), (m 100, m 4), (m (-100), m 4)] Build.east

def lane22 : Structure :=
  Build.lane 22 [(m (-100), m 0), (m 10, m 0), (m 10, m 4), (m (-100), m 4)] Build.east
    (enters := some 50)

def intersection50 : Structure := Build.rect 50 .intersection (m 10) (m (-8)) (m 24) (m 8)

def stopLine51 : Structure :=
  { Build.rect 51 .stopLine (m (-9)) (m 0) (cm (-870)) (m 4) with
      entranceOf := [22], entranceObserved := true, markedBy := some .pavement }

def crosswalk52 : Structure :=
  { Build.rect 52 .crosswalk (m (-9)) (m 0) (m (-6)) (m 4) with
      entranceOf := [22], entranceObserved := true, marked := some true }

/-- A railway signal and gate governing lane 20. -/
def railSignal (lights : RailLights) (gate : GateState) : Device :=
  { Build.device 30 .railwaySignalOrGate [20] with railLights := some lights, gate := some gate }

/-- A person directing traffic on lane 20. -/
def director (role : HumanRole) : Device :=
  { Build.device 40 .humanDirection [20] with humanRole := some role, humanIndication := some .stop }

def stopSign60 : Device := Build.sign 60 .stopSign [22]
def redSignal61 : Device := Build.signal 61 [22] [.circularRed]

/-- The set member `in compliance with law` reads here: a halt required where a railroad flagger
    directs stop on a travel region the road user occupies. -/
def memberAtRest : Formula := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"]

def memberFlaggerHalt : Rule :=
  { id := "witness_member_flagger_halt"
    laws := ["witness"]
    binders := [ { name := "s", cls := .tt } ]
    applicability :=
      .existsDevice (.lit "human_direction") "h"
        (.and (.atom "dev_human_direction_role" [.var "h", .lit "railroad_flagger"] [])
          (.and (.atom "dev_human_direction_indication" [.var "h", .lit "stop"] [])
            (.existsRegion (.lit "travel_region") "r"
              (.and (.atom "dev_governs" [.var "h", .var "r"] [])
                    (.atom "rel_occupies" [.var "s", .var "r"] [])))))
    obligation := memberAtRest
    cases := [ { name := "flagger_stop", kind := .requires .halt, shown := memberAtRest } ] }

/-- `forbid` (violated): s, a car, is at rest at the curb with its body 6 m from the outline of a railroad track; no train, other road user, officer or active device is in the scene: the halt violates the duty. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ sAt (cm (-825)) ]
      [ railroad ]
      [ ]

/-- `permit` (compliant): s drives over the track at 8 m/s: it is not at rest. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 1 (cm (-700 + 800 * (k : Int))) (m 2) Build.east (Units.metresPerSecond 8) ]
      [ railroad, lane20 ]
      [ ]

/-- `idle` (not_applicable): s is at rest 60 m from the nearest railroad track; a streetcar track 5 m from it is of kind streetcar and does not engage the duty. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ sAt (cm (-6225)) ]
      [ railroad
      , { Build.rect 11 .railwayTrack (m (-100)) (cm 790) (m (-30)) (cm 940) with
            railwayKind := some .streetcar } ]
      [ ]

/-- `blind` (unknown): s is at rest near a railroad track whose outline the source does not record: the distance is unknown. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ sAt (cm (-825)) ]
      [ railroad ]
      [ ]

/-- `purpose_standing_or_parking_halt` (violated): s, a car, comes to rest on the road 10 m short of a railroad track whose signal lights are dark and gate up, nothing else in the scene: it remains at rest near the rail, which the rule forbids. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ sAt (cm (-1225)) ]
      [ railroad, lane20 ]
      [ railSignal .dark .up ]

/-- `purpose_standing_or_parking_move` (compliant): at the same place 10 m short of the same track, signal dark and gate up, s creeps toward the track at 1 m/s, above p.halt_speed_tolerance: it does not remain at rest there. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 1 (cm (-1225 + 100 * (k : Int))) (m 2) Build.east (Units.metresPerSecond 1) ]
      [ railroad, lane20 ]
      [ railSignal .dark .up ]

/-- `branch_1` (compliant): s is at rest 8 m from the track on a lane governed by a railway signal whose lights are flashing and whose gate is down: the halt complies with the device. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ sAt (cm (-1025)) ]
      [ railroad, lane20 ]
      [ railSignal .flashing .down ]

/-- `branch_2` (compliant): s is at rest 8 m from the track, queued 2 m behind another car standing
    in its path ahead (s4, the queue limb). -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ sAt (cm (-1025)), car 2 (cm (-375)) (m 2) Build.east Q.zero ]
      [ railroad, lane20 ]
      [ ]

/-- `branch_3` (compliant): s is at rest 8 m from the track while a car coming the other way, 2 m
    to its side, closes on it at 5 m/s and will pass its centre at 2 m within 3 s (s4, the
    closest-approach limb); it is not in s's path ahead. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ sAt (cm (-1025)), car 2 (cm (175 - 250 * (k : Int))) (m 0) Build.west (Units.metresPerSecond 5) ]
      [ railroad, lane20 ]
      [ ]

/-- `branch_4` (compliant): s is at rest 8 m from the track where a railroad flagger directs stop
    on its lane: the set member requires the halt (s5); a railroad flagger is no police officer. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ sAt (cm (-1025)) ]
      [ railroad, lane20 ]
      [ director .railroadFlagger ]

/-- `branch_5` (compliant): s is at rest 8 m from the track where a police officer directs stop on
    its lane (s6). -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ sAt (cm (-1025)) ]
      [ railroad, lane20 ]
      [ director .policeOfficer ]

/-- `branch_6` (compliant): s is at rest with its front 1 m short of the stop line marking the
    entrance of its lane into the intersection beyond the track, a stop sign governing the lane;
    the intersection is 20 m on (s7, stop sign at a stop line). -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ sAt (cm (-1225)) ]
      [ railroad, lane22, intersection50, stopLine51 ]
      [ stopSign60 ]

/-- `branch_7` (compliant): s is at rest with its front 1 m short of the crosswalk marking its
    lane's entrance, a signal head governing the lane showing circular red (s7, signal at a
    crosswalk). -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ sAt (cm (-1225)) ]
      [ railroad, lane22, intersection50, crosswalk52 ]
      [ redSignal61 ]

/-- `branch_8` (compliant): s is at rest just past the track with its front 2 m short of the
    intersection its lane enters, no line marked, a stop sign governing the lane (s7, halt at the
    intersection). -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ sAt (cm 575) ]
      [ railroad, lane22, intersection50 ]
      [ stopSign60 ]

/-- `branch_9` (compliant): s is at rest with its front 1 m short of the stop line marking the
    entrance of the roadway approach segment 23 it occupies, a stop sign governing that segment;
    the lane 24 it also occupies is recorded as entering no intersection, and lane 25 beside it,
    which s does not occupy, enters the intersection (s7, the lane-first guard of st.lane_enters). -/
def roadway23 : Structure :=
  { Build.rect 23 .roadway (m (-100)) (m 0) (m 10) (m 8) with
      lane := some { direction := some Build.east, entersIntersection := some 50 } }
def lane24 : Structure :=
  Build.lane 24 [(m (-100), m 0), (m 10, m 0), (m 10, m 4), (m (-100), m 4)] Build.east
    (entersNone := true)
def lane25 : Structure :=
  Build.lane 25 [(m (-100), m 4), (m 10, m 4), (m 10, m 8), (m (-100), m 8)] Build.east
    (enters := some 50)
def stopLine54 : Structure :=
  { Build.rect 54 .stopLine (m (-9)) (m 0) (cm (-870)) (m 8) with
      entranceOf := [23], entranceObserved := true, markedBy := some .pavement }

def branch_9Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ sAt (cm (-1225)) ]
      [ railroad, roadway23, lane24, lane25, intersection50, stopLine54 ]
      [ Build.sign 63 .stopSign [23] ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_450_1i"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [memberFlaggerHalt] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.region_geometry"]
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
  , witness "branch_9" branch_9Trace .compliant ]

end TrafficSpecWitness.NRS_484B_450_1i
