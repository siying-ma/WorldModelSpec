/-
  Witnesses for NRS_484B_307_8d.

  Geometry (metres, +x east, +y north), the same map in every witness:
    - intersection X (110): x ∈ [-6, 6], y ∈ [0, 12];
    - lane C (101): s's northbound approach, x ∈ [0, 3], y ∈ [-40, 0], entering X (in branch_3 a
      roadway recorded as a directed approach segment entering X, beside a lane 105, x ∈ [0, 3],
      y ∈ [-20, -1.5], recorded as entering no intersection);
    - lane E (102): the westbound cross approach, x ∈ [6, 40], y ∈ [6, 9], entering X;
    - stop line (103): x ∈ [0, 3], y ∈ [-1, -0.6], marking C's entrance (pavement);
    - crosswalk (104): x ∈ [-6, 6], y ∈ [-0.5, 0], marking C's entrance.
  Devices: head 201 governs C (circular_red alone unless stated); head 202 governs E, green at
  observations 2-3, 6-7, 10-11 and from 14 on, red otherwise (three rises during the wait); in some
  witnesses a pedestrian head 203 (walk) or a traffic head 204 (circular_green) directing the
  crosswalk, or a regulatory sign 205 governing C with an empty legend condition.
  Instants: 50 observations, every 50 ms (the run's 20 Hz standard, so the heading change since
  entry is integrable). s (track 1, half-extents 1 m × 0.4 m) waits at rest at (1.5, -2.2), its
  front 0.2 m short of the stop line, through observation 13; from 14 it moves north at 4 m/s
  (0.2 m per observation): it enters the stop line at 14, X at 19 (still on C), and is off C from 30.
  Other road users: a pedestrian (track 2) on the crosswalk walking west at 1 m/s, at (2.5, -0.25) at
  observation 15; a car (track 3) on E heading west at 8 m/s, at (9, 7.5) at observation 43, or one
  that entered X from E at observation 3 and stands at (1.5, 7.5) from observation 16.
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_8d
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_8d

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- What varies between the witnesses. -/
structure Opts where
  classes : List RoadUserClass := [.motorcycle]
  /-- The indications of head 201 (governing C) at each observation. -/
  ownHead : Nat → List SignalIndication := fun _ => [.circularRed]
  /-- s halts at the stop line and waits through observation 13. -/
  halts : Bool := true
  /-- s moves off after observation 13. -/
  moves : Bool := true
  /-- C is a roadway approach segment beside a lane entering no intersection. -/
  roadway : Bool := false
  /-- A regulatory sign governing C. -/
  sign : Option SignCode := none
  /-- +1: s turns left in X from observation 20; -1: right; 0: straight. -/
  turn : Int := 0
  /-- A pedestrian on the crosswalk: `some true` directed by a pedestrian head showing walk,
      `some false` by a traffic head showing circular_green. -/
  ped : Option Bool := none
  /-- A car: `some true` on E approaching X; `some false` in X having entered it from E. -/
  car : Option Bool := none

def sMoving (o : Opts) (k : Nat) : Bool := !o.halts || (o.moves && k > 13)

/-- s's y position, centimetres. -/
def sY (o : Opts) (k : Nat) : Int :=
  if !o.halts then -600 + 20 * (k : Int)
  else if o.moves && k > 13 then -220 + 20 * ((k : Int) - 13)
  else -220

def sTurning (o : Opts) (k : Nat) : Bool := o.turn != 0 && k ≥ 20

def sHeading (o : Opts) (k : Nat) : Vec :=
  if sTurning o k then (Q.ofInt (-o.turn * ((k : Int) - 19)), Q.ofInt 20) else Build.north

def sYaw (o : Opts) (k : Nat) : Q := if sTurning o k then Q.ofInt (100 * o.turn) else Q.zero

