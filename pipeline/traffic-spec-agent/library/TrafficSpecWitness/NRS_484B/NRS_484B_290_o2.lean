/-
  Witnesses for NRS_484B_290_o2.

  Geometry (the witness's own figures, none of them in the rule): a highway region 10 spans
  x ∈ [-60, 120], y ∈ [-10, 10]; a sidewalk 11 inside it spans y ∈ [6, 10]. The vehicle (track 1,
  a motor vehicle, half-extents 2.5 × 1 × 0.75 m) heads east from the origin; the pedestrian
  (track 2, of the blind-pedestrian class, half-extents 0.3 × 0.3 × 0.9 m).
  - forbid / permit / blind: the pedestrian crosses northward at 0.5 m/s at x = 10, y from -0.5 to
    0.5 (lateral offset within the 1.3 m half sum of widths); the vehicle creeps at 2 m/s (forbid,
    blind) or stands (permit). Body gap 7.2 m → 3.2 m, well below the 15 m reach.
  - idle: the pedestrian stands on the sidewalk at (-25, 8), behind the vehicle driving east at
    10 m/s: no approach, body gap above 22 m.
  - branch_1: the pedestrian stands on the sidewalk at (8, 7), beside the vehicle's path (lateral
    7 m) with a body gap of about 7.7 m; the vehicle drives on at 5 m/s.
  - stop_*: the pedestrian stands at (12, 0); the vehicle starts at the origin and stands (halt),
    drives at 10 m/s (drive) or creeps at 1.5 m/s (creep), sampled every 0.25 s; the body gap stays
    between 4.2 m and 9.2 m.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_290_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_290_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1, p ↦ 2

def vehExtent : Q × Q × Q := (cm 250, m 1, cm 75)
def pedExtent : Q × Q × Q := (cm 30, cm 30, cm 90)

def structures : List Structure :=
  [ Build.rect 10 .highway (m (-60)) (m (-10)) (m 120) (m 10)
  , Build.rect 11 .sidewalk (m (-60)) (m 6) (m 120) (m 10) ]

def vehicle (x : Q) (speed : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (x, Q.zero) Build.east speed vehExtent

def pedestrian (pos : Vec) (heading : Vec) (speed : Q) : RoadUser :=
  Build.user 2 [.pedestrian, .pedestrianWithWhiteCaneOrGuideAnimal] pos heading speed pedExtent

/-- The crossing scene: the vehicle at speed `v` (cm/s) from the origin, the pedestrian crossing. -/
def crossingTrace (v : Int) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ vehicle (cm (v * k)) (cm v)
      , pedestrian (m 10, cm (-50 + 50 * k)) Build.north (cm 50) ]
      structures
      []

/-- `forbid` (violated): A pedestrian of the blind-pedestrian class crosses the roadway directly in front of a vehicle, within the encounter reach of its front; the vehicle keeps moving slowly toward it. -/
def forbidTrace : Trace := crossingTrace 200

/-- `permit` (compliant): The same scene, but the vehicle is at rest while the pedestrian is in its path ahead. -/
def permitTrace : Trace := crossingTrace 0

/-- `idle` (not_applicable): A pedestrian of the blind-pedestrian class stands on the sidewalk behind a vehicle driving away: no approach, and the gap exceeds the encounter reach. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ vehicle (m (10 * k)) (m 10)
      , pedestrian (m (-25), m 8) Build.north Q.zero ]
      structures
      []

/-- `blind` (unknown): As in forbid, but the bearing of the pedestrian from the vehicle, the vehicle's heading and the gap between their bodies are not observed, so whether the pedestrian lies in the vehicle's path ahead within the reach is unknown; the approach within the horizon still makes the duty arise. -/
def blindTrace : Trace := crossingTrace 200

/-- `branch_1` (compliant): A blind pedestrian walks on the sidewalk beside a moving vehicle within the encounter reach but outside the width its body sweeps ahead: no stop is necessary and the vehicle keeps moving. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ vehicle (m (5 * k)) (m 5)
      , pedestrian (m 8, m 7) Build.east Q.zero ]
      structures
      []

/-- The stop scene: the pedestrian standing at (12, 0) ahead; the vehicle at speed `v` (cm/s). -/
def stopTrace (v : Int) : Trace :=
  Build.trace 3 0 (Units.milliseconds 250) fun k t =>
    Build.scene t (some 1)
      [ vehicle (Q.mk' (v * k) 400) (cm v)
      , pedestrian (m 12, Q.zero) Build.north Q.zero ]
      structures
      []

/-- `stop_blind_pedestrian_in_path_ahead_halt` (compliant): A blind pedestrian stands on the roadway directly ahead of a vehicle, within the encounter reach of its front; the vehicle is at rest. -/
def stop_blind_pedestrian_in_path_ahead_haltTrace : Trace := stopTrace 0

/-- `stop_blind_pedestrian_in_path_ahead_drive` (violated): The same situation, the vehicle driving toward the pedestrian at an urban speed. -/
def stop_blind_pedestrian_in_path_ahead_driveTrace : Trace := stopTrace 1000

/-- `stop_blind_pedestrian_in_path_ahead_creep` (violated): The same situation, the vehicle creeping toward the pedestrian at a walking pace. -/
def stop_blind_pedestrian_in_path_ahead_creepTrace : Trace := stopTrace 150

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_290_o2"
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
  , witness "blind" blindTrace (.unknown []) ["rel.bearing", "kin.heading", "rel.surface_gap"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "stop_blind_pedestrian_in_path_ahead_halt" stop_blind_pedestrian_in_path_ahead_haltTrace .compliant
  , witness "stop_blind_pedestrian_in_path_ahead_drive" stop_blind_pedestrian_in_path_ahead_driveTrace .violated
  , witness "stop_blind_pedestrian_in_path_ahead_creep" stop_blind_pedestrian_in_path_ahead_creepTrace .violated ]

end TrafficSpecWitness.NRS_484B_290_o2
