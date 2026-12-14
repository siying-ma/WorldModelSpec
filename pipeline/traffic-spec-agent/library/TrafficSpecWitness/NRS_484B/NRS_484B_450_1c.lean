/-
  Witnesses for NRS_484B_450_1c.

  Geometry (the witness's own figures; none appears in the rule): an intersection 100, the square
  (-10,-10)–(10,10) m. The subject s (track 1) is a motor vehicle, half-extents 2 m × 1 m × 0.75 m,
  heading north. Approach lane 101 runs from y = -60 to the intersection's south edge (y = -10) and
  enters 100; a stop line 102 (y -11..-10) or a crosswalk 103 (y -14..-12) marks its entrance. For
  the adjacent-intersection scene, a short link lane 104 (y 10..14) enters a second intersection 105
  (y 14..34). Every trace holds three scenes, 1 s apart. Occupancy is derived from the polygons.
  The run's reading: halt tolerance 0.1 m/s, queue gap 4 m, conflict horizon 3 s, clearance 2.5 m,
  stop-point tolerance 5 m; each scene keeps or breaks them by a clear margin.

  `requiredBy halt` ranges over one small member rule written here (`memberHaltOnCrossing`): a road
  user on a railway-crossing region is required to halt. It is engaged in `branch_4` only.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_450_1c
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_450_1c

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def car : Q × Q × Q := (m 2, m 1, cm 75)

/-- The intersection the subject halts in. -/
def isec : Structure := Build.rect 100 .intersection (m (-10)) (m (-10)) (m 10) (m 10)

/-- The approach lane entering the intersection from the south. -/
def approach : Structure :=
  Build.lane 101 [(m (-2), m (-60)), (m 2, m (-60)), (m 2, m (-10)), (m (-2), m (-10))] Build.north
    (enters := some 100)

/-- s at rest at a point. -/
def restAt (x y : Q) : RoadUser := Build.user 1 [.motorVehicle] (x, y) Build.north Q.zero car

/-- The member rule `requiredBy halt` ranges over: a road user on a railway crossing must halt. -/
def memberHaltOnCrossing : Rule :=
  { id := "W_halt_on_railway_crossing"
    laws := []
    binders := [ { name := "a", cls := .tt } ]
    applicability := .existsRegion (.lit "railway_crossing") "r" (.atom "rel_occupies" [.var "a", .var "r"] [])
    obligation := .derived "drv_motion_at_rest" [.var "a"] [.param "p.halt_speed_tolerance"]
    cases :=
      [ { name := "halt_on_crossing"
          kind := .requires .halt
          shown := .derived "drv_motion_at_rest" [.var "a"] [.param "p.halt_speed_tolerance"] } ] }

/-- `forbid` (violated): s, a car, is at rest (speed 0) in the middle of an intersection; no other road user is in the scene, no police officer directs traffic and no device governs its region: the halt within the intersection violates the duty, which binds s alone. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [ restAt Q.zero Q.zero ] [ isec ] [ ]

/-- `permit` (compliant): s drives through the intersection at 8 m/s: it is not at rest, so the duty is met. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (Q.zero, m (-8 + 8 * (k : Int))) Build.north (Units.metresPerSecond 8) car ]
      [ isec ] [ ]

/-- `idle` (not_applicable): s is at rest in a lane 80 m from the nearest intersection; its footprint overlaps no intersection. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [ restAt Q.zero (m (-90)) ]
      [ isec, Build.lane 101 [(m (-2), m (-150)), (m 2, m (-150)), (m 2, m (-10)), (m (-2), m (-10))]
          Build.north (enters := some 100) ] [ ]

/-- `blind` (unknown): s is at rest near an intersection but the source does not record whether its footprint overlaps the intersection: whether the duty applies is unknown. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [ restAt Q.zero (m (-9)) ] [ isec, approach ] [ ]

/-- `purpose_standing_or_parking_halt` (violated): s, a car, comes to rest inside an empty intersection with no other road user, officer or device in the scene and stays there: it remains at rest within the intersection, which the rule forbids. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [ restAt Q.zero Q.zero ] [ isec ] [ ]

/-- `purpose_standing_or_parking_move` (compliant): in the same intersection and scene, s creeps through at 1 m/s, above p.halt_speed_tolerance, without halting: it does not remain at rest there. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (Q.zero, m (-1 + (k : Int))) Build.north (Units.metresPerSecond 1) car ]
      [ isec ] [ ]

/-- `branch_1` (compliant): s is at rest inside the intersection waiting to turn left while an oncoming car approaches it within p.conflict_horizon to a closest-approach centre distance below p.conflict_clearance: the halt avoids the conflict.
    The oncoming car (track 2) runs south at 10 m/s, 2.2 m to s's right, from 25 m ahead: closest
    approach 2.5, 1.5, 0.5 s ahead at a centre distance of 2.2 m; it is never in s's path ahead
    (lateral 2.2 m > 2 m). -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ restAt Q.zero Q.zero
      , Build.user 2 [.motorVehicle] (cm 220, m (25 - 10 * (k : Int))) Build.south (Units.metresPerSecond 10) car ]
      [ isec ] [ ]

