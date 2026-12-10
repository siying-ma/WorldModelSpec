/-
  Witnesses for NRS_484B_450_1a.

  Geometry (x east, y north, metres; every figure here is the witness's own):
  - sidewalk 10: the strip x ∈ [-50, 50], y ∈ [0, 4];
  - lane 11: an eastbound lane x ∈ [-50, 50], y ∈ [-4, 0], just south of the sidewalk;
  - lane 12: a southbound approach lane x ∈ [-2, 2] below the sidewalk, entering intersection 13;
    stop line 14 and crosswalk 15 mark its entrance where a scene builds them.
  - s (track 1) is a passenger car, half-extents 2.4 × 0.9 × 0.75 m. Heading south at (0, 1.5) its
    body spans y ∈ [-0.9, 3.9]: its rear on the sidewalk, its front past the sidewalk's south edge.
  - Instants: three observations 1 s apart.

  Reading values the scenes break or keep (from the run's reading): halt tolerance 0.1 m/s (s at
  rest has speed 0, a moving s 1.5 m/s); queue gap 4 m (pedestrian 1.3 m ahead); conflict horizon
  3 s and clearance 2.5 m (car closing at 5 m/s, closest approach at most 2.8 s ahead, at a centre
  distance of 2 m); stop-point tolerance 5 m (marks 2.1–2.3 m from s's body, an intersection
  11 m away where it must not count).

  The rule reads `requiredBy`: each witness names one small member rule (`flaggerHalt`): a vehicle
  is required to halt where a flagger's stop direction governs a travel region it occupies. Its case
  holds only in `branch_3`.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_450_1a
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_450_1a

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (cm 240, cm 90, cm 75)
def pedExtent : Q × Q × Q := (cm 30, cm 30, cm 90)

def sidewalk : Structure := Build.rect 10 .sidewalk (m (-50)) (m 0) (m 50) (m 4)
def laneE : Structure :=
  Build.lane 11 [(m (-50), m (-4)), (m 50, m (-4)), (m 50, m 0), (m (-50), m 0)] Build.east
/-- The southbound approach lane 12 from the sidewalk's south edge down to `yEnd`, entering 13. -/
def laneS (yEnd : Q) : Structure :=
  Build.lane 12 [(m (-2), yEnd), (m 2, yEnd), (m 2, m 0), (m (-2), m 0)] Build.south (enters := some 13)
def intersection (yTop : Q) : Structure := Build.rect 13 .intersection (m (-12)) (m (-30)) (m 12) yTop
def stopLine : Structure :=
  { Build.rect 14 .stopLine (m (-2)) (cm (-350)) (m 2) (cm (-320)) with
    entranceOf := [12], entranceObserved := true }
def crosswalk (y0 y1 : Q) : Structure :=
  { Build.rect 15 .crosswalk (m (-2)) y0 (m 2) y1 with
    entranceOf := [12], entranceObserved := true, marked := some true }

/-- s at rest heading south across the sidewalk edge, at (0, 1.5). -/
def sAcross : RoadUser := Build.user 1 [.motorVehicle] (Q.zero, cm 150) Build.south Q.zero carExtent

/-- A person directing traffic, giving stop, over the lane 11. -/
def director (role : HumanRole) : Device :=
  { Build.device 20 .humanDirection [11] with humanRole := some role, humanIndication := some .stop }

/-- The member rule the `requiredBy` reads: a vehicle halts where a flagger's stop direction
    governs a travel region it occupies. -/
def flaggerStop : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (.atom "rel_occupies" [.var "x", .var "c"] [])
      (.existsDevice (.lit "human_direction") "h"
        (.and (.atom "dev_governs" [.var "h", .var "c"] [])
          (.and (.atom "dev_human_direction_role" [.var "h", .lit "flagger"] [])
                (.atom "dev_human_direction_indication" [.var "h", .lit "stop"] [])))))

def flaggerAtRest : Formula := .derived "drv_motion_at_rest" [.var "x"] [.param "p.halt_speed_tolerance"]

def flaggerHalt : Rule :=
  { id := "member_flagger_halt"
    laws := []
    binders := [{ name := "x", cls := .tt }]
    applicability := .tt
    obligation := .implies flaggerStop flaggerAtRest
    cases := [{ name := "flagger_stop", kind := .requires .halt, shown := flaggerAtRest, when := flaggerStop }] }

/-- `forbid` (violated): s, a passenger car, is at rest with its footprint on a sidewalk; no other road user, police officer or device is in the scene and no rule requires it to halt, so the duty binds s alone. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (Q.zero, m 2) Build.east Q.zero carExtent ]
      [ sidewalk ]
      [ ]