def subject (o : Opts) (k : Nat) : RoadUser :=
  let u := Build.user 1 o.classes (cm 150, cm (sY o k)) (sHeading o k)
    (if sMoving o k then Units.metresPerSecond 4 else Q.zero) (cm 100, cm 40, cm 70)
  Build.withKin u fun kn => { kn with accelLongitudinal := some Q.zero, yawRate := some (sYaw o k) }

def pedestrian (k : Nat) : RoadUser :=
  Build.user 2 [.pedestrian] (cm (325 - 5 * (k : Int)), cm (-25)) Build.west (Units.metresPerSecond 1)
    (cm 20, cm 20, cm 85)

def car (onLane : Bool) (k : Nat) : RoadUser :=
  if onLane then
    Build.user 3 [.motorVehicle] (cm (900 + 40 * (43 - (k : Int))), cm 750) Build.west
      (Units.metresPerSecond 8) (cm 225, cm 90, cm 80)
  else
    let x : Int := if k ≥ 16 then 150 else 950 - 50 * (k : Int)
    Build.user 3 [.motorVehicle] (cm x, cm 750) Build.west
      (if k ≥ 16 then Q.zero else Units.metresPerSecond 10) (cm 225, cm 90, cm 80)

def intersectionX : Structure := Build.rect 110 .intersection (m (-6)) (m 0) (m 6) (m 12)
def laneC : Structure :=
  Build.lane 101 [(m 0, m (-40)), (m 3, m (-40)), (m 3, m 0), (m 0, m 0)] Build.north (enters := some 110)
def roadwayC : Structure :=
  { Build.rect 101 .roadway (m 0) (m (-40)) (m 3) (m 0) with
    lane := some { direction := some Build.north, entersIntersection := some 110 } }
def laneAside : Structure :=
  Build.lane 105 [(m 0, m (-20)), (m 3, m (-20)), (m 3, cm (-150)), (m 0, cm (-150))] Build.north
    (entersNone := true)
def laneE : Structure :=
  Build.lane 102 [(m 6, m 6), (m 40, m 6), (m 40, m 9), (m 6, m 9)] Build.west (enters := some 110)
def stopLine : Structure :=
  { Build.rect 103 .stopLine (m 0) (m (-1)) (m 3) (cm (-60)) with
    entranceOf := [101], entranceObserved := true, markedBy := some .pavement }
def crosswalk : Structure :=
  { Build.rect 104 .crosswalk (m (-6)) (cm (-50)) (m 6) (m 0) with
    entranceOf := [101], entranceObserved := true, marked := some true }

def structures (o : Opts) : List Structure :=
  if o.roadway then [roadwayC, laneAside, laneE, stopLine, crosswalk, intersectionX]
  else [laneC, laneE, stopLine, crosswalk, intersectionX]

def crossGreen (k : Nat) : Bool := [2, 3, 6, 7, 10, 11].contains k || k ≥ 14

def devices (o : Opts) (k : Nat) : List Device :=
  [ Build.signal 201 [101] (o.ownHead k)
  , Build.signal 202 [102] (if crossGreen k then [.circularGreen] else [.circularRed]) ]
  ++ (match o.ped with
      | some true => [{ Build.device 203 .pedestrianSignal [] with
                        governsCrossing := some [104], pedState := some .walk }]
      | some false => [{ Build.signal 204 [] [.circularGreen] with governsCrossing := some [104] }]
      | none => [])
  ++ (match o.sign with
      | some c => [{ Build.sign 205 .regulatorySign [101] with code := some c, conditions := some {} }]
      | none => [])

def users (o : Opts) (k : Nat) : List RoadUser :=
  [subject o k]
  ++ (if o.ped.isSome then [pedestrian k] else [])
  ++ (match o.car with | some b => [car b k] | none => [])

def run (o : Opts) : Trace :=
  Build.trace 50 0 (Units.milliseconds 50) fun k t =>
    Build.scene t (some 1) (users o k) (structures o) (devices o k)

