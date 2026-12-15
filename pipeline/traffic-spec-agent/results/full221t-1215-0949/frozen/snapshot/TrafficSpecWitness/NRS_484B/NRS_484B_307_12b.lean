/-
  Witnesses for NRS_484B_307_12b.

  Geometry: a straight eastbound highway h (region 10), x from 0 to 200 m, y from −2 to 10 m. On it
  two lanes, both lying on h: L1 (region 11, y 0–4 m) and L2 (region 12, y 4–8 m), direction east.
  The subject s (track 1, a motor vehicle, half-extents 2.5 × 1 × 0.75 m) runs along the centre of
  L1 (y = 2 m), heading east; its footprint (y 1–3 m) overlaps h and L1 and never L2. Lane control
  signal heads stand over the lanes at x = 180 m (ahead of s, which is at x ≤ 100 m) or at
  x = 20 m (behind s, which starts at x = 50 m). Instants 0, 1, 2 s.
  Speeds: highway speed 25 m/s, creep 1 m/s (above the reading's 0.1 m/s tolerance by a clear
  margin), rest 0 m/s. Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_12b
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_12b

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def hId : RegionId := 10
def l1Id : RegionId := 11
def l2Id : RegionId := 12

def highway : Structure := Build.rect hId .highway (m 0) (m (-2)) (m 200) (m 10)

def laneOn (id : RegionId) (y0 y1 : Int) : Structure :=
  { Build.lane id [(m 0, m y0), (m 200, m y0), (m 200, m y1), (m 0, m y1)] Build.east with
    ways := some [hId] }

def lane1 : Structure := laneOn l1Id 0 4
def lane2 : Structure := laneOn l2Id 4 8

def structures : List Structure := [highway, lane1, lane2]

/-- A lane control signal head over `lane` at x, showing `st`. -/
def head (id : DeviceId) (lane : RegionId) (x y : Int) (st : LaneControlState) : Device :=
  { Build.device id .laneControlSignal [lane] (some (m x, m y)) with laneControl := some st }

/-- The subject at instant k, starting at x0 and moving at `v` m/s along L1. -/
def subj (k : Nat) (x0 v : Int) : RoadUser :=
  Build.user 1 [.motorVehicle] (m (x0 + v * (k : Int)), m 2) Build.east (Units.metresPerSecond v)
    (cm 250, m 1, cm 75)

def sceneWith (k : Nat) (t : Timestamp) (v : Int) (devs : List Device) : Scene :=
  Build.scene t (some 1) [subj k 50 v] structures devs

/-- Head g (21) over L1 ahead of s, showing red_x. -/
def redAhead : Device := head 21 l1Id 180 2 .redX

/-- `forbid` (violated): s (ru.aggregate vehicle) travels along lane L lying on highway h at highway speed; lane control signal head g governing L shows red_x and lies ahead of s along its heading. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => sceneWith k t 25 [redAhead]

/-- `permit` (compliant): s travels along lane L1 of highway h under head g1 showing green_down_arrow ahead of it; the neighbouring lane L2 is governed by head g2 showing red_x; s's footprint does not overlap L2. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneWith k t 25 [head 21 l1Id 180 2 .greenDownArrow, head 22 l2Id 180 6 .redX]

/-- `idle` (not_applicable): s travels along a lane of highway h; no lane control signal head governs any lane lying on h. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => sceneWith k t 25 []

/-- `blind` (unknown): as in forbid, but which lanes head g governs is not observed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => sceneWith k t 25 [redAhead]

/-- `branch_1` (compliant): reversible lane L of highway h has head g1 showing red_x that lies behind s along its heading (it faces the opposite direction) and head g2 showing green_down_arrow ahead of s; s travels along L. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneWith k t 25 [head 21 l1Id 20 2 .redX, head 22 l1Id 180 2 .greenDownArrow]

/-- `stop_in_red_x_lane_halt` (compliant): s's footprint overlaps lane L of highway h under head g showing red_x ahead of it; s is at rest, its speed below p.halt_speed_tolerance. -/
def stop_in_red_x_lane_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => sceneWith k t 0 [redAhead]

/-- `stop_in_red_x_lane_drive` (violated): the same scene as stop_in_red_x_lane_halt, but s drives along L at highway speed. -/
def stop_in_red_x_lane_driveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => sceneWith k t 25 [redAhead]

/-- `stop_in_red_x_lane_creep` (violated): the same scene as stop_in_red_x_lane_halt, but s creeps along L at a walking pace, above p.halt_speed_tolerance. -/
def stop_in_red_x_lane_creepTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => sceneWith k t 1 [redAhead]

/-- `purpose_device_instruction_on` (violated): as in forbid: head g showing red_x governs lane L ahead of s and s drives along L. -/
def purpose_device_instruction_onTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => sceneWith k t 25 [redAhead]

/-- `purpose_device_instruction_off` (not_applicable): the same scenes as purpose_device_instruction_on with no lane control signal head in the scene. -/
def purpose_device_instruction_offTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => sceneWith k t 25 []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_307_12b"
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
  , witness "blind" blindTrace (.unknown []) ["dev.governs"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "stop_in_red_x_lane_halt" stop_in_red_x_lane_haltTrace .compliant
  , witness "stop_in_red_x_lane_drive" stop_in_red_x_lane_driveTrace .violated
  , witness "stop_in_red_x_lane_creep" stop_in_red_x_lane_creepTrace .violated
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable ]

end TrafficSpecWitness.NRS_484B_307_12b
