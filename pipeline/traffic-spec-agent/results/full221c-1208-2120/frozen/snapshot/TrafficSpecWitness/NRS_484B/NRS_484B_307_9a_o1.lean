/-
  Witnesses for NRS_484B_307_9a_o1.

  Geometry (metres, +x east, +y north), shared by every witness:
    - intersection `x`: the square x ∈ [0, 16], y ∈ [-8, 8];
    - approach lane `c` (eastbound, enters `x`): x ∈ [-40, -3], y ∈ [-4, 0];
      stop line `sl` x ∈ [-4, -3.5] and crosswalk `cw` x ∈ [-3, 0] both mark `c`'s entrance, so a
      3 m gap that is no travel region lies between `c` and `x`;
    - exit lanes (enter no intersection): `e` eastbound x ∈ [16, 56], y ∈ [-4, 0]; `nOut` northbound
      x ∈ [8, 12], y ∈ [8, 48]; `sOut` southbound x ∈ [4, 8], y ∈ [-48, -8];
    - cross-street approaches (enter `x`): `cn` southbound x ∈ [4, 8], y ∈ [8, 48]; `cs` northbound
      x ∈ [8, 12], y ∈ [-48, -8];
    - highways `hwE` (east-west) and `hwN` (north-south) the lanes lie on;
    - signal head `h` governs `c`; head `hx` governs `cn` and `cs`.
  Sampling: one scene every 50 ms.
  The car (track 1) is 4 m long and 2 m wide, at y = -2 on `c`; driving straight at 20 m/s (1 m per
  scene) its centre is at x = -9.5 + k, its front enters `x` at k = 8 (front 0.5, rear -3.5, still on
  `c`) and its rear leaves `x` at k = 28 (rear 16.5). Turning left, it follows the same line to
  x = 4.5 (k = 14), turns through 90° on an arc of radius 5.5 m over k = 15 … 24 (yaw rate 180 °/s,
  so about 90° since entry), then runs north on x = 10 and leaves `x` at k = 31.
  Against the run's values (turn minimum 45°, U-turn minimum 135°): straight is 0° (below 45°, above
  -45°), the left turn about 90° (above 45°, below 135°).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_9a_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_9a_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mm (n : Int) : Q := Units.millimetres n

-- Binders ↦ tracks: s ↦ 1

/-- An axis-aligned rectangle from two corners, in millimetres. -/
def box (x0 y0 x1 y1 : Int) : List Vec :=
  [(mm x0, mm y0), (mm x1, mm y0), (mm x1, mm y1), (mm x0, mm y1)]

-- Region ids.
def rX : RegionId := 1      -- the intersection `x`
def rC : RegionId := 2      -- approach lane `c`
def rSL : RegionId := 3     -- stop line `sl`
def rCW : RegionId := 4     -- crosswalk `cw`
def rE : RegionId := 5      -- exit lane `e`
def rNOut : RegionId := 6   -- exit lane `nOut`
def rSOut : RegionId := 7   -- exit lane `sOut`
def rCN : RegionId := 8     -- cross approach `cn`
def rCS : RegionId := 9     -- cross approach `cs`
def rHwE : RegionId := 10   -- highway `hwE`
def rHwN : RegionId := 11   -- highway `hwN`
-- Device ids.
def dH : DeviceId := 1      -- head `h`
def dHx : DeviceId := 2     -- head `hx`

def structures : List Structure :=
  [ Build.rect rX .intersection (m 0) (m (-8)) (m 16) (m 8)
  , { Build.lane rC (box (-40000) (-4000) (-3000) 0) Build.east (enters := some rX) with ways := some [rHwE] }
  , { Build.rect rSL .stopLine (mm (-4000)) (mm (-4000)) (mm (-3500)) (mm 0) with
        entranceOf := [rC], entranceObserved := true, markedBy := some .pavement }
  , { Build.rect rCW .crosswalk (mm (-3000)) (mm (-8000)) (mm 0) (mm 8000) with
        entranceOf := [rC], entranceObserved := true, marked := some true }
  , { Build.lane rE (box 16000 (-4000) 56000 0) Build.east (entersNone := true) with ways := some [rHwE] }
  , { Build.lane rNOut (box 8000 8000 12000 48000) Build.north (entersNone := true) with ways := some [rHwN] }
  , { Build.lane rSOut (box 4000 (-48000) 8000 (-8000)) Build.south (entersNone := true) with ways := some [rHwN] }
  , { Build.lane rCN (box 4000 8000 8000 48000) Build.south (enters := some rX) with ways := some [rHwN] }
  , { Build.lane rCS (box 8000 (-48000) 12000 (-8000)) Build.north (enters := some rX) with ways := some [rHwN] }
  , Build.rect rHwE .highway (m (-60)) (m (-8)) (m 76) (m 8)
  , Build.rect rHwN .highway (m 0) (m (-48)) (m 16) (m 48) ]

