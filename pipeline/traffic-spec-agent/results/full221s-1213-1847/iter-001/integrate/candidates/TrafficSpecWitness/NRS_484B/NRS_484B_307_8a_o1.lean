/-
  Witnesses for NRS_484B_307_8a_o1.

  Geometry (the witness's own figures, none of them in the rule). World frame, +x east.
  - Lane c (region 10): x ∈ [-100, 0] m, y ∈ [0, 4] m, designated direction east, entering
    intersection x (region 20): x ∈ [0, 20] m, y ∈ [-10, 14] m. A second eastbound lane c2
    (region 11), y ∈ [4, 8] m, also entering x, in the scenes with two heads.
  - Stop line (region 30) on c: x ∈ [-10, -9.6] m, marked on the pavement, recorded as marking c.
  - Crosswalk (region 40) on c: x ∈ [-4, -1] m, marked, recorded as marking c (branches 2, 3).
  - Head 50 governs c, head 51 governs c2.
  - s (track 1): a motor vehicle, half-length 2 m, half-width 1 m, centre on y = 2, heading east;
    one observation per second. Positions below are the centre's x (cm) with the speed (m/s).
    Reading: p.halt_speed_tolerance 0.1 m/s, p.stop_point_tolerance 5 m. A halt short of the stop
    line is made with the centre at -13 m (front 1 m short of the line, 11 m from x); short of the
    crosswalk at -8 m (front 2 m short, 6 m from x); short of x at -4 m (front 2 m short). The
    "upstream" observations are at least 6 m from the mark; the in-zone ones at most 4 m.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_8a_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_8a_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- An observation of s: centre x in cm, speed in m/s. -/
def ob (xcm : Int) (v : Int) : Q × Q := (cm xcm, Units.metresPerSecond v)

def laneC : Structure :=
  Build.lane 10 [(m (-100), m 0), (m 0, m 0), (m 0, m 4), (m (-100), m 4)] Build.east (enters := some 20)
def laneC2 : Structure :=
  Build.lane 11 [(m (-100), m 4), (m 0, m 4), (m 0, m 8), (m (-100), m 8)] Build.east (enters := some 20)
def interX : Structure := Build.rect 20 .intersection (m 0) (m (-10)) (m 20) (m 14)
def stopLine : Structure :=
  { Build.rect 30 .stopLine (m (-10)) (m 0) (cm (-960)) (m 4) with
    markedBy := some .pavement, entranceOf := [10], entranceObserved := true }
def crosswalk : Structure :=
  { Build.rect 40 .crosswalk (m (-4)) (m 0) (m (-1)) (m 4) with
    marked := some true, entranceOf := [10], entranceObserved := true }

def mainStructures : List Structure := [laneC, interX, stopLine]
def redHead : Device := Build.signal 50 [10] [.circularRed]
def greenHead : Device := Build.signal 50 [10] [.circularGreen]

def car (p v : Q) : RoadUser := Build.user 1 [.motorVehicle] (p, m 2) Build.east v (m 2, m 1, cm 75)

/-- A trace of s (any body) with devices that may change over the instants. -/
def mkTraceWith (body : Q → Q → RoadUser) (xs : List (Q × Q)) (ss : List Structure)
    (ds : Nat → List Device) : Trace :=
  Build.trace xs.length 0 (Units.seconds 1) fun k t =>
    let pv := xs.getD k (Q.zero, Q.zero)
    Build.scene t (some 1) [body pv.1 pv.2] ss (ds k)

def mkTrace (xs : List (Q × Q)) (ss : List Structure) (ds : List Device) : Trace :=
  mkTraceWith car xs ss (fun _ => ds)

/-- A truck, half-length 3 m, centre on y = `ycm`. -/
def truck (ycm : Int) (p v : Q) : RoadUser :=
  Build.user 1 [.truck] (p, cm ycm) Build.east v (m 3, m 1, m 1)

/-- A car with its centre on y = `ycm`. -/
def carY (ycm : Int) (p v : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (p, cm ycm) Build.east v (m 2, m 1, cm 75)

/-- The head governing c green before instant `k0`, red from it. -/
def greenThenRed (k0 : Nat) (k : Nat) : List Device := if k < k0 then [greenHead] else [redHead]

/-- Drives through the stop line at 8 m/s, no halt. -/
def runThrough : List (Q × Q) :=
  [ob (-5000) 8, ob (-4200) 8, ob (-3400) 8, ob (-2600) 8, ob (-1800) 8, ob (-1000) 8, ob (-200) 8,
   ob 600 8, ob 1400 8]

/-- Halts 1 m short of the stop line, creeps, then passes it. -/
def haltAtLine : List (Q × Q) :=
  [ob (-4900) 8, ob (-4100) 8, ob (-3300) 7, ob (-2600) 6, ob (-2000) 4, ob (-1600) 3,
   ob (-1300) 0, ob (-1300) 0, ob (-1300) 0, ob (-1250) 1, ob (-1000) 3, ob (-200) 6, ob 600 8]

/-- `forbid` (violated): s, a passenger car, drives along lane c entering intersection x; the only head governing c displays circular_red alone; a pavement stop line marks c; s passes the stop line without having been at rest within the stop-point tolerance short of it on its approach; no other road user is in the scene. -/
def forbidPos : List (Q × Q) := runThrough
def forbidTrace : Trace := mkTrace forbidPos mainStructures [redHead]

/-- `permit` (compliant): Same scene; s comes to rest within the stop-point tolerance short of the stop line, then moves on and passes the line while the head still displays circular_red alone. -/
def permitPos : List (Q × Q) := haltAtLine
def permitTrace : Trace := mkTrace permitPos mainStructures [redHead]

/-- `idle` (not_applicable): Same scene with the head displaying circular_green when s passes the stop line. -/
def idlePos : List (Q × Q) := runThrough
def idleTrace : Trace := mkTrace idlePos mainStructures [greenHead]

/-- `blind` (unknown): s passes the stop line without a recorded halt; a head displaying circular_red alone is present but which carriers it governs is not observed. -/
def blindPos : List (Q × Q) := runThrough
def blindTrace : Trace := mkTrace blindPos mainStructures [redHead]

/-- `branch_1` (compliant): No stop line and no crosswalk marks c (its marks observed); s comes to rest short of the intersection edge within the tolerance, then enters x under the red alone. -/
def branch_1Pos : List (Q × Q) :=
  [ob (-4400) 8, ob (-3600) 8, ob (-2800) 8, ob (-2000) 6, ob (-1200) 4, ob (-600) 2,
   ob (-400) 0, ob (-400) 0, ob (-300) 1, ob 0 3, ob 800 6, ob 1600 8]
def branch_1Trace : Trace := mkTrace branch_1Pos [laneC, interX] [redHead]

/-- `history_boundary` (violated): The recording begins with s already within the stopping zone of the stop line on c, moving; it passes the line under the red alone and no halt is recorded. -/
def history_boundaryPos : List (Q × Q) :=
  [ob (-1600) 4, ob (-1300) 3, ob (-1000) 3, ob (-200) 6, ob 600 8]
def history_boundaryTrace : Trace := mkTrace history_boundaryPos mainStructures [redHead]

/-- `purpose_device_instruction_on` (violated): The forbid scene: the head governing c displays circular_red alone and s passes the pavement stop line without a halt on its approach. -/
def purpose_device_instruction_onPos : List (Q × Q) := runThrough
def purpose_device_instruction_onTrace : Trace := mkTrace runThrough mainStructures [redHead]

/-- `purpose_device_instruction_off` (not_applicable): The same scenes with no traffic signal head in the scene: s passes the stop line without a halt. -/
def purpose_device_instruction_offPos : List (Q × Q) := runThrough
def purpose_device_instruction_offTrace : Trace := mkTrace runThrough mainStructures []

/-- `branch_2` (compliant): only a crosswalk marks c; s halts 2 m short of it (6 m from x), then
    crosses it and enters x without a second halt: the crosswalk governs, not the edge of x. -/
def branch_2Pos : List (Q × Q) :=
  [ob (-4800) 8, ob (-4000) 8, ob (-3200) 8, ob (-2400) 6, ob (-1600) 4, ob (-1200) 3,
   ob (-800) 0, ob (-800) 0, ob (-750) 1, ob (-500) 2, ob 100 4, ob 900 6, ob 1700 8]
def branch_2Trace : Trace := mkTrace branch_2Pos [laneC, interX, crosswalk] [redHead]

/-- `branch_3` (compliant): a stop line and a crosswalk both mark c; s halts at the stop line and
    crosses the crosswalk 7 m beyond without a second halt: the stop line governs. -/
def branch_3Pos : List (Q × Q) :=
  [ob (-4900) 8, ob (-4100) 8, ob (-3300) 7, ob (-2600) 6, ob (-2000) 4, ob (-1600) 3,
   ob (-1300) 0, ob (-1300) 0, ob (-1300) 0, ob (-1250) 1, ob (-1000) 3, ob (-500) 5, ob 100 6, ob 900 8]
def branch_3Trace : Trace := mkTrace branch_3Pos [laneC, interX, stopLine, crosswalk] [redHead]

/-- `branch_4` (violated): the red head governs c, a green head governs the neighbouring lane c2;
    s runs the stop line on c: only the heads governing c count. -/
def branch_4Pos : List (Q × Q) := runThrough
def branch_4Trace : Trace :=
  mkTrace branch_4Pos [laneC, laneC2, interX, stopLine]
    [redHead, Build.signal 51 [11] [.circularGreen]]

/-- `branch_5` (not_applicable): the only head shows red but governs c2, not c; s runs the stop
    line on c: no signal faces s. -/
def branch_5Pos : List (Q × Q) := runThrough
def branch_5Trace : Trace :=
  mkTrace branch_5Pos [laneC, laneC2, interX, stopLine] [Build.signal 51 [11] [.circularRed]]

/-- `branch_6` (violated): s halts short of the stop line, backs out of the stopping zone (7 m
    from the line), then drives across the line without halting again. -/
def branch_6Pos : List (Q × Q) :=
  [ob (-3600) 8, ob (-2800) 8, ob (-2100) 6, ob (-1600) 3, ob (-1300) 0, ob (-1300) 0,
   ob (-1600) 3, ob (-1900) 3, ob (-1500) 4, ob (-1000) 6, ob (-200) 8]
def branch_6Trace : Trace := mkTrace branch_6Pos mainStructures [redHead]

/-- `branch_7` (violated): no mark on c; s halts short of x, backs out of the stopping zone (8 m
    from x), then enters x without halting again. -/
def branch_7Pos : List (Q × Q) :=
  [ob (-3000) 8, ob (-2200) 8, ob (-1400) 6, ob (-800) 3, ob (-400) 0, ob (-400) 0,
   ob (-700) 3, ob (-1000) 3, ob (-600) 4, ob 0 6, ob 800 8]
def branch_7Trace : Trace := mkTrace branch_7Pos [laneC, interX] [redHead]

/-- `branch_8` (violated): s halts short of the stop line and passes it (met), backs behind it,
    then passes it again without a new halt: the earlier halt discharged the earlier event only. -/
def branch_8Pos : List (Q × Q) :=
  [ob (-4900) 8, ob (-4100) 8, ob (-3300) 7, ob (-2600) 6, ob (-2000) 4, ob (-1600) 3,
   ob (-1300) 0, ob (-1300) 0, ob (-1000) 3, ob (-1300) 3, ob (-1000) 3, ob (-200) 6, ob 600 8]
def branch_8Trace : Trace := mkTrace branch_8Pos mainStructures [redHead]

/-- `branch_9` (not_applicable): a stop line and a crosswalk mark c; the head is green while s
    passes the stop line and turns red as s enters the crosswalk: the stop line governs, and it
    was passed under green. -/
def branch_9Pos : List (Q × Q) := runThrough
def branch_9Trace : Trace :=
  mkTraceWith car branch_9Pos [laneC, interX, stopLine, crosswalk] (greenThenRed 6)

/-- `branch_10` (not_applicable): only a crosswalk marks c; the head is green while s crosses it
    and red when s enters x: the crosswalk governs, and it was passed under green. -/
def branch_10Pos : List (Q × Q) :=
  [ob (-5000) 8, ob (-4200) 8, ob (-3400) 8, ob (-2600) 8, ob (-1800) 8, ob (-1000) 8,
   ob (-500) 6, ob 100 6, ob 900 8]
def branch_10Trace : Trace :=
  mkTraceWith car branch_10Pos [laneC, interX, crosswalk] (greenThenRed 7)

/-- A crosswalk on c beginning 4.5 m short of the stop line's far edge. -/
def crosswalkNear : Structure :=
  { Build.rect 41 .crosswalk (cm (-550)) (m 0) (m (-3)) (m 4) with
    marked := some true, entranceOf := [10], entranceObserved := true }

/-- `branch_11` (compliant): a 6 m truck halts 1 m short of the stop line (5.5 m from the
    crosswalk), then its body enters the stop line and the crosswalk at one observation: the stop
    line governs, the halt there meets the duty. -/
def branch_11Pos : List (Q × Q) :=
  [ob (-5000) 8, ob (-4200) 8, ob (-3400) 8, ob (-2600) 6, ob (-2000) 4, ob (-1600) 2,
   ob (-1400) 0, ob (-1400) 0, ob (-800) 4, ob 0 6, ob 800 8]
def branch_11Trace : Trace :=
  mkTraceWith (truck 200) branch_11Pos [laneC, interX, stopLine, crosswalkNear] (fun _ => [redHead])

/-- A crosswalk marking c2 only, at the corner of x. -/
def crosswalkC2 : Structure :=
  { Build.rect 42 .crosswalk (m (-1)) (m 4) (m 0) (m 8) with
    marked := some true, entranceOf := [11], entranceObserved := true }

/-- `branch_12` (compliant): only `crosswalkNear` marks c; a truck straddling c and c2 halts 1 m
    short of it (6.5 m from x, 5.5 m from the crosswalk of c2), then at one observation its body
    enters that crosswalk, the crosswalk of c2 and x: the crosswalk of c governs. -/
def branch_12Pos : List (Q × Q) :=
  [ob (-5000) 8, ob (-4200) 8, ob (-3400) 8, ob (-2600) 6, ob (-1800) 4, ob (-1200) 2,
   ob (-950) 0, ob (-950) 0, ob (-300) 5, ob 500 6, ob 1300 8]
def branch_12Trace : Trace :=
  mkTraceWith (truck 350) branch_12Pos [laneC, laneC2, interX, crosswalkNear, crosswalkC2]
    (fun _ => [redHead])

def crosswalkA : Structure :=
  { Build.rect 43 .crosswalk (m (-4)) (m 0) (cm (-250)) (m 4) with
    marked := some true, entranceOf := [10], entranceObserved := true }
def crosswalkB : Structure :=
  { Build.rect 44 .crosswalk (cm (-250)) (m 0) (m (-1)) (m 4) with
    marked := some true, entranceOf := [10], entranceObserved := true }

/-- `branch_13` (compliant): two adjacent crosswalk regions both mark c; s halts 2 m short of the
    first (3.5 m from the second), then enters the first and, one observation later, the second. -/
def branch_13Pos : List (Q × Q) :=
  [ob (-4800) 8, ob (-4000) 8, ob (-3200) 8, ob (-2400) 6, ob (-1600) 4, ob (-1200) 3,
   ob (-800) 0, ob (-800) 0, ob (-750) 1, ob (-600) 2, ob (-400) 2, ob 100 4, ob 900 6]
def branch_13Trace : Trace := mkTrace branch_13Pos [laneC, interX, crosswalkA, crosswalkB] [redHead]

/-- `branch_14` (violated): only a crosswalk marks c; s halts short of it, backs out of its
    stopping zone (7 m from it), then enters it without halting again. -/
def branch_14Pos : List (Q × Q) :=
  [ob (-4000) 8, ob (-3200) 8, ob (-2400) 8, ob (-1600) 6, ob (-1200) 4, ob (-800) 0,
   ob (-800) 0, ob (-1000) 2, ob (-1300) 3, ob (-900) 4, ob (-500) 4, ob 100 6, ob 900 8]
def branch_14Trace : Trace := mkTrace branch_14Pos [laneC, interX, crosswalk] [redHead]

/-- An eastbound roadway segment recorded as an approach to x, written without lanes. -/
def roadwayR : Structure :=
  { Build.lane 12 [(m (-100), m 0), (m 0, m 0), (m 0, m 4), (m (-100), m 4)] Build.east
      (enters := some 20) with kind := .roadway }
/-- The westbound lane beside it, leaving x: recorded as entering no intersection. -/
def laneWest : Structure :=
  Build.lane 13 [(m (-100), m 4), (m 0, m 4), (m 0, m 8), (m (-100), m 8)] Build.west (entersNone := true)
/-- A northbound lane approaching x from the south. -/
def laneNorth : Structure :=
  Build.lane 14 [(m 5, m (-100)), (m 9, m (-100)), (m 9, m (-10)), (m 5, m (-10))] Build.north (enters := some 20)
def stopLineR : Structure :=
  { Build.rect 31 .stopLine (m (-10)) (m 0) (cm (-960)) (m 4) with
    markedBy := some .pavement, entranceOf := [12], entranceObserved := true }

/-- `branch_15` (violated): s approaches on a roadway segment recorded as an approach to x (no
    lane regions on it), its body touching the westbound lane beside it, which enters no
    intersection; a northbound lane elsewhere enters x. The red head governs the roadway, a stop
    line marks it; s runs the line: the roadway is s's approach carrier. -/
def branch_15Pos : List (Q × Q) := runThrough
def branch_15Trace : Trace :=
  mkTraceWith (carY 320) branch_15Pos [roadwayR, laneWest, laneNorth, interX, stopLineR]
    (fun _ => [Build.signal 50 [12] [.circularRed]])

def witness (name : String) (xs : List (Q × Q)) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_307_8a_o1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, ((xs.length : Int) - 1) * 1000)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidPos forbidTrace .violated
  , witness "permit" permitPos permitTrace .compliant
  , witness "idle" idlePos idleTrace .notApplicable
  , witness "blind" blindPos blindTrace (.unknown []) ["dev.governs"]
  , witness "branch_1" branch_1Pos branch_1Trace .compliant
  , witness "history_boundary" history_boundaryPos history_boundaryTrace .violated (boundary := "the approach start of s on c, which lies before the recording begins")
  , witness "purpose_device_instruction_on" purpose_device_instruction_onPos purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offPos purpose_device_instruction_offTrace .notApplicable
  , witness "branch_2" branch_2Pos branch_2Trace .compliant
  , witness "branch_3" branch_3Pos branch_3Trace .compliant
  , witness "branch_4" branch_4Pos branch_4Trace .violated
  , witness "branch_5" branch_5Pos branch_5Trace .notApplicable
  , witness "branch_6" branch_6Pos branch_6Trace .violated
  , witness "branch_7" branch_7Pos branch_7Trace .violated
  , witness "branch_8" branch_8Pos branch_8Trace .violated
  , witness "branch_9" branch_9Pos branch_9Trace .notApplicable
  , witness "branch_10" branch_10Pos branch_10Trace .notApplicable
  , witness "branch_11" branch_11Pos branch_11Trace .compliant
  , witness "branch_12" branch_12Pos branch_12Trace .compliant
  , witness "branch_13" branch_13Pos branch_13Trace .compliant
  , witness "branch_14" branch_14Pos branch_14Trace .violated
  , witness "branch_15" branch_15Pos branch_15Trace .violated ]

end TrafficSpecWitness.NRS_484B_307_8a_o1
