/-
  Witnesses for LVMC_11_60_030_A1.

  Geometry (witness's own figures): a highway region 20 (x 0..100 m, y -3..10 m) carrying one
  eastbound lane 10 (x 0..100 m, y 0..3.5 m). A curb zone 30 (x 40..60 m, y 0..3 m), of kind
  bus_stop, lies along the lane's curb side. The bus (track 1) has half-extents 6 m × 1.25 m ×
  1.5 m and is centred on y = 1.75 m, so its footprint spans y 0.5..3.0 m: centred at x = 50 m it
  overlaps the curb zone; centred at x = 15 m (x 9..21 m) it overlaps none. At rest its speed is
  zero (tolerance 0.1 m/s); moving it travels 6 m/s. Doors are observed closed (`some []`).
  Three instants, 1 s apart; the rule reads no window.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_60_030_A1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_60_030_A1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def laneId : RegionId := 10
def highwayId : RegionId := 20
def curbId : RegionId := 30

def highway : Structure := Build.rect highwayId .highway (m 0) (m (-3)) (m 100) (m 10)

def lane : Structure :=
  Build.lane laneId [(m 0, m 0), (m 100, m 0), (m 100, cm 350), (m 0, cm 350)] Build.east

def busStop : Structure :=
  { Build.rect curbId .curbZone (m 40) (m 0) (m 60) (m 3) with curbKind := some .busStop }

def structures : List Structure := [highway, lane, busStop]

/-- The bus at `x` (m), moving east at `v`, every door closed. -/
def bus (classes : List RoadUserClass) (x : Q) (v : Q) : RoadUser :=
  Build.withSignals
    (Build.user 1 classes (x, cm 175) Build.east v (m 6, cm 125, cm 150))
    (fun g => { g with doorsOpen := some [] })

def cityLimits : List (AsmId × Bool) := [("asm.within_city_limits", true)]

def terminus (v : Bool) : List DeclaredFact :=
  [Build.fact "fact.route_terminus_at_region" [1] v [laneId]]

/-- A three-instant trace of the bus at `x k`, speed `v`, terminus fact `term`. -/
def mkTrace (classes : List RoadUserClass) (x : Nat → Q) (v : Q) (term : Bool) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ bus classes (x k) v ]
      structures
      [ ]
      (assumptions := cityLimits)
      (facts := terminus term)

/-- `forbid` (violated): s, listed ru.bus and not ru.tour_or_shuttle_bus, is at rest in a lane of a highway with every door closed; its footprint overlaps no curb zone; the source declares fact.route_terminus_at_region false for s and that lane; the trace declares asm.within_city_limits. -/
def forbidTrace : Trace := mkTrace [.bus] (fun _ => m 15) Q.zero false

/-- `permit` (compliant): The same bus at rest with doors closed, its footprint overlapping a curb zone of kind bus_stop on that highway. -/
def permitTrace : Trace := mkTrace [.bus] (fun _ => m 50) Q.zero false

/-- `idle` (not_applicable): s is listed ru.tour_or_shuttle_bus (and ru.bus) and stands in a lane outside every curb zone: a tour bus is excluded. -/
def idleTrace : Trace := mkTrace [.bus, .tourOrShuttleBus] (fun _ => m 15) Q.zero false

/-- `blind` (unknown): s, a bus, at rest in a lane outside every curb zone, terminus fact declared false, but its door state is not observed, so whether it stands is unknown. -/
def blindTrace : Trace := mkTrace [.bus] (fun _ => m 15) Q.zero false

/-- `branch_1` (compliant): s, a bus, stands with doors closed in a lane outside every curb zone, and the source declares fact.route_terminus_at_region true for s and that lane. -/
def branch_1Trace : Trace := mkTrace [.bus] (fun _ => m 15) Q.zero true

/-- `purpose_standing_or_parking_halt` (violated): s, a bus not listed ru.tour_or_shuttle_bus, comes to rest in a lane of a highway with every door closed and remains there, overlapping no curb zone; terminus fact declared false; asm.within_city_limits declared. -/
def purpose_standing_or_parking_haltTrace : Trace := mkTrace [.bus] (fun _ => m 10) Q.zero false

/-- `purpose_standing_or_parking_move` (compliant): The same bus in the same lane and situation keeps moving at 6 m/s with every door closed, never coming to rest. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  mkTrace [.bus] (fun k => m (10 + 6 * (k : Int))) (Units.metresPerSecond 6) false

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_60_030_A1"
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

end TrafficSpecWitness.LVMC_11_60_030_A1