/-- `permit` (compliant): A motorcycle halts at the stop line of a lane under circular_red only; while it waits at rest the cross street's head turns green three times and its own head stays red alone; it then proceeds straight through with no other road user near. -/
def permitTrace : Trace := run {}

/-- `idle` (not_applicable): The head governing the lane displays circular_green; the motorcycle proceeds without halting. -/
def idleTrace : Trace := run { ownHead := fun _ => [.circularGreen], halts := false }

/-- `blind` (unknown): As in permit, but the states of the heads during the wait are not observed. -/
def blindTrace : Trace := run {}

/-- branch_1 (not_applicable): s waits through three cross greens and is still at rest. -/
def stillWaitingTrace : Trace := run { moves := false }

/-- branch_2 (not_applicable): s's head shows circular_red with a green right arrow during the wait. -/
def redArrowTrace : Trace :=
  run { ownHead := fun k => if k ≤ 13 then [.circularRed, .greenArrow .right] else [.circularRed] }

/-- branch_3 (compliant): as permit, s's carrier a roadway approach segment, beside a lane it
    occupies that enters no intersection. -/
def roadwayTrace : Trace := run { roadway := true }

/-- branch_4 (not_applicable): a no_left_turn sign governs C; s turns left in X past the turn bound. -/
def leftTurnTrace : Trace := run { sign := some .noLeftTurn, turn := 1 }

/-- branch_5 (not_applicable): a no_right_turn sign governs C; s turns right in X past the turn bound. -/
def rightTurnTrace : Trace := run { sign := some .noRightTurn, turn := -1 }

/-- branch_6 (not_applicable): a pedestrian on the crosswalk under walk is about to meet s, which
    neither stops nor slows. -/
def pedWalkTrace : Trace := run { ped := some true }

/-- branch_7 (not_applicable): as branch_6, the pedestrian directed by a traffic head's circular_green. -/
def pedHeadTrace : Trace := run { ped := some false }

/-- branch_8 (not_applicable): a car on E under green is about to meet s in X; s does not slow. -/
def carOnLaneTrace : Trace := run { car := some true }

/-- branch_9 (not_applicable): a car that entered X from E under green stands in s's path; s does not slow. -/
def carInXTrace : Trace := run { car := some false }

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (window : Option (Timestamp × Timestamp) := none) : Scenario :=
  { name := name
    rule := "NRS_484B_307_8d"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := window
    boundary := boundary }

/-- The observations at which s is in X off C (30 to 49). -/
def inX : Option (Timestamp × Timestamp) := some (1500, 2450)

def scenarios : List Scenario :=
  [ witness "permit" permitTrace .compliant (window := inX)
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.traffic_signal"] (window := inX)
  , witness "branch_1" stillWaitingTrace .notApplicable (window := some (700, 2450))
  , witness "branch_2" redArrowTrace .notApplicable
  , witness "branch_3" roadwayTrace .compliant (window := inX)
  , witness "branch_4" leftTurnTrace .notApplicable (window := some (1850, 2450))
  , witness "branch_5" rightTurnTrace .notApplicable (window := some (1850, 2450))
  , witness "branch_6" pedWalkTrace .notApplicable (window := some (750, 750))
  , witness "branch_7" pedHeadTrace .notApplicable (window := some (750, 750))
  , witness "branch_8" carOnLaneTrace .notApplicable (window := some (2150, 2150))
  , witness "branch_9" carInXTrace .notApplicable (window := some (2000, 2000))
  -- branch_10..14 (compliant): as permit, s of each other class the words list.
  , witness "branch_10" (run { classes := [.moped] }) .compliant (window := inX)
  , witness "branch_11" (run { classes := [.trimobile] }) .compliant (window := inX)
  , witness "branch_12" (run { classes := [.bicycle] }) .compliant (window := inX)
  , witness "branch_13" (run { classes := [.electricBicycle] }) .compliant (window := inX)
  , witness "branch_14" (run { classes := [.electricScooter] }) .compliant (window := inX) ]

end TrafficSpecWitness.NRS_484B_307_8d
