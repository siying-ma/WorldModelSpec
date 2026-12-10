/-
  Witnesses for NRS_484B_250_2.

  Geometry A (crossing, forbid and most witnesses): intersection x (id 10) is the square
  (-4,-4)–(4,4), on highways H1 (21) and H2 (22). Approach lane c1 (11) runs north on x ∈ [0,4],
  y ≤ -4, on H1, entering x; approach lane c2 (12) runs west on y ∈ [0,4], x ≥ 4, on H2, entering x;
  approach lane c4 (14) runs east on y ∈ [-4,0], x ≤ -4, on H2 (branch_1 only). Highways are
  rectangles 16 m wide along their roads (H1 south and through x, H2 east-west, H3 north and
  through x). Vehicles are 4 m × 1.8 m (half-extents 2 m, 0.9 m).
  s (track 1) drives north on x = 2 at 6 m/s, sampled every 0.5 s: y = -10, -7, -4; its footprint
  first overlaps x at t = 1000 ms while still overlapping c1. o (track 2) drives west on y = 2 at
  2.4 m/s: x = 6.8, 5.6, 4.4, entering x at t = 500 ms. At s's entry o lies 2.4 m to s's right and
  6 m ahead, and the two centres meet (distance 0) 1 s later: well inside 3 s and 2.5 m.

  Geometry B (opposed approaches, branches 3–7): x as above, on H1 and H3 (23). c1 (11) runs north on
  x ∈ [-2,0], y ≤ -4, on H1; c3 (13) runs south on x ∈ [0,2], y ≥ 4, on H3. Vehicles 4 m × 1.6 m.
  s drives north on x = -1 at 2 m/s, o south on x = 1 at 6 m/s, so o is on s's right and the
  centres pass 2.0 m apart (below 2.5 m) within the horizon. branches 3–5 and 7: 0.5 s sampling, s
  enters x at 1500 ms and o 1 s later; branch 6: 50 ms sampling, o enters at 500 ms and s at
  1000 ms, o yawing left at 120 deg/s (60 deg since its entry at s's entry).

  Every trace ends while s still overlaps its approach lane, so s's carrier stays decided.
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_250_2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_250_2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def box (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

def highways : List Structure :=
  [ Build.rect 21 .highway (m (-8)) (m (-60)) (m 8) (m 8)
  , Build.rect 22 .highway (m (-60)) (m (-8)) (m 60) (m 8)
  , Build.rect 23 .highway (m (-8)) (m (-8)) (m 8) (m 60) ]

-- Geometry A
def xA : Structure := { Build.rect 10 .intersection (m (-4)) (m (-4)) (m 4) (m 4) with ways := some [21, 22] }
def c1A : Structure :=
  { Build.lane 11 (box (m 0) (m (-60)) (m 4) (m (-4))) Build.north (enters := some 10) with ways := some [21] }
def c2A (ways : List RegionId) : Structure :=
  { Build.lane 12 (box (m 4) (m 0) (m 60) (m 4)) Build.west (enters := some 10) with ways := some ways }
def c4A : Structure :=
  { Build.lane 14 (box (m (-60)) (m (-4)) (m (-4)) (m 0)) Build.east (enters := some 10) with ways := some [22] }

def carA (track : TrackId) (pos : Vec) (h : Vec) (speed : Q) : RoadUser :=
  Build.user track [.motorVehicle] pos h speed (m 2, cm 90, cm 75)

/-- s in geometry A: north on x = 2, entering x at k = 2. -/
def sA (k : Nat) : RoadUser := carA 1 (cm 200, cm (-1000 + 300 * (k : Int))) Build.north (m 6)
/-- o in geometry A: west on y = 2, entering x at k = 1. -/
def oA (k : Nat) : RoadUser := carA 2 (cm (680 - 120 * (k : Int)), cm 200) Build.west (cm 240)

def sceneA (t : Timestamp) (users : List RoadUser) (structures : List Structure) (devices : List Device) : Scene :=
  Build.scene t (some 1) users (structures ++ highways) devices

def crossTrace (c2ways : List RegionId) (devices : List Device) : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    sceneA t [sA k, oA k] [xA, c1A, c2A c2ways] devices

/-- `forbid` (violated): Uncontrolled intersection x. s on lane c1 (on highway H1) and o on lane c2 (on H2 only), o on s's right (rel.bearing lateral negative). o enters x at t=0 ms, s enters x at t=500 ms (within p.simultaneous_entry_time) and o approaches s within p.conflict_horizon to below p.conflict_clearance. -/
def forbidTrace : Trace := crossTrace [22] []

/-- `permit` (compliant): Same arrival; s waits short of x while o crosses and enters only after o has left x and more than p.simultaneous_entry_time after o's entry; no conflict at s's entry. -/
def permitTrace : Trace :=
  Build.trace 8 0 (Units.milliseconds 500) fun k t =>
    let s := if k < 7 then carA 1 (cm 200, m (-7)) Build.north (m 0)
             else carA 1 (cm 200, m (-5)) Build.north (m 4)
    let o := carA 2 (cm (850 - 300 * (k : Int)), cm 200) Build.west (m 6)
    sceneA t [s, o] [xA, c1A, c2A [22]] []

/-- `idle` (not_applicable): Same as forbid but stop signs govern every approach of x: x is controlled. -/
def idleTrace : Trace := crossTrace [22] [Build.sign 31 .stopSign [11], Build.sign 32 .stopSign [12]]

/-- `blind` (unknown): As forbid, but rel.bearing of o from s and s's heading are unobserved: whether o is the vehicle on the right is unknown. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): As forbid, but o lies on s's left (rel.bearing lateral positive): s is the vehicle on the right and owes o nothing; no other vehicle enters x. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    sceneA t [sA k, carA 2 (cm (-680 + 120 * (k : Int)), cm (-200)) Build.east (cm 240)] [xA, c1A, c4A] []

/-- `branch_2` (not_applicable): As forbid, but a yield sign governs the intersection x itself. -/
def branch_2Trace : Trace := crossTrace [22] [Build.sign 31 .yieldSign [10]]

/-- An installed, uncovered signal head governing c1, dark and inoperative. -/
def darkSignal : Device := { Build.signal 31 [11] [.dark] with uncovered := some true, inoperative := some true }

/-- `no_effect_1_target` (not_applicable): An installed, uncovered signal head governing c1 shows dark (dev.inoperative) as s enters x: NRS_484B_250_4_o1 applies; this node does not (controlled intersection). -/
def no_effect_1_targetTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    sceneA t [sA k] [xA, c1A, c2A [22]] [darkSignal]

/-- `no_effect_1_node` (compliant): Uncontrolled x, no signal head, no other vehicle: s enters x; this node applies, NRS_484B_250_4_o1 does not. -/
def no_effect_1_nodeTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    sceneA t [sA k] [xA, c1A, c2A [22]] []

/-- `no_effect_2_target` (not_applicable): As no_effect_1_target with s proceeding after halting: NRS_484B_250_4_o2 applies; this node does not. -/
def no_effect_2_targetTrace : Trace :=
  Build.trace 6 0 (Units.milliseconds 500) fun k t =>
    let s :=
      if k == 0 then carA 1 (cm 200, m (-8)) Build.north (m 4)
      else if k < 5 then carA 1 (cm 200, cm (-620)) Build.north (m 0)
      else carA 1 (cm 200, m (-5)) Build.north (m 3)
    sceneA t [s] [xA, c1A, c2A [22]] [darkSignal]

/-- `no_effect_2_node` (compliant): As no_effect_1_node: this node applies; NRS_484B_250_4_o2 does not. -/
def no_effect_2_nodeTrace : Trace := no_effect_1_nodeTrace

-- branch_8 (compliant): as forbid, but c2 lies on H1 as c1 does: o does not come from a different highway.
def branch_8Trace : Trace := crossTrace [21] []

-- branch_9 (violated): as forbid, but both approaches are roadway approach segments (no lanes):
-- the carriers are taken from the roadways.
def branch_9Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    sceneA t [sA k, oA k] [xA, { c1A with kind := .roadway }, { c2A [22] with kind := .roadway }] []

-- branch_10 (violated): as forbid, but the only signal head governing c1 is covered: x is not controlled.
def branch_10Trace : Trace :=
  crossTrace [22] [{ Build.signal 31 [11] [.circularGreen] with uncovered := some false }]

-- branch_11 (compliant): as forbid, but c2 lies on H1 as c1 does, and beneath c1 lies a roadway
-- approach segment rd (16) into x recorded on H2 only. s occupies lane c1, which enters x, so rd is
-- no approach carrier of s (lanes first); through c1, o comes from no different highway.
def rd : Structure :=
  { Build.lane 16 (box (m 0) (m (-60)) (m 4) (m (-4))) Build.north (enters := some 10) with
      kind := .roadway, ways := some [22] }
def branch_11Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    sceneA t [sA k, oA k] [xA, c1A, rd, c2A [21]] []

/-- The departure lane north of x (15), on H1, recorded as entering no intersection. -/
def exitLane : Structure :=
  { Build.lane 15 (box (m 0) (m 4) (m 4) (m 60)) Build.north (entersNone := true) with ways := some [21] }
def crossTraceExit (devices : List Device) : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    sceneA t [sA k, oA k] [xA, c1A, c2A [22], exitLane] devices

-- branch_12 (violated): as forbid, but a stop sign governs only the departure lane, which enters no
-- intersection: x is not controlled by it.
def branch_12Trace : Trace := crossTraceExit [Build.sign 31 .stopSign [15]]
-- branch_13 (violated): as branch_12 with a yield sign.
def branch_13Trace : Trace := crossTraceExit [Build.sign 31 .yieldSign [15]]
-- branch_14 (violated): as branch_12 with an uncovered signal head showing circular green.
def branch_14Trace : Trace :=
  crossTraceExit [{ Build.signal 31 [15] [.circularGreen] with uncovered := some true, inoperative := some false }]

-- Geometry B
def xB : Structure := { Build.rect 10 .intersection (m (-4)) (m (-4)) (m 4) (m 4) with ways := some [21, 23] }
def c1B : Structure :=
  { Build.lane 11 (box (m (-2)) (m (-60)) (m 0) (m (-4))) Build.north (enters := some 10) with ways := some [21] }
def c3B : Structure :=
  { Build.lane 13 (box (m 0) (m 4) (m 2) (m 60)) Build.south (enters := some 10) with ways := some [23] }

def carB (track : TrackId) (pos : Vec) (h : Vec) (speed : Q) : RoadUser :=
  Build.user track [.motorVehicle] pos h speed (m 2, cm 80, cm 75)

def withTurnSignals (u : RoadUser) (ind : TurnIndicatorState) (hand : HandSignal) : RoadUser :=
  Build.withSignals u fun g => { g with turnIndicator := some ind, handSignal := some hand }

def intentOf (b : Bool) : List DeclaredIntent :=
  [{ vehicle := 1, target := 10, values := [("int.left_turn", b)] }]

/-- Opposed approaches at 0.5 s sampling: s enters x at k = 3, o enters x at k = 5. -/
def opposedTrace (sIntends : Bool) (ind : TurnIndicatorState) (hand : HandSignal) : Trace :=
  Build.trace 7 0 (Units.milliseconds 500) fun k t =>
    let s := carB 1 (cm (-100), cm (-850 + 100 * (k : Int))) Build.north (m 2)
    let o := withTurnSignals (carB 2 (cm 100, cm (1950 - 300 * (k : Int))) Build.south (m 6)) ind hand
    Build.scene t (some 1) [s, o] ([xB, c1B, c3B] ++ highways) [] (intents := intentOf sIntends)

-- branch_3 (compliant): opposed approaches from different highways in conflict; s declares it intends a left turn at x.
def branch_3Trace : Trace := opposedTrace true .off .noSignal
-- branch_4 (compliant): as branch_3, s declares no left turn; o shows its left turn indicator.
def branch_4Trace : Trace := opposedTrace false .left .noSignal
-- branch_5 (compliant): as branch_3, s declares no left turn; o gives the left hand signal.
def branch_5Trace : Trace := opposedTrace false .off .left
-- branch_7 (violated): as branch_3, but no left turn is declared, signalled or under way.
def branch_7Trace : Trace := opposedTrace false .off .noSignal

-- branch_6 geometry: c3 (13) runs south on x ∈ [-1,1], y ≥ 4, on H3; vehicles 2 m × 1 m.
def c3B6 : Structure :=
  { Build.lane 13 (box (m (-1)) (m 4) (m 1) (m 60)) Build.south (enters := some 10) with ways := some [23] }
def um (n : Int) : Q := Units.micrometres n
/-- Headings 25° and 50° to the left of south (sin, -cos). -/
def left25 : Vec := (Units.ratio 422618 1000000, Units.ratio (-906308) 1000000)
def left50 : Vec := (Units.ratio 766044 1000000, Units.ratio (-642788) 1000000)
def carS (track : TrackId) (pos : Vec) (h : Vec) (speed : Q) : RoadUser :=
  Build.user track [.motorVehicle] pos h speed (m 1, cm 50, cm 75)

-- branch_6 (compliant): opposed approaches at 50 ms sampling; o (6 m/s south on x = 0.14) enters x
-- at k = 5 (250 ms), drives through it, then turns 25° at k = 34 and 25° more at k = 35 (yaw rate
-- 500 deg/s over each 50 ms interval): 50° to the left since its entry when s (6 m/s north on
-- x = -1) enters x at k = 35 (1750 ms). o's centre is then 1.5 m right of and 1.0 m ahead of s's,
-- and the centres close to 1.78 m: a conflict but for o's left turn (no declaration, no signal).
def branch_6Trace : Trace :=
  Build.trace 36 0 (Units.milliseconds 50) fun k t =>
    let s := carS 1 (cm (-100), um (-4950000 - 300000 * (35 - (k : Int)))) Build.north (m 6)
    let (pos, h, yaw) : Vec × Vec × Q :=
      if k ≤ 33 then ((um 143400, um (-3485300 + 300000 * (33 - (k : Int)))), Build.south, Units.degrees 0)
      else if k == 34 then ((um 270200, um (-3757200)), left25, Units.degrees 500)
      else ((um 500000, um (-3950000)), left50, Units.degrees 500)
    let o0 := withTurnSignals (carS 2 pos h (m 6)) .off .noSignal
    let o := Build.withKin o0 fun kk => { kk with yawRate := some yaw }
    let s0 := Build.withKin s fun kk => { kk with yawRate := some (Units.degrees 0) }
    Build.scene t (some 1) [s0, o] ([xB, c1B, c3B6] ++ highways) [] (intents := intentOf false)

def spanOf (τ : Trace) : Option (Timestamp × Timestamp) :=
  match τ.head?, τ.getLast? with
  | some a, some b => some (a.t, b.t)
  | _, _ => none

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_250_2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := spanOf τ
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["rel.bearing", "kin.heading"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "no_effect_1_target" no_effect_1_targetTrace .notApplicable
  , witness "no_effect_1_node" no_effect_1_nodeTrace .compliant
  , witness "no_effect_2_target" no_effect_2_targetTrace .notApplicable
  , witness "no_effect_2_node" no_effect_2_nodeTrace .compliant
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .violated
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .violated
  , witness "branch_10" branch_10Trace .violated
  , witness "branch_11" branch_11Trace .compliant
  , witness "branch_12" branch_12Trace .violated
  , witness "branch_13" branch_13Trace .violated
  , witness "branch_14" branch_14Trace .violated ]

end TrafficSpecWitness.NRS_484B_250_2
