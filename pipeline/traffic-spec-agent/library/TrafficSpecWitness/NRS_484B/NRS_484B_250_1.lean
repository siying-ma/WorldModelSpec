/-
  Witnesses for NRS_484B_250_1.

  Geometry (world frame, +x east, +y north; every figure is the witness's own):
  - Intersection x (10): the square [-5, 5] x [-5, 5], on highways 20, 21 and 22.
  - Lane 11 (c): s's approach, eastbound, [-30, -5] x [-4, 0], on highway 20 (the west street),
    entering x. Lane 14, eastbound, [-80, -30] x [-4, 0], on highway 20, leads to lane 11 and
    enters no intersection.
  - Lane 12: the south approach, northbound, [0, 4] x [-30, -5], on highway 21 (the cross
    street), entering x.
  - Lane 13: the east approach, westbound, [5, 30] x [0, 4], on highway 22 (a different highway
    meeting x from the east), entering x: the opposite-direction approach of the branches 7-10.
  - Far junction (branch_1 only): intersection 30 at [100, 110] x [-5, 5] and lane 31 entering it,
    on highway 23; the devices of branch_1 govern lane 31 only.
  - Bodies: cars of half-length 2 m, half-width 1 m. s (track 1) drives along y = -2 heading east;
    v (track 2) is the other vehicle. Occupancy is derived from the footprints.
  - Instants: 1 s apart (branch_10: 50 ms apart, so the heading change since v's entry is
    integrated). s enters x at the last instant of each applicable witness: straddling lane 11 and
    x (forbid, blind, branches 7-10, the no-effect witnesses) or wholly inside x, having left lane
    11 (permit, branches 1-6).
  - Conflict: at s's entry the two centres, under constant velocities, meet exactly (closest centre
    distance 0 m against the 2.5 m clearance) after 1 s (0.5 s in branch_1), within the 3 s horizon.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_250_1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_250_1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mps (n : Int) : Q := Units.metresPerSecond n

-- Binders ↦ tracks: s ↦ 1; the other vehicle is track 2.

def rX : RegionId := 10
def rC : RegionId := 11
def rCv : RegionId := 12
def rCw : RegionId := 13
def rC0 : RegionId := 14
def hWest : RegionId := 20
def hCross : RegionId := 21
def hEast : RegionId := 22
def hFar : RegionId := 23
def rX2 : RegionId := 30
def rC3 : RegionId := 31

def box (x0 y0 x1 y1 : Int) : List Vec := [(m x0, m y0), (m x1, m y0), (m x1, m y1), (m x0, m y1)]

def stX : Structure :=
  { Build.rect rX .intersection (m (-5)) (m (-5)) (m 5) (m 5) with ways := some [hWest, hCross, hEast] }
def stC : Structure :=
  { Build.lane rC (box (-30) (-4) (-5) 0) Build.east (enters := some rX) with ways := some [hWest] }
def stC0 : Structure :=
  { Build.lane rC0 (box (-80) (-4) (-30) 0) Build.east (leadsTo := some [rC]) (entersNone := true) with
    ways := some [hWest] }
def stCv : Structure :=
  { Build.lane rCv (box 0 (-30) 4 (-5)) Build.north (enters := some rX) with ways := some [hCross] }
def stCw : Structure :=
  { Build.lane rCw (box 5 0 30 4) Build.west (enters := some rX) with ways := some [hEast] }
def stHWest : Structure := Build.rect hWest .highway (m (-80)) (m (-6)) (m (-5)) (m 6)
def stHCross : Structure := Build.rect hCross .highway (m (-6)) (m (-80)) (m 6) (m (-5))
def stHEast : Structure := Build.rect hEast .highway (m 5) (m (-6)) (m 80) (m 6)

def junction : List Structure := [stX, stC0, stC, stCv, stCw, stHWest, stHCross, stHEast]

def stX2 : Structure := { Build.rect rX2 .intersection (m 100) (m (-5)) (m 110) (m 5) with ways := some [hFar] }
def stC3 : Structure :=
  { Build.lane rC3 (box 85 (-4) 100 0) Build.east (enters := some rX2) with ways := some [hFar] }
def stHFar : Structure := Build.rect hFar .highway (m 85) (m (-6)) (m 110) (m 6)

def farJunction : List Structure := [stX2, stC3, stHFar]

