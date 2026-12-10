/-
  Witnesses for NRS_484B_290_o1.

  Geometry: one highway region, x ∈ [-60, 60], y ∈ [-10, 10] (roadway and sidewalks alike: the
  highway is the whole way). Vehicle (track 1, motor vehicle) half-extent 2 × 1 × 1 m; blind
  pedestrian (track 2) half-extent 0.3 × 0.3 × 1 m. Observations every 0.5 s, three of them.

  forbid: vehicle eastbound at 5 m/s from x = -10 on y = 0; pedestrian walking north at 0.5 m/s
    from y = -1 on x = 0: the centres meet (closest distance 0 m) 2 s, 1.5 s, 1 s ahead — inside
    the 3 s horizon and far below the 3 m clearance; the vehicle moves.
  permit: same pedestrian; vehicle at rest at x = -6 (gap 3.7 m, within the 15 m reach).
  idle: pedestrian standing at (-40, 8) on the sidewalk part of the way; vehicle at x = 0, 5, 10
    driving east at 10 m/s away from it: no approach, gap above 37 m.
  blind: forbid, with rel.occupies unobserved.
  branch_1: vehicle eastbound at 10 m/s on y = 5 from x = -20; pedestrian walking west at 1 m/s on
    y = -8 from x = 0: the centres approach (closest ≈ 1.8 s ahead) but stay 13 m apart.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_290_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_290_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1, p ↦ 2

def carExt : Q × Q × Q := (m 2, m 1, m 1)
def pedExt : Q × Q × Q := (cm 30, cm 30, m 1)

def highwayRegion : Structure := Build.rect 10 .highway (m (-60)) (m (-10)) (m 60) (m 10)

def dt : Q := Units.milliseconds 500

/-- The blind pedestrian crossing north at 0.5 m/s from (0, -1). -/
def crossingPed (k : Nat) : RoadUser :=
  Build.user 2 [.pedestrianWithWhiteCaneOrGuideAnimal] (m 0, Q.add (m (-1)) (cm (25 * k))) Build.north
    (cm 50) pedExt

/-- `forbid` (violated): A pedestrian of the blind-pedestrian class walks across the roadway of a highway; a vehicle moves toward it and, under constant velocities, their centres would come within the conflict clearance within the conflict horizon; the vehicle is not at rest. -/
def forbidTrace : Trace :=
  Build.trace 3 0 dt fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (Q.add (m (-10)) (cm (250 * k)), m 0) Build.east
          (Units.metresPerSecond 5) carExt
      , crossingPed k ]
      [ highwayRegion ]
      [ ]

/-- `permit` (compliant): The same scene, but the vehicle has come to rest before the pedestrian and waits while it crosses. -/
def permitTrace : Trace :=
  Build.trace 3 0 dt fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m (-6), m 0) Build.east Q.zero carExt
      , crossingPed k ]
      [ highwayRegion ]
      [ ]

/-- `idle` (not_applicable): A pedestrian of the blind-pedestrian class stands on the sidewalk far behind a vehicle that drives away from it: their centres do not approach and the gap between their bodies exceeds the encounter reach. -/
def idleTrace : Trace :=
  Build.trace 3 0 dt fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m (5 * k), m 0) Build.east (Units.metresPerSecond 10) carExt
      , Build.user 2 [.pedestrianWithWhiteCaneOrGuideAnimal] (m (-40), m 8) Build.north Q.zero pedExt ]
      [ highwayRegion ]
      [ ]

/-- `blind` (unknown): As in forbid, but whether the pedestrian's footprint overlaps the highway region is not observed. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): A vehicle moves along the far lane while a blind pedestrian walks on the near sidewalk toward it; their centres approach but the closest-approach distance stays above the conflict clearance: the vehicle passes well clear and yields. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 dt fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (Q.add (m (-20)) (m (5 * k)), m 5) Build.east
          (Units.metresPerSecond 10) carExt
      , Build.user 2 [.pedestrianWithWhiteCaneOrGuideAnimal] (Q.sub (m 0) (cm (50 * k)), m (-8))
          Build.west (Units.metresPerSecond 1) pedExt ]
      [ highwayRegion ]
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_290_o1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1), ("p", 2)]
    expected := expected
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"]
  , witness "branch_1" branch_1Trace .compliant ]

end TrafficSpecWitness.NRS_484B_290_o1
