/-
  Witnesses for NRS_484B_250_4_o1.

  Geometry (metres, +x east, +y north), every figure the witness's own:
  - lane c (region 1): x ∈ [-60, 0], y ∈ [0, 4], direction east, enters intersection x (region 10);
    lane 3: x ∈ [-60, 0], y ∈ [4, 8], east, enters x as well; lane 9: x ∈ [30, 34], y ∈ [20, 60],
    north, recorded as entering no intersection (it carries an unrelated operating head).
  - intersection x (region 10): x ∈ [0, 20], y ∈ [-8, 12].
  - stop-line scenes: pavement stop line (region 2) x ∈ [-3, -2.5] across lane c, marking c.
  - crosswalk scenes: crosswalk (region 6) x ∈ [-4, 0] across lane c, marking c; decoys: a
    sign-indicated stop line (region 4) x ∈ [-7, -6.5] marking c, and a pavement stop line
    (region 5) across lane 3 marking lane 3 only.
  - intersection-edge scenes: no stop line; a crosswalk (region 7) across lane 3 marking lane 3 only.
  - heads: head 20 at x (dark, inoperative, or operating in `idle`); head 29 governs lane 9 only,
    circular green, operating.
  - s (track 1): a motor vehicle, half extents 2.5 × 1 × 0.75, centred on y = 2, heading east;
    one observation per second. Reversing instants carry a westward velocity and reverse gear.
  Reading: p.halt_speed_tolerance 0.1 m/s (halts are at 0 m/s, moves at ≥ 2 m/s),
  p.stop_point_tolerance 5 m (halts 0.5–2.5 m from the place, approach starts ≥ 6.5 m from it).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_250_4_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_250_4_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- s at `px` (centre, metres east), speed `v` m/s; `rev` reversing (velocity westward). -/
def car (px v : Int) (rev : Bool) : RoadUser :=
  let u := Build.user 1 [.motorVehicle] (m px, m 2) Build.east (Units.metresPerSecond v) (cm 250, m 1, cm 75)
  if rev then
    Build.withKin u fun k => { k with velocity := some (Build.scale Build.west (Units.metresPerSecond v)), gear := some (-1) }
  else u

