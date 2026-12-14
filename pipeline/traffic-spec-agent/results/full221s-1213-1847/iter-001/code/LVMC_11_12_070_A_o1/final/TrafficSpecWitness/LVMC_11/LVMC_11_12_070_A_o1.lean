/-
  Witnesses for LVMC_11_12_070_A_o1.

  Geometry (all figures the witness's own; +x east, +y north, metres):
  - through highway h (region 20): the east-west way, x ∈ [-100, 100], y ∈ [-10, 10];
  - minor highway m (region 21): the north-south way, x ∈ [-10, 10], y ∈ [-100, 100];
  - intersection x (region 10): x, y ∈ [-10, 10], lying on h and m;
  - lane c (region 30): northbound lane of m, x ∈ [0, 5], y ∈ [-100, -10], entering x, on m;
    governed by a stop sign (device 50);
  - lane hw (region 31): eastbound lane of h, x ∈ [-100, -10], y ∈ [-5, 0], entering x, on h;
    governed by no device;
  - stop line (region 40): pavement-marked, marking c, y ∈ [-12, -11.5] across c.
  So h is the way with priority at x (its approach hw is not stop- or yield-controlled, c is).
  The subject s (track 1) is a motor vehicle, half-length 2 m, half-width 1 m; observations 1 s
  apart. Every trace ends at the observation at which s's body first reaches x, while s still
  occupies its approach lane.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_12_070_A_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_12_070_A_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def rX : RegionId := 10
def rH : RegionId := 20
def rM : RegionId := 21
def rC : RegionId := 30
def rHw : RegionId := 31
def rSl : RegionId := 40

def structures : List Structure :=
  [ Build.rect rH .highway (m (-100)) (m (-10)) (m 100) (m 10)
  , Build.rect rM .highway (m (-10)) (m (-100)) (m 10) (m 100)
  , { Build.rect rX .intersection (m (-10)) (m (-10)) (m 10) (m 10) with ways := some [rH, rM] }
  , { Build.lane rC [(m 0, m (-100)), (m 5, m (-100)), (m 5, m (-10)), (m 0, m (-10))] Build.north
        (enters := some rX) with ways := some [rM] }
  , { Build.lane rHw [(m (-100), m (-5)), (m (-10), m (-5)), (m (-10), m 0), (m (-100), m 0)] Build.east
        (enters := some rX) with ways := some [rH] }
  , { Build.rect rSl .stopLine (m 0) (m (-12)) (m 5) (cm (-1150)) with
        markedBy := some .pavement, entranceOf := [rC], entranceObserved := true, ways := some [rM] } ]

def devices : List Device :=
  [ Build.sign 50 .stopSign [rC] ]

def body : Q × Q × Q := (m 2, m 1, m 1)

/-- s northbound on c, centre at `y` (centimetres), at `v` m/s. -/
def onC (y : Int) (v : Int) : RoadUser :=
  Build.user 1 [.motorVehicle] (cm 250, cm y) Build.north (Units.metresPerSecond v) body

/-- s eastbound on hw, centre at `xc` (centimetres), at `v` m/s. -/
def onHw (xc : Int) (v : Int) : RoadUser :=
  Build.user 1 [.motorVehicle] (cm xc, cm (-250)) Build.east (Units.metresPerSecond v) body

/-- `forbid` (violated): A minor-road lane c entering intersection x is governed by a stop sign with a pavement stop line marking c; the cross road h has no stop or yield control, so h has priority at x. s drives on c and enters x without being at rest at any observation on the approach: LVMC_11_20_040 is violated, so this node is violated. -/
def forbidTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ onC (-4000 + 1000 * (k : Int)) 10 ]
      structures
      devices

/-- s's motion in `permit`: (centre y in cm, speed m/s) per observation. It halts with its front
    10 cm short of the stop line for two observations, then enters x. -/
def permitMotion : List (Int × Int) :=
  [ (-3410, 8), (-2610, 6), (-2010, 4), (-1610, 2), (-1410, 0), (-1410, 0), (-1150, 3) ]

/-- `permit` (compliant): Same scene; s comes to rest within the stop-point tolerance short of the stop line, then enters x: LVMC_11_20_040 is complied with. -/
def permitTrace : Trace :=
  Build.trace 7 0 (Units.seconds 1) fun k t =>
    let (y, v) := permitMotion.getD k (-1150, 3)
    Build.scene t (some 1)
      [ onC y v ]
      structures
      devices

/-- `idle` (not_applicable): s travels on a lane of h itself (the through highway), which enters x and is governed by no stop or yield device: s is not at an entrance to the through highway. -/
def idleTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ onHw (-4000 + 1000 * (k : Int)) 10 ]
      structures
      devices

/-- `blind` (unknown): Same as forbid, but the source does not record which intersection s's lane enters: whether s is at the entrance cannot be decided. -/
def blindTrace : Trace := forbidTrace

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_12_070_A_o1"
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
  , witness "blind" blindTrace (.unknown []) ["st.lane_enters"] ]

end TrafficSpecWitness.LVMC_11_12_070_A_o1
