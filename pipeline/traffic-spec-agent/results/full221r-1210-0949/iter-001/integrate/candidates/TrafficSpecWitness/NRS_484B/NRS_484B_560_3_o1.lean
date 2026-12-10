/-
  Witnesses for NRS_484B_560_3_o1.

  Geometry (the witness's own figures; none appears in the rule):
  - A highway (region 1) runs east–west, x ∈ [-100, 100] m, y ∈ [-3, 10] m. Two eastbound lanes lie
    on it: lane 11 (ordinal 1 of 2, the left one), y ∈ [3.5, 7]; lane 12 (ordinal 2 of 2, the right
    one), y ∈ [0, 3.5]. Lane 11's right neighbour is 12; lane 12's left neighbour is 11.
  - A railroad crossing (region 100) spans x ∈ [20, 30] across the highway.
  - The car (track 1) is 4.5 m long and 1.8 m wide, heading east. Waiting, it stands with its
    reference point at x = 0, so its front is 17.75 m from the crossing (reach 30 m).
  - A police officer (device 200) directing stop governs both lanes; the library member rule
    `member_officer_stop` requires a vehicle in a lane the stop direction governs to halt.
  - Three observations at 1 s spacing.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_560_3_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_560_3_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The library rule the `requiredBy halt` ranges over here: a stop direction from a person
    directing traffic, governing the lane a road user occupies, requires it to halt. -/
def memberOfficerStop : Rule :=
  { id := "member_officer_stop"
    laws := ["member"]
    binders := [ { name := "v", cls := .tt } ]
    applicability :=
      .existsDevice (.lit "human_direction") "d"
        (.and (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] [])
          (.existsRegion (.lit "lane") "r"
            (.and (.atom "dev_governs" [.var "d", .var "r"] [])
              (.atom "rel_occupies" [.var "v", .var "r"] []))))
    obligation := .cmp (.measure "kin_speed" [.var "v"]) .eq (.lit Q.zero .metrePerSecond)
    cases :=
      [ { name := "officer_stop"
          kind := .requires .halt
          shown := .cmp (.measure "kin_speed" [.var "v"]) .eq (.lit Q.zero .metrePerSecond) } ] }

def box (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

def highway : Structure := Build.rect 1 .highway (m (-100)) (m (-3)) (m 100) (m 10)

def leftLane : Structure :=
  { Build.lane 11 (box (m (-100)) (cm 350) (m 100) (m 7)) Build.east none (some 12) (some 1) (some 2)
    with ways := some [1] }

def rightLane : Structure :=
  { Build.lane 12 (box (m (-100)) (m 0) (m 100) (cm 350)) Build.east (some 11) none (some 2) (some 2)
    with ways := some [1] }

def crossing : Structure :=
  { Build.rect 100 .railwayCrossing (m 20) (m (-3)) (m 30) (m 10) with crossingKind := some .railroad }

def structures : List Structure := [highway, leftLane, rightLane, crossing]

def officer : Device :=
  { Build.device 200 .humanDirection [11, 12] (some (m 18, m 8)) with
      humanRole := some .policeOfficer, humanIndication := some .stop }

def carExtent : Q × Q × Q := (cm 225, cm 90, cm 75)

/-- The car standing still with its reference point at (x, y). -/
def car (x y : Q) : RoadUser := Build.user 1 [.motorVehicle] (x, y) Build.east Q.zero carExtent

/-- `forbid` (violated): A police officer directs a car to stop at a railroad crossing (a library case requiring it to be at rest holds); the car waits within the crossing queue reach in the left of two same-direction lanes while the right lane beside it is empty. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car (m 0) (cm 525) ]
      structures
      [ officer ]

/-- `permit` (compliant): As forbid, but the car waits in the right lane of its direction: decided with s alone. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car (m 0) (cm 175) ]
      structures
      [ officer ]

/-- `idle` (not_applicable): The car drives over a railroad crossing; no rule requires it to halt there. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m (15 + 10 * (k : Int)), cm 525) Build.east (Units.metresPerSecond 10) carExtent ]
      structures
      [ ]

/-- `blind` (unknown): As forbid, but the lane adjacency of the car's lane is not recorded. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (violated): As permit, but the car stands in the right lane reaching 0.7 m into the
    left lane, beyond the intrusion tolerance. -/
def branch1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car (m 0) (cm 330) ]
      structures
      [ officer ]

/-- `branch_2` (compliant): As forbid, but another car stands abreast in the right lane. -/
def branch2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car (m 0) (cm 525)
      , Build.user 2 [.motorVehicle] (m 0, cm 175) Build.east Q.zero carExtent ]
      structures
      [ officer ]

/-- `branch_3` (violated): The car is halted on the railroad crossing itself, in the left lane, with
    the right lane empty; the source supplies occupancy but no region geometry (`st.region_geometry`
    absent), so the ground distance to the crossing is unknown and the occupancy alone places the
    car at the crossing. -/
def branch3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car (m 25) (cm 525) ]
      structures
      [ officer ]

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
    setMembers := [memberOfficerStop] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.lane_adjacency"]
  , witness "branch_1" branch1Trace .violated
  , witness "branch_2" branch2Trace .compliant
  , witness "branch_3" branch3Trace .violated ["st.region_geometry"] ]

end TrafficSpecWitness.NRS_484B_560_3_o1
