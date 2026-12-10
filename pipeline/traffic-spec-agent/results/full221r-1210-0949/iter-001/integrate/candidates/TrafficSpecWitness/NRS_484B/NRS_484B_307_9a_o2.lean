/-
  Witnesses for NRS_484B_307_9a_o2.

  Geometry (metres, +x east, +y north; one observation per second from t = 0):
  - Intersection 10: the square (-10,-10)–(10,10).
  - Lane world: lane 11 northbound approach (0..4, -60..-10) entering 10; lane 12 eastbound approach
    on the west leg (-60..-10, -4..0) entering 10; lane 13 westbound exit on the west leg
    (-60..-10, 0..4), recorded as entering no intersection; crosswalk 14 across the west (exit) leg
    (-14..-10, -5..5), marking lane 12's entrance; crosswalk 15 across the south leg
    (-10..10, -14..-10), marking lane 11's entrance.
  - Road world: roadway 16 (0..10, -60..-10) recorded as a directed approach segment entering 10;
    lane 17 southbound (-4..0, -60..-10), entering no intersection; lane 12 as above; crosswalk 18
    across the south leg marking roadway 16's entrance.
  - Head 20: circular_red with green_arrow(left), governing the approach of s (lane 11 or roadway 16).
  - s (track 1): a car, half-extents 2 × 1 m. Turning left: (2,-22) N, (2,-16) N, (2,-10) N (its
    footprint now overlaps 10: entry), (-2,-4) heading NW, (-8,1) heading W, at 6 m/s.
  - The pedestrian (track 2): half-extents 0.3 m, walking south at 2 m/s along x = -10.5, inside
    crosswalk 14 from y = 5 down to y = -5. At t = 4 s it is at (-10.5, 3): s at 6 m/s westward
    reaches a centre distance of about 1.1 m after 0.5 s (bound: 3 m within 3 s).
  - Car 3: half-extents 2 × 1 m, westbound at 5 m/s, inside 10 when it is a target.
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_9a_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_9a_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- An axis-aligned polygon in whole metres. -/
def box (x0 y0 x1 y1 : Int) : List Vec := [(m x0, m y0), (m x1, m y0), (m x1, m y1), (m x0, m y1)]

/-- North-west, a unit heading. -/
def nw : Vec := (Units.ratio (-3) 5, Units.ratio 4 5)

def intersection : Structure := Build.rect 10 .intersection (m (-10)) (m (-10)) (m 10) (m 10)
def laneNorthApproach : Structure := Build.lane 11 (box 0 (-60) 4 (-10)) Build.north (enters := some 10)
def laneEastApproach : Structure := Build.lane 12 (box (-60) (-4) (-10) 0) Build.east (enters := some 10)
def laneWestExit : Structure := Build.lane 13 (box (-60) 0 (-10) 4) Build.west (entersNone := true)
def crosswalkWest : Structure :=
  { Build.rect 14 .crosswalk (m (-14)) (m (-5)) (m (-10)) (m 5) with entranceOf := [12], entranceObserved := true }
def crosswalkSouth (marks : List RegionId) : Structure :=
  { Build.rect 15 .crosswalk (m (-10)) (m (-14)) (m 10) (m (-10)) with entranceOf := marks, entranceObserved := true }
def roadwayNorthApproach : Structure :=
  { Build.rect 16 .roadway (m 0) (m (-60)) (m 10) (m (-10)) with lane := some { entersIntersection := some 10 } }
def laneSouthExit : Structure := Build.lane 17 (box (-4) (-60) 0 (-10)) Build.south (entersNone := true)
def crosswalkSouthRoad : Structure :=
  { Build.rect 18 .crosswalk (m (-10)) (m (-14)) (m 10) (m (-10)) with entranceOf := [16], entranceObserved := true }

def laneWorld : List Structure :=
  [intersection, laneNorthApproach, laneEastApproach, laneWestExit, crosswalkWest, crosswalkSouth [11]]
def roadWorld : List Structure :=
  [intersection, roadwayNorthApproach, laneSouthExit, laneEastApproach, crosswalkSouthRoad]
/-- Lane 11 lies on roadway 16; both enter the intersection; crosswalk 15 marks both. -/
def laneOnRoadWorld : List Structure :=
  [intersection, laneNorthApproach, roadwayNorthApproach, laneEastApproach, crosswalkSouth [11, 16]]

def arrowHead (governs : List RegionId) : Device := Build.signal 20 governs [.circularRed, .greenArrow .left]
def greenHead (governs : List RegionId) : Device := Build.signal 20 governs [.circularGreen]

/-- s with its speed (m/s) and longitudinal acceleration (m/s²). -/
def sUser (p h : Vec) (v a : Int) : RoadUser :=
  Build.withKin (Build.user 1 [.motorVehicle] p h (Units.metresPerSecond v) (m 2, m 1, cm 75))
    fun k => { k with accelLongitudinal := some (Units.metresPerSecondSq a) }

def ped (p h : Vec) : RoadUser := Build.user 2 [.pedestrian] p h (Units.metresPerSecond 2) (cm 30, cm 30, cm 90)
def car3 (p : Vec) : RoadUser := Build.user 3 [.motorVehicle] p Build.west (Units.metresPerSecond 5) (m 2, m 1, cm 75)

/-- s turning left without slowing. -/
def turnS (k : Nat) : RoadUser :=
  match k with
  | 0 => sUser (m 2, m (-22)) Build.north 6 0
  | 1 => sUser (m 2, m (-16)) Build.north 6 0
  | 2 => sUser (m 2, m (-10)) Build.north 6 0
  | 3 => sUser (m (-2), m (-4)) nw 6 0
  | _ => sUser (m (-8), m 1) Build.west 6 0

