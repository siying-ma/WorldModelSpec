/-
  Witnesses for NRS_484B_257_1_o1.

  Geometry (metres, +x east, +y north), the witness's own figures:
  - highway H (region 10, the through highway) runs north–south over x ∈ [0, 16]; highway H2
    (region 11) runs east–west over y ∈ [-8, 8];
  - the intersection x (region 20) is the square x ∈ [0, 16], y ∈ [-8, 8], lying on H and H2;
  - s's approach carrier c (region 30) is H2's eastbound lane x ∈ [-100, 0], y ∈ [0, 4], direction
    east, entering x; H's approach (region 31) is the southbound lane x ∈ [0, 4], y ∈ [8, 100],
    entering x, with no device: H is the priority way wherever a stop or yield sign governs c;
  - the pavement stop line (region 40) marking c lies at x ∈ [-12, -11.5]: a halt at it is 12.5 m
    from x, farther than the reading's stop-point tolerance (5 m);
  - the crosswalk (region 50) marking c lies at x ∈ [-4, 0]; a stopping place a sign indicates
    (region 41, marked_by sign, marking c) at x ∈ [-30, -29.5], a pavement stop line marking H's lane
    (region 42) and a crosswalk marking H's lane (region 51) are the marks that do not count for c;
  - s (track 1) is a motor vehicle 5 m long, 2 m wide, its reference point at its centre, on
    y = 2; observations 1 s apart. Speeds of 0 m/s are at rest (tolerance 0.1 m/s); a yield
    deceleration of 2 m/s² clears the 0.3 m/s² resolution.
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_257_1_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_257_1_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

-- ---------------------------------------------------------------------------------------------
-- Structures
-- ---------------------------------------------------------------------------------------------

def hwyNS : Structure := Build.rect 10 .highway (m 0) (m (-100)) (m 16) (m 100)
def hwyEW : Structure := Build.rect 11 .highway (m (-100)) (m (-8)) (m 100) (m 8)
def junction : Structure :=
  { Build.rect 20 .intersection (m 0) (m (-8)) (m 16) (m 8) with ways := some [10, 11] }
/-- c: H2's eastbound lane entering x. -/
def laneC : Structure :=
  { Build.lane 30 [(m (-100), m 0), (m 0, m 0), (m 0, m 4), (m (-100), m 4)] Build.east
      (enters := some 20) with ways := some [11] }
/-- c written as a roadway segment recorded as a directed approach (no lane regions). -/
def roadC : Structure := { laneC with kind := .roadway }
/-- H's southbound lane entering x. -/
def laneN : Structure :=
  { Build.lane 31 [(m 0, m 8), (m 4, m 8), (m 4, m 100), (m 0, m 100)] Build.south
      (enters := some 20) with ways := some [10] }
/-- The pavement stop line on c; `observed` says whether the lines it marks are recorded. -/
def stopLine (observed : Bool) : Structure :=
  { Build.rect 40 .stopLine (cm (-1200)) (m 0) (cm (-1150)) (m 4) with
      markedBy := some .pavement
      entranceOf := if observed then [30] else []
      entranceObserved := observed
      ways := some [11] }
/-- The crosswalk on the near side, marking c. -/
def crosswalk : Structure :=
  { Build.rect 50 .crosswalk (m (-4)) (m (-8)) (m 0) (m 8) with
      marked := some true, entranceOf := [30], entranceObserved := true, ways := some [11] }
/-- A stopping place a sign indicates, marking c: no clearly marked stop line. -/
def signLine : Structure :=
  { Build.rect 41 .stopLine (m (-30)) (m 0) (cm (-2950)) (m 4) with
      markedBy := some .sign, entranceOf := [30], entranceObserved := true, ways := some [11] }
/-- A pavement stop line marking H's lane only. -/
def lineN : Structure :=
  { Build.rect 42 .stopLine (m 0) (cm 900) (m 4) (cm 950) with
      markedBy := some .pavement, entranceOf := [31], entranceObserved := true, ways := some [10] }
/-- A crosswalk marking H's lane only. -/
def walkN : Structure :=
  { Build.rect 51 .crosswalk (m 0) (m 9) (m 16) (m 12) with
      marked := some true, entranceOf := [31], entranceObserved := true, ways := some [10] }

def base : List Structure := [hwyNS, hwyEW, junction, laneC, laneN]

