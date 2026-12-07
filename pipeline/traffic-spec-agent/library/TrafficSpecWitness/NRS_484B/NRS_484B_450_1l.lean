/-
  Witnesses for NRS_484B_450_1l.

  Geometry (every figure is the witness's own and appears nowhere in the rule): a highway (100)
  running east, x from −50 to 100 m, y from −5 to 12 m; its right road edge (101) is the strip
  y ∈ [−0.2, 0] lying on the highway; the curb lane (102) is y ∈ [0, 3], the travel lane (103)
  y ∈ [3, 7], both heading east. Bodies are cars of half-length 2.3 m, half-width 1 m.
  Car v (track 2) is at rest at (1, 1.3): its body spans y ∈ [0.3, 2.3], 0.3 m from the edge
  (reach 0.6 m). Car s (track 1) stands at (0, 4.1): its body spans y ∈ [3.1, 5.1], the lateral gap
  to v is 0.8 m (bound 1.5 m), its body is 3.1 m from the edge, and the bodies overlap 3.6 m along
  the heading. In the junction branches the lanes end at x = 6 at an intersection (104), lane 103
  entering it, with a stop line (105) at x ∈ [5, 5.3] marking 103's entrance, 2.7 m ahead of s's
  front (stop-point tolerance 5 m).

  The law exception (s5) is read against one small set member: a flagger's stop direction
  governing a travel region the road user occupies requires it to halt.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_450_1l
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_450_1l

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def ext : Q × Q × Q := (cm 230, m 1, cm 75)

/-- The set member of `requiredBy`: a flagger directing stop requires a halt. -/
def flaggerMember : Rule :=
  { id := "W_flagger_stop"
    laws := ["W-flagger-stop"]
    binders := [ { name := "s", cls := .tt } ]
    applicability :=
      .existsDevice (.lit "human_direction") "d"
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "dev_governs" [.var "d", .var "r"] [])
          (.and (.atom "rel_occupies" [.var "s", .var "r"] [])
          (.and (.atom "dev_human_direction_role" [.var "d", .lit "flagger"] [])
                (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] [])))))
    obligation := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"]
    cases :=
      [ { name := "flagger_stop", kind := .requires .halt
          shown := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"] } ] }

def structures (junction : Bool) : List Structure :=
  let edge : Structure := { Build.rect 101 .roadEdge (m (-50)) (cm (-20)) (m 100) (m 0) with ways := some [100] }
  let hw := Build.rect 100 .highway (m (-50)) (m (-5)) (m 100) (m 12)
  if junction then
    [ hw, edge
    , Build.lane 102 [(m (-50), m 0), (m 6, m 0), (m 6, m 3), (m (-50), m 3)] Build.east
    , Build.lane 103 [(m (-50), m 3), (m 6, m 3), (m 6, m 7), (m (-50), m 7)] Build.east
        (enters := some 104)
    , Build.rect 104 .intersection (m 6) (m (-5)) (m 30) (m 12)
    , { Build.rect 105 .stopLine (m 5) (m 3) (cm 530) (m 7) with
          entranceOf := [103], entranceObserved := true } ]
  else
    [ hw, edge
    , Build.lane 102 [(m (-50), m 0), (m 100, m 0), (m 100, m 3), (m (-50), m 3)] Build.east
    , Build.lane 103 [(m (-50), m 3), (m 100, m 3), (m 100, m 7), (m (-50), m 7)] Build.east ]

def carS (x : Q) (speed : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (x, cm 410) Build.east speed ext

def carV : RoadUser :=
  Build.user 2 [.motorVehicle] (m 1, cm 130) Build.east Q.zero ext

/-- A scene: s at `x` with `speed`, v at the curb, extra users and devices. -/
def sceneOf (t : Timestamp) (x speed : Q) (others : List RoadUser) (devs : List Device)
    (junction : Bool := false) (withV : Bool := true) : Scene :=
  Build.scene t (some 1) ([carS x speed] ++ (if withV then [carV] else []) ++ others)
    (structures junction) devs

/-- `forbid` (violated): Car s stands at rest in the travel lane abreast of car v, which is at rest with its body 0.3 m from the right road edge lying on the highway; the bodies overlap along s's heading, the lateral gap is 0.8 m, s is farther from the edge than v. No other road user is in the scene, no officer or device governs s's lane, and no rule requires s to halt. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => sceneOf t (m 0) Q.zero [] []

/-- `permit` (compliant): Same scene, but s drives past v at 5 m/s: it is beside v on the highway side and not at rest. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf t (m (5 * (k : Int) - 5)) (Units.metresPerSecond 5) [] []

/-- `idle` (not_applicable): Car s stands at rest in the travel lane; no vehicle is at rest at the curb or edge beside it. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => sceneOf t (m 0) Q.zero [] [] (withV := false)

/-- `blind` (unknown): As forbid, but the bodies' extents and the gaps between them are not observed, so whether s's and v's bodies overlap along s's heading is unknown. -/
def blindTrace : Trace :=
  -- With the extents masked, Core measures a body's ground distance to a region from its reference
  -- point; so that only the masked overlap and gap leave the applicability open, v here is a narrow
  -- motorcycle (half-width 0.3 m) at rest with its body 0.1 m from the edge (centre 0.4 m from it),
  -- and s stands 0.8 m beside it (centre y = 2.5 m).
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m 0, cm 250) Build.east Q.zero ext
      , Build.user 2 [.motorcycle] (m 1, cm 40) Build.east Q.zero (cm 110, cm 30, cm 70) ]
      (structures false) []

/-- `branch_1` (compliant): As forbid, but a police officer governing s's lane directs stop. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneOf t (m 0) Q.zero []
      [ { Build.device 1 .humanDirection [103] with
            humanRole := some .policeOfficer, humanIndication := some .stop } ]

/-- `branch_2` (compliant): As forbid, but a car stands at rest 2 m ahead of s in its path, holding it in a queue. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneOf t (m 0) Q.zero [Build.user 3 [.motorVehicle] (cm 660, cm 410) Build.east Q.zero ext] []

/-- `branch_3` (compliant): As forbid, but a flagger governing s's lane directs stop: no police
    officer, but the law (the set member) requires s to halt. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneOf t (m 0) Q.zero []
      [ { Build.device 1 .humanDirection [103] with
            humanRole := some .flagger, humanIndication := some .stop } ]

/-- `branch_4` (compliant): As forbid, but a railway gate governing s's lane is down. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneOf t (m 0) Q.zero []
      [ { Build.device 1 .railwaySignalOrGate [103] with
            railLights := some .dark, gate := some .down } ]

/-- `branch_9` (compliant): As forbid, but a railway signal governing s's lane flashes its lights,
    its gate still up. -/
def branch_9Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneOf t (m 0) Q.zero []
      [ { Build.device 1 .railwaySignalOrGate [103] with
            railLights := some .flashing, gate := some .up } ]

/-- `branch_5` (compliant): As forbid, but s's lane enters an intersection 6 m ahead, governed by a
    stop sign, and s stands short of the stop line. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneOf t (m 0) Q.zero [] [Build.sign 1 .stopSign [103]] (junction := true)

/-- `branch_6` (compliant): As branch_5, but a traffic signal head governing s's lane shows
    circular red instead of a stop sign. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneOf t (m 0) Q.zero [] [Build.signal 1 [103] [.circularRed]] (junction := true)

/-- `branch_7` (violated): As branch_5, but the junction's stop sign governs only the curb lane:
    no device governs s's approach. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneOf t (m 0) Q.zero [] [Build.sign 1 .stopSign [102]] (junction := true)

/-- `branch_8` (compliant): As forbid, but a car comes up behind s in its lane at 5 m/s: its centre
    approaches s's within the conflict horizon. -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 200) fun k t =>
    sceneOf t (m 0) Q.zero
      [Build.user 3 [.motorVehicle] (m ((k : Int) - 9), cm 410) Build.east (Units.metresPerSecond 5) ext] []

/-- `purpose_standing_or_parking_halt` (violated): Car s comes to rest abreast of car v, which is at rest 0.3 m from the curb of the highway, the lateral gap 0.8 m; nothing ahead of s, no officer, device or other road user. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => sceneOf t (m 0) Q.zero [] []

/-- `purpose_standing_or_parking_move` (compliant): Same situation, but s creeps past v at 1 m/s without coming to rest. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf t (m (k : Int)) (Units.metresPerSecond 1) [] []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_450_1l"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [flaggerMember] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["rel.longitudinal_overlap", "kin.extent", "rel.surface_gap"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .violated
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.NRS_484B_450_1l
