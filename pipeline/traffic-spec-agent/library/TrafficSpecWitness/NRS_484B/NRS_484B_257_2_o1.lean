/-
  Witnesses for NRS_484B_257_2_o1.

  Geometry (world frame, +x east, +y north; every figure here is the witness's own):
  - intersection x (region 10): x ∈ [-10, 10] m, y ∈ [0, 20] m.
  - lane c (11): the south approach, x ∈ [0, 4] m, y ∈ [-100, 0] m, northbound, enters x.
  - lane e (12): the east approach, x ∈ [10, 100] m, y ∈ [12, 16] m, westbound, enters x.
  - lane w (13): the west approach, x ∈ [-100, -10] m, y ∈ [4, 8] m, eastbound, enters x.
  - stop line (20) on c: y ∈ [-10.30, -10.00] m, pavement, recorded as marking c (10 m short of
    x, so a halt at it is far from c's entrance end).
  - crosswalk (21) on c (branch_3 only): y ∈ [-9, -6] m, recorded as marking c.
  - one-way roadway segment (15) (branch_5 only): x ∈ [0, 8] m, y ∈ [-100, 0] m, northbound,
    recorded as entering x; no lane is written on it.
  - highways (no_effect_* only): H (30) the east-west way carrying e and w, H2 (31) the
    north-south way carrying c.
  - s (track 1): a motor vehicle, half-extents 2 m × 1 m, heading north, centre x = 2 m (4 m on
    the roadway segment); its centre y (cm), speed (mm/s, negative backing) and longitudinal
    acceleration (mm/s²) are listed per frame; frames are 0.5 s apart.
  - o (track 2, no_effect_* only): a motor vehicle eastbound on w at 10 m/s, centre y = 6 m.
  Reading used for the margins: stop-point tolerance 5 m, halt tolerance 0.1 m/s, deceleration
  resolution 0.3 m/s².
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_257_2_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_257_2_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def xId : RegionId := 10
def cId : RegionId := 11
def eId : RegionId := 12
def wId : RegionId := 13
def rId : RegionId := 15
def lineId : RegionId := 20
def crossId : RegionId := 21
def hId : RegionId := 30
def h2Id : RegionId := 31

def box (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

def xI : Structure := Build.rect xId .intersection (m (-10)) (m 0) (m 10) (m 20)
def laneC : Structure := Build.lane cId (box (m 0) (m (-100)) (m 4) (m 0)) Build.north (enters := some xId)
def laneE : Structure := Build.lane eId (box (m 10) (m 12) (m 100) (m 16)) Build.west (enters := some xId)
def laneW : Structure := Build.lane wId (box (m (-100)) (m 4) (m (-10)) (m 8)) Build.east (enters := some xId)

def lineC (observed : Bool := true) : Structure :=
  { Build.rect lineId .stopLine (m 0) (cm (-1030)) (m 4) (m (-10)) with
      entranceOf := if observed then [cId] else []
      entranceObserved := observed
      markedBy := some .pavement }

def crossC : Structure :=
  { Build.rect crossId .crosswalk (m 0) (m (-9)) (m 4) (m (-6)) with
      entranceOf := [cId]
      entranceObserved := true
      marked := some true }

def roadR : Structure :=
  { Build.rect rId .oneWayRoadway (m 0) (m (-100)) (m 8) (m 0) with
      lane := some { direction := some Build.north, entersIntersection := some xId } }

def hwH : Structure := Build.rect hId .highway (m (-100)) (m 0) (m 100) (m 20)
def hwH2 : Structure := Build.rect h2Id .highway (m (-10)) (m (-100)) (m 10) (m 100)

/-- The structures of the four-way junction. -/
def junction : List Structure := [xI, laneC, laneE, laneW]

/-- The junction on two highways: c on H2, e and w on H. -/
def junctionOnWays : List Structure :=
  [ { xI with ways := some [hId, h2Id] }
  , { laneC with ways := some [h2Id] }
  , { laneE with ways := some [hId] }
  , { laneW with ways := some [hId] }
  , hwH, hwH2, lineC ]

def stopOn (id : DeviceId) (r : RegionId) : Device := Build.sign id .stopSign [r]
def yieldOn (id : DeviceId) (r : RegionId) : Device := Build.sign id .yieldSign [r]

def police (gov : List RegionId) : Device :=
  { Build.device 50 .humanDirection gov with
      humanRole := some .policeOfficer
      humanIndication := some .proceed }

def signalGreen : Device :=
  { Build.signal 60 [cId] [.circularGreen] with
      uncovered := some true
      inoperative := some false }

/-- All-way stop: a stop sign on every approach lane. -/
def allWayStop : List Device := [stopOn 40 cId, stopOn 41 eId, stopOn 42 wId]

/-- s at a frame: centre y (cm), speed (mm/s, negative when backing), acceleration (mm/s²). -/
def subjAt (f : Int × Int × Int) (x : Int := 200) : RoadUser :=
  let (y, v, a) := f
  Build.withKin
    (Build.user 1 [.motorVehicle] (cm x, cm y) Build.north
      (Units.micrometresPerSecond ((Int.ofNat v.natAbs) * 1000)) (m 2, m 1, m 1))
    fun k => { k with
      velocity := some (Q.zero, Units.micrometresPerSecond (v * 1000))
      accelLongitudinal := some (Units.micrometresPerSecondSq (a * 1000)) }

/-- o eastbound on w at 10 m/s, centre x (cm). -/
def otherAt (x : Int) : RoadUser :=
  Build.user 2 [.motorVehicle] (cm x, m 6) Build.east (Units.metresPerSecond 10) (m 2, m 1, m 1)

def dt : Q := Units.milliseconds 500

def run (frames : List (Int × Int × Int)) (structs : List Structure) (devs : List Device)
    (others : Nat → List RoadUser := fun _ => []) (x : Int := 200) : Trace :=
  Build.trace frames.length 0 dt fun k t =>
    Build.scene t (some 1) (subjAt (frames.getD k (0, 0, 0)) x :: others k) structs devs

def span (frames : List (Int × Int × Int)) : Timestamp × Timestamp :=
  (0, 500 * (Int.ofNat frames.length - 1))

/-- s at 6 m/s throughout, never at rest; enters x at the last frame (centre y 0). -/
def noStopFrames : List (Int × Int × Int) :=
  [ (-3000, 6000, 0), (-2700, 6000, 0), (-2400, 6000, 0), (-2100, 6000, 0), (-1800, 6000, 0)
  , (-1500, 6000, 0), (-1200, 6000, 0), (-900, 6000, 0), (-600, 6000, 0), (-300, 6000, 0)
  , (0, 6000, 0) ]

/-- s halts with its front 0.2 m short of the stop line (frames 5–6), then enters x. -/
def haltAtLineFrames : List (Int × Int × Int) :=
  [ (-3000, 6000, 0), (-2700, 6000, 0), (-2400, 6000, 0), (-2000, 4000, -2000), (-1600, 3000, -2000)
  , (-1250, 0, 0), (-1250, 0, 0), (-1100, 3000, 2000), (-700, 5000, 2000), (-300, 6000, 0)
  , (0, 6000, 0) ]

/-- `forbid` (violated): All-way stop: a stop sign governs every lane entering x; s on lane c with a pavement stop line recorded as marking c; s passes the line at 6 m/s and enters x without being at rest within p.stop_point_tolerance of the line. -/
def forbidTrace : Trace := run noStopFrames (junction ++ [lineC]) allWayStop

/-- `permit` (compliant): Same; s comes to rest on c within p.stop_point_tolerance short of the stop line, then enters x. -/
def permitTrace : Trace := run haltAtLineFrames (junction ++ [lineC]) allWayStop

/-- `idle` (not_applicable): A stop sign governs only the minor approach; s enters x along the major road, whose lane no sign governs. -/
def idleTrace : Trace := run noStopFrames junction [stopOn 41 eId]

/-- `blind` (unknown): As permit, no crosswalk, but the stop line's entrances are unobserved: s halted at the line, far from c's entrance end, and whether the line is the governing place is unknown. -/
def blindTrace : Trace := run haltAtLineFrames (junction ++ [lineC false]) allWayStop

/-- s at 8 m/s, decelerating at 2 m/s² from frame 5; at frame 6 its front is 4.5 m short of x. -/
def yieldSlowFrames : List (Int × Int × Int) :=
  [ (-3000, 8000, 0), (-2600, 8000, 0), (-2200, 8000, 0), (-1800, 8000, 0), (-1400, 8000, 0)
  , (-1000, 7000, -2000), (-650, 6000, -2000), (-400, 5000, -2000), (-150, 4000, -2000) ]

/-- `branch_1` (compliant): A yield sign governs c; no stop line and no crosswalk mark c; s decelerates at more than p.deceleration_resolution within p.stop_point_tolerance short of x's edge, then enters x. -/
def branch_1Trace : Trace := run yieldSlowFrames junction [yieldOn 43 cId]

/-- `branch_2` (not_applicable): As forbid, but a police officer's direction (dev.human_direction role police_officer) governs c at the entry: traffic is being controlled by a police officer. -/
def branch_2Trace : Trace := run noStopFrames (junction ++ [lineC]) (allWayStop ++ [police [cId]])

/-- `history_boundary` (violated): The recording begins with s on c already within p.stop_point_tolerance of the stop line moving at 4 m/s; s never comes to rest and enters x. -/
def historyFrames : List (Int × Int × Int) :=
  [ (-1500, 4000, 0), (-1300, 4000, 0), (-1100, 4000, 0), (-900, 4000, 0), (-700, 4000, 0)
  , (-500, 4000, 0), (-300, 4000, 0), (-100, 4000, 0) ]

def history_boundaryTrace : Trace := run historyFrames (junction ++ [lineC]) allWayStop

/-- s halts at the line, enters x slowly and holds at rest in x while o passes. -/
def compliedFrames : List (Int × Int × Int) :=
  [ (-3000, 6000, 0), (-2700, 6000, 0), (-2400, 6000, 0), (-2000, 4000, -2000), (-1600, 3000, -2000)
  , (-1250, 0, 0), (-1250, 0, 0), (-1100, 3000, 2000), (-700, 4000, 0), (-350, 2000, -2000)
  , (-150, 500, -2000), (-100, 0, 0), (-100, 0, 0), (-100, 0, 0), (-100, 0, 0), (-100, 0, 0) ]

/-- `no_effect_1_complied` (compliant): x where highway H is the priority way; a stop sign governs s's lane c (on H2) with a pavement stop line marking c. s comes to rest within p.stop_point_tolerance short of the line, enters x, and holds at rest in x while a vehicle on H within speed times p.yield_critical_gap of x passes: NRS_484B_257_1_o2 applies and is complied with; this node is complied with. -/
def no_effect_1_compliedTrace : Trace :=
  run compliedFrames junctionOnWays [stopOn 40 cId]
    (others := fun k => [otherAt (-2000 + 500 * ((Int.ofNat k) - 11))])

/-- s halts at the line, then crosses x at 6 m/s. -/
def brokenFrames : List (Int × Int × Int) :=
  [ (-3000, 6000, 0), (-2700, 6000, 0), (-2400, 6000, 0), (-2000, 4000, -2000), (-1600, 3000, -2000)
  , (-1250, 0, 0), (-1250, 0, 0), (-1100, 3000, 2000), (-700, 5000, 2000), (-350, 6000, 0)
  , (-50, 6000, 0), (250, 6000, 0) ]

/-- `no_effect_1_broken` (compliant): Same, but after its halt at the line s crosses x at steady speed while the vehicle on H approaches it within p.conflict_horizon to below p.conflict_clearance: NRS_484B_257_1_o2 is violated; this node's stop before entry was made, so it is complied with. -/
def no_effect_1_brokenTrace : Trace :=
  run brokenFrames junctionOnWays [stopOn 40 cId]
    (others := fun k => [otherAt (-900 + 500 * ((Int.ofNat k) - 10))])

/-- s halts with its front 0.5 m short of the crosswalk (9.5 m from x), then enters x. -/
def haltAtCrosswalkFrames : List (Int × Int × Int) :=
  [ (-3000, 6000, 0), (-2700, 6000, 0), (-2400, 6000, 0), (-2000, 4000, -2000), (-1550, 3000, -2000)
  , (-1150, 0, 0), (-1150, 0, 0), (-900, 3000, 2000), (-600, 5000, 2000), (-300, 6000, 0)
  , (0, 6000, 0) ]

/-- `branch_3` (compliant): a stop sign governs c; no stop line, a crosswalk recorded as marking c 6 m short of x; s comes to rest within the tolerance short of the crosswalk, its footprint off it, then enters x. -/
def branch_3Trace : Trace := run haltAtCrosswalkFrames (junction ++ [crossC]) allWayStop

/-- s halts at the line, backs 5.5 m clear of the line's stopping zone, then drives into x
    without stopping again. -/
def backUpFrames : List (Int × Int × Int) :=
  [ (-3000, 6000, 0), (-2700, 6000, 0), (-2400, 6000, 0), (-2000, 4000, -2000), (-1600, 3000, -2000)
  , (-1250, 0, 0), (-1250, 0, 0), (-1500, -2000, 0), (-1800, 0, 0), (-1600, 3000, 2000)
  , (-1200, 5000, 2000), (-800, 6000, 0), (-450, 6000, 0), (-100, 6000, 0) ]

/-- `branch_4` (violated): as permit, but after its halt at the line s backs out of the stopping zone upstream (a new approach start), then enters x without halting again: the earlier halt is beyond the search. -/
def branch_4Trace : Trace := run backUpFrames (junction ++ [lineC]) allWayStop

/-- A lane drop (16) on the right half of the roadway segment, ending 1 m short of x, that the
    source records as entering no intersection. -/
def laneDrop : Structure :=
  Build.lane 16 (box (m 4) (m (-100)) (m 8) (m (-1))) Build.north (entersNone := true)

/-- `branch_5` (violated): s approaches on a one-way roadway segment recorded as entering x, a stop sign governs it, no mark; the only lane s occupies is a lane drop recorded as entering no intersection, so the segment is its approach carrier; s enters x at 6 m/s without stopping. -/
def branch_5Trace : Trace :=
  run noStopFrames [xI, roadR, laneDrop, laneE, laneW] [stopOn 44 rId] (x := 400)

/-- A second northbound lane (14) west of c, x ∈ [-4, 0] m, with its own stop line (22) 20 m
    short of x; s's centre on the lane line x = 0 straddles c and it. -/
def laneC2 (enters : RegionId := xId) : Structure :=
  Build.lane 14 (box (m (-4)) (m (-100)) (m 0) (m 0)) Build.north (enters := some enters)

def lineC2 : Structure :=
  { Build.rect 22 .stopLine (m (-4)) (cm (-2030)) (m 0) (m (-20)) with
      entranceOf := [14]
      entranceObserved := true
      markedBy := some .pavement }

/-- `branch_10` (compliant): s straddles c and a second stop-governed lane c2 entering x; it halts at c's line (past c2's line) and enters x; a police officer's direction governs c2 only, so the duty is owed through c alone. -/
def branch_10Trace : Trace :=
  run haltAtLineFrames (junction ++ [laneC2, lineC, lineC2])
    (allWayStop ++ [stopOn 45 14, police [14]]) (x := 0)

/-- x split into two intersection regions: x1 (10) east of x = 0, x2 (17) west of it. -/
def xEast : Structure := Build.rect xId .intersection (m 0) (m 0) (m 10) (m 20)
def xWest : Structure := Build.rect 17 .intersection (m (-10)) (m 0) (m 0) (m 20)

/-- `branch_11` (compliant): as branch_10, but c2 enters a second intersection x2 that s enters at the same observation, and the police officer's direction governs x2 (not c2): the duty is owed through c into x1 alone. -/
def branch_11Trace : Trace :=
  run haltAtLineFrames [xEast, xWest, laneC, laneC2 17, laneE, laneW, lineC, lineC2]
    (allWayStop ++ [stopOn 45 14, police [17]]) (x := 0)

/-- s halts short of the crosswalk, backs out of its stopping zone, then enters x without
    halting again. -/
def backUpCrosswalkFrames : List (Int × Int × Int) :=
  [ (-3000, 6000, 0), (-2700, 6000, 0), (-2400, 6000, 0), (-2000, 4000, -2000), (-1550, 3000, -2000)
  , (-1150, 0, 0), (-1150, 0, 0), (-1400, -2000, 0), (-1700, 0, 0), (-1500, 3000, 2000)
  , (-1100, 5000, 2000), (-700, 6000, 0), (-350, 6000, 0), (-50, 6000, 0) ]

/-- `branch_12` (violated): as branch_3, but after its halt short of the crosswalk s backs out of the stopping zone upstream (a new approach start), then enters x without halting again. -/
def branch_12Trace : Trace := run backUpCrosswalkFrames (junction ++ [crossC]) allWayStop

/-- `branch_6` (not_applicable): as forbid, but a traffic-control signal head governing c shows circular green: traffic is being controlled by a traffic-control signal. -/
def branch_6Trace : Trace := run noStopFrames (junction ++ [lineC]) (allWayStop ++ [signalGreen])

/-- `branch_7` (not_applicable): as forbid, but a police officer's direction governs the intersection x (not c). -/
def branch_7Trace : Trace := run noStopFrames (junction ++ [lineC]) (allWayStop ++ [police [xId]])

/-- s at rest (no deceleration) with its front 4 m short of x, then enters x. -/
def yieldRestFrames : List (Int × Int × Int) :=
  [ (-3000, 6000, 0), (-2700, 6000, 0), (-2400, 6000, 0), (-2000, 4000, -2000), (-1500, 3000, -2000)
  , (-1000, 2000, -2000), (-600, 0, 0), (-600, 0, 0), (-300, 3000, 0), (0, 4000, 0) ]

/-- `branch_8` (compliant): a yield sign governs c, no mark; s comes to rest within the tolerance short of x's edge, then enters x. -/
def branch_8Trace : Trace := run yieldRestFrames junction [yieldOn 43 cId]

/-- s halts at the line, enters x, backs out onto c past the line, halts there, re-enters. -/
def reEntryFrames : List (Int × Int × Int) :=
  [ (-3000, 6000, 0), (-2700, 6000, 0), (-2400, 6000, 0), (-2000, 4000, -2000), (-1600, 3000, -2000)
  , (-1250, 0, 0), (-1250, 0, 0), (-900, 3000, 2000), (-500, 5000, 0), (-100, 4000, 0)
  , (-400, -2000, 0), (-400, 0, 0), (-100, 3000, 0) ]

/-- `branch_9` (violated): as permit, but after entering x s backs out onto c (past the line) and re-enters: the search for the second entry ends at the first entry, and the halt at the line lies before it. -/
def branch_9Trace : Trace := run reEntryFrames (junction ++ [lineC]) allWayStop

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (window : Option (Timestamp × Timestamp) := none) : Scenario :=
  { name := name
    rule := "NRS_484B_257_2_o1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := window
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated (window := some (span noStopFrames))
  , witness "permit" permitTrace .compliant (window := some (span haltAtLineFrames))
  , witness "idle" idleTrace .notApplicable (window := some (span noStopFrames))
  , witness "blind" blindTrace (.unknown []) ["st.entrance_of"] (window := some (span haltAtLineFrames))
  , witness "branch_1" branch_1Trace .compliant (window := some (span yieldSlowFrames))
  , witness "branch_2" branch_2Trace .notApplicable (window := some (span noStopFrames))
  , witness "history_boundary" history_boundaryTrace .violated (boundary := "s's approach on c before it came within the stopping zone of the stop line.") (window := some (span historyFrames))
  , witness "no_effect_1_complied" no_effect_1_compliedTrace .compliant (window := some (span compliedFrames))
  , witness "no_effect_1_broken" no_effect_1_brokenTrace .compliant (window := some (span brokenFrames))
  , witness "branch_3" branch_3Trace .compliant (window := some (span haltAtCrosswalkFrames))
  , witness "branch_4" branch_4Trace .violated (window := some (span backUpFrames))
  , witness "branch_5" branch_5Trace .violated (window := some (span noStopFrames))
  , witness "branch_6" branch_6Trace .notApplicable (window := some (span noStopFrames))
  , witness "branch_7" branch_7Trace .notApplicable (window := some (span noStopFrames))
  , witness "branch_8" branch_8Trace .compliant (window := some (span yieldRestFrames))
  , witness "branch_9" branch_9Trace .violated (window := some (span reEntryFrames))
  , witness "branch_10" branch_10Trace .compliant (window := some (span haltAtLineFrames))
  , witness "branch_11" branch_11Trace .compliant (window := some (span haltAtLineFrames))
  , witness "branch_12" branch_12Trace .violated (window := some (span backUpCrosswalkFrames)) ]

end TrafficSpecWitness.NRS_484B_257_2_o1
