/-
  Witnesses for NRS_484B_257_1_o2.

  Geometry (metres, +x east, +y north), the witness's own figures:
  - intersection x (10): the square [-10, 10] × [-10, 10], lying on both highways;
  - through highway hMaj (1): [-60, 60] × [-10, 10], east–west; minor highway hMin (2):
    [-10, 10] × [-60, 60], north–south;
  - cS (11): northbound lane [0, 5] × [-60, -10] on hMin, entering x — the subject's approach;
  - cV (12): eastbound lane [-60, -10] × [-5, 0] on hMaj, entering x — the through approach.
  - Bodies: half-length 2, half-width 1, half-height 1.
  Four instants, 1 s apart (0 … 3000 ms). The subject s (track 1) drives north on x = 2.5:
  stop-sign runs stand still at k = 1 (y = −13), creep at k = 2 (y = −12.5, still outside x),
  and enter x at k = 3 (y = −10, 4 m/s). The other vehicle v (track 2) drives east on y = −2.5:
  in `forbid` at 4 m/s, entering x at k = 2 (x = −9) and at x = −5 at k = 3; both centres reach
  (2.5, −2.5) 1.875 s after k = 3 (closest centre distance 0 < 2.5 m, within 3 s). In the
  approaching branch v runs at 8 m/s and is at x = −12.5 at k = 3, outside x, 0.5 m from it
  (≤ 8 m/s × 5 s), again meeting s's centre after 1.875 s.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_257_1_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_257_1_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mps (n : Int) : Q := Units.metresPerSecond n

-- Binders ↦ tracks: s ↦ 1

def hMaj : RegionId := 1
def hMin : RegionId := 2
def xId : RegionId := 10
def cS : RegionId := 11
def cV : RegionId := 12

def structures : List Structure :=
  [ Build.rect hMaj .highway (m (-60)) (m (-10)) (m 60) (m 10)
  , Build.rect hMin .highway (m (-10)) (m (-60)) (m 10) (m 60)
  , { Build.rect xId .intersection (m (-10)) (m (-10)) (m 10) (m 10) with ways := some [hMaj, hMin] }
  , { Build.lane cS [(m 0, m (-60)), (m 5, m (-60)), (m 5, m (-10)), (m 0, m (-10))] Build.north
        (enters := some xId) with ways := some [hMin] }
  , { Build.lane cV [(m (-60), m (-5)), (m (-10), m (-5)), (m (-10), m 0), (m (-60), m 0)] Build.east
        (enters := some xId) with ways := some [hMaj] } ]

def ext : Q × Q × Q := (m 2, m 1, m 1)

def sAt (y : Q) (speed : Q) : RoadUser := Build.user 1 [.motorVehicle] (cm 250, y) Build.north speed ext
def vAt (xp : Q) (speed : Q) : RoadUser := Build.user 2 [.motorVehicle] (xp, cm (-250)) Build.east speed ext

/-- s on a stop-sign approach: moving, at rest at k = 1, creeping at k = 2, inside x at k = 3. -/
def sStop : Nat → RoadUser
  | 0 => sAt (m (-15)) (mps 4)
  | 1 => sAt (m (-13)) (mps 0)
  | 2 => sAt (cm (-1250)) (mps 1)
  | _ => sAt (m (-10)) (mps 4)

/-- s on a yield-sign approach: never at rest, decelerating at 1 m/s² at k = 1 on cS. -/
def sYield (k : Nat) : RoadUser :=
  let (y, sp, a) : Q × Q × Q := match k with
    | 0 => (m (-22), mps 6, Units.metresPerSecondSq (-2))
    | 1 => (m (-17), mps 4, Units.metresPerSecondSq (-1))
    | 2 => (cm (-1350), mps 3, Units.metresPerSecondSq 1)
    | _ => (m (-10), mps 4, Units.metresPerSecondSq 1)
  Build.withKin (sAt y sp) fun kn => { kn with accelLongitudinal := some a }

/-- v entering x from the through approach at k = 2, in x at k = 3. -/
def vEntered (k : Nat) : List RoadUser :=
  [vAt (m (-17 + 4 * (Int.ofNat k))) (mps 4)]

/-- v approaching x on the through approach, outside x throughout. -/
def vApproaching (k : Nat) : List RoadUser :=
  [vAt (cm (-3650 + 800 * (Int.ofNat k))) (mps 8)]

def noOthers (_k : Nat) : List RoadUser := []

