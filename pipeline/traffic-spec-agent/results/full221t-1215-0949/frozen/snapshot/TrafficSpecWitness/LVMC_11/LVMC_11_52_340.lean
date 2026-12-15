/-
  Witnesses for LVMC_11_52_340.

  Geometry: a parking space (region 10) is the rectangle x ∈ [0, 6] m, y ∈ [0, 3] m, of
  designation municipal; a second space (region 11), x ∈ [7, 13] m, y ∈ [0, 3] m, is of
  designation general. The subject (track 1) is a car 4.5 m × 1.8 m, heading east along y = 1.5 m,
  with its doors recorded closed unless a scene says otherwise. Three observations 1 s apart.
  At rest is speed 0 (well under the 0.1 m/s tolerance); moving is 1 or 2 m/s (well over it).
  Occupancy is derived from the footprint.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_340
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_340

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The municipal space and a general space beside it. -/
def spaces : List Structure :=
  [ { Build.rect 10 .parkingSpace (m 0) (m 0) (m 6) (m 3) with designation := some .municipal }
  , { Build.rect 11 .parkingSpace (m 7) (m 0) (m 13) (m 3) with designation := some .general } ]

/-- The subject: a body of the given classes at `x` (centre), heading east at `v`, doors as given. -/
def car (classes : List RoadUserClass) (x : Q) (v : Q) (doors : List DoorSide := []) : RoadUser :=
  Build.withSignals (Build.user 1 classes (x, cm 150) Build.east v (cm 225, cm 90, cm 75))
    (fun g => { g with doorsOpen := some doors })

def privateCar (x v : Q) (doors : List DoorSide := []) : RoadUser := car [.motorVehicle] x v doors

/-- An official vehicle of the given kind, at rest at `x`, doors closed. -/
def official (k : OfficialKind) (x : Q) : RoadUser :=
  { car [.motorVehicle, .officialVehicle] x Q.zero with officialKind := some k }

def still (u : RoadUser) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => Build.scene t (some 1) [u] spaces []

/-- `forbid` (violated): A private passenger car stands with doors closed in a parking space of designation municipal. -/
def forbidTrace : Trace := still (privateCar (m 3) Q.zero)

/-- `permit` (compliant): A private passenger car rolls slowly through a parking space of designation municipal at 2 m/s while manoeuvring and leaves it. -/
def permitTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [privateCar (m (3 + 2 * (k : Int))) (Units.metresPerSecond 2)] spaces []

/-- `idle` (not_applicable): A City maintenance pickup, an official vehicle of kind municipal, stands with doors closed in the municipal space. -/
def idleTrace : Trace := still (official .municipal (m 3))

/-- `blind` (unknown): A private car is at rest with doors closed, but the source does not report which regions its footprint overlaps. -/
def blindTrace : Trace := still (privateCar (m 3) Q.zero)

/-- `purpose_standing_or_parking_halt` (violated): A private car with doors closed is at rest in a parking space of designation municipal. -/
def purpose_standing_or_parking_haltTrace : Trace := still (privateCar (m 3) Q.zero)

/-- `purpose_standing_or_parking_move` (compliant): The same private car in the same municipal space is moving at 1 m/s as it pulls out. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [privateCar (m (2 + (k : Int))) (Units.metresPerSecond 1)] spaces []

/-- `branch_1` (not_applicable): a private car stands, doors closed, in the general space only. -/
def branch_1Trace : Trace := still (privateCar (m 10) Q.zero)

/-- `branch_2` (violated): a postal official vehicle (no City vehicle) stands, doors closed, in the municipal space. -/
def branch_2Trace : Trace := still (official .postal (m 3))

/-- `branch_3` (compliant): a private car at rest in the municipal space with its curb door open. -/
def branch_3Trace : Trace := still (privateCar (m 3) Q.zero [.curb])

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_52_340"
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
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"]
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .compliant ]

end TrafficSpecWitness.LVMC_11_52_340
