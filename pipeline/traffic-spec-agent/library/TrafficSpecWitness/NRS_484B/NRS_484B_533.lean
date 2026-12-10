/-
  Witnesses for NRS_484B_533.

  Geometry (every figure is the witness's own and appears nowhere in the rule):
  - a highway (region 100), x ∈ [−60, 60] m, y ∈ [−4, 12] m;
  - the right curb (road edge 101), a strip y ∈ [−1.25, −1.20] m along the whole highway, lying on
    the highway (`ways = [100]`);
  - the opposite edge (road edge 102), a strip y ∈ [8.90, 8.95] m, lying on the highway;
  - the car (track 1, a motor vehicle), reference point at (0, 0) heading east, half-extent
    2.25 × 0.90 × 0.75 m: its right side at y = −0.90 is 0.30 m from the curb (lateral offset of the
    curb −1.20 m, right), its left side 8.00 m from the opposite edge (offset +8.90 m, left);
  - no door open (observed), no person in or on it (count 0) unless masked;
  - three observations, 1 s apart.
  The grade is 5 % (well above the 1 % resolution) except in `idle` (0); a turned wheel is ±20°
  (well beyond the 2° resolution); a standing car has speed 0 (tolerance 0.1 m/s), a moving one 3 m/s.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_533
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_533

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def highway : Structure := Build.rect 100 .highway (m (-60)) (m (-4)) (m 60) (m 12)
def curbRight : Structure :=
  { Build.rect 101 .roadEdge (m (-60)) (cm (-125)) (m 60) (cm (-120)) with ways := some [100] }
def edgeLeft : Structure :=
  { Build.rect 102 .roadEdge (m (-60)) (cm 890) (m 60) (cm 895) with ways := some [100] }

/-- The car at instant `k`: moving at `speed` along +x from the origin. -/
def car (k : Nat) (speed : Q) (engine brake : Bool) (steer : Q) (grade : Q) (y : Q := Q.zero) : RoadUser :=
  let x : Q := Q.mul speed (Q.ofInt k)
  let u := Build.user 1 [.motorVehicle] (x, y) Build.east speed (cm 225, cm 90, cm 75) (some x)
  let u := Build.withKin u fun kin =>
    { kin with engineRunning := some engine, parkingBrake := some brake, steerAngle := some steer }
  let u := Build.withSignals u fun sg => { sg with doorsOpen := some [] }
  { u with occupants := some 0, roadGrade := some grade }

def sceneTrace (speed : Q) (engine brake : Bool) (steer : Q) (grade : Q) (y : Q := Q.zero) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car k speed engine brake steer grade y ]
      [ highway, curbRight, edgeLeft ]
      [ ]

/-- `forbid` (violated): An unoccupied car stands on a 5 % grade with its engine running, parking brake set and wheels straight. -/
def forbidTrace : Trace :=
  sceneTrace Q.zero true true Q.zero (Units.percent 5)

/-- `permit` (compliant): An unoccupied car stands on a 5 % grade, engine off, parking brake set, front wheels turned 20 degrees to the right toward the curb 0.3 m to its right; the opposite edge is 8 m to its left. -/
def permitTrace : Trace :=
  sceneTrace Q.zero false true (Units.degrees (-20)) (Units.percent 5)

/-- `idle` (not_applicable): An unoccupied car stands on a level road (grade 0). -/
def idleTrace : Trace :=
  sceneTrace Q.zero true true Q.zero Q.zero

/-- `blind` (unknown): As forbid, but the occupant count is not observed. -/
def blindTrace : Trace :=
  sceneTrace Q.zero true true Q.zero (Units.percent 5)

/-- `branch_1` (violated): As permit, but the wheels are turned to the left, away from the nearer edge. -/
def branch_1Trace : Trace :=
  sceneTrace Q.zero false true (Units.degrees 20) (Units.percent 5)

/-- `branch_2` (compliant): the car stands secured with its reference point at y = 7 m, its left side
    1.00 m from the left edge (offset +1.90 m) and its right side 7.30 m from the curb (offset
    −8.20 m), engine off, parking brake set, front wheels turned 20° to the left, toward the nearer
    edge. -/
def branch_2Trace : Trace :=
  sceneTrace Q.zero false true (Units.degrees 20) (Units.percent 5) (m 7)

/-- `purpose_standing_or_parking_halt` (violated): As forbid: the car stands unattended on the grade unsecured. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  sceneTrace Q.zero true true Q.zero (Units.percent 5)

/-- `purpose_standing_or_parking_move` (compliant): Same scene as purpose_standing_or_parking_halt (no person in or on the car, 5 % grade, engine running, wheels straight), but the car moves at 3 m/s: it is not standing, so the duty is not breached. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  sceneTrace (Units.metresPerSecond 3) true true Q.zero (Units.percent 5)

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_533"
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
  , witness "blind" blindTrace (.unknown []) ["ru.occupant_count"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .compliant
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.NRS_484B_533