/-- `permit` (compliant): s crosses the sidewalk at a driveway at walking speed, never at rest. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (Q.zero, Q.sub (m 6) (Q.mul (cm 150) (Q.ofInt k))) Build.south
          (cm 150) carExtent ]
      [ sidewalk, laneE ]
      [ ]

/-- `idle` (not_applicable): s is at rest in a travel lane; its footprint overlaps no sidewalk. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (Q.zero, m (-2)) Build.east Q.zero carExtent ]
      [ sidewalk, laneE ]
      [ ]

/-- `blind` (unknown): s is on the sidewalk, its speed unobserved. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (Q.zero, m 2) Build.east Q.zero carExtent ]
      [ sidewalk ]
      [ ]

/-- `branch_1` (compliant): s, leaving a driveway, is at rest across the sidewalk while a pedestrian walks in its path ahead at a body gap below p.queue_standstill_gap. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (Q.zero, m 5) Build.south Q.zero carExtent
      , Build.user 2 [.pedestrian] (Q.add (cm (-50)) (Q.mul (cm 50) (Q.ofInt k)), m 1) Build.east
          (cm 50) pedExtent ]
      [ sidewalk ]
      [ ]

/-- `branch_2` (compliant): s is at rest with its rear on the sidewalk while a police officer's stop direction governs the lane its front overlaps. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ sAcross ]
      [ sidewalk, laneE ]
      [ director .policeOfficer ]

/-- `branch_3` (compliant): as `branch_2`, but the direction is a flagger's: no police officer
    directs s, yet a rule of the library (the member) requires it to halt — in compliance with law. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ sAcross ]
      [ sidewalk, laneE ]
      [ director .flagger ]

/-- `branch_4` (compliant): s at rest, rear on the sidewalk, in the approach lane a stop sign
    governs, its front 2.3 m short of the stop line marking that lane's entrance. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ sAcross ]
      [ sidewalk, laneS (m (-12)), intersection (m (-12)), stopLine ]
      [ Build.sign 21 .stopSign [12] ]

/-- `branch_5` (compliant): s at rest across the sidewalk edge while a car in the road closes on it
    at 5 m/s, closest approach of the centres 2 m within the horizon, not yet in its path ahead. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sAcross
      , Build.user 3 [.motorVehicle] (Q.add (m (-14)) (Q.mul (m 5) (Q.ofInt k)), cm (-50)) Build.east
          (m 5) carExtent ]
      [ sidewalk ]
      [ ]

/-- `branch_6` (compliant): s at rest, rear on the sidewalk, in the approach lane a signal head
    showing circular red governs, its front 2.1 m short of the crosswalk marking that entrance. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ sAcross ]
      [ sidewalk, laneS (m (-12)), intersection (m (-12)), crosswalk (m (-6)) (m (-3)) ]
      [ Build.signal 22 [12] [.circularRed] ]

/-- `branch_7` (violated): as `branch_6`, but s's front stands on the crosswalk marking the
    entrance: the halt is not where the red signal fixes it. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ sAcross ]
      [ sidewalk, laneS (m (-12)), intersection (m (-12)), crosswalk (m (-3)) (cm (-50)) ]
      [ Build.signal 22 [12] [.circularRed] ]

/-- `branch_8` (compliant): s at rest in the approach lane a stop sign governs, no line or
    crosswalk marked, its front 2.1 m short of the intersection the lane enters. -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ sAcross ]
      [ sidewalk, laneS (m (-3)), intersection (m (-3)) ]
      [ Build.sign 21 .stopSign [12] ]

/-- `branch_9` (violated): as `branch_8`, but s's front reaches into the intersection the lane
    enters: past the place the stop sign fixes. -/
def branch_9Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ sAcross ]
      [ sidewalk, laneS (cm (-50)), intersection (cm (-50)) ]
      [ Build.sign 21 .stopSign [12] ]

/-- `purpose_standing_or_parking_halt` (violated): s comes to rest with its footprint on a sidewalk; no other road user, police officer or device is in the scene. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (Q.zero, m 3) Build.south Q.zero carExtent ]
      [ sidewalk ]
      [ ]

/-- `purpose_standing_or_parking_move` (compliant): The same situation, but s keeps moving across the sidewalk at walking speed without halting. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (Q.zero, Q.sub (cm 450) (Q.mul (cm 150) (Q.ofInt k))) Build.south
          (cm 150) carExtent ]
      [ sidewalk ]
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_450_1a"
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
  , witness "blind" blindTrace (.unknown []) ["kin.speed"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .violated
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .violated
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.NRS_484B_450_1a
