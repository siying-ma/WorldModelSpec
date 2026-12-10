/-
  Witnesses for NRS_484B_307_7a_o3.

  Geometry (metres, +x east, +y north; one observation per second):
  - intersection 100: the square x ∈ [-10, 10], y ∈ [-10, 10];
  - lane 101: the northbound approach x ∈ [0, 4], y ∈ [-40, -10], entering 100;
  - signal head 1 governs lane 101 and shows flashing_yellow_arrow(left) (circular_green in `idle`).
  - s (track 1) and o (track 2) are cars, half-length 2.5 m, half-width 1 m.
  s comes up lane 101 at 6 m/s (y = -16, then y = -10, where its body overlaps both the lane and the
  intersection: the entry), then turns left, heading west at 5 m/s through (0, 0).
  o comes south through the intersection on x = -2 at 5 m/s (y = 14, 9, 4, -1, …).
  At the third observation s at (0, 0) westbound and o at (-2, 4) southbound close to a centre
  distance of about 1.4 m in 0.6 s: below the 2.5 m clearance within the 3 s horizon.
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_7a_o3
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_7a_o3

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mps (n : Int) : Q := Units.metresPerSecond n
def mps2 (n : Int) : Q := Units.metresPerSecondSq n

-- Binders ↦ tracks: s ↦ 1

def xing : Structure := Build.rect 100 .intersection (m (-10)) (m (-10)) (m 10) (m 10)
def laneN : Structure :=
  Build.lane 101 [(m 0, m (-40)), (m 4, m (-40)), (m 4, m (-10)), (m 0, m (-10))] Build.north
    (enters := some 100)

def fyaLeft : SignalIndication := .flashingYellowArrow .left
def head (shows : List SignalIndication) : Device := Build.signal 1 [101] shows

/-- A car with its longitudinal acceleration observed. -/
def car (track : TrackId) (x y : Q) (h : Vec) (v : Q) (a : Q) : RoadUser :=
  Build.withKin (Build.user track [.motorVehicle] (x, y) h v (cm 250, m 1, m 1))
    fun k => { k with accelLongitudinal := some a }

/-- o: southbound on x = -2 at 5 m/s, y = 14 - 5k. -/
def oncoming (k : Nat) : RoadUser :=
  car 2 (m (-2)) (m (14 - 5 * (k : Int))) Build.south (mps 5) (mps2 0)

/-- s turning left without halting; `a` its longitudinal acceleration once in the turn. -/
def turner (a : Q) : Nat → RoadUser
  | 0 => car 1 (m 2) (m (-16)) Build.north (mps 6) (mps2 0)
  | 1 => car 1 (m 2) (m (-10)) Build.north (mps 6) (mps2 0)
  | 2 => car 1 (m 0) (m 0) Build.west (mps 5) a
  | _ => car 1 (m (-5)) (m 0) Build.west (mps 5) a

def turnTrace (devs : List Device) (a : Q) (withOther : Bool := true) : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      (if withOther then [turner a k, oncoming k] else [turner a k])
      [xing, laneN]
      devs

/-- `forbid` (violated): s turns left under flashing_yellow_arrow(left); an oncoming car is crossing the intersection; s keeps its speed and its closest approach to that car, within the horizon, is below the clearance. -/
def forbidTrace : Trace := turnTrace [head [fyaLeft]] (mps2 0)

/-- s halts in the intersection at (0.3, -5), facing north, while o passes 2.3 m (centre to centre)
    to its left, then turns west once o has left the intersection. -/
def waiter : Nat → RoadUser
  | 0 => car 1 (m 2) (m (-16)) Build.north (mps 6) (mps2 0)
  | 1 => car 1 (m 2) (m (-10)) Build.north (mps 6) (mps2 0)
  | 2 => car 1 (cm 30) (m (-5)) Build.north (mps 0) (mps2 0)
  | 3 => car 1 (cm 30) (m (-5)) Build.north (mps 0) (mps2 0)
  | 4 => car 1 (cm 30) (m (-5)) Build.north (mps 0) (mps2 0)
  | 5 => car 1 (cm 30) (m (-5)) Build.north (mps 0) (mps2 0)
  | 6 => car 1 (m (-3)) (m (-2)) Build.west (mps 5) (mps2 0)
  | _ => car 1 (m (-8)) (m (-2)) Build.west (mps 5) (mps2 0)

