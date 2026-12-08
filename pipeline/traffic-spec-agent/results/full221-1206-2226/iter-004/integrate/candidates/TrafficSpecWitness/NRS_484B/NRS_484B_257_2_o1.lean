/-
  Witnesses for NRS_484B_257_2_o1.

  Geometry (every figure here is the witness's own and appears nowhere in the rule):
  - the intersection x (id 10) is the square [-6, 6] × [-6, 6] m, lying on the highways hNS (30,
    x ∈ [-6, 6]) and hEW (31, y ∈ [-6, 6]), each 120 m long;
  - four approach lanes, each entering x and lying on its highway: cS (11, x ∈ [0, 4],
    y ∈ [-60, -6], northbound: the subject's lane), cN (12, southbound), cE (13, westbound),
    cW (14, x ∈ [-60, -6], y ∈ [-4, 0], eastbound);
  - a pavement stop line lS (20, y ∈ [-7, -6] across cS) recorded as marking cS, or, in
    branch_6, a marked crosswalk wS (21, y ∈ [-10, -6]) recorded as marking cS;
  - the subject s (track 1) is a car (half-extents 2 m × 0.9 m) driven along x = 2 m, heading
    north; the other vehicle v (track 2) is a car on cW at y = -0.3 m heading east at 8 m/s;
  - observations every second from t = 0.
  With s at (2, -7) moving north at 6 m/s and v at (-8.6, -0.3) moving east at 8 m/s, the centres
  approach to 1 m at 1.25 s: a conflict within the run's horizon and clearance.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_257_2_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_257_2_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

-- ---------------------------------------------------------------------------------------------
-- The junction
-- ---------------------------------------------------------------------------------------------
def xI : RegionId := 10
def cS : RegionId := 11
def cN : RegionId := 12
def cE : RegionId := 13
def cW : RegionId := 14
def lS : RegionId := 20
def wS : RegionId := 21
def hNS : RegionId := 30
def hEW : RegionId := 31

def box (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

def approachLane (id : RegionId) (b : List Vec) (dir : Vec) (way : RegionId) : Structure :=
  { Build.lane id b dir (enters := some xI) with ways := some [way] }

def junction : Structure :=
  { Build.rect xI .intersection (m (-6)) (m (-6)) (m 6) (m 6) with ways := some [hNS, hEW] }

def highways : List Structure :=
  [ Build.rect hNS .highway (m (-6)) (m (-60)) (m 6) (m 60)
  , Build.rect hEW .highway (m (-60)) (m (-6)) (m 60) (m 6) ]

def lanes : List Structure :=
  [ approachLane cS (box (m 0) (m (-60)) (m 4) (m (-6))) Build.north hNS
  , approachLane cN (box (m (-4)) (m 6) (m 0) (m 60)) Build.south hNS
  , approachLane cE (box (m 6) (m 0) (m 60) (m 4)) Build.west hEW
  , approachLane cW (box (m (-60)) (m (-4)) (m (-6)) (m 0)) Build.east hEW ]

def stopLineS : Structure :=
  { Build.rect lS .stopLine (m 0) (m (-7)) (m 4) (m (-6)) with
      markedBy := some .pavement, entranceOf := [cS], entranceObserved := true, ways := some [hNS] }

def crosswalkS : Structure :=
  { Build.rect wS .crosswalk (m (-4)) (m (-10)) (m 4) (m (-6)) with
      marked := some true, entranceOf := [cS], entranceObserved := true, ways := some [hNS] }

/-- The junction with the stop line on cS. -/
def withLine : List Structure := [junction] ++ lanes ++ highways ++ [stopLineS]
/-- The junction with the crosswalk on cS and no stop line. -/
def withCrosswalk : List Structure := [junction] ++ lanes ++ highways ++ [crosswalkS]
/-- The junction with neither a stop line nor a crosswalk. -/
def bare : List Structure := [junction] ++ lanes ++ highways

/-- A stopping place on cS that a sign indicates (no line on the pavement), recorded as marking cS. -/
def signLineS : Structure :=
  { Build.rect 22 .stopLine (m 0) (m (-7)) (m 4) (m (-6)) with
      markedBy := some .sign, entranceOf := [cS], entranceObserved := true, ways := some [hNS] }
/-- A pavement stop line on cN, recorded as marking cN only. -/
def stopLineN : Structure :=
  { Build.rect 23 .stopLine (m (-4)) (m 6) (m 0) (m 7) with
      markedBy := some .pavement, entranceOf := [cN], entranceObserved := true, ways := some [hNS] }
/-- A marked crosswalk north of x, recorded as marking cN only. -/
def crosswalkN : Structure :=
  { Build.rect 24 .crosswalk (m (-4)) (m 6) (m 4) (m 10) with
      marked := some true, entranceOf := [cN], entranceObserved := true, ways := some [hNS] }
/-- No pavement stop line and no crosswalk marks cS; marks of other kinds or carriers are present. -/
def otherMarks : List Structure := bare ++ [signLineS, stopLineN, crosswalkN]

-- ---------------------------------------------------------------------------------------------
-- Devices
-- ---------------------------------------------------------------------------------------------
def fourWayStop : List Device :=
  [ Build.sign 1 .stopSign [cS], Build.sign 2 .stopSign [cN]
  , Build.sign 3 .stopSign [cE], Build.sign 4 .stopSign [cW] ]
def twoWayStop : List Device := [ Build.sign 1 .stopSign [cS], Build.sign 2 .stopSign [cN] ]
def allYield : List Device :=
  [ Build.sign 1 .yieldSign [cS], Build.sign 2 .yieldSign [cN]
  , Build.sign 3 .yieldSign [cE], Build.sign 4 .yieldSign [cW] ]
/-- Yield signs on cS, cN and cE; cW uncontrolled: no way has priority. -/
def threeYield : List Device :=
  [ Build.sign 1 .yieldSign [cS], Build.sign 2 .yieldSign [cN], Build.sign 3 .yieldSign [cE] ]
def officerOn (r : RegionId) : Device :=
  { Build.device 50 .humanDirection [r] with humanRole := some .policeOfficer, humanIndication := some .proceed }
def signalOnS : Device :=
  { Build.signal 60 [cS] [.circularGreen] with uncovered := some true, inoperative := some false }

-- ---------------------------------------------------------------------------------------------
-- Road users and traces
-- ---------------------------------------------------------------------------------------------
def car (id : TrackId) (p : Vec) (h : Vec) (sp : Q) : RoadUser :=
  Build.user id [.motorVehicle] p h sp (m 2, cm 90, cm 75)

/-- s at (2, y), heading north, moving forward at `sp`. -/
def sAt (y sp : Q) : RoadUser := car 1 (m 2, y) Build.north sp
/-- s at (2, y), heading north, backing at `sp`. -/
def sRev (y sp : Q) : RoadUser :=
  Build.withKin (sAt y sp) fun k => { k with velocity := some (Q.zero, Q.neg sp) }

/-- v on cW at y = -0.3 m, heading east at 8 m/s, at x = -8.6 m at observation `kE`. -/
def vAt (kE k : Nat) : RoadUser :=
  car 2 (cm (-860 + 800 * ((k : Int) - (kE : Int))), cm (-30)) Build.east (m 8)

def run (ss : List RoadUser) (others : Nat → List RoadUser) (sts : List Structure)
    (devs : List Device) : Trace :=
  Build.trace ss.length 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) (ss.getD k (sAt Q.zero Q.zero) :: others k) sts devs

def alone : Nat → List RoadUser := fun _ => []

/-- s drives in without halting: 6 m/s from 40 m short of the line, entering x at 4 m/s (k = 8,
    its body wholly past cS at the entry). -/
def noHalt : List RoadUser :=
  [ sAt (m (-49)) (m 6), sAt (m (-43)) (m 6), sAt (m (-37)) (m 6), sAt (m (-31)) (m 6)
  , sAt (m (-25)) (m 6), sAt (m (-19)) (m 6), sAt (m (-13)) (m 6), sAt (cm (-850)) (m 6)
  , sAt (cm (-350)) (m 4), sAt (cm 50) (m 4) ]

/-- s halts 1.5 m short of the stop line for 2 s (k = 5 … 7), then enters x (k = 9). -/
def haltAtLine : List RoadUser :=
  [ sAt (m (-40)) (m 6), sAt (m (-32)) (m 5), sAt (m (-24)) (m 4), sAt (m (-17)) (m 3)
  , sAt (m (-12)) (m 1), sAt (cm (-1050)) Q.zero, sAt (cm (-1050)) Q.zero, sAt (cm (-1050)) Q.zero
  , sAt (m (-9)) (m 2), sAt (m (-5)) (m 4), sAt (m (-1)) (m 5) ]

-- ---------------------------------------------------------------------------------------------
-- The planned scenarios
-- ---------------------------------------------------------------------------------------------

/-- `forbid` (violated): Four-way stop-controlled junction x (every approach governed by a stop sign, so no way has priority), no signal, no officer. s approaches on lane c with a pavement stop line recorded as marking c, travels from 40 m short of the line at 6 m/s and enters x at 4 m/s without its speed falling to the halt tolerance: NRS_484B_257_1_o1 is violated, so part (i) is. -/
def forbidTrace : Trace := run noHalt alone withLine fourWayStop

/-- `permit` (compliant): Same junction. s decelerates and is at rest 1.5 m short of the stop line on c for 2 s, then enters x. -/
def permitTrace : Trace := run haltAtLine alone withLine fourWayStop

/-- `idle` (not_applicable): s enters x through a carrier no stop sign or yield sign governs. -/
def idleTrace : Trace := run noHalt alone withLine []

/-- `blind` (unknown): Same as forbid, but which carriers the stop sign governs is not observed, so whether a stop sign governs c is unknown and the duty cannot be decided. -/
def blindTrace : Trace := run noHalt alone withLine fourWayStop

/-- `history_boundary` (violated): Same junction. The recording begins with s already 3 m short of the stop line, inside the stopping zone, moving at 2 m/s; it never reaches the halt tolerance and enters x. The approach start lies before the recording; history before the recording is not counted, so the search decides from what the recording holds: no halt is recorded at the place. -/
def history_boundaryTrace : Trace :=
  run [ sAt (m (-12)) (m 2), sAt (cm (-1050)) (m 2), sAt (m (-9)) (m 2), sAt (cm (-750)) (m 2)
      , sAt (cm (-550)) (m 2) ] alone withLine fourWayStop

/-- `no_effect_1_complied` (compliant): Four-way stop with no through highway: s halts at the pavement stop line of c, enters x and moves across it; NRS_484B_257_1_o2 applies to s (it halted on c and moves within x) and is complied with, no through highway entering x; this node applies at the entry and is met. -/
def no_effect_1_compliedTrace : Trace :=
  run (haltAtLine ++ [sAt (m 4) (m 5)]) alone withLine fourWayStop

/-- v for no_effect_1_broken: on cW at y = -2 m heading east, entering x at k = 10. -/
def vBroken (k : Nat) : List RoadUser :=
  match k with
  | 8 => [car 2 (cm (-1520), m (-2)) Build.east (m 7)]
  | 9 => [car 2 (cm (-820), m (-2)) Build.east (m 7)]
  | 10 => [car 2 (cm (-260), m (-2)) Build.east (m 4)]
  | 11 => [car 2 (cm 140, m (-2)) Build.east (m 4)]
  | _ => []

/-- `no_effect_1_broken` (not_applicable): Two-way stop: s halts at the stop line of a stop-controlled carrier and enters x, which the uncontrolled crossing highway h makes part of a through highway; a vehicle on h within x closes on s to 1 m in 1 s while s moves within x, so NRS_484B_257_1_o2 is violated. This node does not apply: x is part of a through highway. -/
def no_effect_1_brokenTrace : Trace :=
  run [ sAt (m (-40)) (m 6), sAt (m (-32)) (m 5), sAt (m (-24)) (m 4), sAt (m (-17)) (m 3)
      , sAt (m (-12)) (m 1), sAt (cm (-1050)) Q.zero, sAt (cm (-1050)) Q.zero, sAt (cm (-1050)) Q.zero
      , sAt (m (-9)) (m 2), sAt (m (-7)) (m 3), sAt (cm (-420)) (m 3), sAt (cm (-120)) (m 3) ]
    vBroken withLine twoWayStop

/-- `branch_1` (compliant): All-way yield junction: a yield sign governs every approach of x, so no way has priority. No other vehicle is within x or approaching; s enters x from c at 5 m/s without halting. -/
def branch_1Trace : Trace :=
  run [ sAt (m (-30)) (m 5), sAt (m (-25)) (m 5), sAt (m (-20)) (m 5), sAt (m (-15)) (m 5)
      , sAt (m (-10)) (m 5), sAt (m (-5)) (m 5), sAt (m 0) (m 5) ] alone withLine allYield

/-- `branch_2` (violated): x: yield signs on both approaches of the minor road and on one approach of the major road, the other major approach uncontrolled, so no way has priority. A vehicle v on the uncontrolled carrier entering x closes on s to a closest approach of 1 m within 2 s at s's entry through the yield-controlled c, and s never halted at the place. -/
def branch_2Trace : Trace :=
  run [ sAt (m (-37)) (m 6), sAt (m (-31)) (m 6), sAt (m (-25)) (m 6), sAt (m (-19)) (m 6)
      , sAt (m (-13)) (m 6), sAt (m (-7)) (m 6) ] (fun k => [vAt 5 k]) withLine threeYield

/-- `branch_3` (not_applicable): Two-way stop: c is stop-controlled and the crossing highway h carries no stop or yield sign at x, so drv.road.priority_way_at(x, h) holds: x is part of a through highway and subsection 1 governs instead. -/
def branch_3Trace : Trace := run noHalt alone withLine twoWayStop

/-- `branch_4` (not_applicable): As forbid, but a person in the role police_officer governs c and directs traffic there while s occupies c. (At its entry, k = 8, s's body still overlaps c.) -/
def branch_4Trace : Trace :=
  run (noHalt.take 8 ++ [sAt (m (-5)) (m 4), sAt (m (-1)) (m 4)]) alone withLine
    (fourWayStop ++ [officerOn cS])

-- ---------------------------------------------------------------------------------------------
-- Branches of this file: the leaves the planned scenes leave unexercised
-- ---------------------------------------------------------------------------------------------

/-- `branch_5` (compliant): as branch_2, but s is at rest 1.5 m short of the pavement stop line
    (k = 6, 7) before entering x (k = 8) with v in conflict. -/
def branch_5Trace : Trace :=
  run [ sAt (m (-40)) (m 6), sAt (m (-33)) (m 6), sAt (m (-26)) (m 5), sAt (m (-20)) (m 4)
      , sAt (m (-15)) (m 3), sAt (m (-12)) (m 1), sAt (cm (-1050)) Q.zero, sAt (cm (-1050)) Q.zero
      , sAt (m (-7)) (m 6) ] (fun k => [vAt 8 k]) withLine threeYield

/-- `branch_6` (compliant): no stop line; a crosswalk marks c; s is at rest 1.5 m short of it
    (k = 6, 7), off it, then enters x (k = 9) with v in conflict. -/
def branch_6Trace : Trace :=
  run [ sAt (m (-40)) (m 6), sAt (m (-33)) (m 6), sAt (m (-26)) (m 5), sAt (m (-21)) (m 4)
      , sAt (m (-17)) (m 3), sAt (m (-15)) (m 1), sAt (cm (-1350)) Q.zero, sAt (cm (-1350)) Q.zero
      , sAt (cm (-1150)) (m 4), sAt (m (-7)) (m 6) ] (fun k => [vAt 9 k]) withCrosswalk threeYield

/-- `branch_7` (compliant): neither a pavement stop line nor a crosswalk marks c (a stopping
    place a sign indicates marks c; a pavement line and a crosswalk mark cN only); s is at rest
    2 m short of x (k = 6, 7), then enters x (k = 8) with v in conflict. -/
def branch_7Trace : Trace :=
  run [ sAt (m (-40)) (m 6), sAt (m (-33)) (m 6), sAt (m (-26)) (m 5), sAt (m (-20)) (m 4)
      , sAt (m (-15)) (m 3), sAt (m (-12)) (m 1), sAt (m (-10)) Q.zero, sAt (m (-10)) Q.zero
      , sAt (m (-7)) (m 6) ] (fun k => [vAt 8 k]) otherMarks threeYield

/-- `branch_8` (not_applicable): as forbid, but a traffic signal head in stop-and-go operation
    governs c. -/
def branch_8Trace : Trace := run noHalt alone withLine (fourWayStop ++ [signalOnS])

/-- `branch_9` (not_applicable): as forbid, but a person in the role police_officer governs x
    and s occupies x at its entry. -/
def branch_9Trace : Trace := run noHalt alone withLine (fourWayStop ++ [officerOn xI])

/-- `branch_10` (violated): as branch_5, but after its halt at the line s backs out of the
    stopping zone (k = 6, 7: 7 m from the line), then drives in without halting again (k = 9),
    v in conflict: the approach start ends the search before the earlier halt. -/
def branch_10Trace : Trace :=
  run [ sAt (m (-25)) (m 5), sAt (m (-18)) (m 4), sAt (m (-13)) (m 2), sAt (cm (-1050)) Q.zero
      , sAt (cm (-1050)) Q.zero, sRev (cm (-1250)) (m 2), sRev (m (-16)) (m 3), sAt (m (-16)) Q.zero
      , sAt (m (-13)) (m 4), sAt (m (-7)) (m 6) ] (fun k => [vAt 9 k]) withLine threeYield

/-- `branch_11` (violated): s halts at the line (k = 3, 4), enters x (k = 5), backs out of x onto
    cS within the stopping zone (k = 7, 8) and enters x again (k = 10) without halting, v in
    conflict: the previous entry ends the search before the earlier halt. -/
def branch_11Trace : Trace :=
  run [ sAt (m (-25)) (m 5), sAt (m (-18)) (m 4), sAt (m (-13)) (m 2), sAt (cm (-1050)) Q.zero
      , sAt (cm (-1050)) Q.zero, sAt (m (-7)) (m 4), sAt (m (-5)) (m 1), sRev (cm (-850)) (m 3)
      , sRev (m (-11)) (m 2), sAt (m (-11)) (m 3), sAt (m (-7)) (m 6) ]
    (fun k => [vAt 10 k]) withLine threeYield

/-- A child (no member of the traffic aggregate) standing on cS. -/
def childOnS : RoadUser := Build.user 4 [.child] (cm 350, m (-25)) Build.north Q.zero (cm 30, cm 30, cm 60)
/-- A car standing on cN. -/
def wOnN : RoadUser := car 3 (m (-2), m 20) Build.south Q.zero
/-- v inside x at the entry (k = 5): at (-1.4, 0.3) heading east at 8 m/s; with s at (2, -3.5)
    moving north at 6 m/s the centres approach to 1 m at 0.5 s. -/
def vInX (k : Nat) : RoadUser :=
  car 2 (cm (-140 + 800 * ((k : Int) - 5)), cm 30) Build.east (m 8)

/-- `branch_12` (violated): yield signs on cS and cN, a stop sign on cE, cW uncontrolled. A police
    officer governs cS, but at s's entry (k = 5, its body wholly in x) no member of traffic is on
    cS (only a child); another police officer governs cN only, where a car stands; a flagger
    governs cS and cN. v, inside x, is in conflict with s, which never halted. -/
def branch_12Trace : Trace :=
  run [ sAt (cm (-3250)) (m 6), sAt (cm (-2650)) (m 6), sAt (cm (-2050)) (m 6), sAt (cm (-1450)) (m 6)
      , sAt (cm (-850)) (m 6), sAt (cm (-350)) (m 6) ]
    (fun k => [vInX k, wOnN, childOnS]) withLine
    [ Build.sign 1 .yieldSign [cS], Build.sign 2 .yieldSign [cN], Build.sign 3 .stopSign [cE]
    , officerOn cS
    , { Build.device 51 .humanDirection [cN] with humanRole := some .policeOfficer, humanIndication := some .stop }
    , { Build.device 52 .humanDirection [cS, cN] with humanRole := some .flagger, humanIndication := some .slow } ]

/-- `branch_13` (violated): no stop line; a crosswalk marks c. s halts 1.5 m short of it (k = 3, 4),
    backs out of the stopping zone (k = 6, 7: 7 m from it), then drives in without halting again
    (k = 10), v in conflict: the approach start ends the search before the earlier halt. -/
def branch_13Trace : Trace :=
  run [ sAt (m (-28)) (m 5), sAt (m (-21)) (m 4), sAt (m (-16)) (m 2), sAt (cm (-1350)) Q.zero
      , sAt (cm (-1350)) Q.zero, sRev (m (-16)) (m 2), sRev (m (-19)) (m 3), sAt (m (-19)) Q.zero
      , sAt (m (-15)) (m 4), sAt (m (-11)) (m 5), sAt (m (-7)) (m 6) ]
    (fun k => [vAt 10 k]) withCrosswalk threeYield

/-- `branch_14` (violated): neither a stop line nor a crosswalk. s halts 2 m short of x (k = 3, 4),
    backs out of the stopping zone (k = 6, 7: 8 m from x), then drives in without halting again
    (k = 9), v in conflict: the approach start ends the search before the earlier halt. -/
def branch_14Trace : Trace :=
  run [ sAt (m (-25)) (m 5), sAt (m (-18)) (m 4), sAt (m (-13)) (m 2), sAt (m (-10)) Q.zero
      , sAt (m (-10)) Q.zero, sRev (m (-13)) (m 3), sRev (m (-16)) (m 3), sAt (m (-16)) Q.zero
      , sAt (m (-12)) (m 4), sAt (m (-7)) (m 6) ]
    (fun k => [vAt 9 k]) bare threeYield

def lastT (τ : Trace) : Timestamp := (τ.getLast?.map (·.t)).getD 0

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_257_2_o1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, lastT τ)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.governs"]
  , witness "history_boundary" history_boundaryTrace .violated (boundary := "the observations of the approach before s came within p.stop_point_tolerance of the stop line, which the recording lacks")
  , witness "no_effect_1_complied" no_effect_1_compliedTrace .compliant
  , witness "no_effect_1_broken" no_effect_1_brokenTrace .notApplicable
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .notApplicable
  , witness "branch_9" branch_9Trace .notApplicable
  , witness "branch_10" branch_10Trace .violated
  , witness "branch_11" branch_11Trace .violated
  , witness "branch_12" branch_12Trace .violated
  , witness "branch_13" branch_13Trace .violated
  , witness "branch_14" branch_14Trace .violated ]

end TrafficSpecWitness.NRS_484B_257_2_o1
