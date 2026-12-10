/-
  Witnesses for NRS_484B_450_1j.

  Geometry (+x east, +y north, metres; three observations 1 s apart):
  - the street: highway 1 spans x ∈ [-100, 100], y ∈ [-12, 12]; its centre line 2 is the strip
    y ∈ [-0.1, 0.1]; the fire station's driveway entrance 3 is x ∈ [-3, 3], y ∈ [-14, -12] on the
    south edge (both recorded as lying on highway 1). A mirrored street (`streetNorth`) puts the
    entrance at y ∈ [12, 14] instead.
  - every car has half-extents 2 m × 1 m × 0.75 m. The subject s (track 1) stands at (0, -8)
    heading east: its body is 3 m from the entrance, within 20 ft (6.096 m).
  - opposite side: s at (0, 7) is 18 m from the entrance across the centre line (between 20 ft and
    75 ft = 22.86 m).
  - device scenes replace the street by a lane 4 (y ∈ [-10, 0], eastbound) that enters an
    intersection 6, with a stop line 7 or crosswalk 8 recorded as marking the lane's entrance; the
    entrance 3 is kept 3 m from s so the rule applies through s11.
  - the rule-set operator ranges over one small rule (`flaggerHalt`): a road user occupying a travel
    region a flagger directs to stop is required to halt. Only `branch_7` has such a flagger.
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_450_1j
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_450_1j

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- A car (a motor vehicle) at `(x, y)` with heading `h` and speed `v`. -/
def car (track : Nat) (x y : Q) (h : Vec) (v : Q) : RoadUser :=
  Build.user track [.motorVehicle] (x, y) h v (m 2, m 1, cm 75)

def highway : Structure := Build.rect 1 .highway (m (-100)) (m (-12)) (m 100) (m 12)
def centreLine : Structure :=
  { Build.rect 2 .centreLine (m (-100)) (cm (-10)) (m 100) (cm 10) with ways := some [1] }
def entranceSouth : Structure :=
  { Build.rect 3 .fireStationEntrance (m (-3)) (m (-14)) (m 3) (m (-12)) with ways := some [1] }
def entranceNorth : Structure :=
  { Build.rect 3 .fireStationEntrance (m (-3)) (m 12) (m 3) (m 14) with ways := some [1] }

/-- The street with the entrance on its south edge. -/
def street : List Structure := [highway, centreLine, entranceSouth]
/-- The street with the entrance on its north edge. -/
def streetNorth : List Structure := [highway, centreLine, entranceNorth]

/-- A lane 4 (y ∈ [-10, 0], eastbound) ending at `xEnd`, entering intersection 6. -/
def laneInto (xEnd : Q) : Structure :=
  Build.lane 4 [(m (-100), m (-10)), (xEnd, m (-10)), (xEnd, m 0), (m (-100), m 0)] Build.east
    (enters := some 6)
/-- A lane 4 (y ∈ [-10, 0], eastbound) recorded as entering no intersection. -/
def laneThrough : Structure :=
  Build.lane 4 [(m (-100), m (-10)), (m 100, m (-10)), (m 100, m 0), (m (-100), m 0)] Build.east
    (entersNone := true)
/-- Intersection 6 from `x0` to `x0 + 20`. -/
def intersectionAt (x0 : Q) : Structure :=
  Build.rect 6 .intersection x0 (m (-10)) (Q.add x0 (m 20)) (m 10)
def stopLine : Structure :=
  { Build.rect 7 .stopLine (cm 300) (m (-10)) (cm 330) (m 0) with
      entranceOf := [4], entranceObserved := true, markedBy := some .pavement }
def crosswalk : Structure :=
  { Build.rect 8 .crosswalk (m 3) (m (-10)) (m 6) (m 10) with
      entranceOf := [4], entranceObserved := true }

/-- A person directing traffic, governing lane 4. -/
def director (role : HumanRole) : Device :=
  { Build.device 1 .humanDirection [4] with humanRole := some role, humanIndication := some .stop }

/-- s standing at the south curb beside the entrance. -/
def sAtCurb : RoadUser := car 1 (m 0) (m (-8)) Build.east Q.zero

/-- A scene generator with everything fixed. -/
def still (users : List RoadUser) (structures : List Structure) (devices : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) users structures devices

/-- `forbid` (violated): s, a car, stands at the curb 3 m from a fire station's driveway entrance; no other road user is in the scene and no device or officer directs it: the duty binds s alone and it is violated. -/
def forbidTrace : Trace := still [sAtCurb] street []

/-- `permit` (compliant): s drives past the entrance at 10 m/s, 3 m from it. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 1 (m (-10 + 10 * (k : Int))) (m (-8)) Build.east (Units.metresPerSecond 10) ]
      street
      [ ]

/-- `idle` (not_applicable): s stands 50 m from the only fire station entrance. -/
def idleTrace : Trace := still [car 1 (m 55) (m (-8)) Build.east Q.zero] street []

