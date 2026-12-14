/-
  Witnesses for LVMC_11_22_090_o1.

  Geometry: a parked car (track 1, motor vehicle) stands at the origin facing east, half-length
  2.5 m, half-width 1 m, speed zero. Three observations at 1 s spacing (t = 0, 1000, 2000 ms): its
  doors are all closed at t = 0 and a door opens at t = 1000 (the rise the rule judges) and stays open.
  The traffic side is its left (north). A bicycle (track 2) rides east at 5 m/s along y = 1.5 m:
  at t = 1000 it is at x = −7 m, so its closest approach to the car's centre comes 1.4 s ahead
  (within a 3 s horizon) at 1.5 m (below a 3 m clearance by half). Branches move the bicycle wide
  (y = 5 m, closest approach 5 m, above the clearance) or put it ahead of the car riding away (no
  approach ahead). Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_22_090_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_22_090_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The parked car, with the doors open at observation `k`: none at the first, `side` after. -/
def car (k : Nat) (side : List DoorSide) : RoadUser :=
  Build.withSignals
    (Build.user 1 [.motorVehicle] (m 0, m 0) Build.east Q.zero (cm 250, m 1, cm 75))
    (fun g => { g with doorsOpen := some (if k = 0 then [] else side) })

/-- A bicycle riding east at 5 m/s, at `x0 + 5k` m east and `y` north at observation `k`. -/
def bike (k : Nat) (x0 : Int) (y : Q) : RoadUser :=
  Build.user 2 [.bicycle] (m (x0 + 5 * (k : Int)), y) Build.east (Units.metresPerSecond 5)
    (cm 90, cm 30, cm 80)

/-- `forbid` (violated): A parked car opens its traffic-side door while a bicycle rides up from behind along the door zone and its closest approach to the car falls within the horizon and below the clearance. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car k [.traffic], bike k (-12) (cm 150) ]
      [ ]
      [ ]

/-- `permit` (compliant): A parked car opens its traffic-side door with no other road user in the scene. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car k [.traffic] ]
      [ ]
      [ ]

/-- `idle` (not_applicable): A parked car opens only its curb-side door while traffic passes. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car k [.curb], bike k (-12) (cm 150) ]
      [ ]
      [ ]

/-- `blind` (unknown): A bicycle approaches a parked car along the door zone; the car's door state is not observed at the observation and the one before. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): the car opens its traffic-side door while a bicycle rides past wide of
    the door zone: its closest approach, within the horizon, stays above the clearance. -/
def branch1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car k [.traffic], bike k (-12) (m 5) ]
      [ ]
      [ ]

/-- `branch_2` (compliant): the car opens its traffic-side door after a bicycle has passed it and
    rides away ahead: the centres do not approach within the horizon. -/
def branch2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car k [.traffic], bike k 8 (cm 150) ]
      [ ]
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_22_090_o1"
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
  , witness "blind" blindTrace (.unknown []) ["sig.door_open"]
  , witness "branch_1" branch1Trace .compliant
  , witness "branch_2" branch2Trace .compliant ]

end TrafficSpecWitness.LVMC_11_22_090_o1
