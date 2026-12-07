/-
  Witnesses for NRS_484A_450_2.

  Geometry (every figure here is the witness's own and appears nowhere in the rule). The main road
  runs east; its eastbound lane 1 is the rectangle x ∈ [-100, 0], y ∈ [0, 4], direction east, and
  enters intersection 10. A cross-street lane 2 runs north and also enters 10.

  Crosswalk layout (`cw*`): crosswalk 20 is x ∈ [0, 3], y ∈ [-4, 4], recorded as marking lane 1
  only (observed list); intersection 10 is x ∈ [3, 13], y ∈ [-4, 4]; lane 2 is x ∈ [8, 13],
  y ∈ [-100, -4].

  Stop-line / edge layout (`sl*`): intersection 10 is x ∈ [0, 10], y ∈ [-4, 4]; lane 2 is
  x ∈ [5, 10], y ∈ [-100, -7]; crosswalk 21 (x ∈ [0, 10], y ∈ [-7, -4]) is recorded as marking
  lane 2 only, so no crosswalk marks lane 1; pavement stop line 31 on lane 2 marks lane 2 only;
  stop line 30 (x ∈ [-1.5, -1.2], y ∈ [0, 4]) is marked on the pavement and recorded as marking
  lane 1 (only in the stop-line witnesses); stop line 32, at the same place, is a stopping place a
  sign indicates, recorded as marking lane 1 (only in branch_6).

  The car (track 1, a motor vehicle) is 4 m long and 2 m wide, its centre on y = 2, heading east;
  one observation per second. With the run's stop-point tolerance (5 m) and halt-speed tolerance
  (0.1 m/s): approach starts are observations with the front 8 m or more short of the mark, halts
  are at speed 0 with the front 1–2 m short of it, and moving observations in the stopping zone are
  at 1 m/s or more.
-/
import TrafficSpec.Rules.NRS_484A.NRS_484A_450_2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484A_450_2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mps (n : Int) : Q := Units.metresPerSecond n

-- Binders ↦ tracks: s ↦ 1

/-- The car at centre `(x, 2)`, heading east at speed `v`. -/
def car (x v : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (x, m 2) Build.east v (m 2, m 1, cm 75)

/-- Lane 1: the eastbound approach, entering intersection 10. -/
def lane1 : Structure :=
  Build.lane 1 [(m (-100), m 0), (m 0, m 0), (m 0, m 4), (m (-100), m 4)] Build.east (enters := some 10)

-- Crosswalk layout
def cwX : Structure := Build.rect 10 .intersection (m 3) (m (-4)) (m 13) (m 4)
def cwLane2 : Structure :=
  Build.lane 2 [(m 8, m (-100)), (m 13, m (-100)), (m 13, m (-4)), (m 8, m (-4))] Build.north (enters := some 10)
def cwK : Structure :=
  { Build.rect 20 .crosswalk (m 0) (m (-4)) (m 3) (m 4) with
      entranceOf := [1], entranceObserved := true, marked := some true }
def cwStructures : List Structure := [lane1, cwLane2, cwX, cwK]

-- Stop-line / edge layout
def slX : Structure := Build.rect 10 .intersection (m 0) (m (-4)) (m 10) (m 4)
def slLane2 : Structure :=
  Build.lane 2 [(m 5, m (-100)), (m 10, m (-100)), (m 10, m (-7)), (m 5, m (-7))] Build.north (enters := some 10)
def slK2 : Structure :=
  { Build.rect 21 .crosswalk (m 0) (m (-7)) (m 10) (m (-4)) with
      entranceOf := [2], entranceObserved := true, marked := some true }
def slLine : Structure :=
  { Build.rect 30 .stopLine (cm (-150)) (m 0) (cm (-120)) (m 4) with
      entranceOf := [1], entranceObserved := true, markedBy := some .pavement }
/-- A pavement stop line on lane 2, recorded as marking lane 2 only. -/
def slLine2 : Structure :=
  { Build.rect 31 .stopLine (m 5) (cm (-850)) (m 10) (cm (-820)) with
      entranceOf := [2], entranceObserved := true, markedBy := some .pavement }
/-- A stopping place a sign indicates on lane 1 (no line marked on the pavement), recorded as
    marking lane 1. -/
def slSignLine : Structure :=
  { Build.rect 32 .stopLine (cm (-150)) (m 0) (cm (-120)) (m 4) with
      entranceOf := [1], entranceObserved := true, markedBy := some .sign }
def edgeStructures : List Structure := [lane1, slLane2, slX, slK2, slLine2]
def slStructures : List Structure := edgeStructures ++ [slLine]

/-- A stop sign governing the given regions. -/
def stopSign (gov : List RegionId) : Device := Build.sign 100 .stopSign gov

/-- One observation per second; the car at the listed centre x and speed. -/
def mkTrace (xs vs : List Q) (structures : List Structure) (devices : List Device) : Trace :=
  Build.trace xs.length 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [car (xs.getD k Q.zero) (vs.getD k Q.zero)] structures devices

-- Trajectories
/-- Leaves the stopping zone upstream at 8 m/s (front 12 m short at t = 2 s), in the zone at
    4 m/s (front 4 m short), enters the crosswalk / the intersection at 3 m/s; never at rest. -/
def rollXs : List Q := [m (-30), m (-22), m (-14), m (-6), m (-1)]
def rollVs : List Q := [mps 8, mps 8, mps 6, mps 4, mps 3]

/-- `forbid` (violated): A car approaches on a lane entering intersection x, the lane governed by a stop sign and its entrance marked by a crosswalk; it leaves the stopping zone upstream at 8 m/s and enters the crosswalk at 3 m/s without having been at rest. -/
def forbidTrace : Trace := mkTrace rollXs rollVs cwStructures [stopSign [1]]

/-- `permit` (compliant): The same approach; the car halts one metre short of the crosswalk, outside it, then proceeds through the crosswalk and x. -/
def permitTrace : Trace :=
  mkTrace [m (-30), m (-20), m (-12), m (-3), cm (-250), cm 50, m 4]
          [mps 8, mps 6, mps 4, mps 0, mps 1, mps 3, mps 3] cwStructures [stopSign [1]]

/-- `idle` (not_applicable): A car approaches x on a lane no stop sign governs (x is controlled for the cross street only) and drives through. -/
def idleTrace : Trace :=
  mkTrace [m (-30), m (-22), m (-14), m (-6), m 2, m 10]
          [mps 8, mps 8, mps 8, mps 8, mps 8, mps 8] cwStructures [stopSign [2]]

/-- `blind` (unknown): The stop-sign approach of the forbid scenario with the car's speed unobserved from the approach start to the entry into the crosswalk. -/
def blindTrace : Trace := mkTrace rollXs rollVs cwStructures [stopSign [1]]

/-- `branch_1` (compliant): The lane's entrance is marked by no crosswalk (observed list) but by a pavement stop line; the car halts two metres before the line, then enters x. -/
def branch_1Trace : Trace :=
  mkTrace [m (-30), m (-20), m (-12), cm (-550), m (-4), m (-1)]
          [mps 8, mps 6, mps 3, mps 0, mps 2, mps 3] slStructures [stopSign [1]]

/-- `branch_2` (violated): No crosswalk and no stop line mark the lane; the car halts twenty metres short of x and then rolls into x without halting again within the stop-point tolerance of its edge. -/
def branch_2Trace : Trace :=
  mkTrace [m (-40), m (-30), m (-22), m (-15), m (-6), m (-1)]
          [mps 8, mps 5, mps 0, mps 4, mps 4, mps 3] edgeStructures [stopSign [1]]

/-- `branch_3` (violated): the stop-line layout of branch_1; the car rolls past the line into x
    without having been at rest. -/
def branch_3Trace : Trace := mkTrace rollXs rollVs slStructures [stopSign [1]]

/-- `branch_4` (compliant): the layout of branch_2 (no crosswalk, no stop line marks the lane);
    the car halts one metre short of x's edge, then enters x. -/
def branch_4Trace : Trace :=
  mkTrace [m (-30), m (-20), m (-12), m (-3), cm (-250), m 0]
          [mps 8, mps 6, mps 4, mps 0, mps 1, mps 3] edgeStructures [stopSign [1]]

/-- `branch_5` (violated): the forbid approach, the stop sign recorded as governing the
    intersection itself rather than the lane. -/
def branch_5Trace : Trace := mkTrace rollXs rollVs cwStructures [stopSign [10]]

/-- `branch_6` (violated): no crosswalk marks lane 1 and its only stop line is a stopping place a
    sign indicates (not marked on the pavement), so the place is x's edge; the car rolls into x
    without having been at rest. -/
def branch_6Trace : Trace := mkTrace rollXs rollVs (edgeStructures ++ [slSignLine]) [stopSign [1]]

/-- `history_boundary` (compliant): The recording begins with the car already within the stopping zone of the crosswalk, moving; the car comes to rest there short of the crosswalk and then enters it. The approach start lies before the recording, but the halt is recorded, so the recording decides the duty met. -/
def history_boundaryTrace : Trace :=
  mkTrace [m (-5), m (-3), cm (-250), cm 50] [mps 3, mps 0, mps 1, mps 3] cwStructures [stopSign [1]]

/-- `purpose_device_instruction_on` (violated): A car on a lane governed by a stop sign, its entrance marked by a crosswalk, enters the crosswalk without having been at rest on the approach. -/
def purpose_device_instruction_onTrace : Trace := mkTrace rollXs rollVs cwStructures [stopSign [1]]

/-- `purpose_device_instruction_off` (not_applicable): The same scenes with the stop sign removed. -/
def purpose_device_instruction_offTrace : Trace := mkTrace rollXs rollVs cwStructures []

/-- The closed range of the timestamps of a trace of `n` observations one second apart from 0. -/
def span (n : Nat) : Option (Timestamp × Timestamp) := some (0, 1000 * ((n : Int) - 1))

def witness (name : String) (τ : Trace) (n : Nat) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484A_450_2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := span n
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace 5 .violated
  , witness "permit" permitTrace 7 .compliant
  , witness "idle" idleTrace 6 .notApplicable
  , witness "blind" blindTrace 5 (.unknown []) ["kin.speed"]
  , witness "branch_1" branch_1Trace 6 .compliant
  , witness "branch_2" branch_2Trace 6 .violated
  , witness "branch_3" branch_3Trace 5 .violated
  , witness "branch_4" branch_4Trace 6 .compliant
  , witness "branch_5" branch_5Trace 5 .violated
  , witness "branch_6" branch_6Trace 5 .violated
  , witness "history_boundary" history_boundaryTrace 4 .compliant (boundary := "the approach start (the car's last observation outside the crosswalk's stopping zone upstream) lies before the first observation of the recording")
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace 5 .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace 5 .notApplicable ]

end TrafficSpecWitness.NRS_484A_450_2
