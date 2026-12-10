/-
  Witnesses for NRS_484B_440_1_o3.

  Geometry (the witness's own figures; none appears in the rule):
  - highway 10: x 0..200 m, y -10..10 m; roadway 11 on it: x 0..120 m, y -4..4 m (ways [10]),
    its sight distance 40 m (below 200 ft = 60.96 m) or 300 m.
  - s (track 1): a motor vehicle, half-extents 2.4 × 0.9 × 0.75 m, heading east at y = 0,
    recorded not disabled unless stated; at rest at x = 100 m, or moving at 8 m/s.
  - other road user (track 2) for the traffic branches: queued 1.2 m ahead of s, or approaching
    s from behind at 8 m/s.
  - intersection branches: lane 12 (x 0..120, y -4..4, east) entering intersection 30
    (x 120..140, y -10..10); stop line 13 at x 117..118 marking lane 12; s at x = 113 m, its
    front 1.6 m short of the line.
  - disabled branches: s recorded disabled, at rest for 2 s (temporary: not applicable) or for
    3660 s (beyond p.disabled_vehicle_removal_time: the duty applies).
  - assumption asm.in_business_or_residence_district declared false, true in `idle`.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_440_1_o3
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_440_1_o3

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def asmId : String := "asm.in_business_or_residence_district"

def highway : Structure := Build.rect 10 .highway (m 0) (m (-10)) (m 200) (m 10)

def roadway (sd : Q) (roadEnd : Int := 200) : Structure :=
  { Build.rect 11 .roadway (m 0) (m (-4)) (m roadEnd) (m 4) with
    ways := some [10], sightDistance := some sd }

def body : Q × Q × Q := (cm 240, cm 90, cm 75)

/-- s at x, heading east at `speed`, recorded disabled or not. -/
def subj (x : Q) (speed : Q) (disabled : Bool := false) : RoadUser :=
  { Build.user 1 [.motorVehicle] (x, m 0) Build.east speed body with disabled := some disabled }

def plainScene (t : Timestamp) (users : List RoadUser) (sd : Q) (asm : Bool := false)
    (devices : List Device := []) : Scene :=
  Build.scene t (some 1) users [highway, roadway sd] devices (assumptions := [(asmId, asm)])

/-- `forbid` (violated): Rural highway (asm false); s, not disabled, at rest on the roadway just beyond a crest with st.sight_distance 40 m (below 200 ft); no other road user, no device, no officer. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    plainScene t [subj (m 100) (m 0)] (m 40)

/-- `permit` (compliant): Rural highway; s at rest on the roadway on a straight level stretch with st.sight_distance 300 m. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    plainScene t [subj (m 100) (m 0)] (m 300)

/-- `idle` (not_applicable): asm.in_business_or_residence_district declared true; s at rest on the roadway with st.sight_distance 40 m. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    plainScene t [subj (m 100) (m 0)] (m 40) (asm := true)

/-- `blind` (unknown): Rural highway; s at rest on the roadway, st.sight_distance not observed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    plainScene t [subj (m 100) (m 0)] (m 40)

/-- `branch_1` (compliant): Rural highway; s drives along the roadway past the crest (st.sight_distance 40 m) without halting. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    plainScene t [subj (m (60 + 8 * (k : Int))) (m 8)] (m 40)

/-- `purpose_standing_or_parking_halt` (violated): Rural highway (asm false); s, not disabled, on the roadway beyond a crest with st.sight_distance 40 m, no other road user, no device: s at rest. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    plainScene t [subj (m 100) (m 0)] (m 40)

/-- `purpose_standing_or_parking_move` (compliant): The same scene; s moves along the roadway at 8 m/s. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    plainScene t [subj (m (100 + 8 * (k : Int))) (m 8)] (m 40)

/-- `branch_2` (compliant): s at rest, sight 40 m, queued 1.2 m behind a halted vehicle in its
    path ahead: a halt to avoid conflict with other traffic. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    plainScene t
      [ subj (m 100) (m 0)
      , Build.user 2 [.motorVehicle] (m 106, m 0) Build.east (m 0) body ] (m 40)

/-- `branch_3` (compliant): s at rest, sight 40 m, a vehicle approaching it from behind at 8 m/s,
    closing on it within the conflict horizon: a halt to avoid conflict with other traffic. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 100) fun k t =>
    plainScene t
      [ subj (m 100) (m 0)
      , Build.user 2 [.motorVehicle] (Q.add (m 90) (cm (80 * (k : Int))), m 0) Build.east (m 8) body ]
      (m 40)

/-- `branch_4` (compliant): s at rest, sight 40 m, a police officer directing it to stop on the
    roadway it occupies. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    plainScene t [subj (m 100) (m 0)] (m 40)
      (devices := [{ Build.device 20 .humanDirection [11] with
                      humanRole := some .policeOfficer, humanIndication := some .stop }])

def lane12 : Structure :=
  Build.lane 12 [(m 0, m (-4)), (m 120, m (-4)), (m 120, m 4), (m 0, m 4)] Build.east
    (enters := some 30)

def stopLine13 : Structure :=
  { Build.rect 13 .stopLine (m 117) (m (-4)) (m 118) (m 4) with
    position := some (cm 11750, m 0), ways := some [10],
    entranceOf := [12], entranceObserved := true }

def intersection30 : Structure :=
  { Build.rect 30 .intersection (m 120) (m (-10)) (m 140) (m 10) with ways := some [10] }

def junctionScene (t : Timestamp) (devices : List Device) : Scene :=
  Build.scene t (some 1) [subj (m 113) (m 0)]
    [highway, roadway (m 40) 120, lane12, stopLine13, intersection30] devices
    (assumptions := [(asmId, false)])

/-- `branch_5` (compliant): s at rest at the stop line of its lane, which a stop sign governs;
    sight 40 m. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    junctionScene t [Build.sign 21 .stopSign [12]]

/-- `branch_6` (compliant): s at rest at the stop line of its lane, whose signal shows a
    circular red; sight 40 m. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    junctionScene t [Build.signal 22 [12] [.circularRed]]

/-- `branch_7` (compliant): s at rest on a roadway governed by a railway signal with flashing
    lights (gate up); sight 40 m. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    plainScene t [subj (m 100) (m 0)] (m 40)
      (devices := [{ Build.device 23 .railwaySignalOrGate [11] with
                      railLights := some .flashing, gate := some .up }])

/-- `branch_8` (compliant): s at rest on a roadway governed by a railway gate that is down
    (lights dark); sight 40 m. -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    plainScene t [subj (m 100) (m 0)] (m 40)
      (devices := [{ Build.device 23 .railwaySignalOrGate [11] with
                      railLights := some .dark, gate := some .down }])

/-- `branch_9` (not_applicable): s recorded disabled, at rest on the roadway for 2 s (left there
    temporarily); sight 40 m: the exception of subsection 2. -/
def branch_9Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    plainScene t [subj (m 100) (m 0) (disabled := true)] (m 40)

/-- `branch_10` (violated): s recorded disabled, at rest on the roadway for 3660 s, beyond the
    removal time; sight 40 m: the leaving is no longer temporary. -/
def branch_10Trace : Trace :=
  Build.trace 62 0 (Units.seconds 60) fun _k t =>
    plainScene t [subj (m 100) (m 0) (disabled := true)] (m 40)

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_440_1_o3"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.sight_distance"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .notApplicable
  , { witness "branch_10" branch_10Trace .violated with window := some (3600000, 3660000) } ]

end TrafficSpecWitness.NRS_484B_440_1_o3
