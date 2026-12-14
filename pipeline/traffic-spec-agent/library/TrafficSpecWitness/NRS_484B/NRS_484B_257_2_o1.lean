/-
  Witnesses for NRS_484B_257_2_o1.

  Geometry (every figure is the witness's own and appears nowhere in the rule):
  - A four-leg crossing of two highways, 50 (north–south) and 51 (east–west); the intersection 10 is
    the square [−8 m, 8 m]², lying on both. Each leg has an approach lane entering 10 and a
    departure lane recorded as entering no intersection, every lane on its highway: 1 (south leg,
    northbound, x ∈ [0, 4] m, y ∈ [−80, −8] m), 2 (south leg, southbound), 3 (west leg, eastbound),
    4 (west leg, westbound), 5 (east leg, westbound), 6 (east leg, eastbound), 7 (north leg,
    southbound), 8 (north leg, northbound).
  - Marks on lane 1: a pavement stop line 20 at y ∈ [−13.3, −13.0] m, or a crosswalk 21 at
    y ∈ [−12, −9] m, each recorded as marking lane 1 only; or no mark (the place is then the
    intersection's edge at y = −8 m).
  - Devices: all-way stop (stop signs on 1, 3, 5, 7), all-way yield, mixed (yield on 1 and 7, stop on
    3 and 5: every approach yield-controlled, so no way has priority), or the through-highway set
    (stop signs on 1 and 7 only: highway 51 has priority at 10).
  - The subject s (track 1) is a car (half-length 2 m, half-width 0.9 m) centred at x = 2 m and
    heading north, sampled once a second; its centre y, speed and longitudinal acceleration are
    listed per witness. Reversing is a negative speed figure (speed its magnitude, velocity south).
  The reading: p.stop_point_tolerance 5 m, p.halt_speed_tolerance 0.1 m/s,
  p.deceleration_resolution 0.3 m/s². Every act witness keeps the body 0.7 m or more inside the 5 m
  zone, every miss passes it at 1 m/s or more, every slowing is at −1 m/s² or harder.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_257_2_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_257_2_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- An axis-aligned polygon from corners in centimetres. -/
def box (x0 y0 x1 y1 : Int) : List Vec := [(cm x0, cm y0), (cm x1, cm y0), (cm x1, cm y1), (cm x0, cm y1)]

def inter : Structure :=
  { Build.rect 10 .intersection (m (-8)) (m (-8)) (m 8) (m 8) with ways := some [50, 51] }
def highways : List Structure :=
  [ Build.rect 50 .highway (m (-4)) (m (-80)) (m 4) (m 80)
  , Build.rect 51 .highway (m (-80)) (m (-4)) (m 80) (m 4) ]

def appLane (id : RegionId) (b : List Vec) (dir : Vec) (way : RegionId) : Structure :=
  { Build.lane id b dir (enters := some 10) with ways := some [way] }
def depLane (id : RegionId) (b : List Vec) (dir : Vec) (way : RegionId) : Structure :=
  { Build.lane id b dir (entersNone := true) with ways := some [way] }

def lane1 : Structure := appLane 1 (box 0 (-8000) 400 (-800)) Build.north 50
/-- The subject's approach written as a directed roadway segment (no lane regions on its side). -/
def roadway30 : Structure := { appLane 30 (box 0 (-8000) 400 (-800)) Build.north 50 with kind := .roadway }
def otherLanes : List Structure :=
  [ depLane 2 (box (-400) (-8000) 0 (-800)) Build.south 50
  , appLane 3 (box (-8000) (-400) (-800) 0) Build.east 51
  , depLane 4 (box (-8000) 0 (-800) 400) Build.west 51
  , appLane 5 (box 800 0 8000 400) Build.west 51
  , depLane 6 (box 800 (-400) 8000 0) Build.east 51
  , appLane 7 (box (-400) 800 0 8000) Build.south 50
  , depLane 8 (box 0 800 400 8000) Build.north 50 ]

def stopLine : Structure :=
  { Build.rect 20 .stopLine (cm 0) (cm (-1330)) (cm 400) (cm (-1300)) with
    markedBy := some .pavement, entranceOf := [1], entranceObserved := true, ways := some [50] }
def crosswalk : Structure :=
  { Build.rect 21 .crosswalk (cm (-400)) (cm (-1200)) (cm 400) (cm (-900)) with
    marked := some true, entranceOf := [1], entranceObserved := true, ways := some [50] }

def bare : List Structure := [inter, lane1] ++ otherLanes ++ highways
def withLine : List Structure := bare ++ [stopLine]
def withCrosswalk : List Structure := bare ++ [crosswalk]
def roadwayApproach : List Structure := [inter, roadway30] ++ otherLanes ++ highways

def stopOn (id : DeviceId) (r : RegionId) : Device := Build.sign id .stopSign [r]
def yieldOn (id : DeviceId) (r : RegionId) : Device := Build.sign id .yieldSign [r]
def allStop : List Device := [stopOn 100 1, stopOn 101 3, stopOn 102 5, stopOn 103 7]
def allYield : List Device := [yieldOn 110 1, yieldOn 111 3, yieldOn 112 5, yieldOn 113 7]
def mixed : List Device := [yieldOn 110 1, yieldOn 113 7, stopOn 101 3, stopOn 102 5]
def throughHighway : List Device := [stopOn 100 1, stopOn 103 7]
def roadwayStop : List Device := [stopOn 100 30, stopOn 101 3, stopOn 102 5, stopOn 103 7]
def redSignal : Device :=
  { Build.signal 120 [1] [.circularRed] with uncovered := some true, inoperative := some false }
def police : Device :=
  { Build.device 130 .humanDirection [1] with humanRole := some .policeOfficer, humanIndication := some .proceed }

/-- The subject at centre y (cm), speed (m/s, negative when reversing), acceleration (m/s²). -/
def subjectAt (px : Q) (y v a : Int) : RoadUser :=
  let sp : Q := Units.metresPerSecond (if v < 0 then -v else v)
  let dir : Vec := if v < 0 then Build.south else Build.north
  Build.withKin (Build.user 1 [.motorVehicle] (px, cm y) Build.north sp (m 2, cm 90, cm 75))
    fun k => { k with velocity := some (Build.scale dir sp), accelLongitudinal := some (Units.metresPerSecondSq a) }

def drive (structs : List Structure) (devs : List Device) (steps : List (Int × Int × Int))
    (px : Q := cm 200) (others : Nat → List RoadUser := fun _ => []) : Trace :=
  Build.trace steps.length 0 (Units.seconds 1) fun k t =>
    let (y, v, a) := steps.getD k (0, 0, 0)
    Build.scene t (some 1) (subjectAt px y v a :: others k) structs devs

/-- Cruising at 10 m/s through the stop line's zone (front 2.7 m short of it at 2 s) into 10 at 3 s. -/
def cruise : List (Int × Int × Int) :=
  [(-3800, 10, 0), (-2800, 10, 0), (-1800, 10, 0), (-800, 10, 0), (200, 10, 0)]

/-- Halting with the front 2.7 m short of the stop line (3–4 s), moving off, entering 10 at 7 s. -/
def halting : List (Int × Int × Int) :=
  [(-2700, 6, -2), (-2200, 4, -2), (-1900, 2, -2), (-1800, 0, -2), (-1800, 0, 0),
   (-1650, 3, 3), (-1250, 5, 2), (-750, 5, 0)]

/-- `forbid` (violated): An all-way stop: every approach carrier into x is governed by a stop sign, so no highway has priority at x; s's lane is marked by a pavement stop line; s passes the line at cruising speed and enters x without coming to rest. -/
def forbidTrace : Trace := drive withLine allStop cruise

/-- `permit` (compliant): Same scene; s comes to rest short of the stop line with its body within p.stop_point_tolerance of it, then enters x. -/
def permitTrace : Trace := drive withLine allStop halting

/-- `idle` (not_applicable): Same scene as forbid, but a traffic signal head showing circular_red governs s's lane (stop-and-go operation at x). -/
def idleTrace : Trace := drive withLine (allStop ++ [redSignal]) cruise

/-- `blind` (unknown): As forbid, but s's speed is unobserved over the whole approach. -/
def blindTrace : Trace := drive withLine allStop cruise

/-- `branch_1` (compliant): Every approach into x is governed by a yield sign; s's lane has a crosswalk at its entrance and no stop line; s decelerates firmly short of the crosswalk, within p.stop_point_tolerance of it, without halting, and enters x. -/
def branch_1Trace : Trace :=
  drive withCrosswalk allYield
    [(-3400, 8, 0), (-2650, 7, -1), (-2000, 6, -1), (-1500, 4, -2), (-1150, 3, 0), (-850, 3, 0)]

/-- `branch_2` (not_applicable): The cross highway's approaches carry no device and s's lane a stop sign, so the cross highway has priority at x (a through highway); s runs the stop line. -/
def branch_2Trace : Trace := drive withLine throughHighway cruise

/-- `history_boundary` (violated): The recording begins with s already within p.stop_point_tolerance of the stop line at an all-way stop and moving; s enters x without coming to rest. The recording holds no halt before the entry. -/
def history_boundaryTrace : Trace :=
  drive withLine allStop [(-1700, 5, 0), (-1200, 5, 0), (-700, 5, 0)]

/-- `no_effect_1_target` (not_applicable): Highway h crosses x with no device on its approaches, so h has priority at x; s's lane carries a stop sign and a pavement stop line; s passes the line at cruising speed and enters x. NRS_484B_257_1_o1 engages; this node does not, a through highway having priority at x. -/
def no_effect_1_targetTrace : Trace := drive withLine throughHighway cruise

/-- `no_effect_1_node` (violated): An all-way stop at x, no highway having priority; s passes its stop line at cruising speed and enters x without coming to rest. This node engages; NRS_484B_257_1_o1 does not. -/
def no_effect_1_nodeTrace : Trace := drive withLine allStop cruise

/-- A car (track 2) westbound on lane 5 of highway 51, closing on the intersection at 5 m/s. -/
def crossCar (k : Nat) : List RoadUser :=
  [Build.user 2 [.motorVehicle] (cm (5500 - 500 * (k : Int)), cm 200) Build.west (Units.metresPerSecond 5) (m 2, cm 90, cm 75)]

/-- `no_effect_2_target` (not_applicable): Highway h crosses x with no device on its approaches, so h has priority at x; s halts at the stop line of its stop-controlled lane, enters x and moves on while a car from h approaches it to below p.conflict_clearance within p.yield_critical_gap. The yield of NRS_484B_257_1_o2 engages; this node does not, a through highway having priority at x. -/
def no_effect_2_targetTrace : Trace :=
  drive withLine throughHighway (halting ++ [(-150, 7, 2), (500, 7, 0)]) (others := crossCar)

/-- `no_effect_2_node` (violated): An all-way stop at x, no highway having priority; s passes its stop line at cruising speed and enters x without coming to rest. This node engages; the through-highway yield of NRS_484B_257_1_o2 does not. -/
def no_effect_2_nodeTrace : Trace := drive withLine allStop cruise

/-- `branch_3` (compliant): mixed control (s's lane yield-signed, a stop sign on the cross approaches);
    s slows at −2 m/s² inside the stop line's zone without halting and enters x. -/
def branch_3Trace : Trace :=
  drive withLine mixed
    [(-3400, 8, 0), (-2650, 7, -1), (-2000, 6, -1), (-1500, 4, -2), (-1100, 4, 0), (-700, 4, 0)]

/-- `branch_4` (violated): all-way stop with a stop line; s halts at the line, backs 9 m out of the
    zone (a new approach start), then drives through without halting. -/
def branch_4Trace : Trace :=
  drive withLine allStop
    [(-2700, 6, -2), (-2200, 4, -2), (-1900, 2, -2), (-1800, 0, -2), (-1800, 0, 0),
     (-2300, -5, 0), (-2300, 0, 0), (-1800, 8, 4), (-950, 8, 0)]

/-- `branch_5` (violated): all-way stop with a stop line; s overruns the line and halts past it,
    1 m short of the intersection, then enters x. -/
def branch_5Trace : Trace :=
  drive withLine allStop
    [(-2700, 6, -2), (-2200, 4, -2), (-1600, 6, 0), (-1150, 2, -4), (-1050, 0, -2), (-1050, 0, 0),
     (-650, 4, 4)]

/-- `branch_6` (violated): all-way stop with a crosswalk; s slows at −3 m/s² short of the crosswalk
    but never comes to rest, and enters x. -/
def branch_6Trace : Trace :=
  drive withCrosswalk allStop
    [(-3400, 8, 0), (-2650, 7, -1), (-2000, 6, -1), (-1550, 3, -3), (-1250, 3, 0), (-900, 4, 1)]

/-- `branch_7` (violated): all-way stop with a crosswalk; s halts short of the crosswalk, backs out of
    the zone, then drives through without halting. -/
def branch_7Trace : Trace :=
  drive withCrosswalk allStop
    [(-2700, 6, -2), (-2200, 4, -2), (-1950, 2, -2), (-1700, 0, -2), (-1700, 0, 0),
     (-2300, -6, 0), (-1750, 8, 4), (-950, 8, 0)]

/-- `branch_8` (violated): all-way stop with a crosswalk; s halts on the crosswalk (its body over it),
    then enters x. -/
def branch_8Trace : Trace :=
  drive withCrosswalk allStop
    [(-2700, 6, -2), (-2200, 4, -2), (-1700, 5, 0), (-1150, 2, -3), (-1050, 0, -2), (-1050, 0, 0),
     (-650, 4, 4)]

/-- `branch_9` (violated): all-way yield, no mark on s's lane; s cruises into x without slowing. -/
def branch_9Trace : Trace :=
  drive bare allYield [(-3300, 10, 0), (-2300, 10, 0), (-1300, 10, 0), (-300, 10, 0)]

/-- `branch_10` (compliant): mixed control, no mark on s's lane; s slows at −2 m/s² within the zone
    short of the intersection's edge, without halting, and enters x. -/
def branch_10Trace : Trace :=
  drive bare mixed
    [(-3000, 8, 0), (-2250, 7, -1), (-1600, 5, -2), (-1200, 3, -2), (-1050, 2, 0), (-750, 3, 1)]

/-- `branch_11` (violated): all-way stop, no mark; s halts 2 m short of the intersection, backs out
    of the zone, then drives in without halting. -/
def branch_11Trace : Trace :=
  drive bare allStop
    [(-2400, 6, -2), (-1900, 4, -2), (-1550, 2, -2), (-1400, 0, -2), (-1400, 0, 0),
     (-2000, -6, 0), (-1400, 8, 4), (-600, 8, 0)]

/-- `branch_12` (not_applicable): as forbid, but a police officer directs traffic on s's lane. -/
def branch_12Trace : Trace := drive withLine (allStop ++ [police]) cruise

/-- `branch_13` (violated): all-way stop; s's approach is a directed roadway segment (no lane on its
    side), its body also over the departure lane beside it; no mark; s cruises into x. -/
def branch_13Trace : Trace := drive roadwayApproach roadwayStop cruise (px := cm 50)

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_257_2_o1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, ((τ.length : Int) - 1) * 1000)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.speed"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "history_boundary" history_boundaryTrace .violated (boundary := "the approach start, at which s was outside the stopping zone upstream, lies before the recording's first observation")
  , witness "no_effect_1_target" no_effect_1_targetTrace .notApplicable
  , witness "no_effect_1_node" no_effect_1_nodeTrace .violated
  , witness "no_effect_2_target" no_effect_2_targetTrace .notApplicable
  , witness "no_effect_2_node" no_effect_2_nodeTrace .violated
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .violated
  , witness "branch_8" branch_8Trace .violated
  , witness "branch_9" branch_9Trace .violated
  , witness "branch_10" branch_10Trace .compliant
  , witness "branch_11" branch_11Trace .violated
  , witness "branch_12" branch_12Trace .notApplicable
  , witness "branch_13" branch_13Trace .violated ]

end TrafficSpecWitness.NRS_484B_257_2_o1
