/-
  Witnesses for NRS_484B_307_3a.

  Geometry (metres, +x east, +y north), instants 1 s apart from t = 0:
  - intersection 10: the square [-10, 10] × [-10, 10] (an intersection carries no lane record, so
    `st_lane_enters` with it as the carrier is unknown: `blind` places its conflict where the
    subject is not in the intersection, so that candidate is decided false by occupancy);
  - lane 20: northbound approach on the south leg, x ∈ [0, 4], y ∈ [-40, -10], entering 10;
  - lane 21: eastbound approach on the west leg, x ∈ [-40, -14], y ∈ [-4, 0], entering 10;
  - crosswalk 30 across the west leg, x ∈ [-14, -10], y ∈ [-10, 10], marking lane 21's entrance;
  - crosswalk 31 across the south leg, x ∈ [-10, 10], y ∈ [-14, -10], marking lane 20's entrance;
  - head 50: traffic signal governing lane 20; head 51: pedestrian signal directing 30 and 31.
  Subject 1: a motor vehicle, half-extents 2.5 × 1 m, 5 m/s. Left turn: (2,-16) N, (2,-11) N,
  (-1,-7) and (-4,-3) heading (-3/5, 4/5), (-8, 0) heading (-4/5, 3/5): in lane 20 only, then in
  lane 20 and the intersection, then in the intersection only.
  Pedestrian 2 walks north at 1 m/s along x = -12 in crosswalk 30, from y = -4. At the last
  instant the closest approach of the centres is 0.8 s ahead at about 1.79 m (< 3 m, < 3 s).
  Bicycle 3 (branch_2) rides east at 2 m/s within the intersection along y = -3; at the third
  instant the right-turning subject at (5,-7) closes to about 1.94 m in 1.12 s (< 2.5 m, < 3 s).
  Every figure here is the witness's own and appears nowhere in the rule.

  `lawful` ranges in every witness over one small device-instruction rule (`pedDontWalk`): a
  pedestrian may not be within a crosswalk whose pedestrian head shows dont_walk_steady.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_3a
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_3a

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The device-instruction rule `lawful` ranges over here: a pedestrian within a crosswalk whose
    pedestrian head shows dont_walk_steady is out of compliance. -/
def pedDontWalk : Rule :=
  { id := "W_NRS_484B_307_3a_ped_dont_walk"
    laws := []
    binders := [ { name := "p", cls := .atom "ru_aggregate" [.var "p", .lit "DEF-NRS-484A-165::pedestrian"] [] } ]
    applicability :=
      .existsDevice (.lit "pedestrian_signal") "d"
        (.existsRegion (.lit "crosswalk") "k"
          (.and (.atom "dev_governs_crossing" [.var "d", .var "k"] [])
            (.and (.atom "dev_pedestrian_signal_state" [.var "d", .lit "dont_walk_steady"] [])
              (.atom "rel_occupies" [.var "p", .var "k"] []))))
    obligation := .ff
    purposes := [.deviceInstruction] }

def v5 : Q := Units.metresPerSecond 5
def zero : Q := Q.zero
def hNW1 : Vec := (Units.ratio (-3) 5, Units.ratio 4 5)
def hNW2 : Vec := (Units.ratio (-4) 5, Units.ratio 3 5)
def hNE1 : Vec := (Units.ratio 3 5, Units.ratio 4 5)

def car (pos : Vec) (h : Vec) (v a : Q) : RoadUser :=
  Build.withKin (Build.user 1 [.motorVehicle] pos h v (cm 250, m 1, cm 75))
    fun kn => { kn with accelLongitudinal := some a }

/-- The subject's left turn from lane 20, keeping its speed; `aLast` its acceleration at the last
    instant. -/
def leftTurn (aLast : Q) (k : Nat) : RoadUser :=
  match k with
  | 0 => car (m 2, m (-16)) Build.north v5 zero
  | 1 => car (m 2, m (-11)) Build.north v5 zero
  | 2 => car (m (-1), m (-7)) hNW1 v5 zero
  | 3 => car (m (-4), m (-3)) hNW1 v5 zero
  | _ => car (m (-8), m 0) hNW2 v5 aLast

/-- branch_1: the subject halts within the intersection at the fourth instant and stays. -/
def leftTurnHalting (k : Nat) : RoadUser :=
  match k with
  | 0 => car (m 2, m (-16)) Build.north v5 zero
  | 1 => car (m 2, m (-11)) Build.north v5 zero
  | 2 => car (m (-1), m (-7)) hNW1 v5 zero
  | 3 => car (cm (-250), m (-5)) hNW1 zero (Units.metresPerSecondSq (-5))
  | _ => car (cm (-250), m (-5)) hNW1 zero zero

/-- branch_2: the subject's right turn from lane 20, keeping its speed. -/
def rightTurn (k : Nat) : RoadUser :=
  match k with
  | 0 => car (m 2, m (-16)) Build.north v5 zero
  | 1 => car (m 2, m (-11)) Build.north v5 zero
  | _ => car (m 5, m (-7)) hNE1 v5 zero

/-- Pedestrian 2 walking north in crosswalk 30. -/
def pedestrian (k : Nat) : RoadUser :=
  Build.user 2 [.pedestrian] (m (-12), m (-4 + (k : Int))) Build.north (Units.metresPerSecond 1)
    (cm 30, cm 30, cm 90)

/-- Bicycle 3 riding east within the intersection. -/
def bicycle (k : Nat) : RoadUser :=
  Build.user 3 [.bicycle] (m (4 + 2 * (k : Int)), m (-3)) Build.east (Units.metresPerSecond 2)
    (cm 90, cm 30, cm 90)

