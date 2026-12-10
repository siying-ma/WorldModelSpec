/-
  Witnesses for NRS_484B_307_12a.

  Geometry (witness figures only, none in the rule): highway region 10 is the rectangle
  x ∈ [0, 200], y ∈ [−10, 10]. Lane 1 is the strip y ∈ [−2, 2], direction east; lane 2 (in
  branch_2) is the strip y ∈ [2, 6]. Each lane lies on highway 10 (`ways := some [10]`) unless a
  scene says otherwise. Track 1 (the subject) is a 4 m × 2 m motor vehicle on y = 0 heading east
  at 10 m/s, at x = 20, 30, 40 over three instants 1 s apart, so its footprint lies in lane 1
  only. Lane control signal head 100 hangs over lane 1 at (60, 0), ahead of the vehicle at every
  instant; in branch_1 it hangs at (5, 0), behind the vehicle. Head 101 (branch_2) hangs over
  lane 2 at (60, 4).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_12a
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_12a

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The highway, region 10. -/
def highway : Structure := Build.rect 10 .highway (m 0) (m (-10)) (m 200) (m 10)

/-- An eastbound lane strip between `y0` and `y1`, lying on the ways `ways`. -/
def laneStrip (id : RegionId) (y0 y1 : Int) (ways : List RegionId := [10]) : Structure :=
  { Build.lane id [(m 0, m y0), (m 200, m y0), (m 200, m y1), (m 0, m y1)] Build.east with
    ways := some ways }

/-- A lane control signal head at `(x, y)` governing `governs` in state `st`. -/
def head (id : DeviceId) (governs : List RegionId) (x y : Int) (st : LaneControlState) : Device :=
  { Build.device id .laneControlSignal governs (some (m x, m y)) with laneControl := some st }

/-- The subject at instant `k`, of classes `cls`, in lane 1. -/
def subject (cls : List RoadUserClass) (k : Nat) : RoadUser :=
  Build.user 1 cls (m (20 + 10 * (k : Int)), m 0) Build.east (Units.metresPerSecond 10)
    (m 2, m 1, m 1)

/-- A three-instant trace of the subject with the given structures and devices. -/
def mkTrace (cls : List RoadUserClass) (structures : List Structure) (devices : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [subject cls k] structures devices

/-- `permit` (compliant): s (ru.aggregate vehicle) travels along lane L lying on highway h; lane control signal head g governing L shows green_down_arrow and lies ahead of s along its heading. -/
def permitTrace : Trace :=
  mkTrace [.motorVehicle] [highway, laneStrip 1 (-2) 2] [head 100 [1] 60 0 .greenDownArrow]

/-- `idle` (not_applicable): s travels along lane L of highway h; the lane control signal head governing L shows red_x, and no head showing green_down_arrow governs a lane s overlaps. -/
def idleTrace : Trace :=
  mkTrace [.motorVehicle] [highway, laneStrip 1 (-2) 2] [head 100 [1] 60 0 .redX]

/-- `blind` (unknown): as in permit, but which lanes head g governs is not observed. -/
def blindTrace : Trace :=
  mkTrace [.motorVehicle] [highway, laneStrip 1 (-2) 2]
    [{ head 100 [] 60 0 .greenDownArrow with governsObserved := false }]

/-- `branch_1` (not_applicable): as in permit, but the green head over lane 1 lies behind the
    vehicle (it has passed under it): the vehicle does not face it. -/
def branch1Trace : Trace :=
  mkTrace [.motorVehicle] [highway, laneStrip 1 (-2) 2] [head 100 [1] 5 0 .greenDownArrow]

/-- `branch_2` (not_applicable): the vehicle travels in lane 1 under a red_x head; the green head
    ahead governs lane 2 beside it, which the vehicle does not overlap. -/
def branch2Trace : Trace :=
  mkTrace [.motorVehicle] [highway, laneStrip 1 (-2) 2, laneStrip 2 2 6]
    [head 100 [1] 60 0 .redX, head 101 [2] 60 4 .greenDownArrow]

/-- `branch_3` (not_applicable): as in permit, but the lane is recorded as lying on no highway. -/
def branch3Trace : Trace :=
  mkTrace [.motorVehicle] [highway, laneStrip 1 (-2) 2 []] [head 100 [1] 60 0 .greenDownArrow]

/-- `branch_4` (not_applicable): as in permit, but the road user is a bicycle, no vehicle of the
    aggregate. -/
def branch4Trace : Trace :=
  mkTrace [.bicycle] [highway, laneStrip 1 (-2) 2] [head 100 [1] 60 0 .greenDownArrow]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_307_12a"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.governs"]
  , witness "branch_1" branch1Trace .notApplicable
  , witness "branch_2" branch2Trace .notApplicable
  , witness "branch_3" branch3Trace .notApplicable
  , witness "branch_4" branch4Trace .notApplicable ]

end TrafficSpecWitness.NRS_484B_307_12a
