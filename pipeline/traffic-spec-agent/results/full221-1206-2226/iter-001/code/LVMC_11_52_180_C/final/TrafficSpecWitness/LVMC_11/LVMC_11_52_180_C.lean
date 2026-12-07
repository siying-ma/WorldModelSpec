/-
  Witnesses for LVMC_11_52_180_C.

  Geometry (the witness's own figures, none in the rule): an alley, region 10, the rectangle
  x ∈ [0, 4000] m, y ∈ [−3, 3] m (long enough for the `move` car to drive along it for 20 min); a
  roadway, region 20, x ∈ [0, 300] m, y ∈ [20, 30] m, clear of the alley. Track 1 is a motor
  vehicle (a member of DEF-NRS-484A-320::vehicle), half-extent 2.5 × 1 × 0.75 m, heading east,
  doors closed (`doorsOpen = some []`). Parked in the alley it stands at (20, 0), its footprint
  wholly inside the alley, speed 0.

  The duration is read from the samples with the run's step (50 ms), so the traces that must show
  more than thirty minutes are sampled every 50 ms; their recording starts at t = 9 min (the car
  has stood since t = 0, the part before the recording counting as not parked) and ends at
  t = 40 min (37 201 scenes): the least sampled standing time at 40 min is 31 min, a minute over
  the limit. Each dense scene is one scene built once (its occupancy derived from the geometry by
  `Build.scene`) with only its instant changed; the `move` car drives off at t = 35 min (26 min of
  standing in the recording) and its driving scenes keep the occupancy of the alley, which its
  footprint stays wholly inside. The `permit` trace needs no dense sampling: at t = 10 min even the
  greatest reading of its gaps is ten minutes, twenty under the limit; nor does `blind`, whose
  applicability is undecided at every observation once occupancy is masked. Windows name the
  instants the witnesses speak about.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_180_C
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_180_C

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def halfExt : Q × Q × Q := (cm 250, m 1, cm 75)

def alley : Structure := Build.rect 10 .alley (m 0) (m (-3)) (m 4000) (m 3)
def street : Structure := Build.rect 20 .roadway (m 0) (m 20) (m 300) (m 30)

/-- The car at `pos`, heading east at `speed`, doors closed. -/
def car (pos : Vec) (speed : Q) : RoadUser :=
  Build.withSignals (Build.user 1 [.motorVehicle] pos Build.east speed halfExt)
    fun g => { g with doorsOpen := some [] }

/-- The recording of the dense traces starts at t = 9 min (the car has stood since t = 0; what
    precedes the recording counts as not parked) and runs to t = 40 min, every 50 ms: 31 min of
    standing in the recording, a minute over the limit. -/
def denseStart : Timestamp := 540000
def denseCount : Nat := 37201
def step : Q := Units.milliseconds 50

/-- The judged stretch at the end of the dense traces: t ∈ [39 min 59 s, 40 min]. -/
def endWindow : Option (Timestamp × Timestamp) := some (2399000, 2400000)

/-- The car standing in the alley, built once. -/
def standingScene : Scene := Build.scene 0 (some 1) [car (m 20, m 0) Q.zero] [alley] []

/-- The car stands in the alley throughout, observed every 50 ms. -/
def standingTrace : Trace :=
  Build.trace denseCount denseStart step fun _k t => { standingScene with t := t }

/-- `forbid` (violated): A car comes to rest in an alley at t=0 with its doors closed and stays at rest there; observations every 50 ms; at t=40 min it is still standing in the alley, so the time standing there in the last hour exceeds thirty minutes. -/
def forbidTrace : Trace := standingTrace

/-- `permit` (compliant): A car comes to rest in an alley at t=0 with its doors closed; at t=10 min it is still standing there, so the time standing in the alley over the last hour is ten minutes. -/
def permitTrace : Trace :=
  Build.trace 11 0 (Units.minutes 1) fun _k t =>
    Build.scene t (some 1) [car (m 20, m 0) Q.zero] [alley, street] []

/-- `idle` (not_applicable): A car drives along a street at 10 m/s and occupies no alley at any observation. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [car (Q.add (m 20) (m (10 * (k : Int))), m 25) (Units.metresPerSecond 10)] [alley, street] []

/-- `blind` (unknown): A car at rest with its doors closed for 40 min, but the source does not report which regions its footprint overlaps. -/
def blindTrace : Trace :=
  Build.trace 41 0 (Units.minutes 1) fun _k t => { standingScene with t := t }

/-- `purpose_standing_or_parking_halt` (violated): A car has stood in an alley with doors closed since t=0; at t=40 min it is still at rest in the alley. -/
def purpose_standing_or_parking_haltTrace : Trace := standingTrace

/-- The observation after which the car of the `move` witness drives off along the alley:
    t = 35 min, so that it has stood at most 26 min in the recording (the paired control holds the
    whole trace to not violated); at 3 m/s it is at x = 920 m, still in the alley, at t = 40 min. -/
def driveOff : Nat := 31200

/-- `purpose_standing_or_parking_move` (not_applicable): The same car, after standing in the alley from t=0, is moving along the alley at 3 m/s at t=40 min: it is not parked there at the judged observation. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace denseCount denseStart step fun k t =>
    if k ≤ driveOff then { standingScene with t := t }
    else
      { standingScene with
          t := t
          users := [car (Q.add (m 20) (Q.mk' (3 * ((k : Int) - (driveOff : Int))) 20), m 0)
                      (Units.metresPerSecond 3)] }

/-- `branch_1` (not_applicable): the car stands, doors closed, for 40 min on the roadway, in no
    alley: standing outside an alley is not what the words limit. -/
def branch_1Trace : Trace :=
  Build.trace 41 0 (Units.minutes 1) fun _k t =>
    Build.scene t (some 1) [car (m 50, m 25) Q.zero] [alley, street] []

/-- `branch_2` (not_applicable): a pedestrian (no vehicle) stands in the alley for 40 min. -/
def branch_2Trace : Trace :=
  Build.trace 41 0 (Units.minutes 1) fun _k t =>
    Build.scene t (some 1)
      [Build.withSignals (Build.user 1 [.pedestrian] (m 20, m 0) Build.east Q.zero (cm 30, cm 30, cm 90))
        fun g => { g with doorsOpen := some [] }] [alley, street] []

/-- `branch_3` (not_applicable): the car drives along the alley at 3 m/s: in the alley, not parked. -/
def branch_3Trace : Trace :=
  Build.trace 11 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [car (Q.add (m 20) (m (3 * (k : Int))), m 0) (Units.metresPerSecond 3)] [alley, street] []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (window : Option (Timestamp × Timestamp) := none) : Scenario :=
  { name := name
    rule := "LVMC_11_52_180_C"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := window
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "permit" permitTrace .compliant (window := some (0, 600000))
  , witness "idle" idleTrace .notApplicable (window := some (0, 2000))
  , witness "branch_1" branch_1Trace .notApplicable (window := some (0, 2400000))
  , witness "branch_2" branch_2Trace .notApplicable (window := some (0, 2400000))
  , witness "branch_3" branch_3Trace .notApplicable (window := some (0, 10000))
  , witness "forbid" forbidTrace .violated (window := endWindow)
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated (window := endWindow)
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .notApplicable (window := endWindow)
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"] (window := some (0, 2400000)) ]

end TrafficSpecWitness.LVMC_11_52_180_C
