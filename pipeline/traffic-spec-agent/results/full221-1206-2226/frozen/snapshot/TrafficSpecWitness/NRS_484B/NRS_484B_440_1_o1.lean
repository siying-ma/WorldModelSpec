/-
  Witnesses for NRS_484B_440_1_o1.

  Geometry (the witness's own figures, nowhere in the rule): a rural highway (region 1) from
  y = -10 to 10 m; its roadway (region 2) from y = -4 to 4 m and a paved shoulder (region 3) from
  y = -7 to -4 m, both lying on the highway. The subject s (track 1, a motor vehicle, 5 m × 2 m) sits
  at y = -2, its body spanning y = -3 … -1: on the roadway, 1 m from the shoulder (reach 3.5 m).
  `branch_3` moves the only shoulder to y = 6 … 9 (7 m away). The device scenes add an eastbound
  lane (region 4, y = -4 … 0, x ≤ 0) entering an intersection (region 5, x = 0 … 20), with a stop
  line (region 6, x = -2 … -1) marking its entrance; s halts with its front 1.5 m short of the line.
  Other road users are track 2. Speeds 0 (at rest), 8 or 20 m/s; the conflict scenes run at 0.5 s.
  The disabled scenes span 10 min (branch_1) and 80 min at 20 min spacing (branch_10).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_440_1_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_440_1_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def hwy : Structure := Build.rect 1 .highway (m (-100)) (m (-10)) (m 100) (m 10)
def roadway : Structure := { Build.rect 2 .roadway (m (-100)) (m (-4)) (m 100) (m 4) with ways := some [1] }
def shoulder : Structure :=
  { Build.rect 3 .shoulder (m (-100)) (m (-7)) (m 100) (m (-4)) with ways := some [1], paved := some true }
def rural : List Structure := [hwy, roadway, shoulder]

/-- branch_3: a wider roadway, its only shoulder on the far side, 7 m from s's body. -/
def roadwayWide : Structure := { Build.rect 2 .roadway (m (-100)) (m (-4)) (m 100) (m 6) with ways := some [1] }
def shoulderFar : Structure :=
  { Build.rect 3 .shoulder (m (-100)) (m 6) (m 100) (m 9) with ways := some [1], paved := some true }

/-- The device scenes: an approach lane into an intersection, its entrance marked by a stop line. -/
def approach : Structure :=
  { Build.lane 4 [(m (-100), m (-4)), (m 0, m (-4)), (m 0, m 0), (m (-100), m 0)] Build.east
      (enters := some 5) with ways := some [1] }
def junction : Structure := { Build.rect 5 .intersection (m 0) (m (-10)) (m 20) (m 10) with ways := some [1] }
def stopLine : Structure :=
  { Build.rect 6 .stopLine (m (-2)) (m (-4)) (m (-1)) (m 0) with
      ways := some [1], entranceOf := [4], entranceObserved := true, markedBy := some .pavement }
def withJunction : List Structure := rural ++ [approach, junction, stopLine]

def ext : Q × Q × Q := (cm 250, m 1, cm 75)

def car (id : TrackId) (x y : Q) (speed : Q) (disabled : Bool := false) : RoadUser :=
  { Build.user id [.motorVehicle] (x, y) Build.east speed ext with
      disabled := some disabled, sig := { doorsOpen := some [] } }

def sceneAt (t : Timestamp) (users : List RoadUser) (structs : List Structure := rural)
    (devs : List Device := []) (asm : Bool := false) : Scene :=
  Build.scene t (some 1) users structs devs
    (assumptions := [("asm.in_business_or_residence_district", asm)])

/-- `forbid` (violated): asm.in_business_or_residence_district false; s, a vehicle not recorded disabled, at rest for 60 s with its footprint on the roadway of a rural highway, a paved shoulder of that highway 1 m from its body; no other road user, no device, no officer. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 30) fun _k t =>
    sceneAt t [car 1 (m 0) (m (-2)) Q.zero]

/-- `permit` (compliant): Same rural highway and shoulder; s drives along the roadway at 20 m/s and never halts. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneAt t [car 1 (m (-40 + 20 * Int.ofNat k)) (m (-2)) (Units.metresPerSecond 20)]

/-- `idle` (not_applicable): asm.in_business_or_residence_district declared true; s at rest on the roadway with a shoulder at hand. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 30) fun _k t =>
    sceneAt t [car 1 (m 0) (m (-2)) Q.zero] (asm := true)

/-- `blind` (unknown): Rural highway, shoulder at hand, s on the roadway with its speed unobserved. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 30) fun _k t =>
    sceneAt t [car 1 (m 0) (m (-2)) Q.zero]

