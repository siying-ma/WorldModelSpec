/-
  Witnesses for NRS_484B_557_o1.

  Geometry (every figure is the witness's own and appears nowhere in the rule): a highway region 1
  spans x ∈ [-100, 50], y ∈ [-10, 10]. The eastbound approach lane 2 is x ∈ [-100, 0], y ∈ [0, 4];
  the westbound lane 4 is x ∈ [-100, 0], y ∈ [-4, 0]; both lie on highway 1. The railroad crossing 3
  is x ∈ [0, 10], y ∈ [-10, 10], on highway 1. A stop sign 10 governs lane 2 (where the scene has it).
  s (track 1) is a motor vehicle, half-extent 2 m × 1 m, centred on y = 2, heading east; its front
  is at x + 2, so its ground distance to the crossing is -(x + 2) while x < -2. 50 ft = 15.24 m,
  15 ft = 4.572 m. Observations are 1 s apart from t = 0. s enters the crossing at the last
  observation (its footprint reaches x ≥ 0). Occupancy is derived from the polygons.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_557_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_557_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The highway, the two lanes and the crossing; `laneWays` is the highway lane 2 lies on, `kind`
    the crossing's kind. -/
def structures (kind : RailwayCrossingKind := .railroad) (laneWays : List RegionId := [1]) : List Structure :=
  [ Build.rect 1 .highway (m (-100)) (m (-10)) (m 50) (m 10)
  , Build.rect 5 .highway (m (-100)) (m (-10)) (m 50) (m 10)
  , { Build.rect 2 .lane (m (-100)) (m 0) (m 0) (m 4) with ways := some laneWays }
  , { Build.rect 4 .lane (m (-100)) (m (-4)) (m 0) (m 0) with ways := some [1] }
  , { Build.rect 3 .railwayCrossing (m 0) (m (-10)) (m 10) (m 10) with
        crossingKind := some kind, ways := some [1] } ]

/-- The stop sign governing the approach lane 2. -/
def signOnApproach : List Device := [Build.sign 10 .stopSign [2]]

/-- An approach: s at x = xs[k] with heading hs[k] and speed vs[k] (m/s) at observation k. -/
def approach (xs vs : List Int) (devices : List Device)
    (kind : RailwayCrossingKind := .railroad) (laneWays : List RegionId := [1])
    (headings : List Vec := []) : Trace :=
  Build.trace xs.length 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m (xs.getD k 0), m 2) (headings.getD k Build.east)
          (Units.metresPerSecond (vs.getD k 0)) (m 2, m 1, m 1) ]
      (structures kind laneWays)
      devices

/-- The forbid conduct: from 60 m out at 10 m/s, never at rest, entering at x = 0. -/
def driveXs : List Int := [-60, -50, -40, -30, -20, -10, 0]
def driveVs : List Int := [10, 10, 10, 10, 10, 10, 10]

/-- `forbid` (violated): s drives toward a railroad crossing on a lane governed by a stop sign and lying on the crossing's highway, from 60 m out at 10 m/s, never comes to rest, and enters the crossing. -/
def forbidTrace : Trace := approach driveXs driveVs signOnApproach

/-- `permit` (compliant): On the same approach s comes to rest with its body 8 m (about 26 ft) from the crossing outline, then moves on and enters the crossing. Halt at x = -10 (front -8). -/
def permitTrace : Trace :=
  approach [-50, -40, -30, -22, -16, -12, -10, -10, -9, -6, -1]
           [10, 10, 8, 6, 4, 2, 0, 0, 2, 4, 5] signOnApproach

/-- `idle` (not_applicable): No stop sign governs the lane s approaches on; s enters the railroad crossing without halting. The only stop sign governs the westbound lane 4. -/
def idleTrace : Trace := approach driveXs driveVs [Build.sign 10 .stopSign [4]]

/-- `blind` (unknown): s approaches on the governed lane and halts once, about 10 m before entering, but the crossing's outline is not recorded, so whether the halt lay in the stated band is not observed. Halt at x = -12 (front -10). -/
def blindTrace : Trace :=
  approach [-40, -30, -21, -15, -12, -12, -9, -4, 0]
           [10, 10, 8, 4, 0, 0, 3, 5, 4] signOnApproach

/-- `branch_1` (violated): s halts with its body 2 m (under 15 ft) from the crossing, at no other observation of its approach, then enters. Halt at x = -4 (front -2). -/
def branch_1Trace : Trace :=
  approach [-40, -30, -21, -14, -8, -5, -4, -4, -3, 0]
           [10, 10, 8, 6, 4, 2, 0, 0, 1, 3] signOnApproach

/-- `history_boundary` (violated): The recording begins with s on the governed lane 10 m from the crossing, already within 50 ft and moving; it enters the crossing without coming to rest. -/
def history_boundaryTrace : Trace :=
  approach [-12, -6, 0] [6, 6, 6] signOnApproach

/-- `purpose_device_instruction_on` (violated): A stop sign governs the lane s approaches a railroad crossing on, the lane lying on the crossing's highway; s drives from 60 m out at 10 m/s and enters the crossing without coming to rest. -/
def purpose_device_instruction_onTrace : Trace := approach driveXs driveVs signOnApproach

/-- `purpose_device_instruction_off` (not_applicable): The same approach and the same conduct, but no stop sign governs the lane: s enters the railroad crossing at 10 m/s without coming to rest. -/
def purpose_device_instruction_offTrace : Trace := approach driveXs driveVs []

/-- `branch_2` (not_applicable): the forbid approach and conduct, but the crossing is a streetcar crossing. -/
def branch_2Trace : Trace := approach driveXs driveVs signOnApproach (kind := .streetcar)

/-- `branch_3` (not_applicable): the forbid approach and conduct, but the governed lane lies on
    highway 5, not on highway 1 on which the crossing lies. -/
def branch_3Trace : Trace := approach driveXs driveVs signOnApproach (laneWays := [5])

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_557_o1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, (τ.length - 1) * 1000)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.region_geometry"]
  , witness "branch_1" branch_1Trace .violated
  , witness "history_boundary" history_boundaryTrace .violated (boundary := "the observation at which s was last farther than 50 ft from the crossing, which begins its approach, lies before the recording")
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .notApplicable ]

end TrafficSpecWitness.NRS_484B_557_o1
