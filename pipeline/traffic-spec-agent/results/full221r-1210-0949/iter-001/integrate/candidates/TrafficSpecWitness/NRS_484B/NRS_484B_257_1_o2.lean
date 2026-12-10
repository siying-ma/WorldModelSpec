/-
  Witnesses for NRS_484B_257_1_o2.

  Geometry (metres, +x east, +y north; one observation per second):
  - intersection X (10): the square (−10,−10)–(10,10), lying on highways H (20, east–west, the
    through highway) and H2 (21, north–south);
  - lane C (11): x 0…5, y −100…−10, northbound, enters X, on H2 — the subject's approach, governed by a
    stop sign (100) (a yield sign (101) in branch_2); in branch_8 the approach is a roadway segment
    Cr (14) on the same footprint, recorded as entering X;
  - lane E (12): x 10…150, y 0…5, westbound, enters X, on H — the protected vehicle's approach;
  - lane W (13): x −150…−10, y −5…0, eastbound, enters X, on H, ungoverned (idle's approach).
  Bodies: half-length 2, half-width 1. s (track 1) runs north along x = 2.5; o (track 2) runs west
  along y = 2.5 at 10 m/s, its centre reaching (2.5, 2.5) when s does (a collision course), its body
  within 0.5–40 m of X at speeds of 10 m/s (below 10 × 5 s), the closest approach 0 m within 2 s.
  Every figure is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_257_1_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_257_1_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def box (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

def regX : Structure :=
  { Build.rect 10 .intersection (m (-10)) (m (-10)) (m 10) (m 10) with ways := some [20, 21] }
def hwyH : Structure := Build.rect 20 .highway (m (-200)) (m (-10)) (m 200) (m 10)
def hwyH2 : Structure := Build.rect 21 .highway (m (-10)) (m (-200)) (m 10) (m 200)
def laneC : Structure :=
  { Build.lane 11 (box (m 0) (m (-100)) (m 5) (m (-10))) Build.north (enters := some 10)
    with ways := some [21] }
def laneE : Structure :=
  { Build.lane 12 (box (m 10) (m 0) (m 150) (m 5)) Build.west (enters := some 10)
    with ways := some [20] }
def laneW : Structure :=
  { Build.lane 13 (box (m (-150)) (m (-5)) (m (-10)) (m 0)) Build.east (enters := some 10)
    with ways := some [20] }
/-- A roadway segment recorded as a directed approach into X (branch_8). -/
def roadC : Structure :=
  { Build.rect 14 .roadway (m 0) (m (-100)) (m 5) (m (-10)) with
    lane := some { direction := some Build.north, entersIntersection := some 10 }
    ways := some [21] }

/-- A lane s straddles beside the roadway segment, recorded as entering no intersection (branch_8). -/
def laneAux : Structure :=
  Build.lane 18 (box (m 3) (m (-100)) (m 8) (m (-10))) Build.north (entersNone := true)
/-- A second intersection record X2 on X's footprint, with its own approach lanes C2 (on C's
    footprint, stop sign) and E2 (on W's footprint, on H, ungoverned) (branch_9, branch_10). -/
def regX2 : Structure :=
  { Build.rect 15 .intersection (m (-10)) (m (-10)) (m 10) (m 10) with ways := some [20, 21] }
def laneC2 : Structure :=
  { Build.lane 16 (box (m 0) (m (-100)) (m 5) (m (-10))) Build.north (enters := some 15)
    with ways := some [21] }
def laneE2 : Structure :=
  { Build.lane 17 (box (m (-150)) (m (-5)) (m (-10)) (m 0)) Build.east (enters := some 15)
    with ways := some [20] }

def baseStructs : List Structure := [regX, hwyH, hwyH2, laneC, laneE, laneW]
def roadStructs : List Structure := [regX, hwyH, hwyH2, roadC, laneAux, laneE, laneW]
def dblStructs : List Structure := baseStructs ++ [regX2, laneC2, laneE2]

def stopC : Device := Build.sign 100 .stopSign [11]
def yieldC : Device := Build.sign 101 .yieldSign [11]
def stopRoad : Device := Build.sign 100 .stopSign [14]
def stopBoth : Device := Build.sign 100 .stopSign [11, 16]
def police (r : RegionId) : Device :=
  { Build.device 102 .humanDirection [r] with
    humanRole := some .policeOfficer, humanIndication := some .proceed }
def signalX : Device :=
  { Build.signal 103 [10] [.circularGreen] with uncovered := some true, inoperative := some false }

def body : Q × Q × Q := (m 2, m 1, m 1)

/-- s on the north–south line x = 2.5. -/
def sNorth (y v a : Q) : RoadUser :=
  Build.withKin (Build.user 1 [.motorVehicle] (cm 250, y) Build.north v body)
    fun k => { k with accelLongitudinal := some a }
/-- s on the east–west line y = −2.5 (idle). -/
def sEast (x v a : Q) : RoadUser :=
  Build.withKin (Build.user 1 [.motorVehicle] (x, cm (-250)) Build.east v body)
    fun k => { k with accelLongitudinal := some a }
/-- o on the east–west line y = 2.5, westbound. -/
def oWest (x v : Q) : RoadUser :=
  Build.withKin (Build.user 2 [.motorVehicle] (x, cm 250) Build.west v body)
    fun k => { k with accelLongitudinal := some Q.zero }

/-- A trace of n observations, s northbound, o westbound. -/
def mkTrace (sY sV sA oX oV : List Q) (structs : List Structure) (devs : List Device) : Trace :=
  Build.trace sY.length 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sNorth (sY.getD k Q.zero) (sV.getD k Q.zero) (sA.getD k Q.zero)
      , oWest (oX.getD k Q.zero) (oV.getD k Q.zero) ]
      structs devs

def zeros (n : Nat) : List Q := List.replicate n Q.zero
def tens (n : Nat) : List Q := List.replicate n (m 10)

/-- s: halted at y = −14 (k 0, 1), enters X at k 2 and crosses at 4 m/s. -/
def forbidSY : List Q := [m (-14), m (-14), cm (-950), cm (-550), cm (-150)]
def forbidSV : List Q := [m 0, m 0, m 4, m 4, m 4]
/-- o: westbound on E at 10 m/s, reaching (2.5, 2.5) at k 5. -/
def forbidOX : List Q := [cm 5250, cm 4250, cm 3250, cm 2250, cm 1250]

/-- `forbid` (violated): s halts on lane c (stop sign, c on highway H2) and enters x; vehicle o on a lane of through highway H entering x has a body distance to x below its speed times p.yield_critical_gap; s moves across x at steady speed while o approaches it within p.conflict_horizon to below p.conflict_clearance. -/
def forbidTrace : Trace :=
  mkTrace forbidSY forbidSV (zeros 5) forbidOX (tens 5) baseStructs [stopC]

/-- `permit` (compliant): Same, but after entering x s holds at rest until o has passed, then crosses with no protected vehicle in conflict. -/
def permitTrace : Trace :=
  mkTrace
    [m (-14), m (-14), m (-13), cm (-1150), cm (-1150), cm (-1150), cm (-1150), cm (-1150), cm (-950), cm (-550)]
    [m 0, m 0, m 1, m 0, m 0, m 0, m 0, m 0, m 2, m 4]
    [m 0, m 0, m 0, m (-1), m 0, m 0, m 0, m 0, m 2, m 2]
    [cm 6250, cm 5250, cm 4250, cm 3250, cm 2250, cm 1250, cm 250, cm (-750), cm (-1750), cm (-2750)]
    (tens 10) baseStructs [stopC]

/-- `idle` (not_applicable): s enters x along H; no stop or yield sign governs its carrier. -/
def idleTrace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sEast ([m (-20), m (-16), m (-12), m (-8), m (-4)].getD k Q.zero) (m 4) Q.zero
      , oWest (forbidOX.getD k Q.zero) (m 10) ]
      baseStructs [stopC]

