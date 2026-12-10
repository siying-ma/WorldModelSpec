/-
  Witnesses for LVMC_11_12_070_B.

  Geometry (every figure is the witness's own and appears nowhere in the rule):
  - intersection x (10): the square (-10,-10)–(10,10), on both highways h (20) and h2 (21);
  - through highway h (20): east–west, (-400,-10)–(400,10); its eastbound lane hE (30),
    (-400,-10)–(-10,0), enters x and lies on h; no device governs it;
  - minor highway h2 (21): north–south, (-10,-300)–(10,300); its northbound lane mN (31),
    (0,-300)–(10,-10), enters x and lies on h2; a stop sign (1) governs mN, so h is the way with
    priority at x;
  - branch_3 replaces hE by an eastbound one-way roadway hR (32), (-400,-10)–(-10,10), recorded as
    an approach entering x, with no lane of h.
  Bodies: motor vehicles of half-length 2.5 m, half-width 1 m. s (track 1) drives east at y = -5;
  w (track 2) drives north at x = 5.
  forbid / permit / blind: 5 s between observations; w at y = -16, -10, -4, 2, 8 (, 14) at 1.2 m/s
  enters x at the second observation; s at 10 m/s is then 148.5 m short of x (beyond its speed
  times any plausible critical gap, 14.85 s). In forbid s enters x at the fifth observation
  (x = -11) while w is still in x; in permit s slows and enters x at the sixth, after w left x.
  branch_1: 1 s steps; w enters x when s is 8.5 m short of x at 10 m/s (within its speed times the
  gap), so w's entry violates LVMC_11_12_070_A_o2; s enters x the next second while w is in x.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_12_070_B
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_12_070_B

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1, the other vehicle w ↦ 2

def box (x0 y0 x1 y1 : Int) : List Vec := [(m x0, m y0), (m x1, m y0), (m x1, m y1), (m x0, m y1)]

def car (id : TrackId) (p : Vec) (hd : Vec) (v : Q) : RoadUser :=
  Build.user id [.motorVehicle] p hd v (cm 250, m 1, cm 75)

def interX : Structure := { Build.rect 10 .intersection (m (-10)) (m (-10)) (m 10) (m 10) with ways := some [20, 21] }
def hwyH : Structure := Build.rect 20 .highway (m (-400)) (m (-10)) (m 400) (m 10)
def hwyH2 : Structure := Build.rect 21 .highway (m (-10)) (m (-300)) (m 10) (m 300)
def laneHE : Structure := { Build.lane 30 (box (-400) (-10) (-10) 0) Build.east (enters := some 10) with ways := some [20] }
def laneMN : Structure := { Build.lane 31 (box 0 (-300) 10 (-10)) Build.north (enters := some 10) with ways := some [21] }
/-- The eastbound half of h's roadway, recorded as a directed approach segment entering x. -/
def roadHR : Structure :=
  { Build.rect 32 .roadway (m (-400)) (m (-10)) (m (-10)) (m 0) with
      lane := some { direction := some Build.east, entersIntersection := some 10 }
      ways := some [20] }
/-- A westbound lane of h leaving x, recorded as entering no intersection. -/
def laneHW : Structure :=
  { Build.lane 33 (box (-400) 0 (-10) 10) Build.west (entersNone := true) with ways := some [20] }

def structures : List Structure := [interX, hwyH, hwyH2, laneHE, laneMN]
def structuresRoadway : List Structure := [interX, hwyH, hwyH2, roadHR, laneHW, laneMN]
def devices : List Device := [Build.sign 1 .stopSign [31]]

/-- w crossing slowly from mN, one observation every 5 s. -/
def wSlow (k : Nat) : RoadUser := car 2 (m 5, m (-16 + 6 * (k : Int))) Build.north (cm 120)

/-- s on h, 50 m per 5 s step, entering x at the fifth observation. -/
def sFast (k : Nat) : RoadUser := car 1 (m (-211 + 50 * (k : Int)), m (-5)) Build.east (m 10)

/-- `forbid` (violated): A stop sign governs minor lane c' entering x; h is the priority way. w entered x from c' when no vehicle on h was within its speed times p.yield_critical_gap of x (LVMC_11_12_070_A_o2 complied with); w is still in x crossing; s, on a lane of h, enters x. -/
def forbidTrace : Trace :=
  Build.trace 5 0 (Units.seconds 5) fun k t =>
    Build.scene t (some 1) [sFast k, wSlow k] structures devices

/-- s slows: x positions and speeds per observation. -/
def permitSX : Nat → Int
  | 0 => -211 | 1 => -161 | 2 => -111 | 3 => -61 | 4 => -31 | _ => -11
def permitSV : Nat → Q
  | 0 => m 10 | 1 => m 10 | 2 => m 10 | 3 => m 8 | 4 => m 5 | _ => m 4

/-- `permit` (compliant): Same, but s slows on its lane of h and enters x only after w has left x. -/
def permitTrace : Trace :=
  Build.trace 6 0 (Units.seconds 5) fun k t =>
    Build.scene t (some 1)
      [car 1 (m (permitSX k), m (-5)) Build.east (permitSV k), wSlow k] structures devices

/-- `idle` (not_applicable): s is on the minor lane c' itself, not on the through highway. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [car 1 (m 5, m (-40 + 2 * (k : Int))) Build.north (m 2)] structures devices

/-- `blind` (unknown): As forbid, but which intersection the carrier w came from enters is not recorded, so whether w came from an intersecting way and engaged LVMC_11_12_070_A_o2 is unknown. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): w entered x from c' while s on h was already within its speed times p.yield_critical_gap of x, violating LVMC_11_12_070_A_o2; w is in x and s enters x: w has not so yielded, so the duty does not concern it. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 1 (m (-31 + 10 * (k : Int)), m (-5)) Build.east (m 10)
      , car 2 (m 5, m (-16 + 6 * (k : Int))) Build.north (m 6) ]
      structures devices

/-- `branch_2` (compliant): No other road user is in the scene; s enters x from its lane of h. The duty binds s alone and is met. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [car 1 (m (-31 + 10 * (k : Int)), m (-5)) Build.east (m 10)] structures devices

/-- `branch_3` (violated): as forbid, but h's eastbound approach into x is a roadway segment
    recorded as an approach, with no eastbound lane; s rides on the centre line, also overlapping a
    westbound lane that enters no intersection: s's carrier is taken through the lanes-first guard. -/
def branch_3Trace : Trace :=
  Build.trace 5 0 (Units.seconds 5) fun k t =>
    Build.scene t (some 1)
      [car 1 (m (-211 + 50 * (k : Int)), m 0) Build.east (m 10), wSlow k] structuresRoadway devices

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_12_070_B"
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
  , witness "blind" blindTrace (.unknown []) ["st.lane_enters"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .violated ]

end TrafficSpecWitness.LVMC_11_12_070_B
