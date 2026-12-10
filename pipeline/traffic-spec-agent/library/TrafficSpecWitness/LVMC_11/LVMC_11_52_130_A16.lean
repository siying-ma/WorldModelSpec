/-
  Witnesses for LVMC_11_52_130_A16.

  Geometry (every figure is the witness's own and appears nowhere in the rule):
  - an eastbound lane (region 200) from x = -100 to 100, y = -2 to 2;
  - a bridge (region 100, `elevated_structure`) from x = -50 to 50, y = -10 to 10, except in
    `idle` (far away, x = 500 to 600) and `blind` (from x = 1, the subject at its end);
  - the subject (track 1), a motor vehicle 4 m long and 2 m wide (half-extents 2, 1, 1), heading
    east, at rest at (0, 0) with its doors closed, or moving at 10 m/s;
  - three instants one second apart.
  Against the reading: halt tolerance 0.1 m/s (at rest 0, moving 10 m/s); queue standstill gap
  4 m (a car ahead 2 m away holds the subject, one 12 m away does not); stop-point tolerance 5 m
  (every mark the subject halts at lies 1 to 4 m from its body).
  The rule-set operator `requiredBy halt` ranges over one small member rule per witness: one that
  requires a halt nowhere (`.ff` applicability), or, in `branch_4`, everywhere (`.tt`).
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_130_A16
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_130_A16

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The subject's body: 4 m long, 2 m wide, 1.5 m high (half-extents). -/
def carExtent : Q × Q × Q := (m 2, m 1, cm 75)

/-- The subject at `x` (on y = 0), heading east at `v`, doors closed. -/
def subjectAt (x : Q) (v : Q) : RoadUser :=
  Build.withSignals (Build.user 1 [.motorVehicle] (x, m 0) Build.east v carExtent)
    fun sg => { sg with doorsOpen := some [] }

/-- The subject at rest at the origin. -/
def subjectHalted : RoadUser := subjectAt (m 0) (m 0)

/-- The subject moving east at 10 m/s, at x = -20 + 10·k. -/
def subjectMoving (k : Nat) : RoadUser :=
  subjectAt (Q.add (m (-20)) (Q.mul (m 10) (Q.ofInt (Int.ofNat k)))) (Units.metresPerSecond 10)

/-- The eastbound lane the subject travels in; `enters` the intersection it is an approach to. -/
def laneE (enters : Option RegionId := none) : Structure :=
  Build.lane 200 [(m (-100), m (-2)), (m 100, m (-2)), (m 100, m 2), (m (-100), m 2)] Build.east
    (enters := enters)

/-- The bridge carrying the roadway. -/
def bridge : Structure := Build.rect 100 .elevatedStructure (m (-50)) (m (-10)) (m 50) (m 10)

/-- A member rule of the library requiring a halt of `s` where `applies` holds. -/
def haltMember (applies : Formula) : Rule :=
  { id := "MEMBER_HALT"
    laws := []
    binders := [ { name := "s", cls := .tt } ]
    applicability := applies
    obligation := .tt
    cases := [ { name := "halt", kind := .requires .halt, shown := .tt } ] }

/-- `forbid` (violated): s, a vehicle, at rest with its footprint on a bridge region (st.elevated_structure); no other road user in the scene; no device or officer governs its lane; no rule requires it to halt: violated -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [subjectHalted] [bridge, laneE] []

/-- `permit` (compliant): s drives across the bridge at a speed well above p.halt_speed_tolerance: compliant -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [subjectMoving k] [bridge, laneE] []

/-- `idle` (not_applicable): s at rest on an at-grade road far from every elevated structure, alone: not_applicable -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [subjectHalted]
      [Build.rect 100 .elevatedStructure (m 500) (m (-10)) (m 600) (m 10), laneE] []

/-- `blind` (unknown): s at rest at the end of a bridge, but the source records neither which regions its footprint overlaps nor its distance to the structure: unknown -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [subjectHalted]
      [Build.rect 100 .elevatedStructure (m 1) (m (-10)) (m 100) (m 10), laneE] []

/-- `branch_1` (violated): s at rest on a road passing beneath a bridge that carries another road: its footprint is not recorded as occupying the bridge, but its ground distance to the bridge region is zero (an underpass): violated -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [subjectHalted]
      [Build.rect 100 .elevatedStructure (m (-6)) (m (-50)) (m 6) (m 50), laneE] []
      (occupies := some [(1, 200)])

/-- `purpose_standing_or_parking_halt` (violated): s at rest with doors closed on a bridge region, alone: violated -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [subjectHalted] [bridge, laneE] []

/-- `purpose_standing_or_parking_move` (compliant): the same scene, s moving across the bridge at a speed well above p.halt_speed_tolerance: compliant -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [subjectMoving k] [bridge, laneE] []

/-- A second car (track 2), at rest at `x` on y = 0, heading east, the subject's size. -/
def carAhead (x : Q) : RoadUser := Build.user 2 [.motorVehicle] (x, m 0) Build.east (m 0) carExtent

/-- `branch_2` (not_applicable): s at rest on the bridge behind a halted car directly in its path,
    2 m between the bodies (s4: necessary to avoid conflict with other traffic). -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [subjectHalted, carAhead (m 6)] [bridge, laneE] []

/-- `branch_3` (violated): the same, the car ahead 12 m away from the subject's body: no queue
    holds the subject. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [subjectHalted, carAhead (m 16)] [bridge, laneE] []

/-- `branch_4` (not_applicable): s at rest on the bridge where a rule of the library requires it
    to halt (s5: in compliance with law). -/
def branch_4Trace : Trace := forbidTrace

/-- `branch_5` (not_applicable): s at rest on the bridge in a lane a police officer governs,
    directing stop (s6). -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [subjectHalted] [bridge, laneE]
      [ { Build.device 300 .humanDirection [200] with
            humanRole := some .policeOfficer, humanIndication := some .stop } ]

/-- `branch_6` (not_applicable): s at rest on the bridge 1 m before the stop line marking its
    lane's entrance, its lane governed by a stop sign (s6). -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [subjectHalted]
      [ bridge, laneE
      , { Build.rect 110 .stopLine (m 3) (m (-2)) (Q.add (m 3) (cm 30)) (m 2) with
            entranceOf := [200], entranceObserved := true } ]
      [ Build.sign 301 .stopSign [200] ]

/-- `branch_7` (not_applicable): s at rest on the bridge 2 m before the crosswalk marking its
    lane's entrance, its lane governed by a signal head showing circular red (s6). -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [subjectHalted]
      [ bridge, laneE
      , { Build.rect 111 .crosswalk (m 4) (m (-2)) (m 7) (m 2) with
            entranceOf := [200], entranceObserved := true } ]
      [ Build.signal 302 [200] [.circularRed] ]

/-- `branch_8` (not_applicable): s at rest on the bridge 4 m before the intersection its lane
    enters, its lane governed by a stop sign, no line or crosswalk recorded (s6). -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [subjectHalted]
      [ bridge, laneE (enters := some 112)
      , Build.rect 112 .intersection (m 6) (m (-10)) (m 20) (m 10) ]
      [ Build.sign 301 .stopSign [200] ]

/-- `branch_9` (not_applicable): s at rest on the bridge 3 m before a railway crossing, its lane
    governed by a crossing signal with lights flashing and gate up (s6). -/
def branch_9Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [subjectHalted]
      [ bridge, laneE
      , Build.rect 113 .railwayCrossing (m 5) (m (-10)) (m 10) (m 10) ]
      [ { Build.device 303 .railwaySignalOrGate [200] with
            railLights := some .flashing, gate := some .up } ]

/-- `branch_10` (not_applicable): the same crossing, the lights dark and the gate down (s6). -/
def branch_10Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [subjectHalted]
      [ bridge, laneE
      , Build.rect 113 .railwayCrossing (m 5) (m (-10)) (m 10) (m 10) ]
      [ { Build.device 303 .railwaySignalOrGate [200] with
            railLights := some .dark, gate := some .down } ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (members : List Rule := [haltMember .ff]) : Scenario :=
  { name := name
    rule := "LVMC_11_52_130_A16"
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
  , witness "blind" blindTrace (.unknown []) ["rel.occupies", "st.region_geometry"]
  , witness "branch_1" branch_1Trace .violated
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .notApplicable (members := [haltMember .tt])
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .notApplicable
  , witness "branch_7" branch_7Trace .notApplicable
  , witness "branch_8" branch_8Trace .notApplicable
  , witness "branch_9" branch_9Trace .notApplicable
  , witness "branch_10" branch_10Trace .notApplicable ]

end TrafficSpecWitness.LVMC_11_52_130_A16
