/-
  Witnesses for LVMC_11_12_070_A_o2.

  Geometry (every figure is the witness's own and appears nowhere in the rule):
  - Intersection x (region 10): the square [-5, 5] × [-5, 5], lying on the main street hMain
    (region 1, [-400, 400] × [-5, 5]) and the side street hSide (region 2, [-5, 5] × [-100, 100]).
  - Main-street approach cM (lane 20): eastbound, [-400, -5] × [-5, 0], on hMain, enters x; no device.
  - Side-street approach cS (lane 30): northbound, [0, 5] × [-100, -5], on hSide, enters x.
  - Opposite side-street approach cS2 (lane 31): southbound, [-5, 0] × [5, 100], on hSide, enters x.
  - Stop sign 100 governs cS and cS2: hMain is the priority way at x, hSide is not.
  - s (track 1, motor vehicle, half extents 2 × 1 × 1 m) runs north on cS at x = 3.5 m:
    y = -15, -8, -1 at t = 0, 1, 2 s (7 m/s); at t = 1 s its body [-10, -6] is on cS only, at
    t = 2 s its body [-3, 1] is inside x only (it enters x, having come from cS). In idle it stands
    at y = -12.
  - v (track 2, motor vehicle, same extents). Reading: p.yield_critical_gap = 5 s.
    forbid: on cM at y = -2.5, x = -60, -45, -30, 15 m/s; at t = 2 s its body is 23 m from x,
      well under 15 × 5 = 75 m.
    permit: x = -210, -195, -180, 15 m/s; 173 m from x, well over 75 m.
    blind: x = -90, -75, -60 (53 m from x), its speed not reported.
    branch_1: x = -12, -6, 0 at 6 m/s: on cM, then across cM and x, then inside x only.
    branch_3: on cS2 at x = -2.5, y = 30, 20, 10, southbound at 10 m/s (3 m from x at t = 2 s).
  Instants judged: t = 1 s and 2 s (each with an observation before it).
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_12_070_A_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_12_070_A_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def hMain : Structure := { Build.rect 1 .highway (m (-400)) (m (-5)) (m 400) (m 5) with ways := none }
def hSide : Structure := { Build.rect 2 .highway (m (-5)) (m (-100)) (m 5) (m 100) with ways := none }

def xInt : Structure :=
  { Build.rect 10 .intersection (m (-5)) (m (-5)) (m 5) (m 5) with ways := some [1, 2] }

def cM : Structure :=
  { Build.lane 20 [(m (-400), m (-5)), (m (-5), m (-5)), (m (-5), m 0), (m (-400), m 0)] Build.east
      (enters := some 10) with ways := some [1] }

def cS : Structure :=
  { Build.lane 30 [(m 0, m (-100)), (m 5, m (-100)), (m 5, m (-5)), (m 0, m (-5))] Build.north
      (enters := some 10) with ways := some [2] }

def cS2 : Structure :=
  { Build.lane 31 [(m (-5), m 5), (m 0, m 5), (m 0, m 100), (m (-5), m 100)] Build.south
      (enters := some 10) with ways := some [2] }

def structures : List Structure := [hMain, hSide, xInt, cM, cS, cS2]

def stopSign : Device := Build.sign 100 .stopSign [30, 31]

def body : Q × Q × Q := (m 2, m 1, m 1)

/-- s on cS at the given northing. -/
def sAt (y : Q) (speed : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (cm 350, y) Build.north speed body

/-- s approaching and entering x: y = -15, -8, -1; at t = 1 s its body lies on cS only, at
    t = 2 s inside x only, so the entry reads its occupancy of x since its occupancy of cS. -/
def sEntering (k : Nat) : RoadUser :=
  sAt (m (-15 + 7 * (Int.ofNat k))) (Units.metresPerSecond 7)

/-- v eastbound on the main street at y = -2.5. -/
def vMain (x : Q) (speed : Q) : RoadUser :=
  Build.user 2 [.motorVehicle] (x, cm (-250)) Build.east speed body

def mkTrace (users : Nat → List RoadUser) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) (users k) structures [stopSign]

/-- `forbid` (violated): s enters x from a stop-controlled side-street lane while vehicle v, on a main-street lane entering x, is close enough that its distance to x is below its speed times the critical gap. -/
def forbidTrace : Trace :=
  mkTrace fun k => [sEntering k, vMain (m (-60 + 15 * (Int.ofNat k))) (Units.metresPerSecond 15)]

/-- `permit` (compliant): The same scene with v far up the main street, its distance to x well above its speed times the critical gap. -/
def permitTrace : Trace :=
  mkTrace fun k => [sEntering k, vMain (m (-210 + 15 * (Int.ofNat k))) (Units.metresPerSecond 15)]

/-- `idle` (not_applicable): s stands on the stop-controlled lane short of x and does not enter it. -/
def idleTrace : Trace :=
  mkTrace fun k => [sAt (m (-12)) Q.zero, vMain (m (-60 + 15 * (Int.ofNat k))) (Units.metresPerSecond 15)]

/-- `blind` (unknown): s enters x while v is on a main-street lane entering x at a moderate distance and the source does not report v's speed. -/
def blindTrace : Trace :=
  mkTrace fun k => [sEntering k, vMain (m (-90 + 15 * (Int.ofNat k))) (Units.metresPerSecond 15)]

/-- `branch_1` (violated): v came into x from a main-street lane and is still crossing it when s enters x. -/
def branch_1Trace : Trace :=
  mkTrace fun k => [sEntering k, vMain (m (-12 + 6 * (Int.ofNat k))) (Units.metresPerSecond 6)]

/-- `branch_2` (compliant): s enters x from the stop-controlled lane with no other road user in the scene. -/
def branch_2Trace : Trace :=
  mkTrace fun k => [sEntering k]

/-- `branch_3` (compliant): The only other vehicle is close on the opposite stop-controlled side-street approach, not on the through highway: it is not one s yields to under this node. -/
def branch_3Trace : Trace :=
  mkTrace fun k =>
    [ sEntering k
    , Build.user 2 [.motorVehicle] (cm (-250), m (30 - 10 * (Int.ofNat k))) Build.south
        (Units.metresPerSecond 10) body ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_12_070_A_o2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (1000, 2000)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.speed"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant ]

end TrafficSpecWitness.LVMC_11_12_070_A_o2