/-- H2's westbound departure lane, overlapping the roadway segment's south edge (y ≤ 1.5): a lane
    s occupies that enters no intersection. -/
def laneWest : Structure :=
  { Build.lane 32 [(m (-100), m (-4)), (m 0, m (-4)), (m 0, cm 150), (m (-100), cm 150)] Build.west
      (entersNone := true) with ways := some [11] }

/-- Two-intersection layout: the junction recorded as x1 (south part, y ∈ [-8, 2]) and x2 (north
    part, y ∈ [2, 8]); c1 (y ∈ [0, 2]) enters x1 and is marked by a pavement stop line at
    x ∈ [-12, -11.5]; c2 (y ∈ [2, 4]) enters x2 and no mark marks it; s on y = 2 occupies both. -/
def junction1 : Structure :=
  { Build.rect 20 .intersection (m 0) (m (-8)) (m 16) (m 2) with ways := some [10, 11] }
def junction2 : Structure :=
  { Build.rect 21 .intersection (m 0) (m 2) (m 16) (m 8) with ways := some [10, 11] }
def laneC1 : Structure :=
  { Build.lane 30 [(m (-100), m 0), (m 0, m 0), (m 0, m 2), (m (-100), m 2)] Build.east
      (enters := some 20) with ways := some [11] }
def laneC2 : Structure :=
  { Build.lane 33 [(m (-100), m 2), (m 0, m 2), (m 0, m 4), (m (-100), m 4)] Build.east
      (enters := some 21) with ways := some [11] }
def laneN2 : Structure :=
  { Build.lane 31 [(m 0, m 8), (m 4, m 8), (m 4, m 100), (m 0, m 100)] Build.south
      (enters := some 21) with ways := some [10] }
def laneS : Structure :=
  { Build.lane 34 [(m 12, m (-100)), (m 16, m (-100)), (m 16, m (-8)), (m 12, m (-8))] Build.north
      (enters := some 20) with ways := some [10] }
def stopLine1 : Structure :=
  { Build.rect 40 .stopLine (cm (-1200)) (m 0) (cm (-1150)) (m 2) with
      markedBy := some .pavement, entranceOf := [30], entranceObserved := true, ways := some [11] }
def twoJunctions : List Structure :=
  [hwyNS, hwyEW, junction1, junction2, laneC1, laneC2, laneN2, laneS, stopLine1]

-- ---------------------------------------------------------------------------------------------
-- Devices
-- ---------------------------------------------------------------------------------------------

def stopSign : Device := Build.sign 1 .stopSign [30]
def yieldSign : Device := Build.sign 2 .yieldSign [30]
def police (r : RegionId) : Device :=
  { Build.device 3 .humanDirection [r] with
      humanRole := some .policeOfficer, humanIndication := some .proceed }
def signalHead : Device :=
  { Build.signal 4 [30] [.circularRed] with uncovered := some true, inoperative := some false }

-- ---------------------------------------------------------------------------------------------
-- Motion
-- ---------------------------------------------------------------------------------------------

/-- s eastbound on y = 2, its centre at `px` centimetres, speed `v` m/s, acceleration `a` m/s². -/
def car (px v a : Int) : RoadUser :=
  Build.withKin (Build.user 1 [.motorVehicle] (cm px, m 2) Build.east (Units.metresPerSecond v)
      (cm 250, m 1, cm 75))
    fun k => { k with accelLongitudinal := some (Units.metresPerSecondSq a) }

/-- s southbound on H's lane, its centre at (2, `py`) metres, speed `v` m/s. -/
def carN (py v : Int) : RoadUser :=
  Build.withKin (Build.user 1 [.motorVehicle] (m 2, m py) Build.south (Units.metresPerSecond v)
      (cm 250, m 1, cm 75))
    fun k => { k with accelLongitudinal := some (Units.metresPerSecondSq 0) }

/-- A trace of s's steps (centre cm, speed, acceleration), 1 s apart. -/
def run (structs : List Structure) (devs : List Device) (steps : List (Int × Int × Int)) : Trace :=
  Build.trace steps.length 0 (Units.seconds 1) fun k t =>
    let st := steps.getD k (0, 0, 0)
    Build.scene t (some 1) [car st.1 st.2.1 st.2.2] structs devs

