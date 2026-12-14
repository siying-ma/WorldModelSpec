/-
  Witnesses for NRS_484B_440_1_o3.

  Geometry (the witness's own figures): a highway (region 10) from x = -100 m to x = 400 m,
  y in [-20, 20]; its roadway (region 11, on way 10) y in [-7, 7]. s (track 1) is a car of
  half-extents 2.3 × 0.9 × 0.75 m heading east at y = -3. Three scenes, 1 s apart; the trace
  declares asm.in_business_or_residence_district false and s not disabled.
  - forbid / purpose halt: s at rest at x = 50 on a roadway whose recorded sight distance is 40 m
    (below 200 ft = 60.96 m).
  - permit: the same, sight distance 300 m.
  - idle / purpose move: s at 15 m/s crossing the stretch.
  - blind: the forbid scene with st.sight_distance masked.
  Branches (forbid's low sight distance unless stated, so each exception moves the verdict):
  - branch_1: another car at rest 2 m ahead of s's front (queue, gap ≤ p.queue_standstill_gap).
  - branch_2: another car closing on s from behind at 10 m/s, same line (conflict).
  - branch_3: a police officer directing stop, governing the roadway s occupies.
  - branch_4..7: the roadway (ending at x = 60) is an approach segment entering intersection 30
    (x 60..74); s at rest with a stop sign + stop line 0.7 m ahead (4), a red signal + crosswalk
    2.7 m ahead (5), a railway signal with flashing lights, s 1.7 m short of the intersection (6),
    a railway gate down + stop line (7).
  - branch_8: s recorded disabled.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_440_1_o3
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_440_1_o3

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def asmId : AsmId := "asm.in_business_or_residence_district"

def carExtent : Q × Q × Q := (cm 230, cm 90, cm 75)

/-- s: a car heading east at y = -3 m, not disabled. -/
def carS (x : Q) (speed : Q) : RoadUser :=
  { Build.user 1 [.motorVehicle] (x, m (-3)) Build.east speed carExtent with disabled := some false }

def highway : Structure := Build.rect 10 .highway (m (-100)) (m (-20)) (m 400) (m 20)

/-- The long roadway of the open stretch, with its recorded sight distance. -/
def roadwayOpen (sight : Q) : Structure :=
  { Build.rect 11 .roadway (m (-100)) (m (-7)) (m 400) (m 7) with
      ways := some [10], sightDistance := some sight }

/-- The roadway as a directed approach segment ending at intersection 30. -/
def roadwayApproach (sight : Q) : Structure :=
  { Build.rect 11 .roadway (m (-100)) (m (-7)) (m 60) (m 7) with
      ways := some [10], sightDistance := some sight,
      lane := some { entersIntersection := some 30 } }

def intersection : Structure :=
  { Build.rect 30 .intersection (m 60) (m (-7)) (m 74) (m 7) with ways := some [10] }

def stopLine : Structure :=
  { Build.rect 31 .stopLine (m 53) (m (-7)) (cm 5350) (m 0) with
      ways := some [10], entranceOf := [11], entranceObserved := true }

def crosswalk : Structure :=
  { Build.rect 32 .crosswalk (cm 5500) (m (-7)) (m 59) (m 7) with
      ways := some [10], entranceOf := [11], entranceObserved := true }

def lowSight : Q := m 40
def highSight : Q := m 300

def sceneOf (t : Timestamp) (users : List RoadUser) (structures : List Structure)
    (devices : List Device := []) : Scene :=
  Build.scene t (some 1) users structures devices (assumptions := [(asmId, false)])

def haltTrace (sight : Q) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneOf t [carS (m 50) Q.zero] [highway, roadwayOpen sight]

def moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf t [carS (m (20 + 15 * (k : Int))) (Units.metresPerSecond 15)] [highway, roadwayOpen lowSight]

/-- `forbid` (violated): Outside any district, s is at rest on the roadway just beyond a crest where the recorded sight distance is below the stated distance; not disabled; no other road user. -/
def forbidTrace : Trace := haltTrace lowSight

/-- `permit` (compliant): s is at rest on the roadway of a straight, level stretch whose recorded sight distance is well beyond the stated distance. -/
def permitTrace : Trace := haltTrace highSight

/-- `idle` (not_applicable): s drives over the crest without halting. -/
def idleTrace : Trace := moveTrace

/-- `blind` (unknown): s is at rest on the roadway while the sight distance at its place is not recorded. -/
def blindTrace : Trace := haltTrace lowSight

/-- `purpose_standing_or_parking_halt` (violated): The forbid scene: s at rest on the roadway beyond the crest where the sight distance is below the stated distance. -/
def purpose_standing_or_parking_haltTrace : Trace := haltTrace lowSight

/-- `purpose_standing_or_parking_move` (not_applicable): The same situation with s moving over the crest. -/
def purpose_standing_or_parking_moveTrace : Trace := moveTrace

/-- `branch_1` (not_applicable): s held at rest by a car stopped 2 m ahead of it (queue). -/
def branch1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneOf t
      [ carS (m 50) Q.zero
      , Build.user 2 [.motorVehicle] (cm 5660, m (-3)) Build.east Q.zero carExtent ]
      [highway, roadwayOpen lowSight]

/-- `branch_2` (not_applicable): s halts to avoid a car closing on it from behind at 10 m/s. -/
def branch2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf t
      [ carS (m 50) Q.zero
      , Build.user 2 [.motorVehicle] (m (25 + 10 * (k : Int)), m (-3)) Build.east
          (Units.metresPerSecond 10) carExtent ]
      [highway, roadwayOpen lowSight]

/-- `branch_3` (not_applicable): s halts at a police officer's stop direction governing its roadway. -/
def branch3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneOf t [carS (m 50) Q.zero] [highway, roadwayOpen lowSight]
      [ { Build.device 20 .humanDirection [11] with
            humanRole := some .policeOfficer, humanIndication := some .stop } ]

def approachTrace (x : Q) (extra : List Structure) (devices : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneOf t [carS x Q.zero] ([highway, roadwayApproach lowSight, intersection] ++ extra) devices

/-- `branch_4` (not_applicable): s halts 0.7 m short of the stop line of a stop sign governing its approach. -/
def branch4Trace : Trace :=
  approachTrace (m 50) [stopLine] [Build.sign 21 .stopSign [11]]

/-- `branch_5` (not_applicable): s halts 2.7 m short of the crosswalk of its approach at a circular red. -/
def branch5Trace : Trace :=
  approachTrace (m 50) [crosswalk] [Build.signal 22 [11] [.circularRed]]

/-- `branch_6` (not_applicable): s halts 1.7 m short of the intersection, a railway signal flashing on its approach. -/
def branch6Trace : Trace :=
  approachTrace (m 56) []
    [ { Build.device 23 .railwaySignalOrGate [11] with
          railLights := some .flashing, gate := some GateState.up } ]

/-- `branch_7` (not_applicable): s halts 0.7 m short of the stop line, a railway gate down on its approach. -/
def branch7Trace : Trace :=
  approachTrace (m 50) [stopLine]
    [ { Build.device 24 .railwaySignalOrGate [11] with
          railLights := some .dark, gate := some GateState.down } ]

/-- `branch_8` (not_applicable): the forbid scene with s recorded disabled. -/
def branch8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneOf t [{ carS (m 50) Q.zero with disabled := some true }] [highway, roadwayOpen lowSight]

/-- `branch_9` (violated): the branch_4 approach, but s occupies a lane (region 40) that enters the
    intersection and no stop sign governs that lane: the lane decides the approach, the roadway
    segment beneath it (which the sign governs) is not read, and s's halt is no device halt. -/
def approachLane : Structure :=
  Build.lane 40 [(m (-100), m (-7)), (m 60, m (-7)), (m 60, m 0), (m (-100), m 0)] Build.east
    (enters := some 30)

def branch9Trace : Trace :=
  approachTrace (m 50) [stopLine, approachLane] [Build.sign 21 .stopSign [11]]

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
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .notApplicable
  , witness "branch_1" branch1Trace .notApplicable
  , witness "branch_2" branch2Trace .notApplicable
  , witness "branch_3" branch3Trace .notApplicable
  , witness "branch_4" branch4Trace .notApplicable
  , witness "branch_5" branch5Trace .notApplicable
  , witness "branch_6" branch6Trace .notApplicable
  , witness "branch_7" branch7Trace .notApplicable
  , witness "branch_8" branch8Trace .notApplicable
  , witness "branch_9" branch9Trace .violated ]

end TrafficSpecWitness.NRS_484B_440_1_o3