def structures : List Structure :=
  [ Build.rect 10 .intersection (m (-10)) (m (-10)) (m 10) (m 10)
  , Build.lane 20 [(m 0, m (-40)), (m 4, m (-40)), (m 4, m (-10)), (m 0, m (-10))] Build.north
      (enters := some 10)
  , Build.lane 21 [(m (-40), m (-4)), (m (-14), m (-4)), (m (-14), m 0), (m (-40), m 0)] Build.east
      (enters := some 10)
  , { Build.rect 30 .crosswalk (m (-14)) (m (-10)) (m (-10)) (m 10) with
        entranceOf := [21], entranceObserved := true, marked := some true }
  , { Build.rect 31 .crosswalk (m (-10)) (m (-14)) (m 10) (m (-10)) with
        entranceOf := [20], entranceObserved := true, marked := some true } ]

def head (shows : List SignalIndication) : Device := Build.signal 50 [20] shows

def pedHead (st : PedSignalState) : Device :=
  { Build.device 51 .pedestrianSignal [] with pedState := some st, governsCrossing := some [30, 31] }

def leftArrow : List SignalIndication := [.circularGreen, .greenArrow .left]

/-- `forbid` (violated): head g governing approach lane c of intersection x shows circular_green and green_arrow(left); s (vehicle) turns left within x having entered it from c, keeping its speed; pedestrian p walks in crosswalk k that marks the entrance of another approach of x, under a pedestrian head showing walk; s's closest approach to p falls within p.pedestrian_crossing_conflict_horizon to below p.pedestrian_crossing_conflict_clearance. -/
def forbidTrace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [leftTurn zero k, pedestrian k] structures [head leftArrow, pedHead .walk]

/-- `permit` (compliant): head g governing approach lane c of x shows circular_green and green_arrow(left); s enters x from c and turns left; no other road user is in the scene. -/
def permitTrace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [leftTurn zero k] structures [head leftArrow, pedHead .walk]

/-- `idle` (not_applicable): head g governing c shows circular_green alone, with no arrow; s enters x from c. -/
def idleTrace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [leftTurn zero k] structures [head [.circularGreen], pedHead .walk]

/-- `blind` (unknown): as in forbid, but which travel regions head g governs is not observed. The
    conflict with the lawful pedestrian is the one of `branch_4`, while s is still in its approach
    lane c: there the only candidate selection left open is the one through c, open only for
    `dev.governs`. -/
def blindTrace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (m 2, m (-22 + 5 * (k : Int))) Build.north v5 zero
      , Build.user 2 [.pedestrian] (m (5 - (k : Int)), m (-12)) Build.west (Units.metresPerSecond 1)
          (cm 30, cm 30, cm 90) ]
      structures [{ head leftArrow with governs := [], governsObserved := false }, pedHead .walk]

/-- `branch_1` (compliant): as in forbid, but s halts within x, its speed below p.halt_speed_tolerance, until p has crossed (at rest from the fourth instant to the end). -/
def branch_1Trace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [leftTurnHalting k, pedestrian k] structures [head leftArrow, pedHead .walk]

/-- `branch_2` (violated): head g shows circular_green and green_arrow(right); s turns right within x keeping its speed; bicycle o, which entered x lawfully from another approach, is within x and s's closest approach to it falls within p.conflict_horizon to below p.conflict_clearance. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [rightTurn k, bicycle k] structures
      [head [.circularGreen, .greenArrow .right], pedHead .walk]

/-- `branch_3` (compliant): as in forbid, but p entered k while its pedestrian head showed dont_walk_steady and remains in k, violating a device-instruction rule engaged for it: p is not lawfully within the crosswalk. -/
def branch_3Trace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [leftTurn zero k, pedestrian k] structures [head leftArrow, pedHead .dontWalkSteady]

/-- `branch_4` (violated): s is still in approach lane c, not yet in x, moving at its speed towards pedestrian p walking west in crosswalk 31, which marks c's own entrance; the closest approach falls within the pedestrian horizon below the pedestrian clearance. -/
def branch_4Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (m 2, m (-22 + 5 * (k : Int))) Build.north v5 zero
      , Build.user 2 [.pedestrian] (m (5 - (k : Int)), m (-12)) Build.west (Units.metresPerSecond 1)
          (cm 30, cm 30, cm 90) ]
      structures [head leftArrow, pedHead .walk]

/-- `branch_5` (compliant): as in forbid, but at the instant of the conflict s slows at 3 m/s², more than the conflict-response deceleration. -/
def branch_5Trace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [leftTurn (Units.metresPerSecondSq (-3)) k, pedestrian k] structures
      [head leftArrow, pedHead .walk]

/-- `purpose_device_instruction_on` (violated): as in forbid: head g showing circular_green and green_arrow(left) governs s's approach lane and s moves into conflict with lawful pedestrian p in the adjacent crosswalk. -/
def purpose_device_instruction_onTrace : Trace := forbidTrace

/-- `purpose_device_instruction_off` (not_applicable): the same scenes as purpose_device_instruction_on with no traffic signal head in the scene. -/
def purpose_device_instruction_offTrace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [leftTurn zero k, pedestrian k] structures []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") (last : Timestamp := 4000) : Scenario :=
  { name := name
    rule := "NRS_484B_307_3a"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, last)
    boundary := boundary
    setMembers := [pedDontWalk] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.governs"] (last := 1000)
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .violated (last := 2000)
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .violated (last := 1000)
  , witness "branch_5" branch_5Trace .compliant
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable ]

end TrafficSpecWitness.NRS_484B_307_3a
