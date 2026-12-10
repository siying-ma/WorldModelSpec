/-
  Witnesses for NRS_484B_250_2.

  The map (the same in every scene of every trace):
  - intersection 10: the square (-5,-5)–(5,5), on highways 20, 21, 22;
  - lane 14: x 0..5, y -60..-30, northbound, enters no intersection, leads to lane 11, on highway 20;
  - lane 11: x 0..5, y -30..-5, northbound, the subject's approach to 10, on highway 20 (south street);
  - lane 12: x 5..60, y 0..5, westbound, an approach to 10, on highway 21 (east street);
  - lane 13: x 0..12, y 6..40, direction (-7,-24) (nearly southbound: cosine -0.96 against
    north), an approach to 10, on highway 22 (a north-north-east street);
  - highways 20 (x -5..5), 21 (y -5..5), 22 (x 0..12, y 5..40).
  Bodies: half-length 2 m, half-width 1 m. The subject s (track 1) drives north in lane 11 at
  5 m/s; at 1 s spacing its footprint first overlaps 10 at t = 2 s (centre y = -6, previous -11).
  The other vehicle v (track 2):
  - forbid/blind: from the east in lane 12 at 5 m/s, at (9, 2.5) when s enters: 2 m from 10
    (≤ 5 m/s × 2 s), on s's right (lateral -6.5 m); closest approach after 1.5 s at 1.41 m.
  - branch_6..9: from lane 13 heading (-0.28,-0.96) at 5 m/s, at (5, 11) when s enters: about
    3.8 m from 10, on s's right (lateral -2.5 m), closest approach after 1.74 s at about 0.07 m;
    the carriers' directions have a dot product of -0.96.
  - branch_11 (50 ms spacing): v enters 10 at 0.25 s from lane 13, turns left at 200 deg/s
    (150 deg by 1 s) and stands at (3.5, 1) when s enters at 1 s (centre y -6.9).
  - branch_12: from the east at 2 m/s, enters 10 at 1 s, at (4, 2.5) when s enters at 2 s;
    closest approach after 1.57 s at 1.77 m.
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_250_2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_250_2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mps (n : Int) : Q := Units.metresPerSecond n

-- Binders ↦ tracks: s ↦ 1

def car : List RoadUserClass := [.motorVehicle]
def ext : Q × Q × Q := (m 2, m 1, m 1)

def structures : List Structure :=
  [ { Build.rect 10 .intersection (m (-5)) (m (-5)) (m 5) (m 5) with ways := some [20, 21, 22] }
  , { Build.lane 14 [(m 0, m (-60)), (m 5, m (-60)), (m 5, m (-30)), (m 0, m (-30))] Build.north
        (leadsTo := some [11]) (entersNone := true) with ways := some [20] }
  , { Build.lane 11 [(m 0, m (-30)), (m 5, m (-30)), (m 5, m (-5)), (m 0, m (-5))] Build.north
        (enters := some 10) with ways := some [20] }
  , { Build.lane 12 [(m 5, m 0), (m 60, m 0), (m 60, m 5), (m 5, m 5)] Build.west
        (enters := some 10) with ways := some [21] }
  , { Build.lane 13 [(m 0, m 6), (m 12, m 6), (m 12, m 40), (m 0, m 40)] (m (-7), m (-24))
        (enters := some 10) with ways := some [22] }
  , Build.rect 20 .highway (m (-5)) (m (-60)) (m 5) (m 60)
  , Build.rect 21 .highway (m (-60)) (m (-5)) (m 60) (m 5)
  , Build.rect 22 .highway (m 0) (m 5) (m 12) (m 40) ]

/-- A second map for branch_13/14: the junction is recorded as two intersection regions on the
    same square, 10 and 15; lane 11 is an approach to 10, lane 16 (the same strip) an approach to
    15, and the east lane 17 an approach to 15 only. -/
