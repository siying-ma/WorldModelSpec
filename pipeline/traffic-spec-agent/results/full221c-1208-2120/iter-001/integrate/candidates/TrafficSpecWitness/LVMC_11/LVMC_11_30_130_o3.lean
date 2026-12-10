/-
  Witnesses for LVMC_11_30_130_o3.

  Geometry (the witness's own figures, none in the rule): a roadway 10 (x −50…200 m, y −5…5 m).
  s (track 1) is a motor vehicle, half-extent 2.4 × 0.9 m, heading east along y = 0. The child
  (track 2) is a pedestrian and a child, half-extent 0.25 × 0.25 m, inside the roadway polygon.
  Two observations, 0 and 500 ms. Visibility of 2 from 1 is supplied (Core cannot compute it);
  contact and occupancy are computed from the bodies.

  forbid: s at 9 m/s (x = 0, then 4.5 m), not braking; the child 12 m ahead at y = −3 running north
  at 3 m/s. Closest approach under constant velocities after 1.3 s (then 0.8 s), centre distance
  about 0.95 m: within the 3 s horizon, below the 3 m clearance, by a clear margin. Not at rest
  (9 m/s ≫ 0.1 m/s), acceleration 0 > −1.5 m/s²: violated.
  permit: as forbid, s braking at −4 m/s² (9 m/s, then 7 m/s at x = 4.0 m): compliant.
  idle: as forbid with an adult pedestrian (no child class): not applicable.
  blind: as forbid, rel.visible masked: unknown.
  branch_1: s at rest (speed 0), the child walking north at 2 m/s on x = 2.8 m (its body clear of
  s's front at 2.4 m); closest centre distance 2.8 m < 3 m within 1.5 s: applicable; at rest:
  compliant (exercises drv.motion.at_rest).
  branch_2: s at rest, a standing child against its front (centre 2.5 m ahead, bodies overlapping),
  no relative motion (no approach): applicable by the contact alone, violated by it.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_30_130_o3
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_30_130_o3

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def roadway : Structure := Build.rect 10 .roadway (m (-50)) (m (-5)) (m 200) (m 5)

def vehicle (x : Q) (speed : Q) (accel : Q) : RoadUser :=
  Build.withKin (Build.user 1 [.motorVehicle] (x, Q.zero) Build.east speed (cm 240, cm 90, cm 75))
    (fun k => { k with accelLongitudinal := some accel })

def walker (classes : List RoadUserClass) (pos : Vec) (speed : Q) : RoadUser :=
  Build.withKin (Build.user 2 classes pos Build.north speed (cm 25, cm 25, cm 60))
    (fun k => { k with accelLongitudinal := some Q.zero })

def visibleRel : MeasuredRelation := Build.relation 1 2 (fun r => { r with visible := some true })

def child : List RoadUserClass := [.pedestrian, .child]
def adult : List RoadUserClass := [.pedestrian]

/-- The crossing of forbid: s keeping 9 m/s, a road user of `cls` running north at 3 m/s from
    (12, −3). -/
def crossing (cls : List RoadUserClass) (sx : Nat → Q) (sv : Nat → Q) (sa : Q) : Trace :=
  Build.trace 2 0 (Units.milliseconds 500) fun k t =>
    Build.withRelations
      (Build.scene t (some 1)
        [ vehicle (sx k) (sv k) sa
        , walker cls (m 12, Q.add (m (-3)) (cm (150 * (k : Int)))) (Units.metresPerSecond 3) ]
        [ roadway ]
        [ ])
      [ visibleRel ]

/-- `forbid` (violated): a visible child runs onto the roadway 12 m ahead of s at 9 m/s; s keeps its speed, closest approach within the horizon below the clearance. -/
def forbidTrace : Trace :=
  crossing child (fun k => cm (450 * (k : Int))) (fun _ => Units.metresPerSecond 9)
    (Units.metresPerSecondSq 0)

/-- `permit` (compliant): as forbid, s brakes at 4 m/s^2. -/
def permitTrace : Trace :=
  crossing child (fun k => cm (400 * (k : Int))) (fun k => Units.metresPerSecond (9 - 2 * (k : Int)))
    (Units.metresPerSecondSq (-4))

/-- `idle` (not_applicable): an adult pedestrian, no child, crosses ahead of s. -/
def idleTrace : Trace :=
  crossing adult (fun k => cm (450 * (k : Int))) (fun _ => Units.metresPerSecond 9)
    (Units.metresPerSecondSq 0)

/-- `blind` (unknown): as forbid, whether the child is visible from s is not observed. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): s at rest; a visible child walks north on x = 2.8 m, its centre passing
    2.8 m from s's within the horizon, bodies clear: applicable, at rest complies. -/
def branch1Trace : Trace :=
  Build.trace 2 0 (Units.milliseconds 500) fun k t =>
    Build.withRelations
      (Build.scene t (some 1)
        [ vehicle Q.zero (Units.metresPerSecond 0) (Units.metresPerSecondSq 0)
        , walker child (cm 280, Q.add (m (-3)) (m (k : Int))) (Units.metresPerSecond 2) ]
        [ roadway ]
        [ ])
      [ visibleRel ]

/-- `branch_2` (violated): s at rest with a visible standing child against its front, bodies
    overlapping, no approach: applicable by the contact, violated by it. -/
def branch2Trace : Trace :=
  Build.trace 2 0 (Units.milliseconds 500) fun _k t =>
    Build.withRelations
      (Build.scene t (some 1)
        [ vehicle Q.zero (Units.metresPerSecond 0) (Units.metresPerSecondSq 0)
        , walker child (cm 250, Q.zero) (Units.metresPerSecond 0) ]
        [ roadway ]
        [ ])
      [ visibleRel ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_30_130_o3"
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
  , witness "blind" blindTrace (.unknown []) ["rel.visible"]
  , witness "branch_1" branch1Trace .compliant
  , witness "branch_2" branch2Trace .violated ]

end TrafficSpecWitness.LVMC_11_30_130_o3
