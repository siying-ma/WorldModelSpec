/-
  Witnesses for NRS_484B_560_3_o1.

  Geometry (the witness's own figures; none appears in the rule):
  - Two eastbound lanes, x ∈ [-100, 100]: lane 12 (right, ordinal 2 of 2) y ∈ [0, 4], lane 11
    (left, ordinal 1 of 2) y ∈ [4, 8]; both designated east.
  - Railroad crossing 13: x ∈ [20, 30], y ∈ [-2, 10], kind railroad.
  - Railway signal 101 at (19, 10), lights flashing (dark in `idle`).
  - The car (track 1), heading east, at rest, half-extent 2 m × 1 m: its front at x = 10, 10 m
    before the crossing; centre y = 5.5 (left lane, body y 4.5..6.5), y = 2 (right lane), or
    y = 4 (straddling the lane line, body 3..5).
  - `branch_1`: a truck (track 2) at rest, heading east, centre (8, 2), half-extent 4 m × 1.5 m
    (body y 0.5..3.5): 1 m to the right of the car's body, their projections sharing 4 m.
  - `branch_3`: the car at rest on the crossing, centre (25, 5.5).
  Three observations 1 s apart; no temporal operator is read.
  The rule-set operator `requiredBy .halt` ranges over one small member rule: a road user must
  halt where a railway signal's lights flash.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_560_3_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_560_3_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The member rule `requiredBy .halt` reads here: a road user halts where a railway signal's
    lights flash. -/
def atRest : Formula := .cmp (.measure "kin_speed" [.var "s"]) .eq (.lit Q.zero .metrePerSecond)

def railSignalHalt : Rule :=
  { id := "witness_railway_signal_halt"
    laws := []
    binders := [ { name := "s", cls := .tt } ]
    applicability :=
      .existsDevice (.lit "railway_signal_or_gate") "d"
        (.atom "dev_railway_signal_or_gate_lights" [.var "d", .lit "flashing"] [])
    obligation := atRest
    cases := [ { name := "halt_at_flashing_signal", kind := .requires .halt, shown := atRest } ] }

def leftLane : Structure :=
  Build.lane 11 [(m (-100), m 4), (m 100, m 4), (m 100, m 8), (m (-100), m 8)] Build.east
    none (some 12) (some 1) (some 2)

def rightLane : Structure :=
  Build.lane 12 [(m (-100), m 0), (m 100, m 0), (m 100, m 4), (m (-100), m 4)] Build.east
    (some 11) none (some 2) (some 2)

def crossing : Structure :=
  { Build.rect 13 .railwayCrossing (m 20) (m (-2)) (m 30) (m 10) with crossingKind := some .railroad }

def structures : List Structure := [leftLane, rightLane, crossing]

def railSignal (lights : RailLights) : Device :=
  { Build.device 101 .railwaySignalOrGate [11, 12] (some (m 19, m 10)) with railLights := some lights }

def car (x y : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (x, y) Build.east Q.zero (m 2, m 1, cm 75)

def truck : RoadUser :=
  Build.user 2 [.truck] (m 8, m 2) Build.east Q.zero (m 4, cm 150, m 2)

def sceneTrace (users : List RoadUser) (lights : RailLights) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) users structures [railSignal lights]

/-- `forbid` (violated): A car is at rest in the left of two same-direction lanes 10 m before a railroad crossing whose railway signal flashes; the right lane beside it is empty and no other road user is present. -/
def forbidTrace : Trace := sceneTrace [car (m 8) (cm 550)] .flashing

/-- `permit` (compliant): The car is at rest wholly in the right lane 10 m before the flashing crossing. -/
def permitTrace : Trace := sceneTrace [car (m 8) (m 2)] .flashing

/-- `idle` (not_applicable): The car is in the left lane 10 m before the crossing; no rule requires it to halt (signal dark, no sign, no officer). -/
def idleTrace : Trace := sceneTrace [car (m 8) (cm 550)] .dark

/-- `blind` (unknown): As permit, but the lanes' ordinals and counts (lane adjacency) are not observed, so whether the car's lane is the rightmost of its direction is unknown; no other road user is present. -/
def blindTrace : Trace := sceneTrace [car (m 8) (m 2)] .flashing

/-- `branch_1` (compliant): As forbid, but a truck stands abreast of the car on its right, 1 m away, in the right lane, heading the same way. -/
def branch_1Trace : Trace := sceneTrace [car (m 8) (cm 550), truck] .flashing

/-- `branch_2` (violated): The car is at rest 10 m before the flashing crossing straddling the line between the left and right same-direction lanes, its footprint overlapping both; no other road user is present. -/
def branch_2Trace : Trace := sceneTrace [car (m 8) (m 4)] .flashing

/-- `branch_3` (violated): The car is at rest on the flashing crossing itself, in the left lane; no other road user is present (the crossing is reached through occupancy, not the approach). -/
def branch_3Trace : Trace := sceneTrace [car (m 25) (cm 550)] .flashing

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_560_3_o1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [railSignalHalt] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.lane_adjacency"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .violated ]

end TrafficSpecWitness.NRS_484B_560_3_o1
