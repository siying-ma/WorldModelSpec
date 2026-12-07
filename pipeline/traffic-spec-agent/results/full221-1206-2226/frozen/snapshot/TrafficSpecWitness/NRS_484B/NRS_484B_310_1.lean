/-
  Witnesses for NRS_484B_310_1.

  Geometry (the witness's own figures, none of them in the rule):
    - carrier c (region 10): an eastbound lane, x ∈ [-100, 0], y ∈ [0, 4], direction east, entering
      the intersection x (region 20, x ∈ [0, 20], y ∈ [-10, 14]);
    - c's stop line (region 30): x ∈ [-8, -7.5], y ∈ [0, 4], recorded as marking c's entrance
      (entrance list observed); it lies 7.5 m short of x, so a halt at it is farther from x's edge
      than the stop-point tolerance (5 m) and only the line's association with c makes it count;
    - the signal head (device 40) governs c and shows flashing_red (circular_green in `idle`);
    - s (track 1): a motor vehicle, half extents 2 × 1 × 1 m, reference point at its centre on
      y = 2, heading east; one observation per second. Each trace is listed as (centre x, speed).
  A halt 1 m short of the line has the centre at -11 (front at -9). The entry is the first
  observation at which the footprint overlaps x (centre at 0: footprint [-2, 2], on c and on x).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_310_1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_310_1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def laneC : Structure :=
  Build.lane 10 [(m (-100), m 0), (m 0, m 0), (m 0, m 4), (m (-100), m 4)] Build.east
    (enters := some 20)

def interX : Structure := Build.rect 20 .intersection (m 0) (m (-10)) (m 20) (m 14)

def stopLine : Structure :=
  { Build.rect 30 .stopLine (m (-8)) (m 0) (cm (-750)) (m 4) with
      entranceOf := [10]
      entranceObserved := true }

def flashingRed : Device := Build.signal 40 [10] [.flashingRed]
def circularGreen : Device := Build.signal 40 [10] [.circularGreen]

/-- s at centre x `px` (m), speed `v` (m/s), heading east. -/
def subject (px v : Int) : RoadUser :=
  Build.user 1 [.motorVehicle] (m px, m 2) Build.east (Units.metresPerSecond v) (m 2, m 1, m 1)

/-- A trace of s along c: one (centre x, speed) per second. -/
def run (states : List (Int × Int)) (structures : List Structure) (devices : List Device) : Trace :=
  Build.trace states.length 0 (Units.seconds 1) fun k t =>
    let (px, v) := states.getD k (0, 0)
    Build.scene t (some 1) [subject px v] structures devices

def forbidStates : List (Int × Int) := [(-40, 10), (-30, 10), (-20, 10), (-10, 10), (0, 10), (10, 10)]
def permitStates : List (Int × Int) := [(-20, 5), (-15, 3), (-11, 0), (-11, 0), (-5, 4), (0, 4), (5, 5)]

/-- `forbid` (violated): c's head shows flashing_red; s approaches at 10 m/s and enters x without halting at c's stop line. -/
def forbidTrace : Trace := run forbidStates [laneC, interX, stopLine] [flashingRed]

/-- `permit` (compliant): c's head shows flashing_red; s halts 1 m short of c's stop line, then enters x. -/
def permitTrace : Trace := run permitStates [laneC, interX, stopLine] [flashingRed]

/-- `idle` (not_applicable): c's head shows circular_green; s enters x without halting. -/
def idleTrace : Trace := run forbidStates [laneC, interX, stopLine] [circularGreen]

/-- `blind` (unknown): s halts 1 m short of a stop line and enters x under flashing_red; whether that line marks c's entrance is not observed. -/
def blindTrace : Trace := run permitStates [laneC, interX, stopLine] [flashingRed]

/-- `history_boundary` (violated): The recording begins with s already on c inside the stop zone of c's stop line, moving at 4 m/s; it enters x under flashing_red without a recorded halt. -/
def history_boundaryTrace : Trace :=
  run [(-11, 4), (-7, 4), (-3, 4), (0, 4), (4, 4)] [laneC, interX, stopLine] [flashingRed]

/-- `purpose_device_instruction_on` (violated): Scenes of forbid with the traffic signal head present. -/
def purpose_device_instruction_onTrace : Trace := run forbidStates [laneC, interX, stopLine] [flashingRed]

/-- `purpose_device_instruction_off` (not_applicable): The same scenes with no signal head in the scene. -/
def purpose_device_instruction_offTrace : Trace := run forbidStates [laneC, interX, stopLine] []

/-- `branch_1` (violated): s halts 1 m short of c's stop line, backs up beyond the stop zone (the
    approach start), then drives into x without halting again: the earlier halt does not count. -/
def branch_1Trace : Trace :=
  run [(-20, 5), (-11, 0), (-11, 0), (-20, 3), (-14, 6), (-5, 8), (0, 8), (8, 8)]
    [laneC, interX, stopLine] [flashingRed]

/-- `branch_2` (violated): no stop line and no crosswalk marks c; s halts 1 m short of x's edge,
    backs up beyond the zone at x's edge (the approach start), then enters x without halting. -/
def branch_2Trace : Trace :=
  run [(-20, 5), (-5, 0), (-5, 0), (-20, 3), (-10, 8), (0, 8), (8, 8)]
    [laneC, interX] [flashingRed]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_310_1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, 7000)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.entrance_of"]
  , witness "history_boundary" history_boundaryTrace .violated (boundary := "the approach start on c, where s lay outside the stop zone upstream, precedes the recording's first observation")
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .violated ]

end TrafficSpecWitness.NRS_484B_310_1