/-- `blind` (unknown): As in forbid, but the source records no boundary for the entrance: the distance to it is unknown. -/
def blindTrace : Trace := still [sAtCurb] street []

/-- `purpose_standing_or_parking_halt` (violated): The forbid situation: s comes to rest at the curb beside the fire station's driveway entrance and stays there, no exception holding: it parks at the place, violated. -/
def purpose_standing_or_parking_haltTrace : Trace := still [sAtCurb] street []

/-- `purpose_standing_or_parking_move` (compliant): The same situation with s creeping forward past the entrance, faster than the halt tolerance: it neither stops, stands nor parks there. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 1 (m (-1 + (k : Int))) (m (-8)) Build.east (Units.metresPerSecond 1) ]
      street
      [ ]

/-- `branch_1` (violated): s stands on the far side of the highway's centre line from the entrance, 18 m from it: opposite and within 75 feet. -/
def branch_1Trace : Trace := still [car 1 (m 0) (m 7) Build.west Q.zero] street []

/-- `branch_2` (not_applicable): s stands on the entrance's own side of the centre line, 15 m from it: beyond 20 feet and not on the opposite side. -/
def branch_2Trace : Trace := still [car 1 (m (-20)) (m (-7)) Build.east Q.zero] street []

/-- `branch_3` (violated): opposite side with the centre line on s's right: s stands on the south
    side heading west, the entrance on the north edge, 18 m away. -/
def branch_3Trace : Trace := still [car 1 (m 0) (m (-7)) Build.west Q.zero] streetNorth []

/-- `branch_4` (compliant): s stands beside the entrance, held 2 m behind a standing car directly
    in its path ahead (s5, queue). -/
def branch_4Trace : Trace :=
  still [sAtCurb, car 2 (m 6) (m (-8)) Build.east Q.zero] street []

/-- `branch_5` (compliant): s stands beside the entrance while a car overtakes it closely from
    behind, 2.3 m to its side, its closest approach within the horizon (s5, conflict). -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sAtCurb
      , car 2 (m (-10 + 4 * (k : Int))) (cm (-570)) Build.east (Units.metresPerSecond 4) ]
      street
      [ ]

/-- `branch_6` (compliant): a police officer directs s's lane to stop (s7). -/
def branch_6Trace : Trace :=
  still [sAtCurb] [highway, laneThrough, entranceSouth] [director .policeOfficer]

/-- `branch_7` (compliant): a flagger directs s's lane to stop; the set's rule requires s to halt
    (s6, in compliance with law); no police officer is present. -/
def branch_7Trace : Trace :=
  still [sAtCurb] [highway, laneThrough, entranceSouth] [director .flagger]

/-- `branch_8` (compliant): s halts 1 m before the stop line of its lane, governed by a stop sign;
    the intersection is 8 m ahead (s8, stop sign at a stop line). -/
def branch_8Trace : Trace :=
  still [sAtCurb] [highway, laneInto (m 10), intersectionAt (m 10), stopLine, entranceSouth]
    [Build.sign 1 .stopSign [4]]

/-- `branch_9` (compliant): s halts 1 m before the crosswalk marking its lane's entrance, its
    signal showing circular red; the intersection is 8 m ahead (s8, red signal at a crosswalk). -/
def branch_9Trace : Trace :=
  still [sAtCurb] [highway, laneInto (m 10), intersectionAt (m 10), crosswalk, entranceSouth]
    [Build.signal 1 [4] [.circularRed]]

/-- `branch_10` (compliant): s halts 3 m before the intersection its lane enters, governed by a stop
    sign, no line or crosswalk marked (s8, at the intersection). -/
def branch_10Trace : Trace :=
  still [sAtCurb] [highway, laneInto (m 5), intersectionAt (m 5), entranceSouth]
    [Build.sign 1 .stopSign [4]]

/-- The rule the rule-set operator ranges over here: a road user on a travel region a flagger
    directs to stop is required to halt. -/
def flaggerHalt : Rule :=
  { id := "W_flagger_halt"
    laws := []
    binders := [ { name := "x", cls := .tt } ]
    applicability :=
      .existsRegion (.lit "travel_region") "r"
        (.and (.atom "rel_occupies" [.var "x", .var "r"] [])
          (.existsDevice (.lit "human_direction") "d"
            (.and (.atom "dev_human_direction_role" [.var "d", .lit "flagger"] [])
              (.and (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] [])
                (.atom "dev_governs" [.var "d", .var "r"] [])))))
    obligation := .derived "drv_motion_at_rest" [.var "x"] [.param "p.halt_speed_tolerance"]
    cases :=
      [ { name := "flagger_stop", kind := .requires .halt
          shown := .derived "drv_motion_at_rest" [.var "x"] [.param "p.halt_speed_tolerance"] } ] }

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_450_1j"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [flaggerHalt] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.region_geometry"]
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .compliant ]

end TrafficSpecWitness.NRS_484B_450_1j