/-- s passes the line at 8 m/s and enters x at the sixth observation. -/
def passThrough : List (Int × Int × Int) :=
  [(-4000, 8, 0), (-3200, 8, 0), (-2400, 8, 0), (-1600, 8, 0), (-800, 8, 0), (0, 8, 0)]
/-- s halts with its front 0.5 m short of the stop line for two observations, then enters x. -/
def haltAtLine : List (Int × Int × Int) :=
  [(-4000, 8, 0), (-2800, 6, -2), (-1500, 0, 0), (-1500, 0, 0), (-800, 6, 2), (0, 8, 0)]

-- ---------------------------------------------------------------------------------------------
-- Planned witnesses
-- ---------------------------------------------------------------------------------------------

/-- `forbid` (violated): x where highway H is the priority way (no device on its approaches); s on lane c (on highway H2, entering x) governed by a stop sign; a pavement stop line is recorded as marking c (st.entrance_of). s passes the line at 8 m/s and enters x, never at rest within p.stop_point_tolerance of the line. -/
def forbidTrace : Trace := run (base ++ [stopLine true]) [stopSign] passThrough

/-- `permit` (compliant): Same; s comes to rest on c with its body within p.stop_point_tolerance short of the stop line, then enters x. -/
def permitTrace : Trace := run (base ++ [stopLine true]) [stopSign] haltAtLine

/-- `idle` (not_applicable): s enters x along H; no sign governs its carrier. -/
def idleTrace : Trace :=
  let steps : List (Int × Int) := [(40, 12), (28, 12), (16, 10), (6, 10)]
  Build.trace steps.length 0 (Units.seconds 1) fun k t =>
    let st := steps.getD k (0, 0)
    Build.scene t (some 1) [carN st.1 st.2] (base ++ [stopLine true]) [stopSign]

/-- `blind` (unknown): As permit, but no crosswalk and the stop line's entrances are unobserved (st.entrance_of absent): s halted at the line, far from c's entrance end, and whether the line is the governing place is unknown. -/
def blindTrace : Trace := run (base ++ [stopLine false]) [stopSign] haltAtLine

/-- `branch_1` (compliant): A yield sign (no stop sign) governs c; s decelerates at more than p.deceleration_resolution within p.stop_point_tolerance short of the stop line without halting, then enters x. -/
def branch_1Trace : Trace :=
  run (base ++ [stopLine true]) [yieldSign]
    [(-4000, 8, 0), (-2800, 7, -1), (-1500, 3, -2), (-700, 5, 1), (0, 6, 0)]

/-- `branch_2` (not_applicable): As forbid, but a police officer's direction (dev.human_direction role police_officer) governs c at s's entry. -/
def branch_2Trace : Trace := run (base ++ [stopLine true]) [stopSign, police 30] passThrough

/-- `history_boundary` (violated): The recording begins with s on c already within p.stop_point_tolerance of the stop line, moving at 5 m/s; s never comes to rest and enters x. Conduct before the recording is not counted. -/
def history_boundaryTrace : Trace :=
  run (base ++ [stopLine true]) [stopSign]
    [(-1500, 5, 0), (-1000, 5, 0), (-500, 5, 0), (0, 5, 0)]

