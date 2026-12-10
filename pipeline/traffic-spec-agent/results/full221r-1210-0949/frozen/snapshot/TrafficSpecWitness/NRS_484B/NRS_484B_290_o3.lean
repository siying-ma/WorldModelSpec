/-
  Witnesses for NRS_484B_290_o3.

  Geometry (the witness's own figures, none of them in the rule): a highway region 10 from
  (-50,-10) to (100,10), with a roadway 11 from (-50,-6) to (100,6) and a sidewalk 12 from (-50,6)
  to (100,10). Vehicle 1 (motor vehicle, half-extent 2.25 × 0.9 × 0.75 m) heads east from (0,0);
  pedestrian 2 (blind pedestrian, half-extent 0.3 × 0.3 × 0.9 m). Observations every second.

  Against the reading (halt tolerance 0.1 m/s, horizon 3 s, clearance 3 m, reach 15 m):
  - forbid: vehicle at rest at k = 0, 1, moving at 1 m/s at k = 2; pedestrian walking north at
    1 m/s at x = 6, y = -1.5 + k. At k = 2 it is 6 m ahead, 0.5 m to the side (in the path: half
    the summed widths is 1.2 m), body gap about 3.45 m (< 15 m); closest approach about 4.6 m
    (> 3 m), so only the path check decides: violated.
  - permit: the vehicle waits at rest until k = 4 and moves at k = 5, the pedestrian then 3.5 m to
    the side (out of the path), closest approach about 6.7 m: compliant.
  - idle: the pedestrian stands on the sidewalk at (-30, 8), the vehicle drives east at 10 m/s from
    (0,0): receding, gap > 27 m: not applicable.
  - blind: forbid with bearing, heading, contact and surface gap masked: the path check is unknown,
    the conflict check false (closest approach 4.6 m): unknown.
  - branch_1: the vehicle moves at 1 m/s past a pedestrian standing at (0, 1.1); the bodies
    overlap by 0.1 m laterally: contact, violated.
  - branch_2: the vehicle moves on at k = 2 with the pedestrian at (3, -2), walking north at 1 m/s,
    out of the path (2 m to the side) but closing to about 0.7 m centre distance at 2.5 s: the
    conflict check decides: violated.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_290_o3
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_290_o3

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1, p ↦ 2

def vehExtent : Q × Q × Q := (cm 225, cm 90, cm 75)
def pedExtent : Q × Q × Q := (cm 30, cm 30, cm 90)

def structures : List Structure :=
  [ Build.rect 10 .highway (m (-50)) (m (-10)) (m 100) (m 10)
  , Build.rect 11 .roadway (m (-50)) (m (-6)) (m 100) (m 6)
  , Build.rect 12 .sidewalk (m (-50)) (m 6) (m 100) (m 10) ]

def vehicle (pos : Vec) (speed : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] pos Build.east speed vehExtent

def pedestrian (pos : Vec) (speed : Q) : RoadUser :=
  Build.user 2 [.pedestrian, .pedestrianWithWhiteCaneOrGuideAnimal] pos Build.north speed pedExtent

/-- Speed of a vehicle that rests until observation `start` and then moves at 1 m/s. -/
def startAt (start k : Nat) : Q := if k < start then Q.zero else Units.metresPerSecond 1

/-- `forbid` (violated): A vehicle has halted for a blind pedestrian crossing in front of it; while the pedestrian is still in its path ahead within the encounter reach, the vehicle starts moving. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ vehicle (m 0, m 0) (startAt 2 k)
      , pedestrian (m 6, cm (-150 + 100 * (k : Int))) (Units.metresPerSecond 1) ]
      structures
      [ ]

/-- `permit` (compliant): The vehicle waits at rest until the blind pedestrian has left its path and is beyond the conflict clearance, then moves on without contact. -/
def permitTrace : Trace :=
  Build.trace 6 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ vehicle (m 0, m 0) (startAt 5 k)
      , pedestrian (m 6, cm (-150 + 100 * (k : Int))) (Units.metresPerSecond 1) ]
      structures
      [ ]

/-- `idle` (not_applicable): A blind pedestrian stands on the sidewalk behind a vehicle that drives away: no approach and the gap exceeds the encounter reach. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ vehicle (m (10 * (k : Int)), m 0) (Units.metresPerSecond 10)
      , pedestrian (m (-30), m 8) Q.zero ]
      structures
      [ ]

/-- `blind` (unknown): As in forbid, but the bearing of the pedestrian from the vehicle is not observed when the vehicle moves on, so whether the pedestrian is in its path ahead is unknown; its heading, contact and the gap between the bodies are not observed either. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (violated): A vehicle moving slowly past a blind pedestrian on the roadway touches the pedestrian's body without having halted. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ vehicle (m (-2 + (k : Int)), m 0) (Units.metresPerSecond 1)
      , pedestrian (m 0, cm 110) Q.zero ]
      structures
      [ ]

/-- `branch_2` (violated): the vehicle moves on from rest with the blind pedestrian beside its path
    ahead but walking into it, the centres closing within the conflict clearance within the horizon. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ vehicle (m 0, m 0) (startAt 2 k)
      , pedestrian (m 3, m (-4 + (k : Int))) (Units.metresPerSecond 1) ]
      structures
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_290_o3"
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
  , witness "blind" blindTrace (.unknown []) ["rel.bearing", "kin.heading", "rel.contact", "rel.surface_gap"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .violated ]

end TrafficSpecWitness.NRS_484B_290_o3
