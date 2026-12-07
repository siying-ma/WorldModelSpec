/-
  Witnesses for LVMC_11_48_060.

  Geometry (every figure is the witness's own): a straight corridor along +x, the band
  y ∈ [-2, 2] carrying the travel regions, each highway the band y ∈ [-10, 10] over its stretch.
  The truck (track 1, half-length 5 m, half-width 1 m) heads east at 15 m/s and is observed every
  2 s at x = 20 + 30k (k = 0 … 5), so its footprint is [15 + 30k, 25 + 30k] in x and never touches
  a region boundary (boundaries at multiples of 30 m plus 0 or 30, chosen off the footprints).
  Occupancy is derived from the polygons.

  forbid: t1 (lane 1, h1 = 101) x ∈ [0, 60] (k = 0, 1); u (lane 3, h3 = 103) x ∈ [60, 90] (k = 2);
    X2 (intersection 5, on h3 and h2) x ∈ [90, 120] (k = 3); t2 (lane 2, h2 = 102) x ∈ [120, 200]
    (k = 4, 5). Signs: 201 truck_route governs t1, 202 truck_route governs t2, 203 no_parking
    governs u (a regulatory sign that is no truck-route sign). The arrival is k = 4; the stretch
    k = 2, 3 holds the use of u.
  permit: t1 x ∈ [0, 60] (k = 0, 1); X (intersection 4, on h1 and h2) x ∈ [60, 90] (k = 2);
    t2 x ∈ [90, 200] (k = 3 … 5). Arrival at k = 3; the stretch is the intersection alone.
  idle: t1 x ∈ [0, 200] on h1 throughout.
  blind: forbid's scenes, `dev.governs` absent.
  branch_1: forbid with fact.call_due_enroute declared true at k = 2 (on u).
  Every scene declares fact.call_due_enroute for track 1 (false but where stated).
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_48_060
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_48_060

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The truck at observation k. -/
def truck (k : Nat) : RoadUser :=
  Build.user 1 [.truck] (m (20 + 30 * (k : Int)), m 0) Build.east (Units.metresPerSecond 15)
    (m 5, m 1, m 2)

def laneOn (id : RegionId) (x0 x1 : Int) (h : RegionId) : Structure :=
  { Build.rect id .lane (m x0) (m (-2)) (m x1) (m 2) with
      ways := some [h], lane := some { direction := some Build.east } }

def junction (id : RegionId) (x0 x1 : Int) (hs : List RegionId) : Structure :=
  { Build.rect id .intersection (m x0) (m (-2)) (m x1) (m 2) with ways := some hs }

def highway (id : RegionId) (x0 x1 : Int) : Structure :=
  Build.rect id .highway (m x0) (m (-10)) (m x1) (m 10)

def regSign (id : DeviceId) (code : SignCode) (governs : List RegionId) : Device :=
  { Build.sign id .regulatorySign governs with code := some code, conditions := some {} }

def callFact (v : Bool) : DeclaredFact := Build.fact "fact.call_due_enroute" [1] v

def forbidStructures : List Structure :=
  [ highway 101 0 60, highway 103 60 120, highway 102 90 200
  , laneOn 1 0 60 101, laneOn 3 60 90 103, junction 5 90 120 [103, 102], laneOn 2 120 200 102 ]

def forbidDevices : List Device :=
  [ regSign 201 .truckRoute [1], regSign 202 .truckRoute [2], regSign 203 .noParking [3] ]

/-- `forbid` (violated): s, a truck, leaves lane t1 governed by a truck_route sign on highway h1, travels on lane u of highway h3 that no truck_route sign governs and that is no intersection, then enters lane t2 governed by a truck_route sign on highway h2; the source declares fact.call_due_enroute false for s throughout. -/
def forbidTrace : Trace :=
  Build.trace 6 0 (Units.seconds 2) fun k t =>
    Build.scene t (some 1) [truck k] forbidStructures forbidDevices
      (facts := [callFact false])

/-- `permit` (compliant): s leaves truck-route lane t1 on h1 and enters truck-route lane t2 on h2 directly, overlapping only the intersection of h1 and h2 between them. -/
def permitTrace : Trace :=
  Build.trace 6 0 (Units.seconds 2) fun k t =>
    Build.scene t (some 1) [truck k]
      [ highway 101 0 90, highway 102 60 200
      , laneOn 1 0 60 101, junction 4 60 90 [101, 102], laneOn 2 90 200 102 ]
      [ regSign 201 .truckRoute [1], regSign 202 .truckRoute [2] ]
      (facts := [callFact false])

/-- `idle` (not_applicable): s travels along truck-route lane t1 throughout and reaches no other truck route. -/
def idleTrace : Trace :=
  Build.trace 6 0 (Units.seconds 2) fun k t =>
    Build.scene t (some 1) [truck k]
      [ highway 101 0 200, laneOn 1 0 200 101 ]
      [ regSign 201 .truckRoute [1] ]
      (facts := [callFact false])

/-- `blind` (unknown): As in forbid, but what the signs of the scene govern is not observed. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (not_applicable): As in forbid, but the source declares fact.call_due_enroute true for s while it is on lane u. -/
def branch_1Trace : Trace :=
  Build.trace 6 0 (Units.seconds 2) fun k t =>
    Build.scene t (some 1) [truck k] forbidStructures forbidDevices
      (facts := [callFact (k == 2)])

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_48_060"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, 10000)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.governs"]
  , witness "branch_1" branch_1Trace .notApplicable ]

end TrafficSpecWitness.LVMC_11_48_060