/-- `blind` (unknown): As forbid, but whether o's lane lies on H is unobserved (st.on_way absent): whether o is protected is unknown. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (not_applicable): As forbid, but s neither halted nor slowed on c before entering x: the words impose this yield after having stopped or slowed; the missing halt is NRS_484B_257_1_o1's. -/
def branch_1Trace : Trace :=
  mkTrace [cm (-1750), cm (-1350), cm (-950), cm (-550), cm (-150)] (List.replicate 5 (m 4))
    (zeros 5) forbidOX (tens 5) baseStructs [stopC]

/-- `branch_2` (violated): a yield sign governs C; s slows (−2 m/s², never at rest) on C, enters X and
    crosses at steady speed in conflict with o. -/
def branch_2Trace : Trace :=
  mkTrace [cm (-2150), cm (-1350), cm (-950), cm (-550), cm (-150)] [m 8, m 6, m 4, m 4, m 4]
    [m (-2), m (-2), m 0, m 0, m 0] forbidOX (tens 5) baseStructs [yieldC]

/-- `branch_3` (not_applicable): as forbid, with a police officer directing traffic on C. -/
def branch_3Trace : Trace :=
  mkTrace forbidSY forbidSV (zeros 5) forbidOX (tens 5) baseStructs [stopC, police 11]

