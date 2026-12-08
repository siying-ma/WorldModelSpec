/-
  Witnesses for NRS_484B_257_1_o1.

  Geometry (the witness's own figures; none appears in the rule). World frame +x east, +y north.
  - Lane c1 (region 1): x ∈ [-100, 0], y ∈ [0, 4], direction east, enters intersection 10.
  - Lane c2 (region 2): x ∈ [-100, 0], y ∈ [4, 8], direction east, enters intersection 10.
  - Lane c3 (region 3): x ∈ [8, 12], y ∈ [20, 60], direction south, enters intersection 10 (cross lane).
  - Intersection i (region 10): x ∈ [0, 20], y ∈ [-8, 20].
  - Layout 1: stop line 11 (pavement) x ∈ [-2, -1.5] across c1, marking c1 (list observed).
  - Layout 2: crosswalk 13 x ∈ [-4, -1] across c1 and c2, marking both; a stop line 11 marked by a
    sign (not on the pavement) at x ∈ [-30, -29.5] marking c1; a pavement stop line 12 at
    x ∈ [-12, -11.5] across c2, marking c2 only.
  - Layout 3: no pavement line and no crosswalk marking c1 (lines 11 and 12 as in layout 2, and a
    crosswalk 14 across c3's approach marking c3 only); highway 20 carries c1, c2 and i, highway 21
    (the through highway) carries i and c3.
  - Branches 20-22 and 25 use layout 1 with line 12 added; in branch 25 c2 enters no intersection.
  - The subject x (track 1): a motor vehicle, half-extents 2 m × 1 m, heading east along y = 2
    (inside c1 only) or y = 4 (straddling c1 and c2). Observations every second; each step is
    (centre x, speed, longitudinal acceleration).
  - Mode 1 place: rest with centre at -5 (front at -3: 1 m short of the line). Approach start: centre
    at -8 or farther back (front 4 m or more from the line). Entry: centre at 1 (front in i).
  - Mode 2 place: rest with centre at -7 (front 1 m short of the crosswalk); at -5.5 the body overlaps
    the crosswalk. Approach start: centre at -11 or farther back.
  - Mode 3 place: rest with centre at -3 (front 1 m short of i); sight along highway 21 of 150 m
    (keeps p.stop_view_sight_distance) or 50 m (breaks it). Approach start: centre at -8 or farther.
  - Reading values used: p.speed_resolution 0.1 m/s (rest at 0, moving at 2 m/s or more),
    p.stop_point_tolerance 3 m (1 m at rest, 4 m or more at the start), p.decel_resolution 0.3 m/s²
    (slowing at -2, steady at 0), p.stop_view_sight_distance 100 m.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_257_1_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_257_1_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: x ↦ 1

/-- One observation of the subject: centre x, speed, longitudinal acceleration. -/
abbrev Step := Q × Q × Q

def st (x sp a : Int) : Step := (m x, Units.metresPerSecond sp, Units.metresPerSecondSq a)

/-! Structures. -/

def lane1 : Structure :=
  Build.lane 1 [(m (-100), m 0), (m 0, m 0), (m 0, m 4), (m (-100), m 4)] Build.east (enters := some 10)
def lane2 (enters : Bool := true) : Structure :=
  if enters then
    Build.lane 2 [(m (-100), m 4), (m 0, m 4), (m 0, m 8), (m (-100), m 8)] Build.east (enters := some 10)
  else
    Build.lane 2 [(m (-100), m 4), (m 0, m 4), (m 0, m 8), (m (-100), m 8)] Build.east (entersNone := true)
def lane3 : Structure :=
  Build.lane 3 [(m 8, m 20), (m 12, m 20), (m 12, m 60), (m 8, m 60)] Build.south (enters := some 10)
def inter : Structure := Build.rect 10 .intersection (m 0) (m (-8)) (m 20) (m 20)

def stopLine (id : RegionId) (x0 y0 y1 : Q) (marks : List RegionId) (by_ : StopLineMarking) : Structure :=
  { Build.rect id .stopLine x0 y0 (Q.add x0 (cm 50)) y1 with
    markedBy := some by_, entranceOf := marks, entranceObserved := true }
def line1 : Structure := stopLine 11 (m (-2)) (m 0) (m 4) [1] .pavement
def line2far : Structure := stopLine 12 (m (-12)) (m 4) (m 8) [2] .pavement
def signLine : Structure := stopLine 11 (m (-30)) (m 0) (m 4) [1] .sign
def crosswalk : Structure :=
  { Build.rect 13 .crosswalk (m (-4)) (m 0) (m (-1)) (m 8) with
    entranceOf := [1, 2], entranceObserved := true }
def hwy1 : Structure := Build.rect 20 .highway (m (-100)) (m (-2)) (m 20) (m 10)
def hwy2 : Structure := Build.rect 21 .highway (m 0) (m (-50)) (m 20) (m 60)

def withWays (s : Structure) (ws : List RegionId) : Structure := { s with ways := some ws }

/-- Layout 1: a pavement-marked stop line marking c1. -/
def layout1 : List Structure := [lane1, lane2, lane3, inter, line1]
/-- A crosswalk across the cross lane c3's approach, marking c3 only. -/
def crosswalk3 : Structure :=
  { Build.rect 14 .crosswalk (m 8) (m 20) (m 12) (m 23) with
    entranceOf := [3], entranceObserved := true }

/-- Layout 2: a crosswalk marking c1 and c2; no pavement line marks c1 (c1's line is marked by a
    sign; the pavement line farther upstream marks c2 only). -/
def layout2 : List Structure := [lane1, lane2, lane3, inter, signLine, line2far, crosswalk]
/-- Layout 3: no pavement line and no crosswalk marks c1 (the pavement line marks c2, the
    crosswalk c3); the highways. -/
def layout3 : List Structure :=
  [withWays lane1 [20], withWays (lane2) [20], withWays lane3 [21], withWays inter [20, 21], signLine,
   line2far, crosswalk3, hwy1, hwy2]

/-! Devices. -/

def stopOn (rs : List RegionId) : Device := Build.sign 30 .stopSign rs
def yieldOn (rs : List RegionId) : Device := Build.sign 31 .yieldSign rs
def human (role : HumanRole) (rs : List RegionId) : Device :=
  { Build.device 32 .humanDirection rs with humanRole := some role, humanIndication := some .proceed }
def signalOn (rs : List RegionId) (shows : List SignalIndication) (inop : Bool) : Device :=
  { Build.signal 33 rs shows with inoperative := some inop, uncovered := some true }

/-! Motions. -/

/-- Mode 1: no rest; at the line moving. -/
def drive1 : List Step := [st (-20) 6 0, st (-14) 6 0, st (-8) 6 0, st (-5) 6 0, st 1 6 0]
/-- Mode 1: rest 1 m short of the line, then entry. -/
def stop1 : List Step := [st (-20) 6 0, st (-14) 6 0, st (-8) 4 0, st (-5) 0 0, st (-5) 0 0, st 1 4 0]
/-- Mode 1: slowing short of the line, no rest. -/
def slow1 : List Step := [st (-20) 6 0, st (-14) 6 0, st (-8) 6 0, st (-5) 4 (-2), st 1 4 0]
/-- Mode 1: rest at the line, back out of the zone upstream (a new approach), drive in without rest. -/
def backup1 : List Step := [st (-20) 6 0, st (-14) 6 0, st (-5) 0 0, st (-12) 2 0, st (-5) 3 0, st 1 6 0]
/-- Mode 1: rest at the line, enter, back out of i into the zone moving, enter again without rest. -/
def reenter1 : List Step := [st (-20) 6 0, st (-14) 6 0, st (-5) 0 0, st 1 4 0, st (-5) 2 0, st 1 4 0]
/-- Mode 1: the recording begins inside the zone, moving. -/
def hist1 : List Step := [st (-6) 4 0, st (-3) 4 0, st 1 4 0]
/-- Mode 2: rest 1 m short of the crosswalk. -/
def stop2 : List Step := [st (-20) 6 0, st (-14) 6 0, st (-11) 4 0, st (-7) 0 0, st (-7) 0 0, st 1 4 0]
/-- Mode 2: rest with the body over the crosswalk. -/
def over2 : List Step :=
  [st (-20) 6 0, st (-14) 6 0, st (-10) 4 0, (cm (-550), m 0, m 0), (cm (-550), m 0, m 0), st 1 4 0]
/-- Mode 2: slowing short of the crosswalk. -/
def slow2 : List Step := [st (-20) 6 0, st (-14) 6 0, st (-11) 6 0, st (-7) 4 (-2), st 1 4 0]
/-- Mode 2: rest, back out upstream, drive in. -/
def backup2 : List Step := [st (-20) 6 0, st (-14) 6 0, st (-7) 0 0, st (-12) 2 0, st (-7) 3 0, st 1 6 0]
/-- Mode 3: rest 1 m short of i. -/
def stop3 : List Step := [st (-20) 6 0, st (-14) 6 0, st (-8) 4 0, st (-3) 0 0, st (-3) 0 0, st 1 4 0]
/-- Mode 3: slowing short of i. -/
def slow3 : List Step := [st (-20) 6 0, st (-14) 6 0, st (-8) 6 0, st (-3) 4 (-2), st 1 4 0]
/-- Mode 3: rest, back out upstream, drive in. -/
def backup3 : List Step := [st (-20) 6 0, st (-14) 6 0, st (-3) 0 0, st (-10) 2 0, st (-3) 3 0, st 1 6 0]

/-! The trace generator. -/

def subjectAt (y : Q) (sight : Option (List (RegionId × Q))) (s : Step) : RoadUser :=
  let (px, sp, a) := s
  let u := Build.withKin (Build.user 1 [.motorVehicle] (px, y) Build.east sp (m 2, m 1, m 1))
    (fun k => { k with accelLongitudinal := some a })
  { u with sightAlongWay := sight }

def world (structs : List Structure) (devs : List Device) (steps : List Step) (y : Q := m 2)
    (sight : Option (List (RegionId × Q)) := none) : Trace :=
  Build.trace steps.length 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [subjectAt y sight (steps.getD k (st 0 0 0))] structs devs

def sightOk : Option (List (RegionId × Q)) := some [(21, m 150)]
def sightShort : Option (List (RegionId × Q)) := some [(21, m 50)]

/-- `forbid` (violated): A stop sign governs x's lane c; a pavement-marked stop line marks c. x is observed upstream outside the zone, passes the line above p.speed_resolution and enters i without a rest. -/
def forbidTrace : Trace := world layout1 [stopOn [1]] drive1

/-- `permit` (compliant): Same; x comes to rest with its body within p.stop_point_tolerance of the line, short of it, then enters i. -/
def permitTrace : Trace := world layout1 [stopOn [1]] stop1

/-- `idle` (not_applicable): No stop or yield sign governs c; x enters i without stopping. (The only stop sign governs the cross lane c3.) -/
def idleTrace : Trace := world layout1 [stopOn [3]] drive1

/-- `blind` (unknown): As in forbid, but dev.governs is not observed for the stop sign and the signal head: whether a sign governs c and whether an exception holds are unknown; no rest is made. -/
def blindTrace : Trace := world layout1 [stopOn [1], signalOn [3] [.circularGreen] false] drive1

/-- `branch_1` (compliant): A yield sign governs c; x decelerates (kin.accel_longitudinal below the negative of p.decel_resolution) on its approach short of the line and enters without a rest. -/
def branch_1Trace : Trace := world layout1 [yieldOn [1]] slow1

/-- `branch_2` (violated): A yield sign governs c; x holds constant speed (no deceleration beyond the floor, no rest) from the approach start to its entry. -/
def branch_2Trace : Trace := world layout1 [yieldOn [1]] drive1

/-- `branch_3` (not_applicable): A police officer (dev.human_direction role police_officer) governs c at the entry, indication proceed; x passes the stop sign without stopping. -/
def branch_3Trace : Trace := world layout1 [stopOn [1], human .policeOfficer [1]] drive1

/-- `branch_4` (not_applicable): An operating signal head (circular_green, dev.inoperative false) governs c as well as the stop sign; x enters without stopping. -/
def branch_4Trace : Trace := world layout1 [stopOn [1], signalOn [1] [.circularGreen] false] drive1

/-- `history_boundary` (violated): The recording begins with x already inside the stop zone of the line under a stop sign, moving; no rest recorded; x enters i. History before the recording is not counted: the search over what the recording holds finds no act. -/
def history_boundaryTrace : Trace := world layout1 [stopOn [1]] hist1

/-- `purpose_device_instruction_on` (violated): The forbid scene: stop sign governing c, x enters without a rest. -/
def purpose_device_instruction_onTrace : Trace := world layout1 [stopOn [1]] drive1

/-- `purpose_device_instruction_off` (not_applicable): The same scenes with the stop sign removed: no device instruction, no duty. -/
def purpose_device_instruction_offTrace : Trace := world layout1 [] drive1

-- branch_5 (violated): stop sign, rest at the line, x backs out of the zone upstream (a new approach
-- starts), comes back and enters without a new rest.
def branch_5Trace : Trace := world layout1 [stopOn [1]] backup1
-- branch_6 (violated): stop sign, rest at the line, entry, x backs out of i into the zone, enters
-- again without a new rest: the previous entry ends the search.
def branch_6Trace : Trace := world layout1 [stopOn [1]] reenter1
-- branch_7 (compliant): no pavement line (only a sign-marked one); crosswalk marks c; rest 1 m short
-- of the crosswalk.
def branch_7Trace : Trace := world layout2 [stopOn [1]] stop2
-- branch_8 (violated): as branch_7, but the rest is made with the body over the crosswalk.
def branch_8Trace : Trace := world layout2 [stopOn [1]] over2
-- branch_9 (compliant): crosswalk place, yield sign, slowing short of the crosswalk.
def branch_9Trace : Trace := world layout2 [yieldOn [1]] slow2
-- branch_10 (violated): crosswalk place, rest, back out upstream, enter without a new rest.
def branch_10Trace : Trace := world layout2 [stopOn [1]] backup2
-- branch_11 (compliant): no pavement line, no crosswalk; rest 1 m short of i with 150 m of sight
-- along the through highway.
def branch_11Trace : Trace := world layout3 [stopOn [1]] stop3 (sight := sightOk)
-- branch_12 (violated): as branch_11, sight along the through highway only 50 m.
def branch_12Trace : Trace := world layout3 [stopOn [1]] stop3 (sight := sightShort)
-- branch_13 (compliant): place (3), yield sign, slowing short of i.
def branch_13Trace : Trace := world layout3 [yieldOn [1]] slow3 (sight := sightOk)
-- branch_14 (violated): place (3), rest, back out upstream, enter without a new rest.
def branch_14Trace : Trace := world layout3 [stopOn [1]] backup3 (sight := sightOk)
-- branch_15 (not_applicable): a police officer governs the intersection itself.
def branch_15Trace : Trace := world layout1 [stopOn [1], human .policeOfficer [10]] drive1
-- branch_16 (not_applicable): an operating signal head governs the intersection itself.
def branch_16Trace : Trace := world layout1 [stopOn [1], signalOn [10] [.circularGreen] false] drive1
-- branch_17 (violated): a signal head governs c but is inoperative: no exception.
def branch_17Trace : Trace := world layout1 [stopOn [1], signalOn [1] [.circularRed] true] drive1
-- branch_18 (violated): a signal head governs c but is dark: no exception.
def branch_18Trace : Trace := world layout1 [stopOn [1], signalOn [1] [.dark] false] drive1
-- branch_19 (violated): a flagger, not a police officer, governs c: no exception.
def branch_19Trace : Trace := world layout1 [stopOn [1], human .flagger [1]] drive1
-- branch_20 (compliant): x straddles c1 and c2, both stop-controlled; it rests at c1's line but not
-- at c2's (farther upstream); a police officer governs c2, so the duty is owed through c1 only.
def branch_20Trace : Trace :=
  world [lane1, lane2, lane3, inter, line1, line2far] [stopOn [1, 2], human .policeOfficer [2]] stop1 (y := m 4)
-- branch_21 (compliant): as branch_20, an operating signal head governs c2 instead.
def branch_21Trace : Trace :=
  world [lane1, lane2, lane3, inter, line1, line2far] [stopOn [1, 2], signalOn [2] [.circularGreen] false] stop1 (y := m 4)
-- branch_22 (compliant): x in c1 only; c2 is stop-controlled too with its line farther upstream; x
-- rests at c1's line: c2, not occupied, owes nothing.
def branch_22Trace : Trace :=
  world [lane1, lane2, lane3, inter, line1, line2far] [stopOn [1, 2]] stop1
-- branch_23 (violated): a police officer governs only the cross lane c3: no exception for c.
def branch_23Trace : Trace := world layout1 [stopOn [1], human .policeOfficer [3]] drive1
-- branch_24 (violated): an operating signal head governs only the cross lane c3: no exception for c.
def branch_24Trace : Trace := world layout1 [stopOn [1], signalOn [3] [.circularGreen] false] drive1
-- branch_25 (compliant): x straddles c1 and c2; c2 is stop-controlled but enters no intersection,
-- so only c1 is an approach; x rests at c1's line.
def branch_25Trace : Trace :=
  world [lane1, lane2 false, lane3, inter, line1, line2far] [stopOn [1, 2]] stop1 (y := m 4)

/-- The last instant of a witness trace built from these steps (observations every second from 0). -/
def lastT (steps : List Step) : Timestamp := 1000 * ((steps.length : Int) - 1)

def witness (name : String) (τ : Trace) (steps : List Step) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_257_1_o1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("x", 1)]
    expected := expected
    window := some (0, lastT steps)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace drive1 .violated
  , witness "permit" permitTrace stop1 .compliant
  , witness "idle" idleTrace drive1 .notApplicable
  , witness "blind" blindTrace drive1 (.unknown []) ["dev.governs"]
  , witness "branch_1" branch_1Trace slow1 .compliant
  , witness "branch_2" branch_2Trace drive1 .violated
  , witness "branch_3" branch_3Trace drive1 .notApplicable
  , witness "branch_4" branch_4Trace drive1 .notApplicable
  , witness "history_boundary" history_boundaryTrace hist1 .violated (boundary := "the approach start upstream of the stop line and any rest made there lie before the recording begins")
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace drive1 .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace drive1 .notApplicable
  , witness "branch_5" branch_5Trace backup1 .violated
  , witness "branch_6" branch_6Trace reenter1 .violated
  , witness "branch_7" branch_7Trace stop2 .compliant
  , witness "branch_8" branch_8Trace over2 .violated
  , witness "branch_9" branch_9Trace slow2 .compliant
  , witness "branch_10" branch_10Trace backup2 .violated
  , witness "branch_11" branch_11Trace stop3 .compliant
  , witness "branch_12" branch_12Trace stop3 .violated
  , witness "branch_13" branch_13Trace slow3 .compliant
  , witness "branch_14" branch_14Trace backup3 .violated
  , witness "branch_15" branch_15Trace drive1 .notApplicable
  , witness "branch_16" branch_16Trace drive1 .notApplicable
  , witness "branch_17" branch_17Trace drive1 .violated
  , witness "branch_18" branch_18Trace drive1 .violated
  , witness "branch_19" branch_19Trace drive1 .violated
  , witness "branch_20" branch_20Trace stop1 .compliant
  , witness "branch_21" branch_21Trace stop1 .compliant
  , witness "branch_22" branch_22Trace stop1 .compliant
  , witness "branch_23" branch_23Trace drive1 .violated
  , witness "branch_24" branch_24Trace drive1 .violated
  , witness "branch_25" branch_25Trace stop1 .compliant ]

end TrafficSpecWitness.NRS_484B_257_1_o1