def car (id : TrackId) (x y : Q) (h : Vec) (spd : Q) : RoadUser :=
  Build.user id [.motorVehicle] (x, y) h spd (m 2, m 1, cm 75)

/-- s on y = -2, heading east. -/
def sAt (x : Q) (spd : Q) : RoadUser := car 1 x (m (-2)) Build.east spd

def sceneAt (t : Timestamp) (users : List RoadUser) (extra : List Structure := [])
    (devices : List Device := []) (intents : List DeclaredIntent := []) : Scene :=
  Build.scene t (some 1) users (junction ++ extra) devices (intents := intents)

/-- s approaching and entering x straddling lane 11 and x at k = 2. -/
def sStraddle (k : Nat) : RoadUser :=
  match k with
  | 0 => sAt (m (-22)) (mps 8)
  | 1 => sAt (m (-14)) (mps 8)
  | _ => sAt (m (-6)) (mps 8)

/-- s approaching and entering x wholly, having left lane 11, at k = 2. -/
def sClear (k : Nat) : RoadUser :=
  match k with
  | 0 => sAt (m (-22)) (mps 8)
  | 1 => sAt (m (-9)) (mps 8)
  | _ => sAt (m (-2)) (mps 8)

/-- v from the south (lane 12, highway 21), entered x at k = 1 straddling, crossing northbound. -/
def vCross (k : Nat) : RoadUser :=
  match k with
  | 0 => car 2 (m 2) (m (-12)) Build.north (mps 2)
  | 1 => car 2 (m 2) (m (-6)) Build.north (mps 2)
  | _ => car 2 (m 2) (m (-4)) Build.north (mps 2)

/-- v from the east (lane 13, highway 22), westbound; at k ≥ 1 wholly in x, heading south. -/
def vOpposite (k : Nat) : RoadUser :=
  match k with
  | 0 => car 2 (m 10) (m 2) Build.west (mps 5)
  | _ => car 2 (m 2) (m 0) Build.south (mps 2)

/-- `forbid` (violated): At an intersection x no device controls, v entered x from the cross street and is crossing it; s enters x from its own street and the two centres approach within the conflict horizon below the conflict clearance. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => sceneAt t [sStraddle k, vCross k]

/-- `permit` (compliant): s enters the uncontrolled intersection x; no other road user is in the scene. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => sceneAt t [sClear k]

/-- `idle` (not_applicable): s drives along a road segment and enters no intersection during the recording. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneAt t [sAt (m (-25 + 5 * (k : Int))) (mps 5)]

/-- `blind` (unknown): As in forbid, but whether v's entry carrier lies on a different highway from s's carrier is not observed. -/
def blindTrace : Trace := forbidTrace

/-- s comes onto lane 11 from lane 14, halts on lane 11 for two observations, then enters x. -/
def sHaltThenEnter (k : Nat) : RoadUser :=
  match k with
  | 0 => sAt (m (-40)) (mps 10)
  | 1 => sAt (m (-10)) (mps 0)
  | 2 => sAt (m (-10)) (mps 0)
  | _ => sAt (m (-6)) (mps 4)

/-- A dark, inoperative signal head governing lane 11 and x. -/
def darkSignal : Device :=
  { Build.signal 1 [rC, rX] [.dark] with inoperative := some true, uncovered := some true }

/-- `no_effect_1_target` (not_applicable): s halts at the stop line of an intersection whose installed signal heads are all dark (inoperative) and enters it: NRS_484B_250_4_o1 applies to s; this node does not, the intersection being controlled by an installed signal. -/
def no_effect_1_targetTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t => sceneAt t [sHaltThenEnter k] (devices := [darkSignal])

/-- `no_effect_1_node` (compliant): s enters an intersection that no device controls, no other road user present: this node applies to s; NRS_484B_250_4_o1 does not, no signal head governing it. -/
def no_effect_1_nodeTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t => sceneAt t [sHaltThenEnter k]

/-- `no_effect_2_target` (not_applicable): s halts at the dark-signal intersection and then enters it: NRS_484B_250_4_o2 applies to s; this node does not. -/
def no_effect_2_targetTrace : Trace := no_effect_1_targetTrace

/-- `no_effect_2_node` (compliant): s enters an intersection that no device controls, alone: this node applies; NRS_484B_250_4_o2 does not. -/
def no_effect_2_nodeTrace : Trace := no_effect_1_nodeTrace

/-- `branch_1` (violated): as forbid, s and v each wholly inside x at their entries, and a signal
    head, a stop sign and a yield sign present that govern only lane 31 of a far junction: devices
    that control another intersection do not lift the duty at x. -/