/-- `branch_4` (not_applicable): as forbid, with a police officer directing traffic in X. -/
def branch_4Trace : Trace :=
  mkTrace forbidSY forbidSV (zeros 5) forbidOX (tens 5) baseStructs [stopC, police 10]

/-- `branch_5` (not_applicable): as forbid, with a stop-and-go signal head (circular green) governing X. -/
def branch_5Trace : Trace :=
  mkTrace forbidSY forbidSV (zeros 5) forbidOX (tens 5) baseStructs [stopC, signalX]

/-- `branch_6` (violated): o (2.5 m/s) has entered X from E (k 2) and is within X when s, crossing,
    approaches it to a collision within 2 s (k 3, 4); o occupies no lane of H then. -/
def branch_6Trace : Trace :=
  mkTrace forbidSY [m 0, m 0, m 2, m 4, m 4] (zeros 5)
    [m 15, cm 1250, m 10, cm 750, m 5] (List.replicate 5 (cm 250)) baseStructs [stopC]

/-- `branch_7` (compliant): as forbid, but s brakes at 2 m/s² while crossing in conflict. -/
def branch_7Trace : Trace :=
  mkTrace forbidSY forbidSV [m 0, m 0, m (-2), m (-2), m (-2)] forbidOX (tens 5) baseStructs [stopC]

/-- `branch_8` (violated): as forbid, but s's approach is a roadway segment recorded as entering X,
    governed by the stop sign; the only lane s straddles enters no intersection. -/
def branch_8Trace : Trace :=
  mkTrace forbidSY forbidSV (zeros 5) forbidOX (tens 5) roadStructs [stopRoad]

/-- `branch_9` (compliant): as forbid, with a second intersection record X2 that s also enters (from
    C2, stop sign); a police officer directs traffic in X only, so the duty at X is lifted, and at X2
    no protected vehicle approaches (o's lane enters X, not X2). -/
def branch_9Trace : Trace :=
  mkTrace forbidSY forbidSV (zeros 5) forbidOX (tens 5) dblStructs [stopBoth, police 10]

/-- `branch_10` (compliant): as branch_9, the police officer directing traffic on C, not on C2. -/
def branch_10Trace : Trace :=
  mkTrace forbidSY forbidSV (zeros 5) forbidOX (tens 5) dblStructs [stopBoth, police 11]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") (n : Nat := 5) : Scenario :=
  { name := name
    rule := "NRS_484B_257_1_o2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, (n - 1) * 1000)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant (n := 10)
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.on_way"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .violated
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .compliant ]

end TrafficSpecWitness.NRS_484B_257_1_o2
