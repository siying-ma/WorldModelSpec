/-
  Witnesses for NRS_484B_450_1i.

  Geometry (+x east, +y north, metres). An eastbound lane 100 (x −100…60, y 0…4) is crossed by a
  railroad track 200 whose outer rails span x 20…21.5 (y −50…50). The subject s (track 1) is a
  motor vehicle 4.5 m long and 1.8 m wide, centred on y = 2 and heading east; at rest at x = 10 its
  body (x 7.75…12.25) lies 7.75 m from the track's outline, well inside 50 ft (15.24 m); at rest at
  x = −40 (idle) it lies 57.75 m away. Moving witnesses drive s at 10 m/s from x = 10.

  The intersection witnesses (branch_8, branch_9) use a lane 101 (x −100…30) entering the
  intersection 400 (x 30…45, y −10…14), a pavement stop line 500 at x 27…27.3 marking lane 101's
  entrance, and the railroad track at x 10…11.5; s at rest at x = 24 lies 0.75 m short of the stop
  line and 10.25 m from the track.

  Traces are three observations one second apart (branch_4: half a second). Every witness carries
  one small member rule for `requiredBy`: a vehicle halts where an emergency vehicle sounding its
  siren is within 300 m (the witness's own, so the verdict does not depend on the library).
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_450_1i
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_450_1i

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The member rule `requiredBy halt` ranges over in these witnesses: a vehicle halts where an
    emergency vehicle sounding its siren is within 300 m. -/
def sirenMember : Rule :=
  { id := "WITNESS_member_halt_for_siren"
    laws := ["WITNESS-member"]
    binders := [ { name := "s", cls := .atom "ru_aggregate" [.var "s", .lit "DEF-NRS-484A-320::vehicle"] [] } ]
    applicability :=
      .existsUser "e"
        (.and (.not (.same (.var "e") (.var "s")))
          (.and (.atom "sig_siren" [.var "e"] [])
            (.cmp (.measure "rel_centre_distance" [.var "s", .var "e"]) .le (.lit (m 300) .metre))))
    obligation := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"]
    cases :=
      [ { name := "halt_for_siren"
          kind := .requires .halt
          shown := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"] } ] }

def halfCar : Q × Q × Q := (cm 225, cm 90, cm 75)

/-- The subject at x (m·100 = cm) on y = 2, heading east, at the given speed. -/
def subjectAt (xCm : Int) (speed : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (cm xCm, m 2) Build.east speed halfCar

def lane100 : Structure :=
  Build.lane 100 [(m (-100), m 0), (m 60, m 0), (m 60, m 4), (m (-100), m 4)] Build.east
    (entersNone := true)

def railroadAt (id : Nat) (x0 x1 : Q) : Structure :=
  { Build.rect id .railwayTrack x0 (m (-50)) x1 (m 50) with railwayKind := some .railroad }

def track200 : Structure := railroadAt 200 (m 20) (cm 2150)

/-- The crossing's lights and gate, governing lane 100. -/
def crossing (lights : RailLights) (gate : GateState) : Device :=
  { Build.device 300 .railwaySignalOrGate [100] with railLights := some lights, gate := some gate }

/-- A scene at the railroad track with s and the given others and devices. -/
def atTrack (t : Timestamp) (s : RoadUser) (others : List RoadUser) (devices : List Device) : Scene :=
  Build.scene t (some 1) (s :: others) [lane100, track200] devices

/-- `forbid` (violated): A vehicle s at rest at the curb, its body nearer the outline of a railroad track than the literal of span p1; the crossing's lights dark and gate up; no other road user or police direction. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    atTrack t (subjectAt 1000 Q.zero) [] [crossing .dark .up]

/-- `permit` (compliant): The same place, s driving over the track faster than p.halt_speed_tolerance. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    atTrack t (subjectAt (1000 + 1000 * (k : Int)) (Units.metresPerSecond 10)) [] [crossing .dark .up]

/-- `idle` (not_applicable): s at rest farther from every railroad track than the literal of span p1. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    atTrack t (subjectAt (-4000) Q.zero) [] [crossing .dark .up]

/-- `blind` (unknown): s at rest near a railroad track whose outline is not recorded, so the distance to the nearest rail is unknown. -/
def blindTrace : Trace := forbidTrace

/-- `purpose_standing_or_parking_halt` (violated): The forbid scene: s at rest near the track, alone. -/
def purpose_standing_or_parking_haltTrace : Trace := forbidTrace

/-- `purpose_standing_or_parking_move` (compliant): The same scene with s moving faster than p.halt_speed_tolerance. -/
def purpose_standing_or_parking_moveTrace : Trace := permitTrace

/-- `branch_1` (compliant): s at rest near the track, held behind a vehicle halted in its path ahead with the gap between their bodies within p.queue_standstill_gap. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    atTrack t (subjectAt 1000 Q.zero)
      [Build.user 2 [.motorVehicle] (m 16, m 2) Build.east Q.zero halfCar] [crossing .dark .up]

/-- `branch_2` (compliant): s at rest near the track with the crossing's gate down and lights flashing, the railway signal and gate governing the lane s occupies. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    atTrack t (subjectAt 1000 Q.zero) [] [crossing .flashing .down]

/-- `branch_3` (not_applicable): s at rest near a track of kind streetcar only, farther than the literal of span p1 from every railroad track. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [subjectAt 1000 Q.zero]
      [lane100, { Build.rect 200 .railwayTrack (m 20) (m (-50)) (cm 2150) (m 50) with
                    railwayKind := some .streetcar }]
      []

/-- `branch_4` (compliant): s at rest near the track while a vehicle closes on it from behind at
    5 m/s, its centre reaching s's within p.conflict_horizon. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    atTrack t (subjectAt 1000 Q.zero)
      [Build.user 2 [.motorVehicle] (cm (-200 + 250 * (k : Int)), m 2) Build.east
        (Units.metresPerSecond 5) halfCar] [crossing .dark .up]

/-- `branch_5` (compliant): s at rest near the track, the crossing's lights flashing, gate up. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    atTrack t (subjectAt 1000 Q.zero) [] [crossing .flashing .up]

/-- `branch_6` (compliant): s at rest near the track, the crossing's lights dark, gate down. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    atTrack t (subjectAt 1000 Q.zero) [] [crossing .dark .down]

/-- `branch_7` (compliant): s at rest near the track, a police officer directing the lane to stop. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    atTrack t (subjectAt 1000 Q.zero) []
      [ crossing .dark .up
      , { Build.device 700 .humanDirection [100] with
            humanRole := some .policeOfficer, humanIndication := some .stop } ]

def lane101 : Structure :=
  Build.lane 101 [(m (-100), m 0), (m 30, m 0), (m 30, m 4), (m (-100), m 4)] Build.east
    (enters := some 400)

def intersection400 : Structure := Build.rect 400 .intersection (m 30) (m (-10)) (m 45) (m 14)

def stopLine500 : Structure :=
  { Build.rect 500 .stopLine (m 27) (m 0) (cm 2730) (m 4) with
      entranceOf := [101], entranceObserved := true, markedBy := some .pavement }

/-- s at rest at x = 24 on lane 101, 0.75 m short of the stop line, with the given devices. -/
def atStopLine (t : Timestamp) (devices : List Device) : Scene :=
  Build.scene t (some 1) [subjectAt 2400 Q.zero]
    [lane101, intersection400, stopLine500, railroadAt 200 (m 10) (cm 1150)] devices

/-- `branch_8` (compliant): s at rest at the stop line of a lane a stop sign governs, near the track. -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    atStopLine t [Build.sign 600 .stopSign [101]]

/-- `branch_9` (compliant): s at rest at the stop line of a lane a signal head showing circular red governs, near the track. -/
def branch_9Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    atStopLine t [Build.signal 601 [101] [.circularRed]]

/-- `branch_10` (compliant): s at rest near the track, halting as the member rule requires for an
    emergency vehicle sounding its siren 70 m behind and driving away. -/
def branch_10Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    atTrack t (subjectAt 1000 Q.zero)
      [Build.withSignals
        (Build.user 3 [.emergencyVehicle, .motorVehicle] (m (-60 - 5 * (k : Int)), m 2) Build.west
          (Units.metresPerSecond 5) halfCar)
        (fun g => { g with siren := some true })] [crossing .dark .up]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_450_1i"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [sirenMember] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.region_geometry"]
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .compliant ]

end TrafficSpecWitness.NRS_484B_450_1i