/-- `branch_1` (not_applicable): s, recorded disabled (ru.disabled), at rest on the roadway of the rural highway for 10 min with a shoulder at hand. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.minutes 5) fun _k t =>
    sceneAt t [car 1 (m 0) (m (-2)) Q.zero (disabled := true)]

/-- `branch_2` (compliant): s at rest on the roadway with a shoulder at hand, a vehicle t at rest directly in s's path ahead with a 2 m surface gap (a queue). -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 30) fun _k t =>
    sceneAt t [car 1 (m 0) (m (-2)) Q.zero, car 2 (m 7) (m (-2)) Q.zero]

/-- `branch_3` (not_applicable): s at rest on the roadway of a rural highway with no shoulder within reach. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 30) fun _k t =>
    sceneAt t [car 1 (m 0) (m (-2)) Q.zero] [hwy, roadwayWide, shoulderFar]

/-- `branch_4` (compliant): s at rest; t comes up behind it in its lane at 10 m/s, 15–25 m away:
    the centres meet within the conflict horizon (a conflict s halts for). -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    sceneAt t [car 1 (m 0) (m (-2)) Q.zero, car 2 (m (-25 + 5 * Int.ofNat k)) (m (-2)) (Units.metresPerSecond 10)]

/-- `branch_5` (compliant): s at rest on the roadway, a police officer directing stop governs the roadway. -/
def officer : Device :=
  { Build.device 40 .humanDirection [2] with humanRole := some .policeOfficer, humanIndication := some .stop }
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 30) fun _k t =>
    sceneAt t [car 1 (m 0) (m (-2)) Q.zero] rural [officer]

/-- `branch_6` (compliant): s at rest 1.5 m short of the stop line of its approach lane, a stop sign governing the lane. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 30) fun _k t =>
    sceneAt t [car 1 (m (-6)) (m (-2)) Q.zero] withJunction [Build.sign 20 .stopSign [4]]

/-- `branch_7` (compliant): the same halt, a signal head showing circular red governing the lane. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 30) fun _k t =>
    sceneAt t [car 1 (m (-6)) (m (-2)) Q.zero] withJunction [Build.signal 50 [4] [.circularRed]]

/-- `branch_8` (compliant): s at rest, a railway signal with lights flashing (gate up) governing the roadway. -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 30) fun _k t =>
    sceneAt t [car 1 (m 0) (m (-2)) Q.zero] rural
      [{ Build.device 30 .railwaySignalOrGate [2] with railLights := some .flashing, gate := some .up }]

/-- `branch_9` (compliant): s at rest, a railway gate down (lights dark) governing the roadway. -/
def branch_9Trace : Trace :=
  Build.trace 3 0 (Units.seconds 30) fun _k t =>
    sceneAt t [car 1 (m 0) (m (-2)) Q.zero] rural
      [{ Build.device 30 .railwaySignalOrGate [2] with railLights := some .dark, gate := some .down }]

/-- `branch_10` (violated): s recorded disabled, at rest on the roadway for 80 min: past the
    removal time the stay is no longer temporary. -/
def branch_10Trace : Trace :=
  Build.trace 5 0 (Units.minutes 20) fun _k t =>
    sceneAt t [car 1 (m 0) (m (-2)) Q.zero (disabled := true)]

/-- `branch_11` (violated): s at rest; t passes 4 m to its side at 10 m/s: the centres approach
    within the horizon but no closer than 4 m, no conflict. -/
def branch_11Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    sceneAt t [car 1 (m 0) (m (-2)) Q.zero, car 2 (m (-25 + 5 * Int.ofNat k)) (m 2) (Units.metresPerSecond 10)]

/-- `branch_12` (violated): s at rest; t at rest ahead in its path with a 10 m gap: not a queue. -/
def branch_12Trace : Trace :=
  Build.trace 3 0 (Units.seconds 30) fun _k t =>
    sceneAt t [car 1 (m 0) (m (-2)) Q.zero, car 2 (m 15) (m (-2)) Q.zero]

/-- `purpose_standing_or_parking_halt` (violated): Rural highway (asm false), shoulder 1 m from s's body, s not disabled, no other road user, no device: s at rest on the roadway. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneAt t [car 1 (m (-20)) (m (-2)) Q.zero]

/-- `purpose_standing_or_parking_move` (compliant): The same scene; s moves along the roadway at 8 m/s. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneAt t [car 1 (m (-20 + 8 * Int.ofNat k)) (m (-2)) (Units.metresPerSecond 8)]

def span (τ : Trace) : Option (Timestamp × Timestamp) :=
  match τ.head?, τ.getLast? with
  | some a, some b => some (a.t, b.t)
  | _, _ => none

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_440_1_o1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := span τ
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.speed"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .violated
  , witness "branch_11" branch_11Trace .violated
  , witness "branch_12" branch_12Trace .violated
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.NRS_484B_440_1_o1
