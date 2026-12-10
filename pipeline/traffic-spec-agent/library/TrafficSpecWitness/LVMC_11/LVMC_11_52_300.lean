/-
  Witnesses for LVMC_11_52_300.

  Geometry: one city street, a highway region (id 1) 120 m long (x from -60 to 60) and 20 m wide
  (y from -10 to 10). The subject (track 1) is a trailer tracked on its own (half-extents 3 m ×
  1.25 m × 1.5 m) at (0, 0) heading east, its doors observed closed; in `idle` it is a passenger car
  (motor vehicle). Observations every ten minutes from 02:00 (7 200 000 ms); both assumptions are
  declared true at every scene. Occupancy is derived from the footprint.
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_300
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_300

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- 02:00 in milliseconds. -/
def t0 : Timestamp := 7200000
/-- 02:40 in milliseconds. -/
def t40 : Timestamp := 9600000

def street : Structure := Build.rect 1 .highway (m (-60)) (m (-10)) (m 60) (m 10)

def asms : List (AsmId × Bool) :=
  [("asm.within_city_limits", true), ("asm.between_one_am_and_six_am", true)]

/-- The subject: classes, position, speed; doors closed. -/
def subj (classes : List RoadUserClass) (x : Int) (speed : Q) : RoadUser :=
  Build.withSignals (Build.user 1 classes (m x, m 0) Build.east speed (m 3, cm 125, cm 150))
    (fun g => { g with doorsOpen := some [] })

def sceneOf (t : Timestamp) (u : RoadUser) : Scene :=
  Build.scene t (some 1) [u] [street] [] (assumptions := asms)

/-- `forbid` (violated): A trailer tracked on its own (vehicle, not a motor vehicle) comes to rest on a city street at 02:00 with its doors closed and stays; the trace declares the city-limits and one-to-six a.m. assumptions; at 02:40 it has stood there forty minutes. -/
def forbidTrace : Trace :=
  Build.trace 5 t0 (Units.minutes 10) fun _k t =>
    sceneOf t (subj [.trailer] 0 Q.zero)

/-- `permit` (compliant): The same trailer has stood on the street for ten minutes at the judged observation, assumptions declared. -/
def permitTrace : Trace :=
  Build.trace 2 t0 (Units.minutes 10) fun _k t =>
    sceneOf t (subj [.trailer] 0 Q.zero)

/-- `idle` (not_applicable): A passenger car, a motor vehicle, stands on the street for forty minutes at 03:00 with both assumptions declared. -/
def idleTrace : Trace :=
  Build.trace 5 (t0 + 1200000) (Units.minutes 10) fun _k t =>
    sceneOf t (subj [.motorVehicle] 0 Q.zero)

/-- `blind` (unknown): The trailer is at rest for forty minutes at 02:00 with assumptions declared, but the source does not report which regions its footprint overlaps. -/
def blindTrace : Trace :=
  Build.trace 5 t0 (Units.minutes 10) fun _k t =>
    sceneOf t (subj [.trailer] 0 Q.zero)

/-- `purpose_standing_or_parking_halt` (violated): A trailer tracked on its own has stood on a city street since 02:00 with assumptions declared; at 02:40 it is still at rest there. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 5 t0 (Units.minutes 10) fun _k t =>
    sceneOf t (subj [.trailer] 0 Q.zero)

/-- `purpose_standing_or_parking_move` (not_applicable): The same trailer, after standing from 02:00, is moving along the street at 02:40 (being towed off at 3 m/s): it is not parked at the judged observation. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 5 t0 (Units.minutes 10) fun k t =>
    if k < 4 then sceneOf t (subj [.trailer] 0 Q.zero)
    else sceneOf t (subj [.trailer] 10 (Units.metresPerSecond 3))

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (window : Option (Timestamp × Timestamp) := none) : Scenario :=
  { name := name
    rule := "LVMC_11_52_300"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := window
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"]
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
      (window := some (t40, t40))
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .notApplicable
      (window := some (t40, t40)) ]

end TrafficSpecWitness.LVMC_11_52_300
