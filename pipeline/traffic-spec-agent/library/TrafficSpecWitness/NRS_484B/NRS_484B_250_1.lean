/-
  Witnesses for NRS_484B_250_1.

  Geometry (metres, +x east, +y north), every figure the witness's own:
    - intersection x (10): the square [-5,5]×[-5,5]; it lies on highways H1 (20), H2 (21), H3 (22).
    - c1 (11): northbound lane [0,5]×[-60,-5], enters x, on H1 — s's approach.
    - c2 (12): eastbound lane [-60,-5]×[-5,0], enters x, on H2 — the crossing vehicle's approach.
    - c3 (13): southbound lane [-5,0]×[5,60], enters x, on H3 — the opposed approach (the north leg
      is another highway, so a vehicle from it comes from a different highway and is opposed).
    - e2 (14): eastbound exit lane [5,60]×[-5,0], enters no intersection, on H2.
  Bodies: half-length 2 m, half-width 1 m; occupancy is derived from the footprints.
  s (track 1) drives north on c1 at x = 2.5 m, 5 m/s; its front reaches x (y = -5) when its
  centre is at y = -6.9 m. Samples every 50 ms.
  Crossing case: o (track 2) drives east at y = -2.5 m, 5 m/s, enters x 20 samples before s and
  at s's entry is at (-1.9, -2.5): centres meet at t = 0.88 s (closest distance 0 m, below the
  2.5 m clearance, within the 3 s horizon).
  Opposed case (branch_2..6): o enters x from c3 at sample 1 and is in x at s's entry (sample 21).
  Straight: o drives south at x = -0.6 m, yaw rate 0 (0 deg since entry, below the 45 deg turn
  bound), s at x = 1.1 m: closest approach 1.7 m after 0.88 s. Turning (branch_4): o's heading turns
  left 3 deg per sample (an exact rational rotation) at 60 deg/s from sample 2, 60 deg since entry;
  s at x = 3.5 m: closest approach about 1.8 m after about 1.2 s.
  branch_8: c1 recorded as entering no intersection over a roadway segment entering x.
  branch_9..11: a second, uncontrolled intersection x2 approached through lane c6 beside c1; s drives
  astride c1 and c6, so the rule applies while x, which s enters, is controlled.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_250_1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_250_1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def xI : RegionId := 10
def c1 : RegionId := 11
def c2 : RegionId := 12
def c3 : RegionId := 13
def e2 : RegionId := 14
def h1 : RegionId := 20
def h2 : RegionId := 21
def h3 : RegionId := 22

def box (x0 y0 x1 y1 : Int) : List Vec := [(m x0, m y0), (m x1, m y0), (m x1, m y1), (m x0, m y1)]

def intersectionS : Structure :=
  { Build.rect xI .intersection (m (-5)) (m (-5)) (m 5) (m 5) with ways := some [h1, h2, h3] }

def approach (id : RegionId) (bd : List Vec) (d : Vec) (way : RegionId) : Structure :=
  { Build.lane id bd d (enters := some xI) with ways := some [way] }

def c1S : Structure := approach c1 (box 0 (-60) 5 (-5)) Build.north h1
def c2S : Structure := approach c2 (box (-60) (-5) (-5) 0) Build.east h2
def c3S : Structure := approach c3 (box (-5) 5 0 60) Build.south h3
def e2S : Structure := { Build.lane e2 (box 5 (-5) 60 0) Build.east (entersNone := true) with ways := some [h2] }

def highways : List Structure :=
  [ Build.rect h1 .highway (m (-5)) (m (-60)) (m 5) (m 5)
  , Build.rect h2 .highway (m (-60)) (m (-5)) (m 60) (m 5)
  , Build.rect h3 .highway (m (-5)) (m (-5)) (m 5) (m 60) ]

def world : List Structure := [intersectionS, c1S, c2S, c3S, e2S] ++ highways

/-- The same junction with the two approaches recorded as directed roadway segments, not lanes. -/
def roadwayWorld : List Structure :=
  [intersectionS, { c1S with kind := .roadway }, { c2S with kind := .roadway }, c3S, e2S] ++ highways

def car (id : TrackId) (xc yc : Int) (h : Vec) (v : Q) : RoadUser :=
  Build.user id [.motorVehicle] (cm xc, cm yc) h v (m 2, m 1, cm 75)

