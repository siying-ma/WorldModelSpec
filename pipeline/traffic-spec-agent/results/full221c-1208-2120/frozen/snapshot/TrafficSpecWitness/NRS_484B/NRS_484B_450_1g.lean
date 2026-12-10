/-
  Witnesses for NRS_484B_450_1g.

  Geometry (metres, +x east): a highway region 100 (x −100…40, y −20…20); lane 1 (x −100…0,
  y 0…4, direction east) on that highway, entering intersection 3 (x 0…20, y −10…10); a pavement
  stop line 4 (x −0.3…0, y 0…4) recorded as marking lane 1's entrance. The traffic signal head 50
  stands at (2, −1), roadside, governing lane 1 (in branch_8 the intersection only). s (track 1)
  is a motor vehicle 5 m long, 2 m wide, its reference point at y = 1.2 (at the curb), doors
  closed. With s at x = −5 the head lies 7 m ahead, 7 − 2.5 = 4.5 m ≤ 30 ft (9.144 m); in idle
  s is at x = −40, 42 − 2.5 = 39.5 m beyond it. Three observations 1 s apart (0.5 s in branch_4).
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_450_1g
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_450_1g

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The vehicle s at `x` (cm) on the curb side of lane 1, heading east, at `speed`. -/
def subj (x : Int) (speed : Q := Q.zero) : RoadUser :=
  Build.withSignals (Build.user 1 [.motorVehicle] (cm x, cm 120) Build.east speed (cm 250, m 1, cm 75))
    (fun g => { g with doorsOpen := some [] })

/-- Another motor vehicle in lane 1. -/
def other (x : Int) (speed : Q := Q.zero) : RoadUser :=
  Build.withSignals (Build.user 2 [.motorVehicle] (cm x, cm 120) Build.east speed (cm 250, m 1, cm 75))
    (fun g => { g with doorsOpen := some [] })

def highway : Structure := Build.rect 100 .highway (m (-100)) (m (-20)) (m 40) (m 20)
def lane1 : Structure :=
  { Build.lane 1 [(m (-100), m 0), (m 0, m 0), (m 0, m 4), (m (-100), m 4)] Build.east (enters := some 3)
    with ways := some [100] }
def junction : Structure := { Build.rect 3 .intersection (m 0) (m (-10)) (m 20) (m 10) with ways := some [100] }
def stopLine : Structure :=
  { Build.rect 4 .stopLine (cm (-30)) (m 0) (m 0) (m 4)
    with entranceOf := [1], entranceObserved := true, markedBy := some .pavement, ways := some [100] }

def structures : List Structure := [highway, lane1, junction, stopLine]

/-- The signal head 50. -/
def head (shows : List SignalIndication) (governs : List RegionId := [1])
    (mount : DeviceMounting := .roadside) (pos : Vec := (m 2, m (-1))) : Device :=
  { Build.signal 50 governs shows with position := some pos, mounting := some mount }

def green : Device := head [.circularGreen]

def scene1 (t : Timestamp) (users : List RoadUser) (devices : List Device) : Scene :=
  Build.scene t (some 1) users structures devices

/-- `forbid` (violated): s, a vehicle alone in the scene, stands at the curb in a lane on a highway; a roadside traffic signal head governing that lane displays circular_green and lies ahead of s along the lane direction well within the literal distance; no officer, no other road user. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => scene1 t [subj (-500)] [green]

/-- `permit` (compliant): Same place; s is at rest behind another vehicle at rest in its path ahead at a gap within the queue standstill gap. -/
def permitTrace : Trace :=
  -- s at x = −7 (front −4.5), the other at x = −1.5 (rear −4.0): gap 0.5 m.
  Build.trace 3 0 (Units.seconds 1) fun _k t => scene1 t [subj (-700), other (-150)] [green]

/-- `idle` (not_applicable): s stands at the curb in a lane whose roadside signal head lies far ahead of it, beyond the literal distance. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => scene1 t [subj (-4000)] [green]

/-- `blind` (unknown): As in forbid, but the position of the signal head is not observed, so whether s is within the distance is unknown. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => scene1 t [subj (-500)] [green]

/-- `branch_1` (compliant): The roadside head governing s's lane displays circular_red; s is at rest at the stop line marking its lane's entrance into the intersection the lane enters, within the distance. -/
def branch_1Trace : Trace :=
  -- s at x = −4: front −1.5, 1.2 m short of the stop line; head 6 m ahead.
  Build.trace 3 0 (Units.seconds 1) fun _k t => scene1 t [subj (-400)] [head [.circularRed]]