def branch1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    let v := match k with
      | 0 => car 2 (m 2) (m (-12)) Build.north (mps 2)
      | _ => car 2 (m 2) (cm (-250)) Build.north (mps 1)
    sceneAt t [sClear k, v] (extra := farJunction)
      (devices := [Build.signal 1 [rC3] [.circularGreen], Build.sign 2 .stopSign [rC3],
                   Build.sign 3 .yieldSign [rC3]])

/-- s enters x alone, with the given devices. -/
def aloneWith (ds : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => sceneAt t [sClear k] (devices := ds)

/-- `branch_2` (not_applicable): a signal head governs x itself. -/
def branch2Trace : Trace := aloneWith [Build.signal 1 [rX] [.circularGreen]]
/-- `branch_3` (not_applicable): a stop sign governs s's approach lane. -/
def branch3Trace : Trace := aloneWith [Build.sign 2 .stopSign [rC]]
/-- `branch_4` (not_applicable): a stop sign governs x itself. -/
def branch4Trace : Trace := aloneWith [Build.sign 2 .stopSign [rX]]
/-- `branch_5` (not_applicable): a yield sign governs s's approach lane. -/
def branch5Trace : Trace := aloneWith [Build.sign 3 .yieldSign [rC]]
/-- `branch_6` (not_applicable): a yield sign governs x itself. -/
def branch6Trace : Trace := aloneWith [Build.sign 3 .yieldSign [rX]]

/-- `branch_7` (compliant): v approached from the opposite direction (lane 13 against lane 11) and
    shows its left turn indicator: the pair is excepted. -/
def branch7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneAt t [sStraddle k, Build.withSignals (vOpposite k) fun g => { g with turnIndicator := some .left }]

/-- `branch_8` (compliant): as branch_7, v giving a left hand signal instead. -/
def branch8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneAt t [sStraddle k, Build.withSignals (vOpposite k) fun g => { g with handSignal := some .left }]

/-- `branch_9` (compliant): as branch_7 without v's signals; the source declares that s intends a
    left turn at x. -/
def branch9Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneAt t [sStraddle k, vOpposite k]
      (intents := [{ vehicle := 1, target := rX, values := [("int.left_turn", true)] }])

/-- `branch_10` (compliant): as branch_7 without signals, sampled every 50 ms. v enters x at k = 1
    heading west and, over the interval before k = 2, turns left through 90 deg (yaw rate
    1800 deg/s held over that 50 ms interval, zero at every other scene), heading south from then
    on; at s's entry (k = 24) its heading change since its entry into x is 90 deg: it is making a
    left turn. -/
def branch10Trace : Trace :=
  Build.trace 25 0 (Units.milliseconds 50) fun k t =>
    let s := if k < 24 then sAt (m (-14)) (mps 8) else sAt (m (-6)) (mps 8)
    let v0 := match k with
      | 0 => car 2 (m 10) (m 2) Build.west (mps 5)
      | 1 => car 2 (m 2) (m 0) Build.west (mps 2)
      | _ => car 2 (m 2) (m 0) Build.south (mps 2)
    let yaw := if k = 2 then Units.degrees 1800 else Units.degrees 0
    let v := Build.withKin v0 fun g => { g with yawRate := some yaw }
    sceneAt t [s, v]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_250_1"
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
  , witness "blind" blindTrace (.unknown []) ["st.on_way"]
  , witness "no_effect_1_target" no_effect_1_targetTrace .notApplicable
  , witness "no_effect_1_node" no_effect_1_nodeTrace .compliant
  , witness "no_effect_2_target" no_effect_2_targetTrace .notApplicable
  , witness "no_effect_2_node" no_effect_2_nodeTrace .compliant
  , witness "branch_1" branch1Trace .violated
  , witness "branch_2" branch2Trace .notApplicable
  , witness "branch_3" branch3Trace .notApplicable
  , witness "branch_4" branch4Trace .notApplicable
  , witness "branch_5" branch5Trace .notApplicable
  , witness "branch_6" branch6Trace .notApplicable
  , witness "branch_7" branch7Trace .compliant
  , witness "branch_8" branch8Trace .compliant
  , witness "branch_9" branch9Trace .compliant
  , witness "branch_10" branch10Trace .compliant ]

end TrafficSpecWitness.NRS_484B_250_1
