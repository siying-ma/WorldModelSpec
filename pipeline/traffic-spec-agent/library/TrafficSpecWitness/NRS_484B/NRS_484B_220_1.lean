/-
  Witnesses for NRS_484B_220_1.

  Geometry: a straight roadway, region 10, the rectangle x ∈ [0, 200] m, y ∈ [−5, 5] m. In the
  one-way scenes it is a `one_way_roadway` whose designated direction is east; in `idle` it is a
  plain two-way `roadway` carrying no direction. Device 100 is a regulatory sign of code
  `one_way` (legend unconditional) governing region 10, present except in `idle` and
  `purpose_device_instruction_off`.
  Road user 1 (x) is a motor vehicle, half extents 2 m × 1 m × 0.75 m, on the centre line y = 0,
  moving at 10 m/s (a hundred times the speed resolution): west (from x = 150 m) in the
  violating scenes, east (from x = 50 m) in `permit`. Three observations, 1 s apart. Occupancy
  is derived from the footprints.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_220_1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_220_1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: x ↦ 1

/-- The one-way roadway, designated direction east. -/
def oneWay : Structure :=
  { Build.rect 10 .oneWayRoadway (m 0) (m (-5)) (m 200) (m 5) with
      lane := some { direction := some Build.east } }

/-- The two-way roadway: no designated direction. -/
def twoWay : Structure := Build.rect 10 .roadway (m 0) (m (-5)) (m 200) (m 5)

/-- The one_way sign governing region 10. -/
def oneWaySign : Device :=
  { Build.sign 100 .regulatorySign [10] with code := some .oneWay, conditions := some {} }

/-- x moving west at 10 m/s. -/
def westbound (k : Nat) : RoadUser :=
  Build.user 1 [.motorVehicle] (m (150 - 10 * (k : Int)), m 0) Build.west
    (Units.metresPerSecond 10) (m 2, m 1, cm 75)

/-- x moving east at 10 m/s. -/
def eastbound (k : Nat) : RoadUser :=
  Build.user 1 [.motorVehicle] (m (50 + 10 * (k : Int)), m 0) Build.east
    (Units.metresPerSecond 10) (m 2, m 1, cm 75)

/-- `forbid` (violated): One-way roadway r with direction east, governed by a one_way sign; x occupies r and moves west. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [westbound k] [oneWay] [oneWaySign]

/-- `permit` (compliant): Same, x moves east. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [eastbound k] [oneWay] [oneWaySign]

/-- `idle` (not_applicable): x moves west on a two-way roadway no one_way sign governs. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [westbound k] [twoWay] []

/-- `blind` (unknown): As forbid, but r's st.lane_direction is not observed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [westbound k] [oneWay] [oneWaySign]

/-- `purpose_device_instruction_on` (violated): The forbid trace, with the one_way sign governing r. -/
def purpose_device_instruction_onTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [westbound k] [oneWay] [oneWaySign]

/-- `purpose_device_instruction_off` (not_applicable): The forbid trace with the one_way sign removed. -/
def purpose_device_instruction_offTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [westbound k] [oneWay] []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_220_1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("x", 1)]
    expected := expected
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.lane_direction"]
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable ]

end TrafficSpecWitness.NRS_484B_220_1