-- ---------------------------------------------------------------------------------------------
-- Further branches (the rule's tests)
-- ---------------------------------------------------------------------------------------------

/-- `branch_3` (not_applicable): as forbid, but a traffic signal head showing a steady red governs c:
    a traffic-control signal is in stop-and-go operation for x. -/
def branch_3Trace : Trace := run (base ++ [stopLine true]) [stopSign, signalHead] passThrough

/-- `branch_4` (compliant): no clearly marked stop line marks c (only a sign-indicated stopping place;
    the pavement line marks H's lane); s halts 1 m short of the crosswalk marking c, then enters x. -/
def branch_4Trace : Trace :=
  run (base ++ [crosswalk, signLine, lineN]) [stopSign]
    [(-4000, 8, 0), (-2400, 6, -2), (-750, 0, 0), (-750, 0, 0), (-450, 3, 0), (200, 5, 0)]

/-- `branch_5` (violated): as branch_4, but s halts with its front on the crosswalk, then enters x. -/
def branch_5Trace : Trace :=
  run (base ++ [crosswalk, signLine, lineN]) [stopSign]
    [(-4000, 8, 0), (-2400, 6, -2), (-450, 0, 0), (-450, 0, 0), (200, 5, 0)]

/-- `branch_6` (violated): c is a roadway segment recorded as the approach (s occupies no lane entering
    x: the one lane it overlaps, H2's westbound lane, enters none), governed by a stop sign, with the
    stop line; s passes it at 8 m/s and enters x. -/
def branch_6Trace : Trace :=
  run [hwyNS, hwyEW, junction, roadC, laneN, laneWest, stopLine true] [stopSign] passThrough

/-- `branch_7` (not_applicable): as forbid, but a police officer's direction governs x itself. -/
def branch_7Trace : Trace := run (base ++ [stopLine true]) [stopSign, police 20] passThrough

/-- `branch_8` (violated): s halts at the stop line, backs off to 15.5 m short of it (a new approach
    start), then drives in without halting: the earlier halt lies before the approach start. -/
def branch_8Trace : Trace :=
  run (base ++ [stopLine true]) [stopSign]
    [(-4000, 8, 0), (-1500, 0, 0), (-3000, 4, 0), (-1500, 6, 0), (-700, 8, 0), (0, 8, 0)]

/-- `branch_9` (violated): s halts at the stop line and enters x, backs out of x onto c (within the
    stopping zone) and enters x again without halting: the search for the second entry ends at the
    first. -/
def branch_9Trace : Trace :=
  run (base ++ [stopLine true]) [stopSign]
    [(-4000, 8, 0), (-1500, 0, 0), (0, 3, 0), (-800, 3, 0), (0, 3, 0)]

/-- `branch_10` (violated): crosswalk place; s halts short of the crosswalk, backs off beyond the
    stopping zone, then drives in without halting. -/
def branch_10Trace : Trace :=
  run (base ++ [crosswalk, signLine, lineN]) [stopSign]
    [(-4000, 8, 0), (-750, 0, 0), (-2400, 4, 0), (-750, 6, 0), (0, 6, 0)]

/-- `branch_11` (compliant): neither a stop line nor a crosswalk marks c (those present mark H's lane);
    s halts 1.5 m short of x on c, then enters x. -/
def branch_11Trace : Trace :=
  run (base ++ [walkN, lineN]) [stopSign]
    [(-4000, 8, 0), (-2400, 6, -2), (-400, 0, 0), (-400, 0, 0), (100, 3, 0)]

/-- `branch_12` (violated): as branch_11, but after halting s backs off beyond the stopping zone
    and drives in without halting. -/
def branch_12Trace : Trace :=
  run (base ++ [walkN, lineN]) [stopSign]
    [(-4000, 8, 0), (-400, 0, 0), (-2400, 4, 0), (-400, 6, 0), (100, 6, 0)]

/-- s halts 1.5 m short of the junction on c1 and c2 (past c1's stop line), then enters x1 and x2. -/
def haltAtJunction : List (Int × Int × Int) :=
  [(-4000, 8, 0), (-2400, 6, -2), (-400, 0, 0), (-400, 0, 0), (100, 3, 0)]

/-- `branch_13` (compliant): two-intersection layout, stop signs on c1 and c2; a police officer's
    direction governs x1: the duty through c1 is lifted, the duty through c2 (place: x2's edge) is met. -/
def branch_13Trace : Trace := run twoJunctions [Build.sign 1 .stopSign [30, 33], police 20] haltAtJunction

/-- `branch_14` (compliant): as branch_13, but the police officer's direction governs c1 itself. -/
def branch_14Trace : Trace := run twoJunctions [Build.sign 1 .stopSign [30, 33], police 30] haltAtJunction

/-- The instants a trace speaks about: its first to its last observation. -/
def spanOf (τ : Trace) : Option (Timestamp × Timestamp) :=
  match τ.head?, τ.getLast? with
  | some a, some b => some (a.t, b.t)
  | _, _ => none

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_257_1_o1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := spanOf τ
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.entrance_of"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "history_boundary" history_boundaryTrace .violated (boundary := "s's approach on c before it came within the stopping zone of the stop line (the approach start lies before the recording).")
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .notApplicable
  , witness "branch_8" branch_8Trace .violated
  , witness "branch_9" branch_9Trace .violated
  , witness "branch_10" branch_10Trace .violated
  , witness "branch_11" branch_11Trace .compliant
  , witness "branch_12" branch_12Trace .violated
  , witness "branch_13" branch_13Trace .compliant
  , witness "branch_14" branch_14Trace .compliant ]

end TrafficSpecWitness.NRS_484B_257_1_o1
