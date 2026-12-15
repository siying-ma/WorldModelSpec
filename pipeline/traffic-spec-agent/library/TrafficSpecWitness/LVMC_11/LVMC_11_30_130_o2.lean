/-
  Witnesses for LVMC_11_30_130_o2.

  Geometry (the witness's own figures, none in the rule): an east–west roadway (region 10,
  x ∈ [-100, 200], y ∈ [-4, 4]) between a south sidewalk (11, y ∈ [-7, -4]) and a north sidewalk
  (12, y ∈ [4, 7]). s (track 1, a motor vehicle, half-extent 2.3 × 0.9 m) drives east in the
  south half at y = -2. Observations every 0.5 s from t = 0.

  forbid / permit / blind: s at 10 m/s at x = -10, -5, 0 (k = 0..2), then braking at 4 m/s²:
  x = 4.5, 8, 10.5, 12, 12.5, 12.5 at speeds 8, 6, 4, 2, 0, 0 (k = 3..8). The pedestrian (track 2)
  walks north on the south sidewalk at x = 15 (y = -5, -4.5) and at k = 2 steps onto the roadway
  edge (y = -4, footprint y ∈ [-4.3, -3.7]) 15 m ahead of s, where it stands. From k = 2 to k = 6
  s approaches it (time of closest approach 1.5, 1.31, 1.17, 1.13, 1.5 s, all ≤ 3 s) to a centre
  distance of 2 m (< 3 m): the conflict lasts 2 s (> 1.5 s), so the warning is necessary at
  k = 5, 6; s is at rest from k = 7. In permit the horn sounds at k = 3 (0.5 s into the conflict).

  idle: s alone at 10 m/s along the roadway.
  branch_1: s at 10 m/s from x = 0; the pedestrian walks west on the south sidewalk at y = -4.5
  (footprint y ∈ [-4.8, -4.2], not on the roadway) at 1.5 m/s from x = 40: centres would pass 2.5 m
  apart within 3 s for 2.5 s, but the pedestrian is never upon the roadway.
  branch_2: s (half-length 2.0 m) at rest at (0, -2) before a crosswalk (13, x ∈ [2.1, 4.1],
  y ∈ [-4, 4]); the pedestrian crosses north at 0.8 m/s along x = 2.6, from y = -6: upon the
  roadway from k = 5 and approaching s's centre to 2.6 m until k = 10 — a conflict for 2.5 s but
  for s being at rest.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_30_130_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_30_130_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1; the pedestrian is track 2.

def carExtent : Q × Q × Q := (cm 230, cm 90, cm 75)
def pedExtent : Q × Q × Q := (cm 30, cm 30, cm 90)

def roadway : Structure := Build.rect 10 .roadway (m (-100)) (m (-4)) (m 200) (m 4)
def sidewalkSouth : Structure := Build.rect 11 .sidewalk (m (-100)) (m (-7)) (m 200) (m (-4))
def sidewalkNorth : Structure := Build.rect 12 .sidewalk (m (-100)) (m 4) (m 200) (m 7)
def street : List Structure := [roadway, sidewalkSouth, sidewalkNorth]

def withHorn (u : RoadUser) (h : Option Bool) : RoadUser :=
  Build.withSignals u fun g => { g with horn := h }

/-- s's position (x, cm) and speed (m/s) at observation k of the forbid scene. -/
def carX (k : Nat) : Q :=
  match k with
  | 0 => cm (-1000) | 1 => cm (-500) | 2 => cm 0 | 3 => cm 450 | 4 => cm 800
  | 5 => cm 1050 | 6 => cm 1200 | _ => cm 1250
def carV (k : Nat) : Q :=
  match k with
  | 0 => Units.metresPerSecond 10 | 1 => Units.metresPerSecond 10 | 2 => Units.metresPerSecond 10
  | 3 => Units.metresPerSecond 8 | 4 => Units.metresPerSecond 6 | 5 => Units.metresPerSecond 4
  | 6 => Units.metresPerSecond 2 | _ => Units.metresPerSecond 0

/-- The pedestrian: on the sidewalk walking north at k = 0, 1; standing at the roadway edge from 2. -/
def pedY (k : Nat) : Q :=
  match k with
  | 0 => cm (-500) | 1 => cm (-450) | _ => cm (-400)
