/-
  Witnesses for NRS_484B_560_3_o2.

  Geometry (every figure is the witness's own and appears nowhere in the rule):
  - A highway (region 1) runs north, x ∈ [-12, 12], y ∈ [-100, 100].
  - Two-lane scenes: a northbound lane 10, x ∈ [0, 4], and a southbound lane 11, x ∈ [-4, 0], each
    on highway 1, each with painted markings (broken yellow centre, solid white edge).
  - Four-lane scene (`idle`): northbound lanes 10 (x ∈ [0, 4]) and 12 (x ∈ [4, 8]), southbound lanes
    11 (x ∈ [-4, 0]) and 13 (x ∈ [-8, -4]), each with at least one painted marking.
  - A railroad crossing (region 20, kind railroad) spans the highway at y ∈ [20, 30].
  - A railway signal (device 30) governing every lane, its lights flashing; the set member rule
    `member_flashing_railway_signal_halt` requires a halt of a road user occupying a lane it governs.
  - Cars: half-length 2.5 m, half-width 1 m, at rest, heading north. The subject (track 1) has its
    front 10 m before the crossing (well inside p.crossing_queue_reach = 30 m); the other car
    (track 2) stands beside it with a 1 m lateral gap (well inside p.adjacent_line_lateral_gap =
    3 m), or queued 4 m behind it (`permit`).
  Three observations 1 s apart; nothing looks back.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_560_3_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_560_3_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The rule the `requiredBy` of y2 ranges over here: a road user in a lane governed by a railway
    signal whose lights flash is required to halt. -/
def memberStop : Rule :=
  { id := "member_flashing_railway_signal_halt"
    laws := []
    binders := [ { name := "v", cls := .tt } ]
    applicability :=
      .existsRegion (.lit "lane") "l"
        (.and (.atom "rel_occupies" [.var "v", .var "l"] [])
          (.existsDevice (.lit "railway_signal_or_gate") "d"
            (.and (.atom "dev_governs" [.var "d", .var "l"] [])
                  (.atom "dev_railway_signal_or_gate_lights" [.var "d", .lit "flashing"] []))))
    obligation := .cmp (.measure "kin_speed" [.var "v"]) .eq (.lit Q.zero .metrePerSecond)
    cases :=
      [ { name := "halt"
          kind := .requires .halt
          shown := .cmp (.measure "kin_speed" [.var "v"]) .eq (.lit Q.zero .metrePerSecond) } ] }

def halfCar : Q × Q × Q := (cm 250, m 1, cm 75)

def car (track : TrackId) (x y : Q) : RoadUser :=
  Build.user track [.motorVehicle] (x, y) Build.north Q.zero halfCar

def highway : Structure := Build.rect 1 .highway (m (-12)) (m (-100)) (m 12) (m 100)

def crossing : Structure :=
  { Build.rect 20 .railwayCrossing (m (-12)) (m 20) (m 12) (m 30) with crossingKind := some .railroad }

/-- A lane on highway 1 between x0 and x1, with its direction and its two side markings. -/
def laneOn (id : RegionId) (x0 x1 : Int) (dir : Vec)
    (left right : MarkingType × MarkingColour) : Structure :=
  { id := id
    kind := .lane
    boundary := some [(m x0, m (-100)), (m x1, m (-100)), (m x1, m 100), (m x0, m 100)]
    lane := some { direction := some dir, markingLeft := some left, markingRight := some right }
    ways := some [1] }

def twoLanes : List Structure :=
  [ laneOn 10 0 4 Build.north (.broken, .yellow) (.solid, .white)
  , laneOn 11 (-4) 0 Build.south (.broken, .yellow) (.solid, .white) ]

def fourLanes : List Structure :=
  [ laneOn 10 0 4 Build.north (.doubleSolid, .yellow) (.broken, .white)
  , laneOn 12 4 8 Build.north (.broken, .white) (.curb, .white)
  , laneOn 11 (-4) 0 Build.south (.doubleSolid, .yellow) (.broken, .white)
  , laneOn 13 (-8) (-4) Build.south (.broken, .white) (.curb, .white) ]

def railSignal (governs : List RegionId) : Device :=
  { Build.device 30 .railwaySignalOrGate governs (some (m 13, m 18)) with railLights := some .flashing }

def sceneWith (users : List RoadUser) (lanes : List Structure) (t : Timestamp) : Scene :=
  Build.scene t (some 1) users (highway :: crossing :: lanes) [railSignal (lanes.map (·.id))]

/-- `forbid` (violated): On a two-lane two-way highway, a car is at rest 10 m before a flashing railroad crossing beside another car at rest 1 m to its left, both heading to the crossing. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneWith [car 1 (m 2) (cm 750), car 2 (m (-1)) (cm 750)] twoLanes t

/-- `permit` (compliant): The car is at rest 10 m before the flashing crossing, alone in its lane, with the other car queued behind it. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneWith [car 1 (m 2) (cm 750), car 2 (m 2) (cm (-150))] twoLanes t

/-- `idle` (not_applicable): As forbid, but the highway is marked with two lanes each way (four lanes). -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneWith [car 1 (m 6) (cm 750), car 2 (m 3) (cm 750)] fourLanes t

/-- `blind` (unknown): As forbid, but the cars' headings and their relations to each other are not observed. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (violated): the car stands on the crossing itself (not ahead of it), beside another
    car 1 m to its left: s occupies the railroad crossing. -/
def branch1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneWith [car 1 (m 2) (m 25), car 2 (m (-1)) (m 25)] twoLanes t

/-- Four lanes on the highway, the outer southbound one (13) with no painted marking on either side. -/
def fourLanesOneUnpainted : List Structure :=
  [ laneOn 10 0 4 Build.north (.doubleSolid, .yellow) (.broken, .white)
  , laneOn 12 4 8 Build.north (.broken, .white) (.curb, .white)
  , laneOn 11 (-4) 0 Build.south (.doubleSolid, .yellow) (.broken, .white)
  , laneOn 13 (-8) (-4) Build.south (.none, .white) (.curb, .white) ]

/-- Three lanes along the highway and a fourth lane of it (14) running east, across s's line of
    travel, beyond the crossing; all four painted. -/
def threeLanesAndCrossLane : List Structure :=
  [ laneOn 10 0 4 Build.north (.doubleSolid, .yellow) (.broken, .white)
  , laneOn 12 4 8 Build.north (.broken, .white) (.curb, .white)
  , laneOn 11 (-4) 0 Build.south (.doubleSolid, .yellow) (.broken, .white)
  , { laneOn 14 0 0 Build.east (.solid, .white) (.solid, .white) with
      boundary := some [(m (-8), m 40), (m 8, m 40), (m 8, m 44), (m (-8), m 44)] } ]

/-- `branch_2` (violated): as idle, but the outer southbound lane carries no painted marking: the
    highway is marked for three lanes only, and the two cars abreast form two lanes. -/
def branch2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneWith [car 1 (m 6) (cm 750), car 2 (m 3) (cm 750)] fourLanesOneUnpainted t

/-- `branch_3` (violated): as idle, but the fourth painted lane of the highway runs east, across the
    cars' line of travel: three lanes along it, and the two cars abreast form two lanes. -/
def branch3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneWith [car 1 (m 6) (cm 750), car 2 (m 3) (cm 750)] threeLanesAndCrossLane t

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_560_3_o2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [memberStop] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.heading", "rel.longitudinal_overlap", "rel.same_direction", "rel.surface_gap"]
  , witness "branch_1" branch1Trace .violated
  , witness "branch_2" branch2Trace .violated
  , witness "branch_3" branch3Trace .violated ]

end TrafficSpecWitness.NRS_484B_560_3_o2
