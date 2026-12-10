/-
  Witnesses for LVMC_11_30_030.

  Geometry (every figure is the witness's own and appears nowhere in the rule):
  - a marked crosswalk (region 10), the rectangle x ∈ [5, 9] m, y ∈ [-7, 7] m, lying across an
    eastbound carriageway;
  - v (track 2), a motor vehicle heading east at rest (speed 0) at (0.5, 0): half-length 2.5 m, so
    its body spans x ∈ [-2, 3]; its front is 2 m short of the crosswalk (stop-point tolerance 5 m);
  - s (track 1), a motor vehicle heading east in the adjacent lane at y = 3.5 m, same half-extents:
    at t=0 s at x = -10 (body [-12.5, -7.5], wholly behind v), at t=1 s at x = 0.5 (abreast of v),
    at t=2 s at x = 12 (body [9.5, 14.5], wholly ahead of v, beyond the crosswalk);
  - p (track 3), a pedestrian walking north at x = 7 on the crosswalk (y = -3, -2, -1).
  Instants t = 0, 1, 2 s; occupancy is derived from the footprints.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_30_030
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_30_030

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- A motor vehicle heading east. -/
def car (track : TrackId) (x y : Q) (speed : Q) : RoadUser :=
  Build.user track [.motorVehicle] (x, y) Build.east speed (cm 250, m 1, cm 75)

/-- The pedestrian, heading north. -/
def walker (x y : Q) : RoadUser :=
  Build.user 3 [.pedestrian] (x, y) Build.north (Units.metresPerSecond 1) (cm 30, cm 30, cm 90)

/-- The marked crosswalk. -/
def crosswalk : Structure :=
  { Build.rect 10 .crosswalk (m 5) (m (-7)) (m 9) (m 7) with marked := some true }

/-- The stopped vehicle v. -/
def stopped : RoadUser := car 2 (cm 50) (m 0) (m 0)

/-- s passing: wholly behind, abreast, wholly ahead. -/
def sPassing (k : Nat) : RoadUser :=
  match k with
  | 0 => car 1 (m (-10)) (cm 350) (Units.metresPerSecond 10)
  | 1 => car 1 (cm 50) (cm 350) (Units.metresPerSecond 11)
  | _ => car 1 (m 12) (cm 350) (Units.metresPerSecond 11)

/-- s halting abreast of v and staying there. -/
def sHalting (k : Nat) : RoadUser :=
  match k with
  | 0 => car 1 (m (-10)) (cm 350) (Units.metresPerSecond 10)
  | _ => car 1 (cm 50) (cm 350) (m 0)

/-- The pedestrian on the crosswalk. -/
def pedOn (k : Nat) : RoadUser := walker (m 7) (m (Int.ofNat k - 3))

/-- `forbid` (violated): v is at rest 2 m short of a marked crosswalk on which a pedestrian walks; s, in the adjacent lane travelling the same way, is wholly behind v at t=0 s, abreast at t=1 s and wholly ahead of v at t=2 s while v is still at rest and the pedestrian on the crosswalk. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sPassing k, stopped, pedOn k ]
      [ crosswalk ]
      [ ]

/-- `permit` (compliant): as forbid, but s halts abreast of v and stays there; it never draws ahead while the pedestrian is on the crosswalk. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sHalting k, stopped, pedOn k ]
      [ crosswalk ]
      [ ]

/-- `idle` (not_applicable): s travels alone on the road; no other vehicle and no pedestrian are in the scene. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sPassing k ]
      [ crosswalk ]
      [ ]

/-- `blind` (unknown): as forbid, but whether the pedestrian's footprint overlaps the crosswalk is not observed at t=2 s. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sPassing k, stopped, pedOn k ]
      [ crosswalk ]
      [ ]

/-- `branch_1` (not_applicable): as forbid, but the crosswalk is empty: v is at rest with no pedestrian on it when s draws ahead (the pedestrian waits on the kerb at (7, -9), off the crosswalk). -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sPassing k, stopped, { walker (m 7) (m (-9)) with kin := { (walker (m 7) (m (-9))).kin with speed := some (m 0), velocity := some (m 0, m 0) } } ]
      [ crosswalk ]
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_30_030"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, 2000)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"]
  , witness "branch_1" branch_1Trace .notApplicable ]

end TrafficSpecWitness.LVMC_11_30_030