def rectPoly (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

def laneC : Structure := Build.lane 1 (rectPoly (m (-60)) (m 0) (m 0) (m 4)) Build.east (enters := some 10)
def lane3 : Structure := Build.lane 3 (rectPoly (m (-60)) (m 4) (m 0) (m 8)) Build.east (enters := some 10)
def lane9 : Structure := Build.lane 9 (rectPoly (m 30) (m 20) (m 34) (m 60)) Build.north (entersNone := true)
def isecX : Structure := Build.rect 10 .intersection (m 0) (m (-8)) (m 20) (m 12)

def stopLineC : Structure :=
  { Build.rect 2 .stopLine (m (-3)) (m 0) (cm (-250)) (m 4) with
    markedBy := some .pavement, entranceOf := [1], entranceObserved := true }
def signLineC : Structure :=
  { Build.rect 4 .stopLine (m (-7)) (m 0) (cm (-650)) (m 4) with
    markedBy := some .sign, entranceOf := [1], entranceObserved := true }
def stopLine3 : Structure :=
  { Build.rect 5 .stopLine (m (-7)) (m 4) (cm (-650)) (m 8) with
    markedBy := some .pavement, entranceOf := [3], entranceObserved := true }
def crosswalkC : Structure :=
  { Build.rect 6 .crosswalk (m (-4)) (m 0) (m 0) (m 4) with
    marked := some true, entranceOf := [1], entranceObserved := true }
def crosswalk3 : Structure :=
  { Build.rect 7 .crosswalk (m (-4)) (m 4) (m 0) (m 8) with
    marked := some true, entranceOf := [3], entranceObserved := true }

def base : List Structure := [laneC, lane3, lane9, isecX]
def lineScene : List Structure := base ++ [stopLineC]
def crosswalkScene : List Structure := base ++ [signLineC, stopLine3, crosswalkC]
def edgeScene : List Structure := base ++ [crosswalk3]

def darkHead (governs : List RegionId) : Device :=
  { Build.signal 20 governs [.dark] with inoperative := some true, uncovered := some true }
def otherHead : Device :=
  { Build.signal 29 [9] [.circularGreen] with inoperative := some false, uncovered := some true }
def liveHead (k : Nat) : Device :=
  { Build.signal 20 [10] [if k < 3 then .circularRed else .circularGreen] with
    inoperative := some false, uncovered := some true }

/-- A trace from a motion plan (centre x, speed, reversing), one observation per second. -/
def drive (plan : List (Int × Int × Bool)) (structs : List Structure) (devs : Nat → List Device) : Trace :=
  Build.trace plan.length 0 (Units.seconds 1) fun k t =>
    let (px, v, r) := plan.getD k (0, 0, false)
    Build.scene t (some 1) [car px v r] structs (devs k)

def dark (_k : Nat) : List Device := [darkHead [10], otherHead]

/-- Passes the stop line at speed: front at -3.5 (k3), into x at k4. -/
def throughPlan : List (Int × Int × Bool) :=
  [(-30, 8, false), (-22, 8, false), (-14, 8, false), (-6, 8, false), (2, 8, false), (10, 8, false)]

/-- `forbid` (violated): Every signal head of intersection x is dark (inoperative); s approaches on lane c, whose entrance a pavement stop line marks, passes the line without coming to rest and enters x; the whole approach is recorded. -/
def forbidTrace : Trace := drive throughPlan lineScene dark

/-- `permit` (compliant): Same scene: s comes to rest within the stop-point tolerance short of the stop line, then enters x. -/
def permitTrace : Trace :=
  drive [(-30, 8, false), (-20, 8, false), (-12, 6, false), (-6, 0, false), (-6, 0, false),
         (-4, 2, false), (1, 5, false), (8, 7, false)] lineScene dark

/-- `idle` (not_applicable): Same intersection with the signal operating (circular_red then circular_green, not inoperative); s enters x. -/
def idleTrace : Trace := drive throughPlan lineScene fun k => [liveHead k, otherHead]

/-- `blind` (unknown): s enters x without having halted; whether the governing signal head is inoperative is not observed. -/
def blindTrace : Trace := drive throughPlan lineScene dark

/-- `history_boundary` (violated): The recording begins with s already inside the stopping zone of the stop line on c, moving; it enters x at the dark signal; no halt is recorded and no approach start lies in the recording, so the recording alone shows the entry without the act. -/
def history_boundaryTrace : Trace :=
  drive [(-9, 6, false), (-4, 6, false), (1, 6, false), (7, 6, false)] lineScene dark

/-- `branch_1` (violated): s halts at the stop line, reverses beyond the stopping zone (a new
    approach), then drives through the line into x without halting again. -/
def branch1Trace : Trace :=
  drive [(-30, 8, false), (-20, 8, false), (-12, 6, false), (-6, 0, false), (-6, 0, false),
         (-10, 4, true), (-16, 6, true), (-8, 8, false), (0, 8, false), (8, 8, false)] lineScene dark

/-- `branch_2` (compliant): no pavement stop line marks c (a sign-indicated line marks it, a
    pavement line marks lane 3); s halts short of the crosswalk marking c, then enters x. -/
def branch2Trace : Trace :=
  drive [(-30, 8, false), (-20, 8, false), (-12, 5, false), (-7, 0, false), (-7, 0, false),
         (-3, 4, false), (2, 5, false), (9, 7, false)] crosswalkScene dark

/-- `branch_3` (violated): crosswalk place; s halts short of it, reverses beyond the zone, then
    enters x without halting again. -/
def branch3Trace : Trace :=
  drive [(-30, 8, false), (-20, 8, false), (-12, 5, false), (-7, 0, false), (-7, 0, false),
         (-11, 4, true), (-17, 6, true), (-9, 8, false), (-1, 8, false), (7, 8, false)] crosswalkScene dark

/-- `branch_4` (compliant): no stop line and no crosswalk marks c (a crosswalk marks lane 3); s
    halts 2.5 m short of x, then enters it. -/
def branch4Trace : Trace :=
  drive [(-30, 8, false), (-20, 8, false), (-12, 6, false), (-5, 0, false), (-5, 0, false),
         (1, 6, false), (8, 7, false)] edgeScene dark

/-- `branch_5` (violated): intersection-edge place; s halts short of x, reverses beyond the zone,
    then enters x without halting again. -/
def branch5Trace : Trace :=
  drive [(-30, 8, false), (-20, 8, false), (-12, 6, false), (-5, 0, false), (-5, 0, false),
         (-9, 4, true), (-1, 8, false), (6, 7, false)] edgeScene dark

/-- `branch_6` (violated): the dark head is recorded as governing lane c only (not x); s passes
    the stop line without halting and enters x. -/
def branch6Trace : Trace := drive throughPlan lineScene fun _ => [darkHead [1], otherHead]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (window : Option (Timestamp × Timestamp) := none) : Scenario :=
  { name := name
    rule := "NRS_484B_250_4_o1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := window
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated (window := some (0, 5000))
  , witness "permit" permitTrace .compliant (window := some (0, 7000))
  , witness "idle" idleTrace .notApplicable (window := some (0, 5000))
  , witness "blind" blindTrace (.unknown []) ["dev.inoperative"] (window := some (0, 5000))
  , witness "history_boundary" history_boundaryTrace .violated (boundary := "the approach of s on c before it came within the stop-point tolerance of the stop line, which lies before the recording begins") (window := some (0, 3000))
  , witness "branch_1" branch1Trace .violated (window := some (0, 9000))
  , witness "branch_2" branch2Trace .compliant (window := some (0, 7000))
  , witness "branch_3" branch3Trace .violated (window := some (0, 9000))
  , witness "branch_4" branch4Trace .compliant (window := some (0, 6000))
  , witness "branch_5" branch5Trace .violated (window := some (0, 7000))
  , witness "branch_6" branch6Trace .violated (window := some (0, 5000)) ]

end TrafficSpecWitness.NRS_484B_250_4_o1
