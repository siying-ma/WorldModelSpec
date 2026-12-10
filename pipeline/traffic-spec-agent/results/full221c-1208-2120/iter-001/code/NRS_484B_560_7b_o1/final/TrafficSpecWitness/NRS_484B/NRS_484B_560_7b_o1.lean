/-
  Witnesses for NRS_484B_560_7b_o1.

  Geometry (the witness's own figures; none appears in the rule). One eastbound carriageway along
  y = 0, 4 m wide (y ∈ [-2, 2]). The approach lane (region 10) runs from x = -100 to x = -7 and is
  governed by a stop sign (device 20); past a 2 m gap the departure lane (region 11) runs from
  x = -5 to x = 100. The level crossing (region 12) spans x ∈ [-4, 4], y ∈ [-6, 6]. The subject
  (track 1) is a motor vehicle, 4 m long and 2 m wide, observed once a second.

  Device-instruction rule of the witnesses (`setMembers`): a small stop-sign rule — once `s` has left
  a lane a stop sign governs, it must have been at rest on that lane at some observation of the
  last 60 s. It declares the device-instruction purpose, so it is the scope of the `lawful` leaf.

  forbid: s at x = -40, -30, -20, -10, 0, 10, 20 at 10 m/s: it passes the stop sign without halting
    and crosses the track (on the crossing at x = 0, within 30 m of it from x = -30 on).
  permit: s halts on the approach lane at x = -10 (two observations at rest), then crosses.
  idle: as forbid, but region 12 is an ordinary intersection and the only railroad crossing lies at
    x ∈ [500, 508], about 480 m away.
  blind: as forbid, with `st.railway_crossing` unobserved.
  branch_1: as forbid, with the crossing of kind streetcar.
  branch_2: as forbid, but the subject's body outline is not recorded (no extent): every ground
    distance is unknown, and the occupancy is stated; s is on the crossing at x = 0 (the occupancy
    limb alone makes the rule apply).
  branch_3: the approach lane ends at x = -27, the departure lane starts at x = -25; s passes the
    stop sign without halting and is at x = -20 (body 14 m short of the crossing) at the last
    observation: the queue-reach limb alone makes the rule apply.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_560_7b_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_560_7b_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def vS : Arg := .var "s"

/-- The stop-sign rule of the witnesses: having left a lane a stop sign governs, `s` was at rest on
    it within the last 60 s. -/
def stopSignRule : Rule :=
  let look : Term := .lit (Units.seconds 60) .second
  let onLane : Formula := .atom "rel_occupies" [vS, .var "l"] []
  let governed (φ : Formula) : Formula :=
    .existsDevice (.lit "stop_sign") "d"
      (.existsRegion (.lit "lane") "l" (.and (.atom "dev_governs" [.var "d", .var "l"] []) φ))
  { id := "W_NRS_484B_560_7b_o1_stop_sign"
    laws := ["witness"]
    binders := [ { name := "s", cls := .tt } ]
    applicability := governed (.and (.not onLane) (.onceWithin .time look "s" onLane))
    obligation := governed
      (.onceWithin .time look "s"
        (.and onLane (.cmp (.measure "kin_speed" [vS]) .eq (.lit Q.zero .metrePerSecond))))
    purposes := [.deviceInstruction] }

def car (x : Int) (speed : Int) : RoadUser :=
  Build.user 1 [.motorVehicle] (m x, m 0) Build.east (Units.metresPerSecond speed) (m 2, m 1, m 1)

def approachLane (x1 : Int) : Structure := Build.rect 10 .lane (m (-100)) (m (-2)) (m x1) (m 2)
def departureLane (x0 : Int) : Structure := Build.rect 11 .lane (m x0) (m (-2)) (m 100) (m 2)
def crossing (id : Nat) (x0 : Int) (kind : RailwayCrossingKind) : Structure :=
  { Build.rect id .railwayCrossing (m x0) (m (-6)) (m (x0 + 8)) (m 6) with crossingKind := some kind }
def stopSign : Device := Build.sign 20 .stopSign [10]

def forbidXs : List Int := [-40, -30, -20, -10, 0, 10, 20]

/-- A trace of the subject at the positions `xs` with the speeds `vs`, among `structures`. -/
def drive (xs vs : List Int) (structures : List Structure) : Trace :=
  Build.trace xs.length 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [car (xs.getD k 0) (vs.getD k 0)] structures [stopSign]

/-- `forbid` (violated): s, a vehicle alone in the scene, approaches a railroad crossing governed by a stop sign and crosses the track without halting; the stop-sign rule stating that device's instruction is violated for s. -/
def forbidTrace : Trace :=
  drive forbidXs [10, 10, 10, 10, 10, 10, 10]
    [approachLane (-7), departureLane (-5), crossing 12 (-4) .railroad]

/-- `permit` (compliant): Same crossing; s halts at the stopping place before the track, then crosses; every device-instruction rule engaged for s is complied with. -/
def permitTrace : Trace :=
  drive [-40, -30, -20, -10, -10, 0, 10, 20] [10, 10, 10, 0, 0, 10, 10, 10]
    [approachLane (-7), departureLane (-5), crossing 12 (-4) .railroad]

/-- `idle` (not_applicable): s runs a stop sign at an ordinary intersection far from any railway crossing. -/
def idleTrace : Trace :=
  drive forbidXs [10, 10, 10, 10, 10, 10, 10]
    [approachLane (-7), departureLane (-5), Build.rect 12 .intersection (m (-4)) (m (-6)) (m 4) (m 6),
     crossing 13 500 .railroad]

/-- `blind` (unknown): s crosses without halting as in forbid, but the source does not observe the level crossing, so whether s is at a railroad crossing is unknown. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (not_applicable): s runs a stop sign at a level crossing of kind streetcar: no railroad crossing. -/
def branch_1Trace : Trace :=
  drive forbidXs [10, 10, 10, 10, 10, 10, 10]
    [approachLane (-7), departureLane (-5), crossing 12 (-4) .streetcar]

/-- `branch_2` (violated): as forbid, the body outline unrecorded (ground distances unknown) and the
    occupancy stated: s runs the stop sign and is on the railroad crossing. -/
def branch_2Occupies (x : Int) : List (TrackId × RegionId) :=
  if x ≤ -10 then [(1, 10)] else if x == 0 then [(1, 11), (1, 12)] else [(1, 11)]

def branch_2Trace : Trace :=
  Build.trace forbidXs.length 0 (Units.seconds 1) fun k t =>
    let x := forbidXs.getD k 0
    Build.scene t (some 1) [Build.withKin (car x 10) fun kin => { kin with extent := none }]
      [approachLane (-7), departureLane (-5), crossing 12 (-4) .railroad] [stopSign]
      (occupies := some (branch_2Occupies x))

/-- `branch_3` (violated): s runs the stop sign and stops its run 14 m short of the railroad
    crossing, within the queue reach but not on it. -/
def branch_3Trace : Trace :=
  drive [-60, -50, -40, -30, -20] [10, 10, 10, 10, 10]
    [approachLane (-27), departureLane (-25), crossing 12 (-4) .railroad]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_560_7b_o1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [stopSignRule] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.railway_crossing"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .violated ]

end TrafficSpecWitness.NRS_484B_560_7b_o1