def mps (n : Int) : Q := Units.metresPerSecond n

/-- s driving north on c1, entering x at sample `K`. -/
def sAt (K : Int) (k : Nat) : RoadUser := car 1 250 (-690 - 25 * (K - (k : Int))) Build.north (mps 5)

/-- o crossing east from c2, entering x at sample 2, at (-1.9,-2.5) at sample 22. -/
def oCross (k : Nat) : RoadUser := car 2 (-190 - 25 * (22 - (k : Int))) (-250) Build.east (mps 5)

def ms50 : Q := Units.milliseconds 50

def crossingTrace (sts : List Structure) (devs : List Device) : Trace :=
  Build.trace 23 0 ms50 fun k t => Build.scene t (some 1) [sAt 22 k, oCross k] sts devs

def stopOnC1 : Device := Build.sign 30 .stopSign [c1]
def yieldOnX : Device := Build.sign 31 .yieldSign [xI]
def darkHeadOnC1 : Device := { Build.signal 32 [c1] [.dark] with uncovered := some true, inoperative := some true }

/-- `forbid` (violated): Intersection x, no signal head, stop sign or yield sign governs x or its approaches. s occupies lane c1 (st.on_way highway H1, st.lane_enters x); vehicle o occupied lane c2 (st.on_way H2 only, enters x) and entered x at t=0 ms. At t=1000 ms s enters x while o still occupies x crossing ahead; o approaches s within p.conflict_horizon to a closest-approach distance below p.conflict_clearance. -/
def forbidTrace : Trace := crossingTrace world []

/-- s's height on c1 in `permit`: approach, halt short of x (front at -5.5 m), then enter at sample 64. -/
def sPermit (k : Nat) : RoadUser :=
  if k ≤ 10 then car 1 250 (-1000 + 25 * (k : Int)) Build.north (if k < 10 then mps 5 else Q.zero)
  else if k ≤ 62 then car 1 250 (-750) Build.north Q.zero
  else car 1 250 (-750 + 30 * ((k : Int) - 62)) Build.north (mps 6)

/-- o crossing east, in x from sample 5 to sample 60, on the exit lane e2 when s enters. -/
def oPermit (k : Nat) : RoadUser := car 2 (-810 + 25 * (k : Int)) (-250) Build.east (mps 5)

/-- `permit` (compliant): Same scene; s halts short of x on c1 while o crosses, and enters x only after o has left x; at s's entry no vehicle in x approaches it below p.conflict_clearance. -/
def permitTrace : Trace :=
  Build.trace 65 0 ms50 fun k t => Build.scene t (some 1) [sPermit k, oPermit k] world []

/-- `idle` (not_applicable): Same as forbid but a stop sign governs c1 (dev.governs): x is controlled by an official traffic-control device. -/
def idleTrace : Trace := crossingTrace world [stopOnC1]

/-- `blind` (unknown): As forbid, but whether c2 lies on H1 or only on H2 is unobserved (st.on_way absent for c2): whether o came from a different highway is unknown. -/
def blindTrace : Trace := crossingTrace world []

/-- s alone, entering x at sample 22 and continuing into x until sample 25. -/
def aloneTrace (devs : List Device) : Trace :=
  Build.trace 26 0 ms50 fun k t => Build.scene t (some 1) [sAt 22 k] world devs

/-- `no_effect_1_target` (not_applicable): An installed, uncovered traffic signal head governing c1 shows dark (dev.inoperative) as s enters x: NRS_484B_250_4_o1 applies to s; x is controlled by the signal head, so this node does not apply. -/
def no_effect_1_targetTrace : Trace := aloneTrace [darkHeadOnC1]

/-- `no_effect_1_node` (compliant): Uncontrolled x, no signal head in the scene, no other vehicle: s enters x from c1; this node applies and is complied with, NRS_484B_250_4_o1 does not apply. -/
def no_effect_1_nodeTrace : Trace := aloneTrace []

/-- s approaches on c1, halts with its front 0.1 m short of x (samples 10–30), then enters x at 31. -/
def sHaltThenGo (k : Nat) : RoadUser :=
  if k ≤ 10 then car 1 250 (-960 + 25 * (k : Int)) Build.north (if k < 10 then mps 5 else Q.zero)
  else if k ≤ 30 then car 1 250 (-710) Build.north Q.zero
  else car 1 250 (-710 + 25 * ((k : Int) - 30)) Build.north (mps 5)

