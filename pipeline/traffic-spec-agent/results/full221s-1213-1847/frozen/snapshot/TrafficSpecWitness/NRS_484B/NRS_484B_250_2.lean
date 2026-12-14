/-
  Witnesses for NRS_484B_250_2.

  Geometry (metres, +x east, +y north). Intersection 10: the square [-10,10]². Approach lanes,
  each entering 10:
    11  northbound, south leg, x ∈ [0,10], y ∈ [-60,-10], on highway 20 (s's lane);
    12  westbound, east leg, x ∈ [10,60], y ∈ [0,10], on highway 21 (from s's right);
    13  eastbound, west leg, x ∈ [-60,-10], y ∈ [-10,0], on highway 21 (from s's left);
    14  southbound, north leg, x ∈ [-10,0], y ∈ [10,60], on highway 22 (opposed to 11).
  Lane 15 is the southbound exit lane of the south leg (enters no intersection). Highways 20, 21,
  22 are the south, east-west and north ways. Bodies are 4 m × 2 m (half-extents 2, 1, 1).
  s (track 1) drives north at x = 5; v (track 2) is the other vehicle.

  Crossing traces (1 s apart, t = 0…3 s): v from the east at y = 5 at x = 14, 11, 8, 5 (enters 10
  at t = 1 s); s at y = -16, -14, -11, -6 (enters 10 at t = 2 s, 1 s after v, with v at (8, 5),
  3 m to its right and still in 10). p.simultaneous_entry_time is 2.5 s.
  Opposed traces (50 ms apart, the acquisition step): v enters 10 from lane 14 at 50 ms and moves
  to (6, 5) by 1550 ms, when s enters 10 (v 1 m to its right, 1.5 s after v's entry); its yaw rate
  is 60 deg/s (90 deg since entry, a left turn beyond p.turn_heading_min = 45) or 10 deg/s (15 deg).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_250_2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_250_2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mps (n : Int) : Q := Units.metresPerSecond n

-- Binders ↦ tracks: s ↦ 1

def body : Q × Q × Q := (m 2, m 1, m 1)

def box (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

def interX : Structure := Build.rect 10 .intersection (m (-10)) (m (-10)) (m 10) (m 10)
def hwSouth : Structure := Build.rect 20 .highway (m (-10)) (m (-60)) (m 10) (m (-10))
def hwEastWest : Structure := Build.rect 21 .highway (m (-60)) (m (-10)) (m 60) (m 10)
def hwNorth : Structure := Build.rect 22 .highway (m (-10)) (m 10) (m 10) (m 60)

def approachLane (id : RegionId) (poly : List Vec) (dir : Vec) (ways : List RegionId) : Structure :=
  { Build.lane id poly dir (enters := some 10) with ways := some ways }

def laneSN : Structure := approachLane 11 (box (m 0) (m (-60)) (m 10) (m (-10))) Build.north [20]
def laneVW (ways : List RegionId := [21]) : Structure :=
  approachLane 12 (box (m 10) (m 0) (m 60) (m 10)) Build.west ways
def laneVE : Structure := approachLane 13 (box (m (-60)) (m (-10)) (m (-10)) (m 0)) Build.east [21]
def laneVS : Structure := approachLane 14 (box (m (-10)) (m 10) (m 0) (m 60)) Build.south [22]
def laneExit : Structure :=
  { Build.lane 15 (box (m (-10)) (m (-60)) (m 0) (m (-10))) Build.south (entersNone := true) with
    ways := some [20] }

def baseStructures : List Structure := [interX, hwSouth, hwEastWest, hwNorth, laneSN]

def sAt (y : Q) (speed : Q := mps 2) : RoadUser :=
  Build.user 1 [.motorVehicle] (m 5, y) Build.north speed body

def vAt (pos : Vec) (h : Vec) (cls : List RoadUserClass := [.motorVehicle]) : RoadUser :=
  Build.user 2 cls pos h (mps 3) body

/-- s's positions in the crossing traces: enters 10 at t = 2 s. -/
def sCross (k : Nat) : Q :=
  match k with
  | 0 => m (-16)
  | 1 => m (-14)
  | 2 => m (-11)
  | _ => m (-6)

/-- v from the east (lane 12): enters 10 at t = 1 s. -/
def vFromEast (k : Nat) : Vec :=
  match k with
  | 0 => (m 14, m 5)
  | 1 => (m 11, m 5)
  | 2 => (m 8, m 5)
  | _ => (m 5, m 5)

/-- The crossing trace: v from the east entering 10 one second before s. -/
def crossTrace (vCls : List RoadUserClass := [.motorVehicle]) (vWays : List RegionId := [21])
    (extra : List Structure := []) (devices : List Device := []) : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sAt (sCross k), vAt (vFromEast k) Build.west vCls ]
      (baseStructures ++ [laneVW vWays] ++ extra)
      devices

/-- s alone entering 10 (uncontrolled unless devices are given). -/
def aloneTrace (devices : List Device := []) : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [ sAt (sCross k) ] baseStructures devices

/-- `forbid` (violated): Uncontrolled x; s and v approach on perpendicular roads, v on s's right; v enters x and, within the simultaneous-entry time, s enters while v is still crossing. -/
def forbidTrace : Trace := crossTrace

/-- `permit` (compliant): Same, but the roles reversed: v approaches from s's left; both enter at about the same time; s, on the right, has the right of way. -/
def permitTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    let vx : Q := match k with
      | 0 => m (-14)
      | 1 => m (-11)
      | 2 => m (-8)
      | _ => m (-5)
    Build.scene t (some 1)
      [ sAt (sCross k), vAt (vx, m (-5)) Build.east ]
      (baseStructures ++ [laneVE])
      []

/-- `idle` (not_applicable): A stop sign governs s's approach lane into x. -/
def idleTrace : Trace := crossTrace (devices := [Build.sign 100 .stopSign [11]])

/-- `blind` (unknown): As forbid, but neither the bearing between the vehicles nor their headings are observed, so which vehicle is on the right is unknown. -/
def blindTrace : Trace := crossTrace

/-- `branch_1` (compliant): Uncontrolled x, no other road user in the scene; s enters x. -/
def branch_1Trace : Trace := aloneTrace

/-- `branch_2` (compliant): v on s's right entered x well before s, beyond the simultaneous-entry time, and has left it when s enters. -/
def branch_2Trace : Trace :=
  Build.trace 7 0 (Units.seconds 1) fun k t =>
    let sy : Q := match k with
      | 0 => m (-20)
      | 1 => m (-18)
      | 2 => m (-16)
      | 3 => m (-14)
      | 4 => cm (-1250)
      | 5 => m (-11)
      | _ => m (-6)
    let v : RoadUser := match k with
      | 0 => vAt (m 14, m 5) Build.west
      | 1 => vAt (m 11, m 5) Build.west
      | 2 => vAt (m 8, m 5) Build.west
      | 3 => vAt (m 8, m 13) Build.north
      | 4 => vAt (m 8, m 20) Build.north
      | 5 => vAt (m 8, m 27) Build.north
      | _ => vAt (m 8, m 34) Build.north
    Build.scene t (some 1) [ sAt sy, v ] (baseStructures ++ [laneVW]) []

/-- An uncovered, dark, inoperative signal head governing s's lane 11. -/
def darkHead : Device :=
  { Build.signal 101 [11] [.dark] with uncovered := some true, inoperative := some true }

/-- `no_effect_1_target` (not_applicable): The head governing s's lane into x is uncovered and dark; s enters x: NRS_484B_250_4_o1 applies and this node does not. -/
def no_effect_1_targetTrace : Trace := aloneTrace [darkHead]

/-- `no_effect_1_node` (compliant): Uncontrolled x; s enters it alone: this node applies, NRS_484B_250_4_o1 does not. -/
def no_effect_1_nodeTrace : Trace := aloneTrace

/-- `no_effect_2_target` (not_applicable): The head governing s's lane into x is uncovered and dark; s enters x: NRS_484B_250_4_o2 applies and this node does not. -/
def no_effect_2_targetTrace : Trace := aloneTrace [darkHead]

/-- `no_effect_2_node` (compliant): Uncontrolled x; s enters it alone: this node applies, NRS_484B_250_4_o2 does not. -/
def no_effect_2_nodeTrace : Trace := aloneTrace

/-- `no_effect_3_target` (not_applicable): The head governing s's lane into x is uncovered and dark; s halted at the stop line and enters x: NRS_484B_250_4_o3 applies and this node does not. -/
def no_effect_3_targetTrace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t =>
    let s : RoadUser := match k with
      | 0 => sAt (m (-16))
      | 1 => sAt (cm (-1210)) (mps 0)
      | 2 => sAt (cm (-1210)) (mps 0)
      | 3 => sAt (m (-11))
      | _ => sAt (m (-6))
    Build.scene t (some 1) [ s ] baseStructures [darkHead]

/-- `no_effect_3_node` (compliant): Uncontrolled x; s enters it alone: this node applies, NRS_484B_250_4_o3 does not. -/
def no_effect_3_nodeTrace : Trace := aloneTrace

/-- `branch_3` (violated): v on s's right enters x one second after s, within the simultaneous-entry time. -/
def branch_3Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    let vx : Q := match k with
      | 0 => m 20
      | 1 => m 17
      | 2 => m 13
      | _ => m 9
    Build.scene t (some 1)
      [ sAt (sCross k), vAt (vx, m 5) Build.west ]
      (baseStructures ++ [laneVW])
      []

/-- `branch_4` (compliant): as forbid, but the other road user is a bicycle, no vehicle. -/
def branch_4Trace : Trace := crossTrace (vCls := [.bicycle])

/-- `branch_5` (compliant): as forbid, but v's approach lies on s's own highway (the way bends at x). -/
def branch_5Trace : Trace := crossTrace (vWays := [20])

/-- `branch_6` (violated): as forbid, with devices that control nothing at x: a covered head on
    lane 11, and an uncovered head, a stop sign and a yield sign on the exit lane 15. -/
def branch_6Trace : Trace :=
  crossTrace (extra := [laneExit])
    (devices :=
      [ { Build.signal 102 [11] [.circularGreen] with uncovered := some false }
      , { Build.signal 103 [15] [.circularGreen] with uncovered := some true }
      , Build.sign 104 .stopSign [15]
      , Build.sign 105 .yieldSign [15] ])

/-- `branch_7` (not_applicable): as forbid, but a yield sign governs the intersection itself. -/
def branch_7Trace : Trace := crossTrace (devices := [Build.sign 106 .yieldSign [10]])

/-- The opposed trace: v from the north (lane 14, highway 22) enters 10 at 50 ms and is 1 m to
    s's right when s enters at 1550 ms; `yaw` its yaw rate (deg/s). -/
def oppTrace (yaw : Int) (indicator : TurnIndicatorState) (intends : Bool) : Trace :=
  Build.trace 34 0 (Units.milliseconds 50) fun k t =>
    let kk : Int := Int.ofNat k
    let j : Int := kk - 1
    let sy : Q := cm (-1505 + 10 * kk)
    let vpos : Vec :=
      if k == 0 then (m (-5), m 13)
      else (Q.mk' (-15000 + 1100 * j) 3000, Q.mk' (34500 - 650 * j) 3000)
    -- the heading swings from south towards east, a different direction at every scene
    let vh : Vec := (Q.mk' kk 30, Q.mk' (kk - 30) 30)
    let v : RoadUser :=
      Build.withSignals
        (Build.withKin (Build.user 2 [.motorVehicle] vpos vh (mps 4) body)
          (fun kn => { kn with yawRate := some (Units.degrees yaw) }))
        (fun sg => { sg with turnIndicator := some indicator, handSignal := some .noSignal })
    let s : RoadUser :=
      Build.withKin (sAt sy) (fun kn => { kn with yawRate := some (Units.degrees 0) })
    Build.scene t (some 1) [ s, v ] (baseStructures ++ [laneVS]) []
      (intents := [{ vehicle := 1, target := 10, values := [("int.left_turn", intends)] }])

/-- `branch_8` (violated): v approaches from the opposite direction and, with no left signal, no
    declared left turn of s and a heading change of 15 deg, is on s's right as s enters. -/
def branch_8Trace : Trace := oppTrace 10 .off false

/-- `branch_9` (compliant): as branch_8, but v is making a left turn (90 deg since its entry). -/
def branch_9Trace : Trace := oppTrace 60 .off false

/-- A directed approach segment of roadway (no lane regions) entering 10. -/
def approachRoadway (id : RegionId) (poly : List Vec) (dir : Vec) (ways : List RegionId) : Structure :=
  { Build.region id .roadway poly with
    lane := some { direction := some dir, entersIntersection := some 10 }
    ways := some ways }

/-- The eastbound exit lane of the east leg (enters no intersection). -/
def laneExitEast : Structure :=
  { Build.lane 16 (box (m 10) (m (-10)) (m 60) (m 0)) Build.east (entersNone := true) with
    ways := some [21] }

/-- `branch_10` (compliant): s alone enters 10 through the northbound roadway segment 30 of the
    south leg, written without lanes; its body touches the exit lane 15, which enters nothing. -/
def branch_10Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m 1, sCross k) Build.north (mps 2) body ]
      [ interX, hwSouth, hwEastWest, hwNorth, laneVW, laneExit,
        approachRoadway 30 (box (m 0) (m (-60)) (m 10) (m (-10))) Build.north [20] ]
      []

/-- `branch_11` (violated): as branch_3, but v enters 10 one second after s through the westbound
    roadway segment 31 of the east leg, written without lanes, its body touching exit lane 16. -/
def branch_11Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    let vx : Q := match k with
      | 0 => m 20
      | 1 => m 17
      | 2 => m 13
      | _ => m 9
    Build.scene t (some 1)
      [ sAt (sCross k), vAt (vx, m 1) Build.west ]
      (baseStructures ++
        [ laneExitEast, approachRoadway 31 (box (m 10) (m 0) (m 60) (m 10)) Build.west [21] ])
      []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (window : Option (Timestamp × Timestamp) := none) : Scenario :=
  { name := name
    rule := "NRS_484B_250_2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := window
    boundary := boundary }

def w4 : Option (Timestamp × Timestamp) := some (0, 3000)
def w5 : Option (Timestamp × Timestamp) := some (0, 4000)
def w7 : Option (Timestamp × Timestamp) := some (0, 6000)
def wOpp : Option (Timestamp × Timestamp) := some (0, 1650)

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated (window := w4)
  , witness "permit" permitTrace .compliant (window := w4)
  , witness "idle" idleTrace .notApplicable (window := w4)
  , witness "blind" blindTrace (.unknown []) ["rel.bearing", "kin.heading"] (window := w4)
  , witness "branch_1" branch_1Trace .compliant (window := w4)
  , witness "branch_2" branch_2Trace .compliant (window := w7)
  , witness "no_effect_1_target" no_effect_1_targetTrace .notApplicable (window := w4)
  , witness "no_effect_1_node" no_effect_1_nodeTrace .compliant (window := w4)
  , witness "no_effect_2_target" no_effect_2_targetTrace .notApplicable (window := w4)
  , witness "no_effect_2_node" no_effect_2_nodeTrace .compliant (window := w4)
  , witness "no_effect_3_target" no_effect_3_targetTrace .notApplicable (window := w5)
  , witness "no_effect_3_node" no_effect_3_nodeTrace .compliant (window := w4)
  , witness "branch_3" branch_3Trace .violated (window := w4)
  , witness "branch_4" branch_4Trace .compliant (window := w4)
  , witness "branch_5" branch_5Trace .compliant (window := w4)
  , witness "branch_6" branch_6Trace .violated (window := w4)
  , witness "branch_7" branch_7Trace .notApplicable (window := w4)
  , witness "branch_8" branch_8Trace .violated (window := wOpp)
  , witness "branch_9" branch_9Trace .compliant (window := wOpp)
  , witness "branch_10" branch_10Trace .compliant (window := w4)
  , witness "branch_11" branch_11Trace .violated (window := w4) ]

end TrafficSpecWitness.NRS_484B_250_2