/-- `branch_2` (compliant): A police officer's direction with indication stop governs s's lane; s is at rest within the distance. -/
def officer : Device :=
  { Build.device 60 .humanDirection [1] with humanRole := some .policeOfficer, humanIndication := some .stop }
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => scene1 t [subj (-500)] [green, officer]

/-- `branch_3` (not_applicable): As in forbid, but the head is mounted overhead, not at the side of the highway. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    scene1 t [subj (-500)] [head [.circularGreen] (mount := .overhead)]

/-- `branch_4` (compliant): another vehicle comes up behind s in its lane at 5 m/s, closing on s
    within the conflict horizon; s at rest to avoid that conflict (g4, closest approach). -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    scene1 t [subj (-500), other (-1700 + 250 * (k : Int)) (m 5)] [green]

/-- `branch_5` (compliant): a stop sign governs s's lane; s is at rest at the stop line of its
    lane, the head showing green (g7, stop sign). -/
def stopSign : Device := Build.sign 61 .stopSign [1]
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => scene1 t [subj (-400)] [green, stopSign]

/-- `branch_6` (compliant): a railway gate, down with lights dark, governs s's lane; s at rest
    (g7, gate). -/
def gateDown : Device :=
  { Build.device 62 .railwaySignalOrGate [1] with railLights := some .dark, gate := some .down }
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => scene1 t [subj (-500)] [green, gateDown]

/-- `branch_7` (compliant): a railway signal with lights flashing, gate up, governs s's lane; s at
    rest (g7, lights). -/
def lightsFlashing : Device :=
  { Build.device 62 .railwaySignalOrGate [1] with railLights := some .flashing, gate := some .up }
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => scene1 t [subj (-500)] [green, lightsFlashing]

/-- `branch_8` (violated): the roadside head governs only the intersection lane 1 enters; s
    stands within the distance (g9, control through the intersection entered). -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    scene1 t [subj (-500)] [head [.circularGreen] (governs := [3])]

/-- `branch_9` (not_applicable): the roadside head governing s's lane stands behind s (at x = −12),
    so s is not upon the approach to it (g9, "upon the approach"). -/
def branch_9Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    scene1 t [subj (-500)] [head [.circularGreen] (pos := (m (-12), m (-1)))]

/-- `branch_10` (compliant): a flagger's stop direction governs s's lane, and the set member rule
    requires s to halt there; s at rest (g5, compliance with law). -/
def flagger : Device :=
  { Build.device 63 .humanDirection [1] with humanRole := some .flagger, humanIndication := some .stop }
def branch_10Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => scene1 t [subj (-500)] [green, flagger]

/-- `purpose_standing_or_parking_halt` (violated): Situation of forbid: s at rest within the distance on the approach to the roadside head showing green. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => scene1 t [subj (-500)] [green]

/-- `purpose_standing_or_parking_move` (compliant): Same scene, s moving through the place at a steady speed. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    scene1 t [subj (-1100 + 300 * (k : Int)) (m 3)] [green]

/-- The set the `requiredBy halt` of g5 ranges over in these witnesses: one small rule requiring a
    road user to halt where a flagger's stop direction governs a travel region it occupies. -/
def memberFlaggerStop : Rule :=
  { id := "witness_member_flagger_stop"
    laws := []
    binders := [{ name := "u", cls := .tt }]
    applicability :=
      .existsDevice (.lit "human_direction") "f"
        (.and (.atom "dev_human_direction_role" [.var "f", .lit "flagger"] [])
          (.and (.atom "dev_human_direction_indication" [.var "f", .lit "stop"] [])
            (.existsRegion (.lit "travel_region") "r"
              (.and (.atom "dev_governs" [.var "f", .var "r"] [])
                    (.atom "rel_occupies" [.var "u", .var "r"] [])))))
    obligation := .cmp (.measure "kin_speed" [.var "u"]) .le (.param "p.halt_speed_tolerance")
    cases := [{ name := "halt_for_flagger", kind := .requires .halt,
                shown := .cmp (.measure "kin_speed" [.var "u"]) .le (.param "p.halt_speed_tolerance") }] }

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_450_1g"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [memberFlaggerStop] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.position"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .violated
  , witness "branch_9" branch_9Trace .notApplicable
  , witness "branch_10" branch_10Trace .compliant
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.NRS_484B_450_1g