def structures2 : List Structure :=
  [ { Build.rect 10 .intersection (m (-5)) (m (-5)) (m 5) (m 5) with ways := some [20, 21] }
  , { Build.rect 15 .intersection (m (-5)) (m (-5)) (m 5) (m 5) with ways := some [20, 21] }
  , { Build.lane 14 [(m 0, m (-60)), (m 5, m (-60)), (m 5, m (-30)), (m 0, m (-30))] Build.north
        (leadsTo := some [11, 16]) (entersNone := true) with ways := some [20] }
  , { Build.lane 11 [(m 0, m (-30)), (m 5, m (-30)), (m 5, m (-5)), (m 0, m (-5))] Build.north
        (enters := some 10) with ways := some [20] }
  , { Build.lane 16 [(m 0, m (-30)), (m 5, m (-30)), (m 5, m (-5)), (m 0, m (-5))] Build.north
        (enters := some 15) with ways := some [20] }
  , { Build.lane 17 [(m 5, m 0), (m 60, m 0), (m 60, m 5), (m 5, m 5)] Build.west
        (enters := some 15) with ways := some [21] }
  , Build.rect 20 .highway (m (-5)) (m (-60)) (m 5) (m 60)
  , Build.rect 21 .highway (m (-60)) (m (-5)) (m 60) (m 5) ]

def mk (t : Timestamp) (users : List RoadUser) (devices : List Device := [])
    (intents : List DeclaredIntent := []) (sts : List Structure := structures) : Scene :=
  Build.scene t (some 1) users sts devices (intents := intents)

/-- s, 1 s spacing: centre y = -16, -11, -6; enters 10 at k = 2. -/
def sAt (k : Nat) : RoadUser :=
  Build.user 1 car (cm 250, m (-16 + 5 * (k : Int))) Build.north (mps 5) ext

/-- v from the east at 5 m/s: centre x = 19, 14, 9 (outside 10 throughout). -/
def vEast (k : Nat) : RoadUser :=
  Build.user 2 car (m (19 - 5 * (k : Int)), cm 250) Build.west (mps 5) ext

def hDiag : Vec := (Units.ratio (-7) 25, Units.ratio (-24) 25)

/-- v from lane 13 at 5 m/s: (7.8, 20.6), (6.4, 15.8), (5, 11). -/
def vDiag (k : Nat) : RoadUser :=
  let j : Int := 2 - (k : Int)
  Build.user 2 car (cm (500 + 140 * j), cm (1100 + 480 * j)) hDiag (mps 5) ext

def tr3 (f : Nat → Timestamp → Scene) : Trace := Build.trace 3 0 (Units.seconds 1) f

/-- `forbid` (violated): At an intersection x no device controls, s approaches from the south street and v from the east street, v on s's right; both reach x within the arrival window and s enters first on a conflicting path (closest approach within the horizon below the clearance). -/
def forbidTrace : Trace := tr3 fun k t => mk t [sAt k, vEast k]

/-- `permit` (compliant): s enters the uncontrolled intersection x; no other road user is in the scene. -/
def permitTrace : Trace := tr3 fun k t => mk t [sAt k]

/-- `idle` (not_applicable): s drives along a road segment and enters no intersection during the recording. -/
def idleTrace : Trace :=
  tr3 fun k t => mk t [Build.user 1 car (cm 250, m (-50 + 5 * (k : Int))) Build.north (mps 5) ext]

/-- `blind` (unknown): As in forbid, but whether v's approach carrier lies on a different highway from s's carrier is not observed. -/
def blindTrace : Trace := forbidTrace

/-- s comes onto lane 11, halts at its end, then enters 10; the signal head governing lane 11 is
    installed, uncovered and dark (inoperative). -/
def darkSignal : Device :=
  { Build.signal 30 [11] [.dark] with inoperative := some true, uncovered := some true }

