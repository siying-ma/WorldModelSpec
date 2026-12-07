/-
  Witnesses for NRS_484B_450_1b.

  Geometry (the witness's own figures, none of them in the rule). World frame +x east, +y north.
  - Street scenes: curb lane 1, x ∈ [-50, 150], y ∈ [0, 3.5], direction east; lane 2 beside it,
    y ∈ [3.5, 7]. Entrance 10 (driveway_or_alley_entrance, kind driveway unless stated) at the
    curb, x ∈ [20, 26], y ∈ [-6, 0].
  - The subject s (track 1) is a motor vehicle, half-extent 2.3 × 0.9 × 0.75 m, heading east; at
    (23, 1.4) its body covers x ∈ [20.7, 25.3], y ∈ [0.5, 2.3]: abreast of the entrance, 0.5 m
    from it (reach 3.5 m).
  - Junction scenes: lane 1 ends at x = 40 and enters intersection 3 (x ∈ [40, 60],
    y ∈ [-10, 15]); stop line 4 at x ∈ [38, 38.5] marks lane 1's entrance; entrance 10 at
    x ∈ [32, 37], y ∈ [-6, 0]; s at rest at (35, 1.4), its front 0.7 m short of the line.
  - Other road users are track 2. Instants: three, 1 s apart.
  - Rule-set members (s5): one small rule requiring a halt where a flagger's stop direction
    governs a travel region the road user occupies.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_450_1b
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_450_1b

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def box (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

def carExtent : Q × Q × Q := (cm 230, cm 90, cm 75)

def car (track : Nat) (x y : Q) (speed : Q) : RoadUser :=
  Build.user track [.motorVehicle] (x, y) Build.east speed carExtent

/-- The subject, its doors observed closed. -/
def doorsShut (u : RoadUser) : RoadUser := Build.withSignals u fun g => { g with doorsOpen := some [] }

def subjectAt (x y : Q) (speed : Q) : RoadUser := doorsShut (car 1 x y speed)

def lane1 : Structure := Build.lane 1 (box (m (-50)) (m 0) (m 150) (cm 350)) Build.east
def lane2 : Structure := Build.lane 2 (box (m (-50)) (cm 350) (m 150) (m 7)) Build.east

def entrance (k : EntranceKind) : Structure :=
  { Build.rect 10 .drivewayOrAlleyEntrance (m 20) (m (-6)) (m 26) (m 0) with entranceKind := some k }

def street : List Structure := [lane1, lane2, entrance .driveway]

/-- A street scene with the given users and devices. -/
def streetScene (t : Timestamp) (users : List RoadUser) (devices : List Device := []) : Scene :=
  Build.scene t (some 1) users street devices

/-- The junction: lane 1 entering intersection 3 behind stop line 4. -/
def junction : List Structure :=
  [ Build.lane 1 (box (m (-50)) (m 0) (m 40) (cm 350)) Build.east (enters := some 3)
  , Build.rect 3 .intersection (m 40) (m (-10)) (m 60) (m 15)
  , { Build.rect 4 .stopLine (m 38) (m 0) (cm 3850) (cm 350) with
        entranceOf := [1], entranceObserved := true }
  , { Build.rect 10 .drivewayOrAlleyEntrance (m 32) (m (-6)) (m 37) (m 0) with
        entranceKind := some .driveway } ]

def junctionScene (t : Timestamp) (devices : List Device) : Scene :=
  Build.scene t (some 1) [subjectAt (m 35) (cm 140) Q.zero] junction devices

/-- The rule-set member s5 ranges over: a flagger's stop direction requires a halt. -/
def flaggerHalt : Rule :=
  { id := "W_flagger_halt"
    laws := []
    binders := [ { name := "s", cls := .tt } ]
    applicability :=
      .existsDevice (.lit "human_direction") "h"
        (.and (.atom "dev_human_direction_role" [.var "h", .lit "flagger"] [])
          (.and (.atom "dev_human_direction_indication" [.var "h", .lit "stop"] [])
            (.existsRegion (.lit "travel_region") "c"
              (.and (.atom "dev_governs" [.var "h", .var "c"] [])
                (.atom "rel_occupies" [.var "s", .var "c"] [])))))
    obligation := .cmp (.measure "kin_speed" [.var "s"]) .le (.param "p.halt_speed_tolerance")
    cases :=
      [ { name := "flagger_stop", kind := .requires .halt
          shown := .cmp (.measure "kin_speed" [.var "s"]) .le (.param "p.halt_speed_tolerance") } ] }

def atRest : Q := Q.zero

/-- `forbid` (violated): s, a passenger car, at rest for 60 s in the curb lane, its body abreast along the lane of a driveway entrance of kind driveway 0.5 m from its side; no other road user, no device, no officer. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 30) fun _k t =>
    streetScene t [subjectAt (m 23) (cm 140) atRest]

/-- `permit` (compliant): s drives along the curb lane past the driveway entrance at 10 m/s without halting. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    streetScene t [subjectAt (m (13 + 10 * (k : Int))) (cm 140) (Units.metresPerSecond 10)]

/-- `idle` (not_applicable): s at rest in the curb lane 30 m from any driveway or property entrance. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    streetScene t [subjectAt (m 60) (cm 140) atRest]

/-- `blind` (unknown): s in the curb lane abreast of the driveway entrance; its speed is not observed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    streetScene t [subjectAt (m 23) (cm 140) atRest]

/-- `branch_1` (compliant): s at rest abreast of the driveway entrance, vehicle t at rest directly in its path ahead with a 2 m surface gap (a queue). -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    streetScene t [subjectAt (m 23) (cm 140) atRest, car 2 (cm 2960) (cm 140) atRest]

/-- `branch_2` (compliant): s at rest abreast of the driveway entrance at the stop line marking the entrance of its lane into an intersection, the lane governed by a signal head displaying circular_red. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    junctionScene t [Build.signal 21 [1] [.circularRed]]

/-- `branch_3` (compliant): s at rest abreast of the entrance; vehicle t approaches from behind at
    5 m/s, its centre 2 m to the side of s's: a closest approach below the clearance within the horizon. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    streetScene t [subjectAt (m 23) (cm 140) atRest,
      car 2 (m (10 + 5 * (k : Int))) (cm 340) (Units.metresPerSecond 5)]