def stopSign : Device := Build.sign 100 .stopSign [cS]
def yieldSign : Device := Build.sign 100 .yieldSign [cS]
def policeAt (r : RegionId) : Device :=
  { Build.device 101 .humanDirection [r] with humanRole := some .policeOfficer, humanIndication := some .proceed }
def greenSignal : Device :=
  { Build.signal 102 [cS] [.circularGreen] with uncovered := some true, inoperative := some false }

def mkTrace (subj : Nat → RoadUser) (others : Nat → List RoadUser) (devices : List Device)
    (structs : List Structure := structures) : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) (subj k :: others k) structs devices

/-- A second, overlapping junction for the branches where one selection is excepted and another
    is not: intersection x1 (20), [0, 5] × [-10, -6] on hMin only, entered by cS2 (13), a carrier
    drawn over cS on hMin. x1 has no approach of hMaj, so no way has priority there. -/
def x1Id : RegionId := 20
def cS2 : RegionId := 13
def twoJunctions : List Structure :=
  structures ++
  [ { Build.rect x1Id .intersection (m 0) (m (-10)) (m 5) (m (-6)) with ways := some [hMin] }
  , { Build.lane cS2 [(m 0, m (-60)), (m 5, m (-60)), (m 5, m (-10)), (m 0, m (-10))] Build.north
        (enters := some x1Id) with ways := some [hMin] } ]
def stopSignBoth : Device := Build.sign 100 .stopSign [cS, cS2]

/-- `forbid` (violated): s comes to rest at the stop line of its stop-sign approach, then moves across intersection x while v, which entered x from the through highway, crosses its path: their centres approach within the conflict horizon below the conflict clearance. -/
def forbidTrace : Trace := mkTrace sStop vEntered [stopSign]

/-- `permit` (compliant): s comes to rest at its stop line and crosses x; no other road user is in the scene. -/
def permitTrace : Trace := mkTrace sStop noOthers [stopSign]

/-- `idle` (not_applicable): No stop or yield sign governs s's approach lane; s crosses x. -/
def idleTrace : Trace := mkTrace sStop vEntered []

/-- `blind` (unknown): As in forbid, but whether v's entry carrier lies on the through highway is not observed. -/
def blindTrace : Trace := mkTrace sStop vEntered [stopSign]

/-- `branch_1` (violated): a yield sign alone governs cS; s slows (never stops) on cS, then
    crosses x into v's path, v having entered x from the through highway. -/
def branch1Trace : Trace := mkTrace sYield vEntered [yieldSign]

/-- `branch_2` (violated): as in forbid, but v has not entered x: it approaches on the through
    highway within the critical headway, on a collision course with s. -/
def branch2Trace : Trace := mkTrace sStop vApproaching [stopSign]

/-- `branch_3` (not_applicable): as in forbid, with a police officer directing traffic at x. -/
def branch3Trace : Trace := mkTrace sStop vEntered [stopSign, policeAt xId]

/-- `branch_4` (not_applicable): as in forbid, with a police officer directing traffic on cS. -/
def branch4Trace : Trace := mkTrace sStop vEntered [stopSign, policeAt cS]

/-- `branch_5` (not_applicable): as in forbid, with a traffic signal showing circular green
    operating for cS's entry into x. -/
def branch5Trace : Trace := mkTrace sStop vEntered [stopSign, greenSignal]

/-- `branch_6` (compliant): as in forbid, with x1 and cS2 added; a police officer directs
    traffic on cS, so the selection (x, cS) is excepted and v's conflict at x raises no duty; the
    selection (x1, cS2) engages the rule, and at x1 no way has priority. -/
def branch6Trace : Trace := mkTrace sStop vEntered [stopSignBoth, policeAt cS] twoJunctions

/-- `branch_7` (compliant): as branch_6, the police officer directing traffic at x instead. -/
def branch7Trace : Trace := mkTrace sStop vEntered [stopSignBoth, policeAt xId] twoJunctions

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_257_1_o2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, 3000)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.on_way"]
  , witness "branch_1" branch1Trace .violated
  , witness "branch_2" branch2Trace .violated
  , witness "branch_3" branch3Trace .notApplicable
  , witness "branch_4" branch4Trace .notApplicable
  , witness "branch_5" branch5Trace .notApplicable
  , witness "branch_6" branch6Trace .compliant
  , witness "branch_7" branch7Trace .compliant ]

end TrafficSpecWitness.NRS_484B_257_1_o2
