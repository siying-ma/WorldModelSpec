/-
  Witnesses for NRS_484B_307_7a_o2.

  Geometry (metres, +x east, +y north; one observation per second unless stated):
    intersection 10: the square [-10, 10] × [-10, 10].
    south leg: lane 20 northbound x ∈ [0, 4], y ∈ [-60, -10], enters 10 (s's approach);
               lane 21 southbound x ∈ [-4, 0], enters none.
    west leg:  lane 22 westbound y ∈ [0, 4], x ∈ [-60, -10], enters none (s's exit);
               lane 23 eastbound y ∈ [-4, 0], enters 10.
    crosswalk 30 across the west leg, x ∈ [-14, -10], y ∈ [-10, 10], marks the entrance of lane 23.
    crosswalk 31 across the south leg, x ∈ [-4, 4], y ∈ [-14, -10], marks the entrance of lane 20.
    head 40 governs lane 20 (roadway 50 in branch_5).
  s (track 1) is a motor vehicle 5 m × 2 m, at 8 m/s: (2,-35), (2,-27), (2,-19) north on lane 20;
  (2,-11) north, its footprint across the lane's end and the intersection (the entry); (0,-4)
  heading north-west (−3/5, 4/5); (-6, 1) heading west, inside the intersection.
  The pedestrian (track 2, 0.6 m square) walks north at 1 m/s in crosswalk 30 at x = -12 from
  y = -6. At the sixth observation s (heading west from (-6,1)) and the pedestrian (-12,-1) reach a
  closest centre distance of about 1.2 m in about 0.8 s, well inside 3 m and 3 s; at every earlier
  observation the closest approach is beyond 6 m or later than the horizon.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_7a_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_7a_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mps (n : Int) : Q := Units.metresPerSecond n
def mps2 (n : Int) : Q := Units.metresPerSecondSq n

-- Binders ↦ tracks: s ↦ 1

def rectPts (x0 y0 x1 y1 : Int) : List Vec := [(m x0, m y0), (m x1, m y0), (m x1, m y1), (m x0, m y1)]

def northWest : Vec := (Units.ratio (-3) 5, Units.ratio 4 5)

def intersection : Structure := Build.rect 10 .intersection (m (-10)) (m (-10)) (m 10) (m 10)
def laneNorthIn : Structure := Build.lane 20 (rectPts 0 (-60) 4 (-10)) Build.north (enters := some 10)
def laneSouthOut : Structure := Build.lane 21 (rectPts (-4) (-60) 0 (-10)) Build.south (entersNone := true)
def laneWestOut : Structure := Build.lane 22 (rectPts (-60) 0 (-10) 4) Build.west (entersNone := true)
def laneEastIn : Structure := Build.lane 23 (rectPts (-60) (-4) (-10) 0) Build.east (enters := some 10)
def crosswalkWest : Structure :=
  { Build.rect 30 .crosswalk (m (-14)) (m (-10)) (m (-10)) (m 10) with
      marked := some true, entranceOf := [23], entranceObserved := true }
def crosswalkSouth : Structure :=
  { Build.rect 31 .crosswalk (m (-4)) (m (-14)) (m 4) (m (-10)) with
      marked := some true, entranceOf := [20], entranceObserved := true }
/-- A directed approach segment recorded as a roadway, in place of lane 20 (branch_5). -/
def roadwayNorthIn : Structure :=
  { Build.rect 50 .roadway (m 0) (m (-60)) (m 4) (m (-10)) with
      lane := some { direction := some Build.north, entersIntersection := some 10 } }

def structures : List Structure :=
  [intersection, laneNorthIn, laneSouthOut, laneWestOut, laneEastIn, crosswalkWest, crosswalkSouth]
def structuresRoadway : List Structure :=
  [intersection, roadwayNorthIn, laneSouthOut, laneWestOut, laneEastIn, crosswalkWest,
   { crosswalkSouth with entranceOf := [50] }]

def head (governs : List RegionId) (shows : List SignalIndication) : Device := Build.signal 40 governs shows
def fya : List SignalIndication := [.flashingYellowArrow .left]

/-- s, a motor vehicle, with its longitudinal acceleration observed. -/
def sAt (pos : Vec) (h : Vec) (v : Q) (a : Q) : RoadUser :=
  Build.withKin (Build.user 1 [.motorVehicle] pos h v (cm 250, m 1, cm 75))
    fun k => { k with accelLongitudinal := some a }

/-- The pedestrian. -/
def ped (pos : Vec) (h : Vec) (v : Q) : RoadUser :=
  Build.withKin (Build.user 2 [.pedestrian] pos h v (cm 30, cm 30, cm 90))
    fun k => { k with accelLongitudinal := some Q.zero }

/-- s's left turn, observation by observation. -/
def turnPose : Nat → Vec × Vec
  | 0 => ((m 2, m (-35)), Build.north)
  | 1 => ((m 2, m (-27)), Build.north)
  | 2 => ((m 2, m (-19)), Build.north)
  | 3 => ((m 2, m (-11)), Build.north)
  | 4 => ((m 0, m (-4)), northWest)
  | _ => ((m (-6), m 1), Build.west)

def sTurning (k : Nat) (a : Q := Q.zero) : RoadUser := sAt (turnPose k).1 (turnPose k).2 (mps 8) a

/-- The pedestrian crossing the west leg northward in crosswalk 30. -/
def pedWest (k : Nat) : RoadUser := ped (m (-12), m (-6 + (k : Int))) Build.north (mps 1)

/-- The turn under a head over lane 20 showing `shows`, with the pedestrian present or not. -/
def turnTrace (shows : Nat → List SignalIndication) (withPed : Bool) (devices : Bool := true)
    (accelAtConflict : Q := Q.zero) : Trace :=
  Build.trace 6 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      ([sTurning k (if k = 5 then accelAtConflict else Q.zero)] ++ (if withPed then [pedWest k] else []))
      structures
      (if devices then [head [20] (shows k)] else [])

/-- `forbid` (violated): s turns left under flashing_yellow_arrow(left); a pedestrian is in the crosswalk across its exit leg; s keeps its speed and its closest approach to the pedestrian, within the horizon, is below the clearance. -/
def forbidTrace : Trace := turnTrace (fun _ => fya) true

/-- s halts in the intersection at (-3, 0), heading west, from the sixth to the eighteenth
    observation, while the pedestrian crosses; it then completes its turn. -/
def permitUser (k : Nat) : RoadUser :=
  if k ≤ 4 then sTurning k
  else if k ≤ 17 then sAt (m (-3), m 0) Build.west (mps 0) Q.zero
  else if k = 18 then sAt (m (-7), m 1) Build.west (mps 6) (mps2 3)
  else sAt (m (-14), m 2) Build.west (mps 8) Q.zero

/-- `permit` (compliant): The same scene; s halts short of the crosswalk until the pedestrian has crossed, then completes its turn. -/
def permitTrace : Trace :=
  Build.trace 20 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [permitUser k, pedWest k] structures [head [20] fya]

/-- `idle` (not_applicable): The head governing the approach displays circular_green only; s turns left past the crosswalk. -/
def idleTrace : Trace := turnTrace (fun _ => [.circularGreen]) true

/-- `blind` (unknown): As in forbid, but the state of the head governing the approach is not observed. -/
def blindTrace : Trace := turnTrace (fun _ => fya) true

/-- `branch_1` (compliant): s turns left under flashing_yellow_arrow(left) and no road user other than s is in the scene: the duty binds s alone and is met. -/
def branch_1Trace : Trace := turnTrace (fun _ => fya) false

/-- `branch_2` (compliant): as forbid, but at the conflict s brakes at 3 m/s² (slowing at least
    the conflict response deceleration grants precedence). -/
def branch_2Trace : Trace := turnTrace (fun _ => fya) true (accelAtConflict := mps2 (-3))

/-- `branch_3` (compliant): s halts inside the intersection at (-6, 1) heading west; a pedestrian
    within the intersection walks north at 1.5 m/s toward its side and its closest approach is about
    1 m within about 2.3 s: s is at rest, so it grants precedence. -/
def branch_3Trace : Trace :=
  Build.trace 7 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ (if k ≤ 4 then sTurning k else sAt (m (-6), m 1) Build.west (mps 0) Q.zero)
      , ped (m (-7), cm (-250 - 150 * (6 - (k : Int)))) Build.north (Units.ratio 3 2) ]
      structures [head [20] fya]

/-- `branch_4` (violated): s, still on lane 20 short of the intersection under the arrow, keeps
    8 m/s toward a pedestrian walking east in crosswalk 31 at its own entrance: closest approach
    about 2.1 m within 3 s. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sTurning k, ped (m (-3 + (k : Int)), m (-12)) Build.east (mps 1) ]
      structures [head [20] fya]

