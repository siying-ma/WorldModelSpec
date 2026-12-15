/-
  Witnesses for LVMC_11_12_070_B.

  Geometry (every figure is the witness's own and appears nowhere in the rule):
  - highway h (region 10): east–west, x ∈ [-100, 100], y ∈ [-5, 5]; highway m (region 11):
    north–south, x ∈ [-5, 5], y ∈ [-100, 100].
  - intersection x (region 20): x ∈ [-5, 5], y ∈ [-5, 5], on both ways.
  - lane c_s (region 30) of h: eastbound, x ∈ [-60, -5], y ∈ [-5, 0], enters x.
  - lane c (region 31) of m: northbound, x ∈ [0, 5], y ∈ [-60, -5], enters x; a stop sign (device 40)
    governs it, so h has priority at x and m does not.
  - s (track 1) eastbound on c_s at y = -2.5; u (track 2) northbound on c at x = 2.5; both bodies
    half-length 2 m, half-width 1 m. One observation a second.
  - forbid: u at rest at (2.5, -8) (body clear of x), then moving at 2 m/s; at t = 2 s s, at 4 m/s,
    enters x at (-4, -2.5) while u, in x at (2.5, -6), closes on it: closest approach of the centres
    after 1.65 s at about 0.22 m, against a horizon of 3 s and a clearance of 2.5 m.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_12_070_B
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_12_070_B

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def hWay : Nat := 10
def mWay : Nat := 11
def xId : Nat := 20
def csId : Nat := 30
def cId : Nat := 31

def body : Q × Q × Q := (m 2, m 1, m 1)

def structures : List Structure :=
  [ Build.rect hWay .highway (m (-100)) (m (-5)) (m 100) (m 5)
  , Build.rect mWay .highway (m (-5)) (m (-100)) (m 5) (m 100)
  , { Build.rect xId .intersection (m (-5)) (m (-5)) (m 5) (m 5) with ways := some [hWay, mWay] }
  , { Build.lane csId [(m (-60), m (-5)), (m (-5), m (-5)), (m (-5), m 0), (m (-60), m 0)] Build.east
        (enters := some xId) with ways := some [hWay] }
  , { Build.lane cId [(m 0, m (-60)), (m 5, m (-60)), (m 5, m (-5)), (m 0, m (-5))] Build.north
        (enters := some xId) with ways := some [mWay] } ]

def stopSign : Device := Build.sign 40 .stopSign [cId]

/-- s eastbound on c_s, centre at (px, -2.5). -/
def sAt (px : Q) (v : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (px, cm (-250)) Build.east v body
/-- u northbound on c / in x, centre at (2.5, py). -/
def uAt (py : Q) (v : Q) : RoadUser :=
  Build.user 2 [.motorVehicle] (cm 250, py) Build.north v body

def sc (t : Timestamp) (users : List RoadUser) : Scene :=
  Build.scene t (some 1) users structures [stopSign]

/-- `forbid` (violated): Minor-road lane c with a stop sign enters x; cross road h has priority. u halts on c short of x, then starts toward x; s on a lane of h is approaching x, the centres of s and u come within the conflict clearance inside the horizon, and s enters x. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    match k with
    | 0 => sc t [sAt (m (-12)) (m 4), uAt (m (-8)) (m 0)]
    | 1 => sc t [sAt (m (-8)) (m 4), uAt (cm (-750)) (m 2)]
    | _ => sc t [sAt (m (-4)) (m 4), uAt (m (-6)) (m 2)]

/-- `permit` (compliant): Same scene; s slows on its lane of h and does not enter x until u has crossed and left x. -/
def permitTrace : Trace :=
  Build.trace 6 0 (Units.seconds 1) fun k t =>
    match k with
    | 0 => sc t [sAt (m (-14)) (m 4), uAt (m (-8)) (m 0)]
    | 1 => sc t [sAt (m (-10)) (m 0), uAt (cm (-750)) (m 2)]
    | 2 => sc t [sAt (m (-10)) (m 0), uAt (m (-6)) (m 2)]
    | 3 => sc t [sAt (m (-10)) (m 0), uAt (m (-2)) (m 4)]
    | 4 => sc t [sAt (m (-10)) (m 0), uAt (m 3) (m 4)]
    | _ => sc t [sAt (m (-4)) (m 4), uAt (m 10) (m 4)]

/-- `idle` (not_applicable): s is on the minor-road lane c (not on the through highway). -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    let py : Q := Q.add (m (-30)) (Q.mul (Q.ofInt (Int.ofNat k)) (m 4))
    sc t [Build.user 1 [.motorVehicle] (cm 250, py) Build.north (m 4) body]

/-- `blind` (unknown): As forbid, but the regions the stop sign governs are not observed, so which way has priority at x is unknown. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): s on a lane of h enters x with no other road user in the scene. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    match k with
    | 0 => sc t [sAt (m (-12)) (m 4)]
    | 1 => sc t [sAt (m (-8)) (m 4)]
    | _ => sc t [sAt (m (-4)) (m 4)]

/-- `branch_2` (compliant): As forbid, except that u never came to rest on c (it rolled toward x without halting): u has not so yielded, and s entering x violates nothing of this node. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    match k with
    | 0 => sc t [sAt (m (-12)) (m 4), uAt (m (-10)) (m 2)]
    | 1 => sc t [sAt (m (-8)) (m 4), uAt (m (-8)) (m 2)]
    | _ => sc t [sAt (m (-4)) (m 4), uAt (m (-6)) (m 2)]

/-- Roadway approach segments (no lane recorded on them): R_h (32) of h eastbound and R_m (33) of m
    northbound, each recorded as entering x; exit lanes W_h (34, westbound on h) and W_m (35,
    southbound on m) recorded as entering no intersection; lane N_m (36) of m southbound entering x.
    A stop sign governs R_m and N_m. -/
def roadwayStructures : List Structure :=
  [ Build.rect hWay .highway (m (-100)) (m (-5)) (m 100) (m 5)
  , Build.rect mWay .highway (m (-5)) (m (-100)) (m 5) (m 100)
  , { Build.rect xId .intersection (m (-5)) (m (-5)) (m 5) (m 5) with ways := some [hWay, mWay] }
  , { Build.rect 32 .roadway (m (-60)) (m (-5)) (m (-5)) (m 0) with
        lane := some { entersIntersection := some xId }, ways := some [hWay] }
  , { Build.rect 33 .roadway (m 0) (m (-60)) (m 5) (m (-5)) with
        lane := some { entersIntersection := some xId }, ways := some [mWay] }
  , { Build.lane 34 [(m (-60), m 0), (m (-5), m 0), (m (-5), m 5), (m (-60), m 5)] Build.west
        (entersNone := true) with ways := some [hWay] }
  , { Build.lane 35 [(m (-5), m (-60)), (m 0, m (-60)), (m 0, m (-5)), (m (-5), m (-5))] Build.south
        (entersNone := true) with ways := some [mWay] }
  , { Build.lane 36 [(m (-5), m 5), (m 0, m 5), (m 0, m 60), (m (-5), m 60)] Build.south
        (enters := some xId) with ways := some [mWay] } ]

def scR (t : Timestamp) (users : List RoadUser) : Scene :=
  Build.scene t (some 1) users roadwayStructures [Build.sign 41 .stopSign [33, 36]]

/-- `branch_3` (violated): approaches recorded as roadway segments, no lane entering x under either
    vehicle (each straddles an exit lane): u halts on R_m clear of x, then proceeds into x; s on R_h
    enters x in conflict with it. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    let sR (px : Q) : RoadUser := Build.user 1 [.motorVehicle] (px, cm (-50)) Build.east (m 4) body
    let uR (py : Q) (v : Q) : RoadUser := Build.user 2 [.motorVehicle] (cm 50, py) Build.north v body
    match k with
    | 0 => scR t [sR (m (-12)), uR (m (-9)) (m 0)]
    | 1 => scR t [sR (m (-8)), uR (m (-8)) (m 3)]
    | _ => scR t [sR (m (-4)), uR (m (-5)) (m 3)]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_12_070_B"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := (τ.head?.map (·.t)).bind fun a => (τ.getLast?.map (·.t)).map fun b => (a, b)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.governs"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .violated ]

end TrafficSpecWitness.LVMC_11_12_070_B
