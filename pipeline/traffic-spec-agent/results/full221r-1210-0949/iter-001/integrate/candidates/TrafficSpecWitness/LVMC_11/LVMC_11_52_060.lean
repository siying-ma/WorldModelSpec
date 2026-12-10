/-
  Witnesses for LVMC_11_52_060.

  Geometry (every figure is the witness's own and appears nowhere in the rule):
  - a highway (region 12) from x = −50 m to 50 m, y = −3 m to 10 m;
  - the curb, a road edge (region 10), a strip from y = −0.2 m to 0 along x, its reference point
    (0, 0), lying on the highway;
  - one lane (region 11), y = 0 to 3.5 m, direction east, reference point (0, 1.75), lying on the
    highway. The street side of the curb is north (+y), so a body's reach is the y of its farthest
    point.
  - s (track 1): a truck 9 m × 2.5 m or a car 4.5 m × 1.8 m.
  Instants: three scenes, one second apart. The reading's p.curb_standing_reach is 0.6 m and
  p.halt_speed_tolerance 0.1 m/s; fifteen feet is 4.572 m.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_060
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_060

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The street: the curb edge, the curb lane and the highway they lie on. -/
def street : List Structure :=
  [ { Build.rect 10 .roadEdge (m (-50)) (cm (-20)) (m 50) Q.zero with
        position := some (Q.zero, Q.zero), ways := some [12] }
  , { Build.lane 11 [(m (-50), Q.zero), (m 50, Q.zero), (m 50, cm 350), (m (-50), cm 350)] Build.east with
        position := some (Q.zero, cm 175), ways := some [12] }
  , Build.rect 12 .highway (m (-50)) (m (-3)) (m 50) (m 10) ]

/-- The 9 m truck perpendicular to the curb, rear 0.2 m from it: centre y = 0.2 + 4.5. -/
def truckAtCurb (speed : Q) (y : Q) : RoadUser :=
  Build.user 1 [.truck] (Q.zero, y) Build.north speed (cm 450, cm 125, cm 150)

/-- `forbid` (violated): s, a 9 m truck, is at rest perpendicular to the curb with its rear 0.2 m from the curb, so its front reaches about 9.2 m into the street. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ truckAtCurb Q.zero (cm 470) ]
      street
      [ ]

/-- `permit` (compliant): s, a 4.5 m car, is at rest parallel to the curb 0.3 m from it, reaching about 2.1 m into the street. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (Q.zero, cm 120) Build.east Q.zero (cm 225, cm 90, cm 75) ]
      street
      [ ]

/-- `idle` (not_applicable): s moves along the curb lane at 8 m/s. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m (8 * Int.ofNat k), cm 175) Build.east (Units.metresPerSecond 8)
          (cm 225, cm 90, cm 75) ]
      street
      [ ]

/-- `blind` (unknown): s, a 9 m truck, is at rest at the curb but its heading is not observed.
    Core measures a body without a footprint (heading unobserved) from its reference point, so the
    truck is placed backed perpendicular over the curb, its centre 0.3 m into the street (within
    p.curb_standing_reach of the edge): it stands at the curb on either reading, and only the
    heading decides its reach (4.8 m perpendicular, 1.55 m parallel). -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ truckAtCurb Q.zero (cm 30) ]
      street
      [ ]

/-- `purpose_standing_or_parking_halt` (violated): s, a 9 m truck, is at rest perpendicular to the curb, its rear 0.2 m from it. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ truckAtCurb Q.zero (cm 470) ]
      street
      [ ]

/-- `purpose_standing_or_parking_move` (not_applicable): The same scene, s backing away from the curb at 1 m/s. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ truckAtCurb (Units.metresPerSecond 1) (Q.add (cm 470) (m (Int.ofNat k))) ]
      street
      [ ]

/-- `branch_1` (not_applicable): s, a 4.5 m car, is at rest in the curb lane 1.5 m from the curb:
    it does not stand at the curb. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (Q.zero, cm 240) Build.east Q.zero (cm 225, cm 90, cm 75) ]
      street
      [ ]

/-- `branch_2` (compliant): s, a 4.5 m car, is at rest parallel to the curb 0.3 m from it (reach
    2.1 m); a lane of another way (region 21, on highway 22) lies under it beside the curb, and the
    curb's own highway's lane (region 11) begins 2.5 m out: the curb's axis is read from the lane of
    the curb's highway, not from the nearer lane of the other way. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (Q.zero, cm 120) Build.east Q.zero (cm 225, cm 90, cm 75) ]
      [ { Build.rect 10 .roadEdge (m (-50)) (cm (-20)) (m 50) Q.zero with
            position := some (Q.zero, Q.zero), ways := some [12] }
      , { Build.lane 11 [(m (-50), cm 250), (m 50, cm 250), (m 50, m 6), (m (-50), m 6)] Build.east with
            position := some (Q.zero, cm 425), ways := some [12] }
      , Build.rect 12 .highway (m (-50)) (m (-3)) (m 50) (m 10)
      , { Build.lane 21 [(m (-50), Q.zero), (m 50, Q.zero), (m 50, cm 250), (m (-50), cm 250)] Build.east with
            position := some (Q.zero, cm 125), ways := some [22] }
      , Build.rect 22 .highway (m (-50)) Q.zero (m 50) (cm 250) ]
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_52_060"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.heading"]
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .notApplicable
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .compliant ]

end TrafficSpecWitness.LVMC_11_52_060