/-- A scene with the one road user, head `h` (governing `c`) and head `hx` (the cross street). -/
def sceneAt (t : Timestamp) (u : RoadUser) (hShows crossShows : List SignalIndication) : Scene :=
  Build.scene t (some 1) [u] structures
    [Build.signal dH [rC] hShows, Build.signal dHx [rCN, rCS] crossShows]

/-- A road user at a pose, with its yaw rate. -/
def body (classes : List RoadUserClass) (half : Q × Q × Q) (pos heading : Vec) (speed yaw : Q) : RoadUser :=
  Build.withKin (Build.user 1 classes pos heading speed half) fun k => { k with yawRate := some yaw }

def carHalf : Q × Q × Q := (m 2, m 1, cm 75)
def motoHalf : Q × Q × Q := (cm 150, cm 50, cm 75)

/-- The pose of the car driving straight east at 1 m per scene: centre x = -9.5 + k. -/
def straightPose (k : Nat) : Vec × Vec × Q × Q :=
  ((mm (-9500 + 1000 * (k : Int)), mm (-2000)), Build.east, Units.metresPerSecond 20, Units.degrees 0)

/-- sin and cos of 9°·j, j = 0 … 10, in units of 1/10000. -/
def sin10k : List Int := [0, 1564, 3090, 4540, 5878, 7071, 8090, 8910, 9511, 9877, 10000]
def cos10k : List Int := [10000, 9877, 9511, 8910, 8090, 7071, 5878, 4540, 3090, 1564, 0]

/-- The pose of the car turning left: straight to x = 4.5 (k ≤ 14), a 90° arc of radius 5.5 m about
    (4.5, 3.5) over k = 15 … 24 at 180 °/s, then north on x = 10 at 1 m per scene. -/
def leftPose (k : Nat) : Vec × Vec × Q × Q :=
  if k ≤ 14 then straightPose k
  else if k ≤ 24 then
    let j := k - 14
    let s := sin10k.getD j 0
    let c := cos10k.getD j 0
    ((mm (4500 + s * 55 / 100), mm (3500 - c * 55 / 100)), (Units.ratio c 10000, Units.ratio s 10000),
      Units.metresPerSecond 17, Units.degrees 180)
  else
    ((mm 10000, mm (3500 + 1000 * ((k : Int) - 24))), Build.north, Units.metresPerSecond 20, Units.degrees 0)

def car (classes : List RoadUserClass) (p : Vec × Vec × Q × Q) : RoadUser :=
  body classes carHalf p.1 p.2.1 p.2.2.1 p.2.2.2

def redLeft : List SignalIndication := [.circularRed, .greenArrow .left]

/-- `forbid` (violated): Car s enters while the head governing its lane shows circular red with a green left arrow, and drives straight through, leaving with a heading change near zero. -/
def forbidTrace : Trace :=
  Build.trace 32 0 (Units.milliseconds 50) fun k t =>
    sceneAt t (car [.motorVehicle] (straightPose k)) redLeft [.circularGreen]

/-- `permit` (compliant): The same entry; s turns left and leaves with a heading change of about ninety degrees. -/
def permitTrace : Trace :=
  Build.trace 34 0 (Units.milliseconds 50) fun k t =>
    sceneAt t (car [.motorVehicle] (leftPose k)) redLeft [.circularGreen]