/-- `no_effect_2_target` (not_applicable): As no_effect_1_target, with s proceeding into x after halting: NRS_484B_250_4_o2 applies; this node does not (controlled intersection). -/
def no_effect_2_targetTrace : Trace :=
  Build.trace 35 0 ms50 fun k t => Build.scene t (some 1) [sHaltThenGo k] world [darkHeadOnC1]

/-- `no_effect_2_node` (compliant): As no_effect_1_node: this node applies with no vehicle in x; NRS_484B_250_4_o2 does not apply (no signal head). -/
def no_effect_2_nodeTrace : Trace := aloneTrace []

/-- s on c1 at a given lateral position (cm), entering x at sample 21. -/
def sOpp (xc : Int) (k : Nat) : RoadUser :=
  car 1 xc (-690 - 25 * (21 - (k : Int))) Build.north (mps 5)

/-- o straight south from c3 at x = -0.6 m, 5 m/s, yaw rate 0: out of x at sample 0 (rear edge
    of x at y = 5, its front at 5.15), entering x at sample 1; at sample 21 at (-0.6, 1.9), s at
    (1.1, -6.9): closest approach 1.7 m after 0.88 s. -/
def oStraight (k : Nat) : RoadUser :=
  Build.withKin (car 2 (-60) (715 - 25 * (k : Int)) Build.south (mps 5)) fun kn => { kn with yawRate := some Q.zero }

/-- tan 1.5°, to six decimals: the rational rotation below turns a heading by 3° (to 10⁻⁵°). -/
def tHalf : Q := Q.mk' 26186 1000000
def rotDen : Q := Q.add (Q.ofInt 1) (Q.mul tHalf tHalf)
def rotCos : Q := Q.div (Q.sub (Q.ofInt 1) (Q.mul tHalf tHalf)) rotDen
def rotSin : Q := Q.div (Q.mul (Q.ofInt 2) tHalf) rotDen
/-- The heading turned 3° to the left (exact unit vector in, exact unit vector out). -/
def rotL (h : Vec) : Vec :=
  (Q.sub (Q.mul rotCos h.1) (Q.mul rotSin h.2), Q.add (Q.mul rotSin h.1) (Q.mul rotCos h.2))
/-- The heading `j` samples after the entry: south turned left by 3° per sample. -/
def turnHeading : Nat → Vec
  | 0 => Build.south
  | j + 1 => rotL (turnHeading j)
/-- o's heading at sample k: south through its entry (sample 1), then turning 60 deg/s. -/
def turnHeadingAt (k : Nat) : Vec := turnHeading (k - 1)
/-- o's position at sample k: south on c3, then advancing 0.25 m per sample along its heading. -/
def turnPos : Nat → Vec
  | 0 => (cm (-250), cm 715)
  | 1 => (cm (-250), cm 690)
  | k + 2 =>
    let p := turnPos (k + 1)
    let h := turnHeadingAt (k + 2)
    (Q.add p.1 (Q.mul (Units.ratio 1 4) h.1), Q.add p.2 (Q.mul (Units.ratio 1 4) h.2))

/-- o turning left from c3: 60 deg/s from sample 2 on, 60 deg since its entry at sample 21, there at
    about (0.0, 2.8) heading about (0.87, -0.5); s at (3.5, -6.9): closest approach about 1.8 m after
    about 1.2 s. -/
def oTurning (k : Nat) : RoadUser :=
  Build.withKin (Build.user 2 [.motorVehicle] (turnPos k) (turnHeadingAt k) (mps 5) (m 2, m 1, cm 75))
    fun kn => { kn with yawRate := some (if k ≤ 1 then Q.zero else Units.degrees 60) }

def opposedTrace (turning : Bool) (ind : TurnIndicatorState) (hand : HandSignal) (sIntent : Bool) : Trace :=
  Build.trace 22 0 ms50 fun k t =>
    Build.scene t (some 1)
      [ if turning then sOpp 350 k else sOpp 110 k
      , Build.withSignals (if turning then oTurning k else oStraight k)
          fun g => { g with turnIndicator := some ind, handSignal := some hand } ]
      world []
      (intents := [{ vehicle := 1, target := xI, values := [("int.left_turn", sIntent)] }])