/-- `branch_2` (compliant): s is at rest inside the intersection while a police officer's direction with indication stop governs the intersection region its footprint overlaps. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [ restAt Q.zero Q.zero ] [ isec ]
      [ { Build.device 200 .humanDirection [100] with
            humanRole := some .policeOfficer, humanIndication := some .stop } ]

/-- `branch_3` (compliant): s is at rest in the intersection behind a halted car 3 m ahead in its path
    (gap at most p.queue_standstill_gap): it is held in place by the queue. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ restAt Q.zero Q.zero
      , Build.user 2 [.motorVehicle] (Q.zero, m 7) Build.north Q.zero car ]
      [ isec ] [ ]

/-- `branch_4` (compliant): s is at rest in the intersection on a railway crossing, where a member rule
    of the set requires it to halt: the halt is in compliance with law. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [ restAt Q.zero Q.zero ]
      [ isec, Build.rect 300 .railwayCrossing (m (-10)) (m (-3)) (m 10) (m 3) ] [ ]

/-- `branch_5` (compliant): s is at rest at the south edge of the intersection in approach lane 101,
    which a stop sign governs; its body touches the stop line marking 101's entrance. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [ restAt Q.zero (m (-10)) ]
      [ isec, approach
      , { Build.rect 102 .stopLine (m (-2)) (m (-11)) (m 2) (m (-10)) with
            entranceOf := [101], entranceObserved := true } ]
      [ Build.sign 201 .stopSign [101] ]

/-- `branch_6` (compliant): as branch_5, but a signal head showing circular red governs 101 and a
    crosswalk marks its entrance, which s's body reaches. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [ restAt Q.zero (m (-10)) ]
      [ isec, approach
      , { Build.rect 103 .crosswalk (m (-2)) (m (-14)) (m 2) (m (-12)) with
            entranceOf := [101], entranceObserved := true } ]
      [ Build.signal 202 [101] [.circularRed] ]

/-- `branch_7` (compliant): s is at rest straddling the north edge of intersection 100 and link lane
    104, which enters intersection 105 2 m ahead of s's front; a flashing red head governs 104, and s
    halts within p.stop_point_tolerance of 105 without overlapping it. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [ restAt Q.zero (m 10) ]
      [ isec
      , Build.lane 104 [(m (-2), m 10), (m 2, m 10), (m 2, m 14), (m (-2), m 14)] Build.north
          (enters := some 105)
      , Build.rect 105 .intersection (m (-10)) (m 14) (m 10) (m 34) ]
      [ Build.signal 203 [104] [.flashingRed] ]

/-- `branch_8` (compliant): s is at rest in the intersection, which a railway signal with flashing
    lights (gate up) governs. -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [ restAt Q.zero Q.zero ] [ isec ]
      [ { Build.device 204 .railwaySignalOrGate [100] with railLights := some .flashing, gate := some .up } ]

/-- `branch_9` (compliant): s is at rest in the intersection, which a railway gate that is down
    (lights dark) governs. -/
def branch_9Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [ restAt Q.zero Q.zero ] [ isec ]
      [ { Build.device 205 .railwaySignalOrGate [100] with railLights := some .dark, gate := some .down } ]

/-- `branch_10` (compliant): no lanes are recorded; s is at rest at the south edge of the
    intersection on roadway segment 106, recorded as a directed approach entering 100, which a stop
    sign governs; s's body touches the stop line marking 106's entrance. -/
def branch_10Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [ restAt Q.zero (m (-10)) ]
      [ isec
      , { Build.rect 106 .roadway (m (-6)) (m (-60)) (m 6) (m (-10)) with
            lane := some { direction := some Build.north, entersIntersection := some 100 } }
      , { Build.rect 102 .stopLine (m (-6)) (m (-11)) (m 6) (m (-10)) with
            entranceOf := [106], entranceObserved := true } ]
      [ Build.sign 206 .stopSign [106] ]

/-- `branch_11` (violated): as branch_10, but s also occupies approach lane 101, which enters the
    intersection and which no device governs; the stop sign and the stop line are recorded for the
    roadway segment 106 beneath it only. The lane decides s's approach (lane-first), so the roadway's
    sign excuses nothing and the halt within the intersection violates the duty. -/
def branch_11Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [ restAt Q.zero (m (-10)) ]
      [ isec, approach
      , { Build.rect 106 .roadway (m (-6)) (m (-60)) (m 6) (m (-10)) with
            lane := some { direction := some Build.north, entersIntersection := some 100 } }
      , { Build.rect 102 .stopLine (m (-6)) (m (-11)) (m 6) (m (-10)) with
            entranceOf := [106], entranceObserved := true } ]
      [ Build.sign 206 .stopSign [106] ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_450_1c"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [memberHaltOnCrossing] }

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
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .compliant
  , witness "branch_11" branch_11Trace .violated ]

end TrafficSpecWitness.NRS_484B_450_1c
