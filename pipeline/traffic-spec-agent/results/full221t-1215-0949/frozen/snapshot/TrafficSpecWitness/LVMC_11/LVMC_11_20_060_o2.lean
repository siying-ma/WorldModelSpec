/-
  Witnesses for LVMC_11_20_060_o2.

  Geometry (the witness's own figures, none of them in the rule):
  - roadway 10: x ∈ [-30, 30], y ∈ [0, 8]; sidewalk 11: x ∈ [-30, 30], y ∈ [8, 11];
    entrance 12 (driveway_or_alley_entrance): x ∈ [-3, 3], y ∈ [8, 14], meeting the roadway
    across the sidewalk. The district assumption is declared true in every scene.
  - car (track 1, motor_vehicle): half-extents 2.25 × 0.9, heading south out of the entrance.
  - pedestrian (track 2): half-extents 0.25 × 0.25, walking east along the sidewalk at y = 9.5.
  - forbid: dt 0.25 s; car centre (0, 11.5 − τ) at 1 m/s, pedestrian (−3.5 + τ, 9.5) at 1 m/s:
    body gap ≥ 1.85 m (above the 1.5 m clearance), centres approach at t* = 2.75 − τ s (inside the
    3 s horizon) to 1.06 m (below the clearance). Private driveway entrance.
  - permit: dt 1 s; car at rest at (0, 12.5) while the pedestrian passes x = −3.5 … 3.5, then moves
    south at 1 m/s once the pedestrian is at x ≥ 4.5 and walking away (no approach, gap > 3 m).
  - idle: car on the roadway at (0, 4), heading east: on no sidewalk and no entrance.
  - blind: car across the sidewalk at (0, 10.5), pedestrian at (−2, 9.5) (gap 0.85 m), car speed
    masked.
  - branch_1: the forbid car alone.
  - branch_2: an alley entrance recorded public; the car moves south at (0, 10.5); a pedestrian
    stands at (−2, 9.5): gap 0.85 m below the clearance, closest approach of centres 2 m (not
    below it) — the conflict through the body gap alone, the entrance through its kind alone.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_20_060_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_20_060_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (cm 225, cm 90, cm 75)
def pedExtent : Q × Q × Q := (cm 25, cm 25, cm 90)

def roadway : Structure := Build.rect 10 .roadway (m (-30)) (m 0) (m 30) (m 8)
def sidewalk : Structure := Build.rect 11 .sidewalk (m (-30)) (m 8) (m 30) (m 11)
def privateDriveway : Structure :=
  { Build.rect 12 .drivewayOrAlleyEntrance (m (-3)) (m 8) (m 3) (m 14) with
    entranceKind := some .driveway, privateWay := some true }
def publicAlley : Structure :=
  { Build.rect 12 .drivewayOrAlleyEntrance (m (-3)) (m 8) (m 3) (m 14) with
    entranceKind := some .alley, privateWay := some false }

def district : List (AsmId × Bool) := [("asm.in_business_or_residence_district", true)]

def car (y : Q) (speed : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (m 0, y) Build.south speed carExtent

def ped (x : Q) (speed : Q) : RoadUser :=
  Build.user 2 [.pedestrian] (x, cm 950) Build.east speed pedExtent

/-- `forbid` (violated): In a declared residence district a car emerging from a private driveway moves across the sidewalk while a pedestrian walking along the sidewalk is on a course to pass within the clearance of it inside the horizon. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 250) fun k t =>
    Build.scene t (some 1)
      [ car (cm (1150 - 25 * (k : Int))) (Units.metresPerSecond 1)
      , ped (cm (-350 + 25 * (k : Int))) (Units.metresPerSecond 1) ]
      [ roadway, sidewalk, privateDriveway ]
      []
      (assumptions := district)

/-- `permit` (compliant): Same scene; the car stays at rest on the edge of the sidewalk until the pedestrian has passed, then moves on. -/
def permitTrace : Trace :=
  Build.trace 10 0 (Units.seconds 1) fun k t =>
    let carU := if k ≤ 7 then car (cm 1250) Q.zero
                else car (cm (1250 - 100 * ((k : Int) - 7))) (Units.metresPerSecond 1)
    Build.scene t (some 1)
      [ carU
      , ped (cm (-350 + 100 * (k : Int))) (Units.metresPerSecond 1) ]
      [ roadway, sidewalk, privateDriveway ]
      []
      (assumptions := district)

/-- `idle` (not_applicable): The car is on the roadway, its footprint on no sidewalk region at a driveway entrance. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m (-10 + 5 * (k : Int)), m 4) Build.east
          (Units.metresPerSecond 5) carExtent
      , ped (cm (-350 + 100 * (k : Int))) (Units.metresPerSecond 1) ]
      [ roadway, sidewalk, privateDriveway ]
      []
      (assumptions := district)

/-- `blind` (unknown): The car is across the sidewalk at the driveway with a pedestrian approaching closely, but the car's speed is unrecorded, so whether it moved is undecided. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car (cm 1050) (Units.metresPerSecond 1)
      , ped (m (-2)) Q.zero ]
      [ roadway, sidewalk, privateDriveway ]
      []
      (assumptions := district)

/-- `branch_1` (compliant): The car moves across the sidewalk at the driveway with no other road user in the scene: decided for the subject alone. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 250) fun k t =>
    Build.scene t (some 1)
      [ car (cm (1150 - 25 * (k : Int))) (Units.metresPerSecond 1) ]
      [ roadway, sidewalk, privateDriveway ]
      []
      (assumptions := district)

/-- `branch_2` (violated): at a public alley entrance the car moves across the sidewalk past a
    pedestrian standing within the clearance of its body. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 250) fun k t =>
    Build.scene t (some 1)
      [ car (cm (1050 - 25 * (k : Int))) (Units.metresPerSecond 1)
      , ped (m (-2)) Q.zero ]
      [ roadway, sidewalk, publicAlley ]
      []
      (assumptions := district)

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_20_060_o2"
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
  , witness "blind" blindTrace (.unknown []) ["kin.speed"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .violated ]

end TrafficSpecWitness.LVMC_11_20_060_o2