-- branch_1 (not_applicable): as forbid, but a yield sign governs x itself: x is controlled.
def branch1Trace : Trace := crossingTrace world [yieldOnX]
-- branch_2 (compliant): o comes from the opposed approach c3 (another highway) showing its left
-- turn indicator: the exception lifts the duty toward it.
def branch2Trace : Trace := opposedTrace false .left .noSignal false
-- branch_3 (compliant): as branch_2, o giving a left hand signal instead.
def branch3Trace : Trace := opposedTrace false .off .left false
-- branch_4 (compliant): as branch_2, o signalling nothing but turning left 60 deg since its entry.
def branch4Trace : Trace := opposedTrace true .off .noSignal false
-- branch_5 (compliant): as branch_2, o signalling nothing, s's declared intention a left turn at x.
def branch5Trace : Trace := opposedTrace false .off .noSignal true
-- branch_6 (violated): opposed approaches, nobody intending or making a left turn: the duty stands.
def branch6Trace : Trace := opposedTrace false .off .noSignal false
-- branch_7 (violated): as forbid, both approaches recorded as directed roadway segments (no lanes).
def branch7Trace : Trace := crossingTrace roadwayWorld []

/-- A roadway segment (15) under lane c1, recorded as entering x; c1 itself recorded as entering no
    intersection. -/
def r1 : RegionId := 15
def worldRoadwayUnderLane : List Structure :=
  [ intersectionS
  , { Build.lane c1 (box 0 (-60) 5 (-5)) Build.north (entersNone := true) with ways := some [h1] }
  , { approach r1 (box 0 (-60) 5 (-5)) Build.north h1 with kind := .roadway }
  , c2S, c3S, e2S ] ++ highways
-- branch_8 (violated): s occupies lane c1, which enters no intersection, and the roadway segment
-- beneath it, which enters x: the roadway is s's approach carrier; o crossing from c2 is endangered.
def branch8Trace : Trace := crossingTrace worldRoadwayUnderLane []

/-- A second, uncontrolled intersection x2 (16) far to the north, approached through lane c6 (17)
    beside c1; s drives astride c1 and c6 (centre at x = 5 m), so it approaches x2 while it enters x. -/
def x2I : RegionId := 16
def c6 : RegionId := 17
def worldTwoJunctions : List Structure :=
  world ++
  [ { Build.rect x2I .intersection (m 5) (m 50) (m 15) (m 60) with ways := some [h1] }
  , { Build.lane c6 (box 5 (-60) 10 (-5)) Build.north (enters := some x2I) with ways := some [h1] } ]

def astrideTrace (devs : List Device) : Trace :=
  Build.trace 23 0 ms50 fun k t =>
    Build.scene t (some 1)
      [car 1 500 (-690 - 25 * (22 - (k : Int))) Build.north (mps 5), oCross k] worldTwoJunctions devs

def greenHeadOnX : Device := { Build.signal 33 [xI] [.circularGreen] with uncovered := some true }
def yieldOnC1 : Device := Build.sign 34 .yieldSign [c1]
-- branch_9 (compliant): s approaches uncontrolled x2 (the rule applies) while it enters x, which a
-- stop sign on c1 controls: no duty at x, so entering ahead of the crossing o breaks nothing.
def branch9Trace : Trace := astrideTrace [stopOnC1]
-- branch_10 (compliant): as branch_9, x controlled by an uncovered signal head governing x itself.
def branch10Trace : Trace := astrideTrace [greenHeadOnX]
-- branch_11 (compliant): as branch_9, x controlled by a yield sign governing c1.
def branch11Trace : Trace := astrideTrace [yieldOnC1]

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
  , witness "branch_1" branch1Trace .notApplicable
  , witness "branch_2" branch2Trace .compliant
  , witness "branch_3" branch3Trace .compliant
  , witness "branch_4" branch4Trace .compliant
  , witness "branch_5" branch5Trace .compliant
  , witness "branch_6" branch6Trace .violated
  , witness "branch_7" branch7Trace .violated
  , witness "branch_8" branch8Trace .violated
  , witness "branch_9" branch9Trace .compliant
  , witness "branch_10" branch10Trace .compliant
  , witness "branch_11" branch11Trace .compliant ]

end TrafficSpecWitness.NRS_484B_250_1
