/-
  Witnesses for LVMC_11_52_136.

  Geometry: a parking lot. An access aisle (parking space of designation access_aisle) spans
  x ∈ [0, 2.5] m, y ∈ [0, 5] m; beside it a disabled space x ∈ [2.5, 5.5] m; a general space
  x ∈ [10, 13] m. The subject (track 1) is a motor vehicle, half-extent 2 m × 0.9 m × 0.75 m,
  heading north. At rest it stands centred at (1.25, 2.5) in the aisle, speed 0 (the halt tolerance
  is 0.1 m/s); moving it drives north at 5 m/s, sampled every 100 ms, centred at y = 1.5, 2, 2.5,
  its footprint overlapping the aisle throughout. In `idle` it stands centred at (11.5, 2.5) in the
  general space, its footprint (x ∈ [10.6, 12.4]) well clear of the aisle. Every figure here is the
  witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_136
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_136

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def dt : Q := Units.milliseconds 100

def extent : Q × Q × Q := (m 2, cm 90, cm 75)

def aisle : Structure :=
  { Build.rect 10 .parkingSpace (m 0) (m 0) (cm 250) (m 5) with designation := some .accessAisle }

def disabledSpace : Structure :=
  { Build.rect 11 .parkingSpace (cm 250) (m 0) (cm 550) (m 5) with designation := some .disabled }

def generalSpace : Structure :=
  { Build.rect 12 .parkingSpace (m 10) (m 0) (m 13) (m 5) with designation := some .general }

def lot : List Structure := [aisle, disabledSpace, generalSpace]

def doors (u : RoadUser) (d : Option (List DoorSide)) : RoadUser :=
  Build.withSignals u fun g => { g with doorsOpen := d }

/-- The subject at rest at `(x, y)` with the given door state. -/
def resting (x y : Q) (d : Option (List DoorSide)) : RoadUser :=
  doors (Build.user 1 [.motorVehicle] (x, y) Build.north Q.zero extent) d

/-- The subject driving north at 5 m/s, at instant `k`, doors closed. -/
def driving (k : Nat) : RoadUser :=
  doors (Build.user 1 [.motorVehicle] (cm 125, Q.add (cm 150) (Q.mul (cm 50) (Q.ofInt k)))
    Build.north (Units.metresPerSecond 5) extent) (some [])

def restScene (x y : Q) (d : Option (List DoorSide)) : Trace :=
  Build.trace 3 0 dt fun _k t =>
    Build.scene t (some 1) [ resting x y d ] lot [ ]

/-- `forbid` (violated): The subject, a vehicle, is at rest with all doors closed, its footprint overlapping a parking space of designation access_aisle beside a disabled space. -/
def forbidTrace : Trace := restScene (cm 125) (cm 250) (some [])

/-- `permit` (compliant): The subject is at rest over the access aisle with its curb-side door open while a passenger alights: it is not parked. -/
def permitTrace : Trace := restScene (cm 125) (cm 250) (some [.curb])

/-- `idle` (not_applicable): The subject is at rest in a general parking space; its footprint overlaps no access aisle. -/
def idleTrace : Trace := restScene (cm 1150) (cm 250) (some [])

/-- `blind` (unknown): The subject is at rest over the access aisle, but the source does not observe the state of its doors. -/
def blindTrace : Trace := restScene (cm 125) (cm 250) none

/-- `branch_1` (compliant): The subject drives across the access aisle at a speed well above the halt tolerance, doors closed. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 dt fun k t =>
    Build.scene t (some 1) [ driving k ] lot [ ]

/-- `purpose_standing_or_parking_halt` (violated): The situation of the forbid scenario: the subject is at rest with its doors closed at the place the rule names, no other road user, device or officer in the scene and no exception holding. -/
def purpose_standing_or_parking_haltTrace : Trace := restScene (cm 125) (cm 250) (some [])

/-- `purpose_standing_or_parking_move` (compliant): The same scene and place as purpose_standing_or_parking_halt, but the subject moves through the place at a speed well above the halt tolerance: it neither stands nor parks there. -/
def purpose_standing_or_parking_moveTrace : Trace := branch_1Trace

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_52_136"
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
  , witness "branch_1" branch_1Trace .compliant
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.LVMC_11_52_136