def haltThenEnter : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t =>
    let u := match k with
      | 0 => Build.user 1 car (cm 250, m (-36)) Build.north (mps 5) ext
      | 1 => Build.user 1 car (cm 250, m (-24)) Build.north (mps 5) ext
      | 2 => Build.user 1 car (cm 250, m (-11)) Build.north (mps 0) ext
      | 3 => Build.user 1 car (cm 250, m (-11)) Build.north (mps 0) ext
      | _ => Build.user 1 car (cm 250, m (-6)) Build.north (mps 5) ext
    mk t [u] [darkSignal]

/-- `no_effect_1_target` (not_applicable): s halts at the stop line of an intersection whose installed signal heads are all dark and enters it: NRS_484B_250_4_o1 applies to s; this node does not. -/
def no_effect_1_targetTrace : Trace := haltThenEnter

/-- `no_effect_1_node` (compliant): s enters an intersection no device controls, alone: this node applies; NRS_484B_250_4_o1 does not. -/
def no_effect_1_nodeTrace : Trace := permitTrace

/-- `no_effect_2_target` (not_applicable): s halts at the dark-signal intersection and enters it: NRS_484B_250_4_o2 applies to s; this node does not. -/
def no_effect_2_targetTrace : Trace := haltThenEnter

/-- `no_effect_2_node` (compliant): s enters an intersection no device controls, alone: this node applies; NRS_484B_250_4_o2 does not. -/
def no_effect_2_nodeTrace : Trace := permitTrace

/-- branch_1 (not_applicable): as forbid, a traffic signal head governs the intersection itself (ex1). -/
def branch1Trace : Trace := tr3 fun k t => mk t [sAt k, vEast k] [Build.signal 30 [10] [.circularGreen]]
/-- branch_2 (not_applicable): as forbid, a stop sign governs s's approach lane (ex1). -/
def branch2Trace : Trace := tr3 fun k t => mk t [sAt k, vEast k] [Build.sign 30 .stopSign [11]]
/-- branch_3 (not_applicable): as forbid, a stop sign governs the intersection (ex1). -/
def branch3Trace : Trace := tr3 fun k t => mk t [sAt k, vEast k] [Build.sign 30 .stopSign [10]]
/-- branch_4 (not_applicable): as forbid, a yield sign governs v's approach lane (ex1). -/
def branch4Trace : Trace := tr3 fun k t => mk t [sAt k, vEast k] [Build.sign 30 .yieldSign [12]]
/-- branch_5 (not_applicable): as forbid, a yield sign governs the intersection (ex1). -/
def branch5Trace : Trace := tr3 fun k t => mk t [sAt k, vEast k] [Build.sign 30 .yieldSign [10]]

/-- branch_6 (compliant): v approaches from the opposite direction (lane 13) showing a left turn
    indicator (ex2 with ex3 read through its signal). -/
def branch6Trace : Trace :=
  tr3 fun k t => mk t [sAt k, Build.withSignals (vDiag k) fun g => { g with turnIndicator := some .left }]
/-- branch_7 (compliant): as branch_6, v gives a left arm signal instead. -/
def branch7Trace : Trace :=
  tr3 fun k t => mk t [sAt k, Build.withSignals (vDiag k) fun g => { g with handSignal := some .left }]
/-- branch_8 (compliant): as branch_6 without v's signal; the source declares that s intends to
    turn left at the intersection (ex3). -/
def branch8Trace : Trace :=
  tr3 fun k t => mk t [sAt k, vDiag k] []
    [{ vehicle := 1, target := 10, values := [("int.left_turn", true)] }]
/-- branch_9 (violated): opposite directions but nobody turns left: v's indicator off, no arm
    signal, s declared not to intend a left turn. -/
def branch9Trace : Trace :=
  tr3 fun k t => mk t [sAt k, Build.withSignals (vDiag k) fun g =>
      { g with turnIndicator := some .off, handSignal := some .noSignal }] []
    [{ vehicle := 1, target := 10, values := [("int.left_turn", false)] }]
