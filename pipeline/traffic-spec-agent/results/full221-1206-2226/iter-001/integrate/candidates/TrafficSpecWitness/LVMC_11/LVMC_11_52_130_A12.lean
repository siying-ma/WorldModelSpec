/-
  Witnesses for LVMC_11_52_130_A12.

  Geometry (the witness's own figures, nowhere in the rule):
  - lane 10, eastbound, x 0..60 m, y 0..4 m (x 0..27 where it enters intersection 30 in branch_10);
  - crosswalk 20, x 24..27 m, y -2..6 m; marked unless stated; its entrances observed, marking
    no carrier unless stated (branch_7: it marks lane 10's entrance);
  - s (track 1), a motor vehicle heading east, half-extents 2.5 × 1 × 0.75 m, centre at (20, 2):
    its front at x 22.5, 1.5 m (under five feet) from the crosswalk, well inside twenty feet
    (6.096 m) and inside the stop-point tolerance (5 m);
  - idle: the crosswalk at x 50..53, 27.5 m from the body;
  - branch_2: a pedestrian (track 2), half-extents 0.3 m, at (25.5, 2) crossing north on the
    crosswalk: straight ahead of s, 2.7 m from its body (under the 4 m standstill gap);
  - branch_6: stop line 21 at x 23..23.5 marking lane 10's entrance (0.5 m from the body);
  - branch_8/9: railway crossing 22 at x 27..30 (4.5 m from the body);
  - branch_10: intersection 30 at x 27..40 that lane 10 enters (4.5 m from the body).
  Three instants, one second apart, unless stated. The rule reads no history, so no window.

  The rule's s5 exception reads `requiredBy .halt`; each witness names its set members: a vehicle
  rule with a case requiring a halt that never holds (`memberNone`), or, in branch_4, one that
  holds everywhere (`memberHalt`).
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_130_A12
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_130_A12

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- A set member: a vehicle rule whose case requiring a halt holds where `app` does. -/
def member (id : String) (app : Formula) : Rule :=
  { id := id
    laws := []
    binders := [ { name := "x", cls := .atom "ru_aggregate" [.var "x", .lit "DEF-NRS-484A-320::vehicle"] [] } ]
    applicability := app
    obligation := .derived "drv_motion_at_rest" [.var "x"] [.param "p.halt_speed_tolerance"]
    cases := [ { name := "halt", kind := .requires .halt,
                 shown := .derived "drv_motion_at_rest" [.var "x"] [.param "p.halt_speed_tolerance"] } ] }

def memberNone : Rule := member "MEMBER_HALT_NEVER" .ff
def memberHalt : Rule := member "MEMBER_HALT_HERE" .tt

def subjectAt (x : Q) (v : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (x, m 2) Build.east v (cm 250, m 1, cm 75)

def doorsClosed (u : RoadUser) : RoadUser := Build.withSignals u fun g => { g with doorsOpen := some [] }

def lane1 : Structure :=
  Build.lane 10 [(m 0, m 0), (m 60, m 0), (m 60, m 4), (m 0, m 4)] Build.east

def crosswalkAt (x0 x1 : Q) (marked : Bool) (entrance : List RegionId) : Structure :=
  { Build.rect 20 .crosswalk x0 (m (-2)) x1 (m 6) with
    marked := some marked, entranceObserved := true, entranceOf := entrance }

def crosswalk (marked : Bool := true) (entrance : List RegionId := []) : Structure :=
  crosswalkAt (m 24) (m 27) marked entrance

def stillTrace (users : List RoadUser) (structures : List Structure) (devices : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) users structures devices

/-- `forbid` (violated): s, a vehicle, at rest on a lane with its body a few feet from a crosswalk whose marked attribute is true; no other road user in the scene; no device or officer governs its lane and the crosswalk marks no entrance of it; no rule requires it to halt: violated -/
def forbidTrace : Trace :=
  stillTrace [subjectAt (m 20) Q.zero] [lane1, crosswalk] []

/-- `permit` (compliant): s drives across the marked crosswalk at a speed well above p.halt_speed_tolerance: compliant -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ subjectAt (m (20 + 5 * (k : Int))) (Units.metresPerSecond 10) ]
      [ lane1, crosswalk ]
      [ ]

/-- `idle` (not_applicable): s at rest with its body far beyond twenty feet from every crosswalk, alone: not_applicable -/
def idleTrace : Trace :=
  stillTrace [subjectAt (m 20) Q.zero] [lane1, crosswalkAt (m 50) (m 53) true []] []

/-- `blind` (unknown): s at rest near a marked crosswalk whose boundary the source does not record, so the ground distance from s's body to it is unknown: unknown -/
def blindTrace : Trace :=
  stillTrace [subjectAt (m 20) Q.zero] [lane1, crosswalk] []

/-- `branch_1` (not_applicable): s at rest a few feet from a crosswalk whose marked attribute is false (the unmarked prolongation of sidewalks), no marked crosswalk within twenty feet: not_applicable -/
def branch_1Trace : Trace :=
  stillTrace [subjectAt (m 20) Q.zero] [lane1, crosswalk (marked := false)] []

/-- `branch_2` (not_applicable): s at rest a few feet from a marked crosswalk with a pedestrian crossing directly in its path ahead within p.queue_standstill_gap: necessary to avoid conflict: not_applicable -/
def branch_2Trace : Trace :=
  stillTrace
    [ subjectAt (m 20) Q.zero
    , Build.user 2 [.pedestrian] (cm 2550, m 2) Build.north (Units.metresPerSecond 1) (cm 30, cm 30, cm 90) ]
    [lane1, crosswalk] []

/-- `branch_3` (violated): s at rest a few feet from the marked crosswalk with its curb door open (a stop, not a standing): violated -/
def branch_3Trace : Trace :=
  stillTrace [Build.withSignals (subjectAt (m 20) Q.zero) fun g => { g with doorsOpen := some [.curb] }]
    [lane1, crosswalk] []

/-- `branch_4` (not_applicable): the forbid scene, a rule of the set requiring s to halt there: in compliance with law: not_applicable -/
def branch_4Trace : Trace := forbidTrace

/-- `branch_5` (not_applicable): the forbid scene, a police officer directing stop governs s's lane: not_applicable -/
def branch_5Trace : Trace :=
  stillTrace [subjectAt (m 20) Q.zero] [lane1, crosswalk]
    [ { Build.device 40 .humanDirection [10] with
        humanRole := some .policeOfficer, humanIndication := some .stop } ]

/-- `branch_6` (not_applicable): s halted 0.5 m from a stop line marking its lane's entrance, a stop sign governing the lane: not_applicable -/
def branch_6Trace : Trace :=
  stillTrace [subjectAt (m 20) Q.zero]
    [ lane1, crosswalk
    , { Build.rect 21 .stopLine (m 23) (m 0) (cm 2350) (m 4) with
        entranceObserved := true, entranceOf := [10] } ]
    [ Build.sign 41 .stopSign [10] ]

/-- `branch_7` (not_applicable): s halted 1.5 m before the marked crosswalk that marks its lane's entrance, a traffic signal governing the lane showing circular red: not_applicable -/
def branch_7Trace : Trace :=
  stillTrace [subjectAt (m 20) Q.zero] [lane1, crosswalk (entrance := [10])]
    [ Build.signal 42 [10] [.circularRed] ]

def railwayCrossing : Structure := Build.rect 22 .railwayCrossing (m 27) (m 0) (m 30) (m 4)

/-- `branch_8` (not_applicable): s halted 4.5 m from a railway crossing, a railway signal governing its lane flashing (gate up): not_applicable -/
def branch_8Trace : Trace :=
  stillTrace [subjectAt (m 20) Q.zero] [lane1, crosswalk, railwayCrossing]
    [ { Build.device 43 .railwaySignalOrGate [10] with railLights := some .flashing, gate := some .up } ]

/-- `branch_9` (not_applicable): the same, the lights dark and the gate down: not_applicable -/
def branch_9Trace : Trace :=
  stillTrace [subjectAt (m 20) Q.zero] [lane1, crosswalk, railwayCrossing]
    [ { Build.device 43 .railwaySignalOrGate [10] with railLights := some .dark, gate := some .down } ]

/-- `branch_10` (not_applicable): s halted 4.5 m from the intersection its lane enters, a stop sign governing the lane, no stop line, the crosswalk marking no entrance: not_applicable -/
def branch_10Trace : Trace :=
  stillTrace [subjectAt (m 20) Q.zero]
    [ Build.lane 10 [(m 0, m 0), (m 27, m 0), (m 27, m 4), (m 0, m 4)] Build.east (enters := some 30)
    , crosswalk
    , Build.rect 30 .intersection (m 27) (m (-10)) (m 40) (m 14) ]
    [ Build.sign 41 .stopSign [10] ]

/-- `purpose_standing_or_parking_halt` (violated): s at rest with doors closed a few feet from a marked crosswalk that marks no entrance of its lane, alone: violated -/
def purpose_standing_or_parking_haltTrace : Trace :=
  stillTrace [doorsClosed (subjectAt (m 20) Q.zero)] [lane1, crosswalk] []

/-- `purpose_standing_or_parking_move` (compliant): the same scene, s moving at a speed well above p.halt_speed_tolerance: compliant -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ doorsClosed (subjectAt (m (18 + 2 * (k : Int))) (Units.metresPerSecond 2)) ]
      [ lane1, crosswalk ]
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (members : List Rule := [memberNone]) : Scenario :=
  { name := name
    rule := "LVMC_11_52_130_A12"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := members }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.region_geometry"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .notApplicable (members := [memberHalt])
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .notApplicable
  , witness "branch_7" branch_7Trace .notApplicable
  , witness "branch_8" branch_8Trace .notApplicable
  , witness "branch_9" branch_9Trace .notApplicable
  , witness "branch_10" branch_10Trace .notApplicable
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.LVMC_11_52_130_A12
