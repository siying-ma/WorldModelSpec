/-
  Witnesses for NRS_484B_400_2b.

  Geometry (metres, +x east, +y north). Highway h1 (region 1) runs east-west, x ∈ [-60, 60],
  y ∈ [-6, 6]; highway h2 (region 2) runs north-south, x ∈ [-6, 6], y ∈ [-60, 60]. Intersection i
  (region 3) is x ∈ [-4, 4], y ∈ [-4, 4] and lies on both. Each leg carries one 4 m lane per
  direction, lying on its highway:
    10 h1 eastbound west leg (y ∈ [-4, 0], east)   11 h1 westbound west leg (y ∈ [0, 4], west)
    12 h1 eastbound east leg                         13 h1 westbound east leg
    14 h2 northbound north leg (x ∈ [0, 4], north)   15 h2 southbound north leg (x ∈ [-4, 0], south)
    16 h2 northbound south leg                       17 h2 southbound south leg
  Centre lines: 20 on h1 (y ∈ [-0.1, 0.1]), 21 on h2 (x ∈ [-0.1, 0.1]), over the whole length.
  Branch scenes add a median (30, on h2, x ∈ [-1, 1], y ∈ [40, 60], far from x's path) or replace
  h2's north-leg lanes with one roadway (18, x ∈ [-4, 4], y ∈ [4, 60]).

  x (track 1, a motor vehicle, 4 m × 2 m) is sampled every 50 ms (the reading's heading step). A turn
  is a quarter circle of radius R, parametrised rationally by u = j/20 (j = 0 … 20, one second):
  heading (cos θ, ±sin θ) with cos θ = (1-u²)/(1+u²), sin θ = 2u/(1+u²), speed 2R/(1+u²) and yaw
  rate ±114.592/(1+u²) deg/s (360/π per unit of u per second), so the yaw integrates to ±90 deg.
  Before the arc x approaches east at y = -2 at the arc's initial speed (15 samples); after it, x
  goes straight on at the arc's final speed (30 samples), clearing i by metres.
    permit: left, R = 6, centre (-4, 4): exits north at x = 2 (northbound lane 14); the centre line
            21 lies 1.9 m to its left.
    forbid: left, R = 4, centre (-6, 2): exits north at x = -2 (southbound lane 15); the centre line
            lies 1.9 m to its right.
    branch_2: right, R = 2, centre (-4, -4): exits south at x = -2 (lane 17): heading change -90 deg.
    idle: straight east at y = -2, 10 m/s, from x = -14 into lane 12.
  The left-turn intention at i is declared at every scene of the turning witnesses, none in idle.
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_400_2b
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_400_2b

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: x ↦ 1

/-- The sampling interval, 50 ms. -/
def dt : Q := Units.milliseconds 50

/-- Samples of a quarter turn (u = j / nTurn, one second). -/
def nTurn : Nat := 20
def nApproach : Nat := 15
def nExit : Nat := 30

/-- What a sample shows of x: position, heading, speed, yaw rate (deg/s). -/
structure Pose where
  pos : Vec
  heading : Vec
  speed : Q
  yaw : Q

def uOf (j : Nat) : Q := Units.ratio (Int.ofNat j) nTurn
def onePlusU2 (j : Nat) : Q := Q.add (Units.ratio 1 1) (Q.mul (uOf j) (uOf j))
def cosU (j : Nat) : Q := Q.div (Q.sub (Units.ratio 1 1) (Q.mul (uOf j) (uOf j))) (onePlusU2 j)
def sinU (j : Nat) : Q := Q.div (Q.mul (Units.ratio 2 1) (uOf j)) (onePlusU2 j)
/-- The yaw rate a scene reports, held over the interval before it: at sample `j ≥ 1` the rate at the
    interval's midpoint u = (2j - 1) / 40; zero at the arc's first sample (the heading has not yet
    turned). -/
def yawU (j : Nat) : Q :=
  if j = 0 then Q.zero else
    let um := Units.ratio (Int.ofNat (2 * j - 1)) (2 * nTurn)
    Q.div (Units.millidegrees 114592) (Q.add (Units.ratio 1 1) (Q.mul um um))
def speedU (r : Q) (j : Nat) : Q := Q.div (Q.mul (Units.ratio 2 1) r) (onePlusU2 j)

/-- Sample `j` of a quarter turn of radius `r` about centre `c`, starting heading east. -/
def arcPose (left : Bool) (c : Vec) (r : Q) (j : Nat) : Pose :=
  let s := sinU j
  let co := cosU j
  if left then
    { pos := (Q.add c.1 (Q.mul r s), Q.sub c.2 (Q.mul r co)), heading := (co, s),
      speed := speedU r j, yaw := yawU j }
  else
    { pos := (Q.add c.1 (Q.mul r s), Q.add c.2 (Q.mul r co)), heading := (co, Q.neg s),
      speed := speedU r j, yaw := Q.neg (yawU j) }

/-- Sample `k` of a turning drive: approach east, quarter turn, straight on. -/
def turnPose (left : Bool) (c : Vec) (r : Q) (k : Nat) : Pose :=
  if k < nApproach then
    let a := arcPose left c r 0
    let d := Q.mul (Q.mul (Units.ratio (Int.ofNat (nApproach - k)) 1) a.speed) dt
    { pos := (Q.sub a.pos.1 d, a.pos.2), heading := Build.east, speed := a.speed, yaw := Q.zero }
  else if k - nApproach ≤ nTurn then
    arcPose left c r (k - nApproach)
  else
    let b := arcPose left c r nTurn
    let d := Q.mul (Q.mul (Units.ratio (Int.ofNat (k - nApproach - nTurn)) 1) b.speed) dt
    { pos := (Q.add b.pos.1 (Q.mul d b.heading.1), Q.add b.pos.2 (Q.mul d b.heading.2)),
      heading := b.heading, speed := b.speed, yaw := Q.zero }

def nTurnTrace : Nat := nApproach + nTurn + 1 + nExit

/-- Sample `k` of the straight drive east at y = -2, 10 m/s, from x = -14. -/
def straightPose (k : Nat) : Pose :=
  { pos := (Q.add (m (-14)) (Q.mul (Units.ratio (Int.ofNat k) 1) (Q.mul (Units.metresPerSecond 10) dt)), m (-2)),
    heading := Build.east, speed := Units.metresPerSecond 10, yaw := Q.zero }

def nStraightTrace : Nat := 50

def xUser (p : Pose) : RoadUser :=
  Build.withKin (Build.user 1 [.motorVehicle] p.pos p.heading p.speed (m 2, m 1, m 1))
    fun k => { k with yawRate := some p.yaw }

def box (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

def onWay (s : Structure) (w : RegionId) : Structure := { s with ways := some [w] }

/-- The highways; each records that it lies on no other way. -/
def h1 : Structure := { Build.rect 1 .highway (m (-60)) (m (-6)) (m 60) (m 6) with ways := some [] }
def h2 : Structure := { Build.rect 2 .highway (m (-6)) (m (-60)) (m 6) (m 60) with ways := some [] }
def iId : RegionId := 3
def inter : Structure := { Build.rect iId .intersection (m (-4)) (m (-4)) (m 4) (m 4) with ways := some [1, 2] }

def h1Lanes : List Structure :=
  [ onWay (Build.lane 10 (box (m (-60)) (m (-4)) (m (-4)) (m 0)) Build.east) 1
  , onWay (Build.lane 11 (box (m (-60)) (m 0) (m (-4)) (m 4)) Build.west) 1
  , onWay (Build.lane 12 (box (m 4) (m (-4)) (m 60) (m 0)) Build.east) 1
  , onWay (Build.lane 13 (box (m 4) (m 0) (m 60) (m 4)) Build.west) 1 ]

def h2NorthLanes : List Structure :=
  [ onWay (Build.lane 14 (box (m 0) (m 4) (m 4) (m 60)) Build.north) 2
  , onWay (Build.lane 15 (box (m (-4)) (m 4) (m 0) (m 60)) Build.south) 2 ]

def h2SouthLanes : List Structure :=
  [ onWay (Build.lane 16 (box (m 0) (m (-60)) (m 4) (m (-4))) Build.north) 2
  , onWay (Build.lane 17 (box (m (-4)) (m (-60)) (m 0) (m (-4))) Build.south) 2 ]

def centreH1 : Structure := onWay (Build.rect 20 .centreLine (m (-60)) (cm (-10)) (m 60) (cm 10)) 1
def centreH2 : Structure := onWay (Build.rect 21 .centreLine (cm (-10)) (m (-60)) (cm 10) (m 60)) 2
def medianH2 : Structure := onWay (Build.rect 30 .medianOrDivider (m (-1)) (m 40) (m 1) (m 60)) 2
def roadwayH2North : Structure := onWay (Build.rect 18 .roadway (m (-4)) (m 4) (m 4) (m 60)) 2

/-- The two-way crossing of the planned scenes. -/
def crossing : List Structure :=
  [h1, h2, inter] ++ h1Lanes ++ h2NorthLanes ++ h2SouthLanes ++ [centreH1, centreH2]

def leftIntent : List DeclaredIntent :=
  [{ vehicle := 1, target := iId, values := [("int.turn_left", true)] }]

def drive (n : Nat) (pose : Nat → Pose) (structs : List Structure) (intents : List DeclaredIntent) : Trace :=
  Build.trace n 0 dt fun k t =>
    Build.scene t (some 1) [xUser (pose k)] structs [] (intents := intents)

def forbidPose : Nat → Pose := turnPose true (m (-6), m 2) (m 4)
def permitPose : Nat → Pose := turnPose true (m (-4), m 4) (m 6)
def rightPose : Nat → Pose := turnPose false (m (-4), m (-4)) (m 2)

/-- `forbid` (violated): Highways h1 (east-west) and h2 (north-south) each carry one lane per direction lying on them (st.on_way), opposed st.lane_direction, no st.median_or_divider; intersection i lies on both; a st.centre_line region lies on each. x (ru.aggregate vehicle) travels east in h1's eastbound lane with int.turn_left x i declared, enters i, yaws left until its heading has changed by 90 deg since entry, and leaves i into h2's southbound lane: at the exit observation prim.region_lateral_offset of h2's centre line from x is negative (the line lies to its right). -/
def forbidTrace : Trace := drive nTurnTrace forbidPose crossing leftIntent

/-- `permit` (compliant): Same scene and approach; x leaves i into h2's northbound lane with h2's centre line to its left (prim.region_lateral_offset positive) at the exit observation. -/
def permitTrace : Trace := drive nTurnTrace permitPose crossing leftIntent

/-- `idle` (not_applicable): Same scene; x declares no intention, goes straight through i (heading change 0 since entry) and leaves into h1's eastbound lane: no left turn, the rule does not apply. -/
def idleTrace : Trace := drive nStraightTrace straightPose crossing []

/-- `blind` (unknown): As permit, but the source records no st.centre_line region on h2: whether x leaves to the right of the centerline cannot be decided. -/
def blindTrace : Trace :=
  drive nTurnTrace permitPose ([h1, h2, inter] ++ h1Lanes ++ h2NorthLanes ++ h2SouthLanes ++ [centreH1]) leftIntent

/-- `branch_1` (not_applicable): As forbid, but a st.median_or_divider lies on h2: h2 is divided, not two-directional, so this paragraph does not apply. -/
def branch_1Trace : Trace := drive nTurnTrace forbidPose (crossing ++ [medianH2]) leftIntent

/-- `branch_2` (not_applicable): As forbid, int.turn_left x i declared, but x yaws right through i (heading change -90 deg) and leaves into h2's southbound lane: no left turn was made. -/
def branch_2Trace : Trace := drive nTurnTrace rightPose crossing leftIntent

/-- `branch_3` (violated): As forbid, but h2's north leg is recorded as one roadway (no lanes there);
    x leaves i into that roadway west of h2's centre line: the highway entered is identified through
    the roadway, and the line lies to x's right. -/
def branch_3Trace : Trace :=
  drive nTurnTrace forbidPose
    ([h1, h2, inter] ++ h1Lanes ++ [roadwayH2North] ++ h2SouthLanes ++ [centreH1, centreH2]) leftIntent

/-- A divided highway h3 (region 4) away from the crossing, with a median (31) lying on it; i does
    not lie on it. -/
def h3 : Structure := { Build.rect 4 .highway (m 100) (m (-6)) (m 200) (m 6) with ways := some [] }
def medianH3 : Structure := onWay (Build.rect 31 .medianOrDivider (m 100) (m (-1)) (m 200) (m 1)) 4

/-- `branch_4` (violated): As forbid, with a divided highway h3 elsewhere in the scene that the
    intersection does not lie on: only the intersecting highways must be two-directional, so the
    duty stands and x, leaving left of h2's centre line, breaks it. -/
def branch_4Trace : Trace := drive nTurnTrace forbidPose (crossing ++ [h3, medianH3]) leftIntent

def lastT (τ : Trace) : Timestamp := (τ.getLast?.map (·.t)).getD 0

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_400_2b"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("x", 1)]
    expected := expected
    window := some (0, lastT τ)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.centre_line"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated ]

end TrafficSpecWitness.NRS_484B_400_2b