/-- s turning left, halting at the west crosswalk until the pedestrian has crossed. -/
def haltS (k : Nat) : RoadUser :=
  match k with
  | 0 => sUser (m 2, m (-22)) Build.north 6 0
  | 1 => sUser (m 2, m (-16)) Build.north 6 (-2)
  | 2 => sUser (m 2, m (-10)) Build.north 4 (-2)
  | 3 => sUser (m (-2), m (-4)) nw 2 (-2)
  | 4 | 5 | 6 => sUser (m (-8), m 1) Build.west 0 0
  | 7 => sUser (m (-9), m 1) Build.west 2 2
  | 8 => sUser (m (-12), m 1) Build.west 4 2
  | _ => sUser (m (-17), m 1) Build.west 6 0

/-- The pedestrian walking south along x = -10.5 at 2 m/s, at y = 11 − 2k. -/
def crossingPed (k : Nat) : RoadUser := ped (cm (-1050), m (11 - 2 * (Int.ofNat k))) Build.south

def turnScene (withPed : Bool) (devs : List Device) (k : Nat) (t : Timestamp) : Scene :=
  Build.scene t (some 1) (turnS k :: (if withPed then [crossingPed k] else [])) laneWorld devs

/-- `forbid` (violated): s turns left under circular_red with green_arrow(left); a pedestrian is in the crosswalk across its exit leg; s keeps its speed and its closest approach to the pedestrian, within the horizon, is below the clearance. -/
def forbidTrace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t => turnScene true [arrowHead [11]] k t

/-- `permit` (compliant): The same scene; s halts until the pedestrian has crossed, then completes its turn. -/
def permitTrace : Trace :=
  Build.trace 10 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [haltS k, crossingPed k] laneWorld [arrowHead [11]]

/-- `idle` (not_applicable): The head displays circular_green only; s turns left. -/
def idleTrace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t => turnScene true [greenHead [11]] k t

/-- `blind` (unknown): As in forbid, but the head's state is not observed. -/
def blindTrace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t => turnScene true [arrowHead [11]] k t

/-- `branch_1` (compliant): s turns left under circular_red with green_arrow(left) and no other road user is in the scene. -/
def branch_1Trace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t => turnScene false [arrowHead [11]] k t

/-- `purpose_device_instruction_on` (violated): A head displaying circular_red with green_arrow(left) governs s's lane; s turns left without slowing, passing close by a pedestrian in the crosswalk of its exit leg. -/
def purpose_device_instruction_onTrace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t => turnScene true [arrowHead [11]] k t

/-- `purpose_device_instruction_off` (not_applicable): The same conduct, but no signal head governs s's lane: there is no device instruction to yield under. -/
def purpose_device_instruction_offTrace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t => turnScene true [] k t

/-- `branch_2` (violated): s approaches in lane 11 under the arrow, its footprint off the intersection,
    at 6 m/s toward a pedestrian crossing the near crosswalk 15 (which marks lane 11's entrance). -/
def branch_2Trace : Trace :=
  Build.trace 1 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sUser (m 2, m (-22)) Build.north 6 0, ped (m 0, m (-12)) Build.east]
      laneWorld [arrowHead [11]]

/-- `branch_3` (violated): s approaches on roadway 16 (a directed approach segment, no lane of it
    recorded; the lane it also overlaps enters no intersection) under the arrow, toward a pedestrian in
    crosswalk 18, which marks roadway 16's entrance. -/
def branch_3Trace : Trace :=
  Build.trace 1 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sUser (cm 50, m (-22)) Build.north 6 0, ped (m (-2), m (-12)) Build.east]
      roadWorld [arrowHead [16]]

/-- `branch_4` (violated): s enters the intersection from roadway 16 under the arrow without slowing,
    toward car 3 crossing inside the intersection. -/
def branch_4Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      (if k = 0 then [sUser (cm 50, m (-16)) Build.north 6 0, car3 (m 13, m 1)]
       else [sUser (cm 50, m (-10)) Build.north 6 0, car3 (m 8, m 1)])
      roadWorld [arrowHead [16]]

/-- `branch_5` (not_applicable): s is in lane 11, which lies on roadway 16; the head governs only the
    roadway. An occupied lane enters the intersection, so the roadway is no approach carrier, and the
    lane's own heads show nothing: s approaches and enters close to a pedestrian, then to car 3. -/
def branch_5Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      (if k = 0 then [sUser (m 2, m (-22)) Build.north 6 0, ped (m 6, m (-12)) Build.west, car3 (m 13, m (-1))]
       else [sUser (m 2, m (-10)) Build.north 6 0, ped (m 4, m (-12)) Build.west, car3 (m 8, m (-1))])
      laneOnRoadWorld [arrowHead [16]]

/-- `branch_6` (not_applicable): s entered the intersection under circular_green; the head turns to
    circular_red with green_arrow(left) while s still straddles lane 11 and the intersection, moving
    toward car 3 inside the intersection: it neither approaches off the intersection nor entered under
    the arrow. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    match k with
    | 0 => Build.scene t (some 1) [sUser (m 2, m (-16)) Build.north 6 0, car3 (m 17, m (-7))] laneWorld [greenHead [11]]
    | 1 => Build.scene t (some 1) [sUser (m 2, m (-10)) Build.north 6 0, car3 (m 12, m (-7))] laneWorld [greenHead [11]]
    | _ => Build.scene t (some 1) [sUser (m 2, m (-9)) Build.north 1 0, car3 (m 7, m (-7))] laneWorld [arrowHead [11]]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_307_9a_o2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, (Int.ofNat (τ.length - 1)) * 1000)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.traffic_signal"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .notApplicable ]

end TrafficSpecWitness.NRS_484B_307_9a_o2