/-- branch_10 (violated): as forbid, v shows a left indicator; it does not approach from the
    opposite direction, so the exception does not lift the duty. -/
def branch10Trace : Trace :=
  tr3 fun k t => mk t [sAt k, Build.withSignals (vEast k) fun g => { g with turnIndicator := some .left }]

/-- branch_11 (compliant): v came from lane 13 into the intersection and is turning left within it
    (heading change since its entry well beyond the turn bound) when s enters (ex4). -/
def vTurn (k : Nat) : RoadUser :=
  if k ≤ 4 then
    Build.withKin (Build.user 2 car (m 5, m 9) hDiag (mps 5) ext) fun kn => { kn with yawRate := some (Units.degrees 0) }
  else
    let j : Int := (k : Int) - 4
    let back : Int := 20 - (k : Int)
    Build.withKin
      (Build.user 2 car (cm (350 + 5 * back), cm (100 + 30 * back))
        (Units.ratio (-14 + 4 * j) 2, Units.ratio (-48 + 3 * j) 2) (mps 0) ext)
      fun kn => { kn with yawRate := some (Units.degrees 200) }
def branch11Trace : Trace :=
  Build.trace 21 0 (Units.milliseconds 50) fun k t =>
    mk t [Build.user 1 car (cm 250, cm (-1190 + 25 * (k : Int))) Build.north (mps 5) ext, vTurn k]

/-- branch_12 (violated): v from the east entered the intersection 1 s before s, within the
    arrival window, and is still crossing on a conflicting path when s enters. -/
def branch12Trace : Trace :=
  tr3 fun k t => mk t [sAt k, Build.user 2 car (m (8 - 2 * (k : Int)), cm 250) Build.west (mps 2) ext]

/-- branch_13 (compliant): s enters the uncontrolled intersection 10 and, at the same instant, the
    intersection 15 that a traffic signal head governs; v, from the east, approaches 15 only. The
    duty arises at 10, where nobody is owed precedence; at 15 the signal lifts it (ex1). -/
def branch13Trace : Trace :=
  tr3 fun k t => mk t [sAt k, vEast k] [Build.signal 30 [15] [.circularGreen]] [] structures2
/-- branch_14 (compliant): as branch_13, a stop sign governing s's approach lane 16 into 15 lifts
    the duty there (ex1, through a carrier entering the intersection). -/
def branch14Trace : Trace :=
  tr3 fun k t => mk t [sAt k, vEast k] [Build.sign 30 .stopSign [16]] [] structures2

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (window : Option (Timestamp × Timestamp) := some (0, 2000)) : Scenario :=
  { name := name
    rule := "NRS_484B_250_2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := window
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.on_way"]
  , witness "no_effect_1_target" no_effect_1_targetTrace .notApplicable (window := some (0, 4000))
  , witness "no_effect_1_node" no_effect_1_nodeTrace .compliant
  , witness "no_effect_2_target" no_effect_2_targetTrace .notApplicable (window := some (0, 4000))
  , witness "no_effect_2_node" no_effect_2_nodeTrace .compliant
  , witness "branch_1" branch1Trace .notApplicable
  , witness "branch_2" branch2Trace .notApplicable
  , witness "branch_3" branch3Trace .notApplicable
  , witness "branch_4" branch4Trace .notApplicable
  , witness "branch_5" branch5Trace .notApplicable
  , witness "branch_6" branch6Trace .compliant
  , witness "branch_7" branch7Trace .compliant
  , witness "branch_8" branch8Trace .compliant
  , witness "branch_9" branch9Trace .violated
  , witness "branch_10" branch10Trace .violated
  , witness "branch_11" branch11Trace .compliant (window := some (0, 1000))
  , witness "branch_12" branch12Trace .violated
  , witness "branch_13" branch13Trace .compliant
  , witness "branch_14" branch14Trace .compliant ]

end TrafficSpecWitness.NRS_484B_250_2