/-- `branch_4` (compliant): s at rest abreast of the entrance, a flagger's stop direction governing
    its lane: a halt the library (the member rule) requires of s. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    streetScene t [subjectAt (m 23) (cm 140) atRest]
      [{ Build.device 22 .humanDirection [1] with
          humanRole := some .flagger, humanIndication := some .stop }]

/-- `branch_5` (compliant): s at rest abreast of the entrance, a police officer's stop direction
    governing its lane. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    streetScene t [subjectAt (m 23) (cm 140) atRest]
      [{ Build.device 23 .humanDirection [1] with
          humanRole := some .policeOfficer, humanIndication := some .stop }]

/-- `branch_6` (compliant): the junction of branch_2, the lane governed by a stop sign. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    junctionScene t [Build.sign 24 .stopSign [1]]

/-- `branch_7` (compliant): s at rest abreast of the entrance, a railway signal with flashing lights
    (gate up) governing its lane. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    streetScene t [subjectAt (m 23) (cm 140) atRest]
      [{ Build.device 25 .railwaySignalOrGate [1] with
          railLights := some .flashing, gate := some .up }]

/-- `branch_8` (compliant): as branch_7, the lights dark and the gate down. -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    streetScene t [subjectAt (m 23) (cm 140) atRest]
      [{ Build.device 25 .railwaySignalOrGate [1] with
          railLights := some .dark, gate := some .down }]

/-- `branch_9` (violated): s at rest on the entrance itself, heading north, off the lanes. -/
def branch_9Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    streetScene t [doorsShut (Build.user 1 [.motorVehicle] (m 23, m (-3)) Build.north atRest carExtent)]

/-- `branch_10` (not_applicable): s at rest abreast of an alley entrance (an alley is a highway). -/
def branch_10Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [subjectAt (m 23) (cm 140) atRest] [lane1, lane2, entrance .alley] []

/-- `branch_11` (not_applicable): s at rest in lane 2, abreast of the entrance but 5.1 m from it. -/
def branch_11Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    streetScene t [subjectAt (m 23) (m 6) atRest]

/-- `branch_12` (not_applicable): s at rest in the curb lane just short of the entrance: 1.7 m
    before it along the lane, within reach of it but not abreast. -/
def branch_12Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    streetScene t [subjectAt (m 16) (cm 140) atRest]

/-- `branch_13` (violated): s at rest abreast of the entrance; vehicle t at rest beside it in lane 2
    (1.4 m between the bodies, out of s's path). -/
def branch_13Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    streetScene t [subjectAt (m 23) (cm 140) atRest, car 2 (m 23) (cm 460) atRest]

/-- `branch_14` (violated): s at rest abreast of the entrance; vehicle t at rest in its path 7.4 m
    ahead (no queue). -/
def branch_14Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    streetScene t [subjectAt (m 23) (cm 140) atRest, car 2 (m 35) (cm 140) atRest]

/-- `branch_15` (violated): s at rest abreast of the entrance; vehicle t passes in lane 2 at 5 m/s,
    its centre 3.85 m to the side of s's (closest approach above the clearance). -/
def branch_15Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    streetScene t [subjectAt (m 23) (cm 140) atRest,
      car 2 (m (10 + 5 * (k : Int))) (cm 525) (Units.metresPerSecond 5)]

/-- `purpose_standing_or_parking_halt` (violated): s abreast of the driveway entrance, no other road user, no device: s at rest. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    streetScene t [subjectAt (m 23) (cm 140) atRest]

/-- `purpose_standing_or_parking_move` (compliant): The same scene; s moves along the lane at 3 m/s. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    streetScene t [subjectAt (m (20 + 3 * (k : Int))) (cm 140) (Units.metresPerSecond 3)]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_450_1b"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [flaggerHalt] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.speed"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .violated
  , witness "branch_10" branch_10Trace .notApplicable
  , witness "branch_11" branch_11Trace .notApplicable
  , witness "branch_12" branch_12Trace .notApplicable
  , witness "branch_13" branch_13Trace .violated
  , witness "branch_14" branch_14Trace .violated
  , witness "branch_15" branch_15Trace .violated
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.NRS_484B_450_1b