/-- `permit` (compliant): The same scene; s halts within the intersection until the oncoming car has passed, then completes its turn. -/
def permitTrace : Trace :=
  Build.trace 8 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [waiter k, oncoming k] [xing, laneN] [head [fyaLeft]]

/-- `idle` (not_applicable): The head governing the approach displays circular_green only; s turns left. -/
def idleTrace : Trace := turnTrace [head [.circularGreen]] (mps2 0)

/-- `blind` (unknown): As in forbid, but the state of the head governing the approach is not observed. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): s turns left under flashing_yellow_arrow(left) and no other road user is in the scene. -/
def branch_1Trace : Trace := turnTrace [head [fyaLeft]] (mps2 0) (withOther := false)

/-- `purpose_device_instruction_on` (violated): A head displaying flashing_yellow_arrow(left) governs s's lane; s turns left without slowing, cutting close in front of an oncoming car in the intersection. -/
def purpose_device_instruction_onTrace : Trace := forbidTrace

/-- `purpose_device_instruction_off` (not_applicable): The same conduct, but no signal head governs s's lane: there is no device instruction to yield under. -/
def purpose_device_instruction_offTrace : Trace := turnTrace [] (mps2 0)

/-- `branch_2` (violated): s still on lane 101 at (2, -14), 8 m/s north, outside the intersection,
    under the arrow; o crosses the intersection eastbound at (-4, -6), 4 m/s; their centres close to
    about 0.9 m in about 1.1 s. The duty binds on the approach, before entry. -/
def branch_2Trace : Trace :=
  Build.trace 1 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car 1 (m 2) (m (-14)) Build.north (mps 8) (mps2 0)
      , car 2 (m (-4)) (m (-6)) Build.east (mps 4) (mps2 0) ]
      [xing, laneN]
      [head [fyaLeft]]

/-- Roadway 102: a northbound directed approach segment x ∈ [0, 8], y ∈ [-40, -10] entering 100; lane
    103 (x ∈ [4, 8]) on it enters 100; lane 104 (x ∈ [-4, 1/2], southbound) enters no intersection.
    The head governs the roadway only. -/
def roadN : Structure :=
  { Build.rect 102 .roadway (m 0) (m (-40)) (m 8) (m (-10)) with
    lane := some { direction := some Build.north, entersIntersection := some 100 } }
def laneEast : Structure :=
  Build.lane 103 [(m 4, m (-40)), (m 8, m (-40)), (m 8, m (-10)), (m 4, m (-10))] Build.north
    (enters := some 100)
def laneSouth : Structure :=
  Build.lane 104 [(m (-4), m (-40)), (cm 50, m (-40)), (cm 50, m (-10)), (m (-4), m (-10))] Build.south
    (entersNone := true)

/-- `branch_3` (violated): s on roadway 102 at (1, -14), 8 m/s north, straddling the southbound lane
    104, which enters no intersection, and not in lane 103: the roadway is its approach carrier, under
    the arrow governing the roadway; o crosses eastbound at (-4, -6), 4 m/s; centres close to about
    0.9 m in about 1 s. -/
def branch_3Trace : Trace :=
  Build.trace 1 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car 1 (m 1) (m (-14)) Build.north (mps 8) (mps2 0)
      , car 2 (m (-4)) (m (-6)) Build.east (mps 4) (mps2 0) ]
      [xing, roadN, laneEast, laneSouth]
      [Build.signal 1 [102] [fyaLeft]]

/-- `branch_4` (compliant): as in forbid, but once in the turn s brakes at 3 m/s²: it is slowing at
    a deceleration above the response level when the close approach is predicted. -/
def branch_4Trace : Trace := turnTrace [head [fyaLeft]] (mps2 (-3))

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_307_7a_o3"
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
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .compliant ]

end TrafficSpecWitness.NRS_484B_307_7a_o3