/-- `branch_5` (violated): as forbid, but the approach is a roadway segment recorded as entering
    the intersection, with no lane entering it; the head governs that roadway. s keeps to
    x = 0.5 m on the approach, its footprint also over lane 21, which enters no intersection, so the
    roadway is its approach carrier. -/
def branch_5User (k : Nat) : RoadUser :=
  if k ≤ 3 then sAt (cm 50, (turnPose k).1.2) Build.north (mps 8) Q.zero else sTurning k

def branch_5Trace : Trace :=
  Build.trace 6 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [branch_5User k, pedWest k] structuresRoadway [head [50] fya]

/-- `branch_7` (violated): as forbid, but the pedestrian walks north inside the intersection
    itself at x = -9, outside every crosswalk; s keeps 8 m/s and its closest approach is about
    1.6 m within about 0.4 s. -/
def branch_7Trace : Trace :=
  Build.trace 6 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [sTurning k, ped (m (-9), m (-6 + (k : Int))) Build.north (mps 1)]
      structures [head [20] fya]

/-- `branch_6` (compliant): as forbid, but the arrow turns steady yellow before s enters: at its
    entry no head over its carrier flashes, so its passage through the intersection is not under
    this duty, and no conflict arises on the approach. -/
def branch_6Trace : Trace := turnTrace (fun k => if k ≤ 2 then fya else [.yellowArrow .left]) true

/-- `purpose_device_instruction_on` (violated): A head displaying flashing_yellow_arrow(left) governs s's lane; s turns left without slowing, passing close by a pedestrian in the crosswalk of its exit leg. -/
def purpose_device_instruction_onTrace : Trace := turnTrace (fun _ => fya) true

/-- `purpose_device_instruction_off` (not_applicable): The same conduct, but no signal head governs s's lane: there is no device instruction to yield under. -/
def purpose_device_instruction_offTrace : Trace := turnTrace (fun _ => fya) true (devices := false)

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_307_7a_o2"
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
  , witness "blind" blindTrace (.unknown []) ["dev.traffic_signal"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .violated
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable ]

end TrafficSpecWitness.NRS_484B_307_7a_o2