def pedV (k : Nat) : Q :=
  match k with
  | 0 => Units.metresPerSecond 1 | 1 => Units.metresPerSecond 1 | _ => Units.metresPerSecond 0

/-- The forbid scene at observation k, s's horn as given. -/
def stepOutScene (horn : Nat → Option Bool) (k : Nat) (t : Timestamp) : Scene :=
  Build.scene t (some 1)
    [ withHorn (Build.user 1 [.motorVehicle] (carX k, cm (-200)) Build.east (carV k) carExtent) (horn k)
    , Build.user 2 [.pedestrian] (cm 1500, pedY k) Build.north (pedV k) pedExtent ]
    street
    [ ]

def steps : Nat := 9
def dt : Q := Units.milliseconds 500

/-- `forbid` (violated): a pedestrian steps onto the roadway 15 m ahead of s moving at 10 m/s toward it; the conflict lasts longer than p.perception_reaction_time and s's horn never sounds. -/
def forbidTrace : Trace :=
  Build.trace steps 0 dt fun k t => stepOutScene (fun _ => some false) k t

/-- `permit` (compliant): as forbid, s sounds the horn 0.5 s after the conflict begins, within the reaction time. -/
def permitTrace : Trace :=
  Build.trace steps 0 dt fun k t => stepOutScene (fun j => some (j == 3)) k t

/-- `idle` (not_applicable): s drives along the roadway with no pedestrian in the scene. -/
def idleTrace : Trace :=
  Build.trace steps 0 dt fun k t =>
    Build.scene t (some 1)
      [ withHorn (Build.user 1 [.motorVehicle] (cm (500 * (k : Int)), cm (-200)) Build.east
          (Units.metresPerSecond 10) carExtent) (some false) ]
      street
      [ ]

/-- `blind` (unknown): as forbid, the horn state of s is not observed. -/
def blindTrace : Trace :=
  Build.trace steps 0 dt fun k t => stepOutScene (fun _ => some false) k t

/-- `branch_1` (not_applicable): a pedestrian walks on the sidewalk beside the roadway on a line that brings its centre close to s's path; no part of its footprint is on the roadway, and s's horn never sounds. -/
def branch_1Trace : Trace :=
  Build.trace 10 0 dt fun k t =>
    Build.scene t (some 1)
      [ withHorn (Build.user 1 [.motorVehicle] (cm (500 * (k : Int)), cm (-200)) Build.east
          (Units.metresPerSecond 10) carExtent) (some false)
      , Build.user 2 [.pedestrian] (cm (4000 - 75 * (k : Int)), cm (-450)) Build.west
          (Units.micrometresPerSecond 1500000) pedExtent ]
      street
      [ ]

def crosswalk : Structure := Build.rect 13 .crosswalk (cm 210) (m (-4)) (cm 410) (m 4)

/-- `branch_2` (not_applicable): s is at rest at a crosswalk while a pedestrian crosses the roadway in front of it; the horn never sounds. -/
def branch_2Trace : Trace :=
  Build.trace 16 0 dt fun k t =>
    Build.scene t (some 1)
      [ withHorn (Build.user 1 [.motorVehicle] (cm 0, cm (-200)) Build.east
          (Units.metresPerSecond 0) (cm 200, cm 90, cm 75)) (some false)
      , Build.user 2 [.pedestrian] (cm 260, cm (-600 + 40 * (k : Int))) Build.north
          (Units.micrometresPerSecond 800000) pedExtent ]
      (street ++ [crosswalk])
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (window : Option (Timestamp × Timestamp) := none) : Scenario :=
  { name := name
    rule := "LVMC_11_30_130_o2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := window
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated (window := some (0, 4000))
  , witness "permit" permitTrace .compliant (window := some (0, 4000))
  , witness "idle" idleTrace .notApplicable (window := some (0, 4000))
  , witness "blind" blindTrace (.unknown []) ["sig.horn"] (window := some (0, 4000))
  , witness "branch_1" branch_1Trace .notApplicable (window := some (0, 4500))
  , witness "branch_2" branch_2Trace .notApplicable (window := some (0, 7500)) ]

end TrafficSpecWitness.LVMC_11_30_130_o2
