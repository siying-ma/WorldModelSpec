/-
  Witnesses for NRS_484B_113_2.

  Geometry (the witness's own figures, none of them in the rule): an intersection is the square
  x ∈ [0, 20] m, y ∈ [-10, 10] m; a crosswalk is the strip x ∈ [-6, -1] m, y ∈ [-10, 10] m on its
  west approach. Car 1 is a motor vehicle 4 m long and 2 m wide (half-extent 2 × 1 × 1 m) on
  y = 0, its body pointing east throughout; a reversing car has its velocity pointing west.
  Scenes are 1 s apart; occupancy is derived from the footprints. Every scene is declared within
  city limits. Reading: p.halt_speed_tolerance 0.1 m/s, p.yaw_rate_resolution 1 deg/s.

  forbid   reverses at 1.5 m/s from x = 24.5 m: footprint 22.5–26.5, 21–25, 19.5–23.5 — enters the
           intersection at the third scene; yaw rate 0.
  permit   drives forward at 5 m/s, x = -10, -5, 0, 5: over the crosswalk, then the intersection.
  idle     reverses at 1.5 m/s on a lane at x ≈ 100 m, far from both regions.
  blind    stands over the crosswalk (x = -3, footprint -5…-1, clear of the intersection), its
           velocity masked.
  branch_1 reverses at 1 m/s over a mid-block crosswalk (no intersection in the scene).
  branch_2 one scene: reverses at 1 m/s at x = 12 m inside the intersection (no entry is read at
           the first observation), yaw rate 15 deg/s, no crosswalk in the scene. A single scene,
           so no interval exists over which the yaw rate would have to turn the heading.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_113_2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_113_2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def cityLimits : List (AsmId × Bool) := [("asm.within_city_limits", true)]

def intersection : Structure := Build.rect 10 .intersection (m 0) (m (-10)) (m 20) (m 10)
def crosswalk : Structure := Build.rect 11 .crosswalk (m (-6)) (m (-10)) (m (-1)) (m 10)
def farLane : Structure := Build.rect 12 .lane (m 50) (m (-2)) (m 150) (m 2)

/-- Car 1 on y = 0, body pointing east, velocity `vEast` (m/s, negative westward), speed `spd`,
    yaw rate `yaw` (deg/s). -/
def car (x : Q) (vEast spd yaw : Q) : RoadUser :=
  Build.withKin (Build.user 1 [.motorVehicle] (x, Q.zero) Build.east spd (m 2, m 1, m 1))
    fun k => { k with velocity := some (vEast, Q.zero), speed := some spd, yawRate := some yaw }

/-- `forbid` (violated): A car reverses at 1.5 m/s, its velocity opposite its heading, and its footprint enters an intersection at this observation. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (cm (2450 - 150 * (k : Int))) (cm (-150)) (cm 150) Q.zero ]
      [ intersection, crosswalk ]
      []
      (assumptions := cityLimits)

/-- `permit` (compliant): A car drives forward into the intersection and across the crosswalk. -/
def permitTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (m (-10 + 5 * (k : Int))) (m 5) (m 5) Q.zero ]
      [ intersection, crosswalk ]
      []
      (assumptions := cityLimits)

/-- `idle` (not_applicable): A car reverses along a lane far from any intersection or crosswalk. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (cm (10000 - 150 * (k : Int))) (cm (-150)) (cm 150) Q.zero ]
      [ intersection, crosswalk, farLane ]
      []
      (assumptions := cityLimits)

/-- `blind` (unknown): A car's footprint overlaps a crosswalk; its velocity is unobserved. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car (m (-3)) Q.zero Q.zero Q.zero ]
      [ intersection, crosswalk ]
      []
      (assumptions := cityLimits)

/-- `branch_1` (violated): A car reverses at 1 m/s with its footprint over a crosswalk outside any intersection. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (cm (-250 - 100 * (k : Int))) (m (-1)) (m 1) Q.zero ]
      [ crosswalk ]
      []
      (assumptions := cityLimits)

/-- `branch_2` (violated): Within a city, a car already inside an intersection reverses at 1 m/s while turning at 15 deg/s around the corner. -/
def branch_2Trace : Trace :=
  Build.trace 1 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car (m 12) (m (-1)) (m 1) (Units.degrees 15) ]
      [ intersection ]
      []
      (assumptions := cityLimits)

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_113_2"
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
  , witness "blind" blindTrace (.unknown []) ["kin.velocity"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .violated ]

end TrafficSpecWitness.NRS_484B_113_2
