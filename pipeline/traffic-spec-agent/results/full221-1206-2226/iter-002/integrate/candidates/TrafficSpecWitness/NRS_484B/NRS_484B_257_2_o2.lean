/-
  Witnesses for NRS_484B_257_2_o2.

  Geometry (the witness's own figures; none appears in the rule):
  - intersection x (100): the square [-8, 8] × [-8, 8], lying on highways h1 (110, north–south,
    [-8, 8] × [-100, 100]) and h2 (111, east–west, [-100, 100] × [-8, 8]).
  - approach carriers, each entering x: cS (101, [0, 8] × [-100, -8], northbound, on h1),
    cN (102, [-8, 0] × [8, 100], southbound, on h1), cW (103, [-100, -8] × [-8, 0], eastbound, on
    h2), cE (104, [8, 100] × [0, 8], westbound, on h2).
  - devices: stop signs on cS (200) and cN (201), a yield sign on cE (202), none on cW: no way has
    priority (h1's approaches are both controlled, h2's far approach is). Signal heads (203, 204)
    and a police officer (205) appear only in the witnesses that name them.
  - s (track 1): a car, half-extent 2 × 1 m, northbound on x = 2 through cS; at 4 m/s it is at
    y = -16, -12, -8, -4 at t = 0, 1, 2, 3 s, entering x at t = 2 s (footprint [-10, -6]).
  - v (track 2): a car, half-extent 2 × 1 m, eastbound on y = -2 through cW (no sign).
  Occupancy is derived from the footprints. Instants every 1 s.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_257_2_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_257_2_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mps (n : Int) : Q := Units.metresPerSecond n

-- Binders ↦ tracks: s ↦ 1

def box (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

def approach (id : RegionId) (b : List Vec) (dir : Vec) (way : RegionId) : Structure :=
  { Build.lane id b dir (enters := some 100) with ways := some [way] }

def structures : List Structure :=
  [ { Build.rect 100 .intersection (m (-8)) (m (-8)) (m 8) (m 8) with ways := some [110, 111] }
  , approach 101 (box (m 0) (m (-100)) (m 8) (m (-8))) Build.north 110
  , approach 102 (box (m (-8)) (m 8) (m 0) (m 100)) Build.south 110
  , approach 103 (box (m (-100)) (m (-8)) (m (-8)) (m 0)) Build.east 111
  , approach 104 (box (m 8) (m 0) (m 100) (m 8)) Build.west 111
  , { Build.lane 105 (box (m 0) (m 8) (m 8) (m 100)) Build.north (entersNone := true) with ways := some [110] }
  , Build.rect 110 .highway (m (-8)) (m (-100)) (m 8) (m 100)
  , Build.rect 111 .highway (m (-100)) (m (-8)) (m 100) (m 8) ]

/-- A second intersection record x2 (120) over the same square, on h1 and a highway h3 (112):
    cS2 (121) over cS enters x2 under a stop sign (206), cW3 (122) over cW enters x2 with no sign,
    so h3 is a through highway at x2. cW itself carries a yield sign (207) here. -/
def structures2 : List Structure :=
  structures ++
  [ { Build.rect 120 .intersection (m (-8)) (m (-8)) (m 8) (m 8) with ways := some [110, 112] }
  , { Build.lane 121 (box (m 0) (m (-100)) (m 8) (m (-8))) Build.north (enters := some 120) with ways := some [110] }
  , { Build.lane 122 (box (m (-100)) (m (-8)) (m (-8)) (m 0)) Build.east (enters := some 120) with ways := some [112] }
  , Build.rect 112 .highway (m (-100)) (m (-8)) (m 100) (m 8) ]

def stopS : Device := Build.sign 200 .stopSign [101]
def stopN : Device := Build.sign 201 .stopSign [102]
def yieldE : Device := Build.sign 202 .yieldSign [104]
def signs : List Device := [stopS, stopN, yieldE]

def signals : List Device :=
  [ { Build.signal 203 [101, 102] [.circularRed] with uncovered := some true, inoperative := some false }
  , { Build.signal 204 [103, 104] [.circularGreen] with uncovered := some true, inoperative := some false } ]

def director (role : HumanRole) (governed : List RegionId) : Device :=
  { Build.device 205 .humanDirection governed with
      humanRole := some role, humanIndication := some .stop }

def police (governed : List RegionId) : Device := director .policeOfficer governed

def car (id : TrackId) (x y : Q) (h : Vec) (spd : Q) : RoadUser :=
  Build.user id [.motorVehicle] (x, y) h spd (m 2, m 1, m 1)

def sc (t : Timestamp) (us : List RoadUser) (ds : List Device) : Scene :=
  Build.scene t (some 1) us structures ds

/-- s northbound at 4 m/s through cS, entering x at k = 2. -/
def sAt (k : Nat) : RoadUser :=
  let i : Int := k
  car 1 (m 2) (m (-16 + 4 * i)) Build.north (mps 4)

/-- v eastbound at 8 m/s on cW, at x = -10.5 m at k = 2: closest approach to s 0.2 m in 1.55 s. -/
def vForbid (k : Nat) : RoadUser :=
  let i : Int := k
  car 2 (cm (-2650 + 800 * i)) (m (-2)) Build.east (mps 8)

/-- `forbid` (violated): x on a minor road whose approaches carry stop signs and whose crossing road carries yield signs only on the far approach, so no way has priority. s halted at its stop line and now moves at 4 m/s within x; a vehicle v on a crossing carrier that no sign governs is 12 m away closing at 8 m/s on s, closest approach 1 m in 1.5 s. -/
def forbidTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t => sc t [sAt k, vForbid k] signs

/-- `permit` (compliant): Same, but v is 80 m away: its closest approach to s lies beyond the critical gap, and no other road user is in conflict; s crosses x at 4 m/s. -/
def permitTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    let i : Int := k
    sc t [sAt k, car 2 (cm (-9600 + 800 * i)) (m (-2)) Build.east (mps 8)] signs

/-- `idle` (not_applicable): s is at rest within x (not moving across or within it). s rolls up to
    y = -9.5 (footprint over x and cS) and stands there; v as in forbid. -/
def idleTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    let sU := if k = 0 then car 1 (m 2) (m (-11)) Build.north (mps 1)
              else car 1 (m 2) (cm (-950)) Build.north (mps 0)
    sc t [sU, vForbid k] signs

/-- `blind` (unknown): As forbid, but the occupancy of the carriers by v is unobserved, so whether v is approaching on an uncontrolled carrier is unknown. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): No other road user is in the scene; s crosses x after halting at its stop sign: the duty binds the subject alone and is met. -/
def branch_1Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t => sc t [sAt k] signs

/-- `branch_2` (violated): v is already within x, having entered it from an uncontrolled carrier, and crosses s's path with closest approach 0.5 m in 1 s while s moves within x.
    v at 4 m/s on y = -2 enters x from cW at k = 1; at k = 2 its closest approach to s is 0.7 m in
    1.6 s, at k = 3 0.7 m in 0.6 s. -/
def branch_2Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    let i : Int := k
    sc t [sAt k, car 2 (m (-13 + 4 * i)) (m (-2)) Build.east (mps 4)] signs

/-- `branch_3` (not_applicable): As forbid, but a traffic-control signal displaying circular_red and circular_green alternately governs the carriers entering x. -/
def branch_3Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t => sc t [sAt k, vForbid k] (signs ++ signals)

/-- `branch_4` (violated): immediate hazard alone. s enters x at 2 m/s; v on cW (no sign) at
    8 m/s reaches the crossing point with s in 3.75 s: within the critical gap, beyond the
    conflict horizon. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    let i : Int := k
    sc t [ car 1 (m 2) (cm (-1350 + 200 * i)) Build.north (mps 2)
         , car 2 (cm (-4400 + 800 * i)) (m (-2)) Build.east (mps 8) ] signs

/-- `branch_5` (violated): s enters x westbound from cE, which the yield sign governs, at k = 2;
    a pedestrian walking north on x = 2 at 2 m/s meets it in 1.5 s: the duty applies through a
    yield sign and is broken. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    let i : Int := k
    sc t [ car 1 (m (16 - 4 * i)) (m 2) Build.west (mps 4)
         , Build.user 3 [.pedestrian] (m 2, m (-5 + 2 * i)) Build.north (mps 2) (cm 30, cm 30, cm 90) ]
         signs

/-- `branch_6` (violated): immediate hazard from a vehicle within x alone. v entered x from cW at
    k = 2 and crosses it at 1 m/s; s enters x at 2 m/s at k = 10, when they meet in 3.75 s. -/
def branch_6Trace : Trace :=
  Build.trace 11 0 (Units.seconds 1) fun k t =>
    let i : Int := k
    sc t [ car 1 (m 2) (cm (-2950 + 200 * i)) Build.north (mps 2)
         , car 2 (cm (-1175 + 100 * i)) (m (-2)) Build.east (mps 1) ] signs

/-- `branch_7` (violated): not cautiously alone. A pedestrian (no vehicle) crosses x on y = -2 at
    2 m/s; s enters x at k = 2, when they meet in 1.5 s. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    let i : Int := k
    sc t [ sAt k
         , Build.user 3 [.pedestrian] (m (-5 + 2 * i), m (-2)) Build.east (mps 2) (cm 30, cm 30, cm 90) ]
         signs

/-- `branch_8` (not_applicable): as forbid without the yield sign on cE: h2 is a through highway
    at x (its approaches are free, h1's are stop-controlled), and x is part of it. -/
def branch_8Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t => sc t [sAt k, vForbid k] [stopS, stopN]

/-- `branch_9` (not_applicable): as forbid, with a police officer directing x itself while s, of
    the traffic, occupies x. -/
def branch_9Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t => sc t [sAt k, vForbid k] (signs ++ [police [100]])

/-- `branch_10` (not_applicable): as forbid, with a police officer directing cS, a carrier entering
    x, while a car queued in cS occupies it. -/
def branch_10Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    sc t [sAt k, vForbid k, car 4 (m 2) (m (-30)) Build.north (mps 0)] (signs ++ [police [101]])

/-- `branch_11` (violated): as forbid, with a flagger (no police officer) directing x while s
    occupies it: the exception does not hold. -/
def branch_11Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    sc t [sAt k, vForbid k] (signs ++ [director .flagger [100]])

/-- `branch_12` (violated): as forbid, with a police officer directing only the exit lane north of
    x (105, entering no intersection) while a car stands in it: traffic at x is not so controlled. -/
def branch_12Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    sc t [sAt k, vForbid k, car 4 (m 4) (m 30) Build.north (mps 0)] (signs ++ [police [105]])

/-- `branch_13` (violated): as forbid, with a police officer directing cN while only a child (no
    member of the traffic) stands in cN: traffic is not being controlled by the officer. -/
def branch_13Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    sc t [ sAt k, vForbid k
         , Build.user 4 [.child] (m (-4), m 30) Build.south (mps 0) (cm 30, cm 30, cm 60) ]
         (signs ++ [police [102]])

/-- `branch_14` (compliant): two intersection records over the square (structures2). s enters both
    at 2 m/s at k = 2; v on cW and cW3 reaches the crossing point in 3.75 s. At x, v's approach is
    yield-controlled and no road user is in conflict: the duty at x is met; x2 is part of a
    through highway (h3), where the duty does not apply. -/
def branch_14Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    let i : Int := k
    Build.scene t (some 1)
      [ car 1 (m 2) (cm (-1350 + 200 * i)) Build.north (mps 2)
      , car 2 (cm (-4400 + 800 * i)) (m (-2)) Build.east (mps 8) ]
      structures2
      (signs ++ [Build.sign 206 .stopSign [121], Build.sign 207 .yieldSign [103]])

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_257_2_o2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .violated
  , witness "branch_8" branch_8Trace .notApplicable
  , witness "branch_9" branch_9Trace .notApplicable
  , witness "branch_10" branch_10Trace .notApplicable
  , witness "branch_11" branch_11Trace .violated
  , witness "branch_12" branch_12Trace .violated
  , witness "branch_13" branch_13Trace .violated
  , witness "branch_14" branch_14Trace .compliant ]

end TrafficSpecWitness.NRS_484B_257_2_o2