/-- `idle` (not_applicable): The head governing s's lane shows circular_green alone as s enters; s drives straight through. -/
def idleTrace : Trace :=
  Build.trace 32 0 (Units.milliseconds 50) fun k t =>
    sceneAt t (car [.motorVehicle] (straightPose k)) [.circularGreen] [.circularRed]

/-- `blind` (unknown): As forbid, but s's yaw rate is unobserved after the entry (the manifest masks
    `kin.yaw_rate`). -/
def blindTrace : Trace :=
  Build.trace 32 0 (Units.milliseconds 50) fun k t =>
    sceneAt t (car [.motorVehicle] (straightPose k)) redLeft [.circularGreen]

/-- `branch_1` (not_applicable): A motorcycle s halted at the stopping place of its lane while the head showed circular red with a green left arrow, waited while that display persisted and green indications of the cross street began twice, no pedestrian or traffic in conflict, and then proceeded straight through: case proceed_on_unchanging_red_arrow of NRS_484B_307_9b held at its entry.
    The motorcycle (3 m long) stands with its front 0.25 m short of the stop line (centre x = -6.25)
    from k = 0 to 33; `h` shows circular red alone for k < 3, then circular red with a green left
    arrow to the end; `hx` shows circular green for k = 8 … 15 and k = 22 … 29, circular red
    otherwise. From k = 34 it moves east at 10 m/s (0.5 m per scene), enters `x` at k = 43 and
    leaves it at k = 81. -/
def branch_1Trace : Trace :=
  Build.trace 84 0 (Units.milliseconds 50) fun k t =>
    let hShows : List SignalIndication := if k < 3 then [.circularRed] else redLeft
    let cross : List SignalIndication :=
      if (8 ≤ k ∧ k ≤ 15) ∨ (22 ≤ k ∧ k ≤ 29) then [.circularGreen] else [.circularRed]
    let x : Int := if k ≤ 33 then -6250 else -6250 + 500 * ((k : Int) - 33)
    let v : Q := if k ≤ 33 then Units.metresPerSecond 0 else Units.metresPerSecond 10
    sceneAt t (body [.motorcycle] motoHalf (mm x, mm (-2000)) Build.east v (Units.degrees 0)) hShows cross

/-- `branch_2` (violated): the head governing s's lane shows circular red with a green right arrow;
    s drives straight through (heading change 0°, not at most minus the turn minimum). -/
def branch_2Trace : Trace :=
  Build.trace 32 0 (Units.milliseconds 50) fun k t =>
    sceneAt t (car [.motorVehicle] (straightPose k)) [.circularRed, .greenArrow .right] [.circularGreen]

/-- `branch_3` (violated): the head shows circular red with a green U-turn arrow; s turns left through
    about 90° and leaves (below the U-turn minimum). -/
def branch_3Trace : Trace :=
  Build.trace 34 0 (Units.milliseconds 50) fun k t =>
    sceneAt t (car [.motorVehicle] (leftPose k)) [.circularRed, .greenArrow .uTurn] [.circularGreen]

/-- `branch_4` (violated): a motorcycle 3 m long at 20 m/s, red with a green left arrow, straight
    through; its centre is at x = -9 + k, so at its entry into `x` (k = 8, rear -2.5) it no longer
    overlaps `c`, which it overlapped at the observation before (k = 7, rear -3.5): the lane it faced
    is read at the observation before the entry. -/
def branch_4Trace : Trace :=
  Build.trace 30 0 (Units.milliseconds 50) fun k t =>
    sceneAt t (body [.motorcycle] motoHalf (mm (-9000 + 1000 * (k : Int)), mm (-2000)) Build.east
      (Units.metresPerSecond 20) (Units.degrees 0)) redLeft [.circularGreen]

/-- `branch_5` (not_applicable): as forbid, but s is a road user of no class either aggregate
    includes (a child, not recorded as a pedestrian or a vehicle): no vehicular traffic. -/
def branch_5Trace : Trace :=
  Build.trace 32 0 (Units.milliseconds 50) fun k t =>
    sceneAt t (car [.child] (straightPose k)) redLeft [.circularGreen]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_307_9a_o1"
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
  , witness "blind" blindTrace (.unknown []) ["kin.yaw_rate"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .notApplicable ]

end TrafficSpecWitness.NRS_484B_307_9a_o1
