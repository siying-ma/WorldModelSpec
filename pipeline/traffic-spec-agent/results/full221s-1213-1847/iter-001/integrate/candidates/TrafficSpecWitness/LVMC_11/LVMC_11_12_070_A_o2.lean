/-
  Witnesses for LVMC_11_12_070_A_o2.

  Geometry (the witness's own figures; none appears in the rule):
  - Through highway h (id 10): east–west, y ∈ [-5, 5]; minor highway m (id 11): north–south,
    x ∈ [-5, 5]. Intersection x (id 20): the square [-5, 5]², lying on both ways.
  - Lanes of h entering x: hE (id 30), eastbound, x ∈ [-200, -5], y ∈ [-5, 0]; hW (id 31),
    westbound, x ∈ [5, 200], y ∈ [0, 5]. Lane c of m (id 32), northbound, x ∈ [0, 5],
    y ∈ [-200, -5], enters x; a stop sign (device 1) governs c, so h has priority at x.
  - s (track 1), half-extent 2 × 1 m, centre x = 2.5 on c, northbound at 2 m/s: centre y = -10,
    -8, -6 at t = 0, 1, 2 s; at t = 2 s its footprint (y ∈ [-8, -4]) overlaps c and x: it enters x.
  - forbid: v (track 2) on hE eastbound at 4 m/s, centre y = -2.5, x = -6, -2, 2: at t = 0 it
    straddles hE and x, then stays in x; s enters x at t = 2 s while v is in x.
  - permit: s alone, at rest at y = -8 for two instants, then enters x.
  - idle: s on hE eastbound (a lane of h) entering x.
  - blind: forbid with dev.governs unobserved.
  - branch_1: v on hE at 8 m/s, centre x = -27.5, -19.5, -11.5 (never in x); at t = 2 s the
    relative position (-14, 3.5) is -1.75 × the relative velocity (8, -2): the centres meet at
    1.75 s (well inside 5 s) at distance 0 (well below 2.5 m).
  - branch_2: v on hE at 8 m/s, centre x = -106, -98, -90: closest approach at about 11 s, at
    about 19 m — beyond the critical gap and the clearance.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_12_070_A_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_12_070_A_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def hId : RegionId := 10
def mId : RegionId := 11
def xId : RegionId := 20
def hEId : RegionId := 30
def hWId : RegionId := 31
def cId : RegionId := 32
def dId : RegionId := 33
def r1Id : RegionId := 40
def r2Id : RegionId := 41

def box (x0 y0 x1 y1 : Int) : List Vec :=
  [(m x0, m y0), (m x1, m y0), (m x1, m y1), (m x0, m y1)]

def structures : List Structure :=
  [ Build.rect hId .highway (m (-200)) (m (-5)) (m 200) (m 5)
  , Build.rect mId .highway (m (-5)) (m (-200)) (m 5) (m 200)
  , { Build.rect xId .intersection (m (-5)) (m (-5)) (m 5) (m 5) with ways := some [hId, mId] }
  , { Build.lane hEId (box (-200) (-5) (-5) 0) Build.east (enters := some xId) with ways := some [hId] }
  , { Build.lane hWId (box 5 0 200 5) Build.west (enters := some xId) with ways := some [hId] }
  , { Build.lane cId (box 0 (-200) 5 (-5)) Build.north (enters := some xId) with ways := some [mId] }
  , { Build.lane dId (box (-5) 5 0 200) Build.south (enters := some xId) with ways := some [mId] } ]

/-- A two-way roadway beneath hE and hW's west part (R1, id 40) and one beneath m north of x
    (R2, id 41): the source records neither their entry nor the way they lie on. -/
def roadwayWest : Structure := Build.rect r1Id .roadway (m (-200)) (m (-5)) (m (-5)) (m 5)
def roadwayNorth : Structure := Build.rect r2Id .roadway (m (-5)) (m 5) (m 5) (m 200)

def devices : List Device := [ Build.sign 1 .stopSign [cId], Build.sign 2 .stopSign [dId] ]

def ext : Q × Q × Q := (m 2, m 1, m 1)

/-- s on c, northbound at 2 m/s, entering x at the third instant. -/
def sOnC (k : Nat) : RoadUser :=
  Build.user 1 [.motorVehicle] (cm 250, m (-10 + 2 * (Int.ofNat k))) Build.north (Units.metresPerSecond 2) ext

/-- v on hE (and then x), eastbound, centre x = x0 (cm) + speed (m/s) · k s. -/
def vEast (x0 speed : Int) (k : Nat) : RoadUser :=
  Build.user 2 [.motorVehicle] (cm (x0 + 100 * speed * (Int.ofNat k)), cm (-250)) Build.east
    (Units.metresPerSecond speed) ext

/-- `forbid` (violated): Minor-road lane c with a stop sign enters x; cross road h has priority. A vehicle v entered x from a lane of h and is crossing it; s, on c, enters x while v still occupies x. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [ sOnC k, vEast (-600) 4 k ] structures devices

/-- `permit` (compliant): Same intersection with no other road user in the scene: s halts, then enters x. The duty binds s alone and is met. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    let s :=
      if k < 2 then Build.user 1 [.motorVehicle] (cm 250, m (-8)) Build.north (Units.metresPerSecond 0) ext
      else Build.user 1 [.motorVehicle] (cm 250, m (-6)) Build.north (Units.metresPerSecond 2) ext
    Build.scene t (some 1) [ s ] structures devices

/-- `idle` (not_applicable): s travels on a lane of h (the through highway) into x: it is not at the entrance of an intersecting highway. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m (-10 + 2 * (Int.ofNat k)), cm (-250)) Build.east
          (Units.metresPerSecond 2) ext ]
      (structures ++ [roadwayWest]) devices

/-- `blind` (unknown): As forbid, but the regions the stop sign governs are not observed, so which way has priority at x is unknown. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (violated): No vehicle is in x; a vehicle v on a lane of h approaches x at speed such that the centres of s and v come within the conflict clearance inside the critical gap; s enters x. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [ sOnC k, vEast (-2750) 8 k ] structures devices

/-- `branch_2` (compliant): A vehicle v on a lane of h is far up the road, its closest approach to s lying beyond the critical gap; s enters x. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [ sOnC k, vEast (-10600) 8 k ] structures devices

/-- `branch_3` (compliant): a vehicle v stands across the mouth of the other minor approach d (on m,
    not the through highway) and x; s enters x. v entered x from no lane of h: no duty to it here. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sOnC k
      , Build.user 2 [.motorVehicle] (cm (-250), cm 550) Build.south (Units.metresPerSecond 0) ext ]
      structures devices

/-- `branch_4` (compliant): a vehicle v on the other minor approach d (on m) drives south towards x,
    its centre passing s's within the conflict clearance inside the critical gap; s enters x. v is
    not on the through highway: no duty to it here. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    let narrow : Q × Q × Q := (m 2, cm 80, m 1)
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (cm 90, m (-10 + 2 * (Int.ofNat k))) Build.north
          (Units.metresPerSecond 2) narrow
      , Build.user 2 [.motorVehicle] (cm (-90), m (18 - 5 * (Int.ofNat k))) Build.south
          (Units.metresPerSecond 5) narrow ]
      (structures ++ [roadwayNorth]) devices

/-- Branch 5's junction: x also lies on a third way k (id 12), whose diagonal lane f (id 34) from
    the south-west enters x under a stop sign (device 3); c and d carry no device, so h and m both
    have priority at x. A two-way roadway beneath c and the south part of m (R3, id 42) carries no
    record of its entry or its way. -/
def kId : RegionId := 12
def fId : RegionId := 34
def r3Id : RegionId := 42

def fPolygon : List Vec := [(m (-5), m (-5)), (m (-100), m (-100)), (m (-96), m (-104)), (m (-1), m (-9))]

def structures3 : List Structure :=
  [ Build.rect hId .highway (m (-200)) (m (-5)) (m 200) (m 5)
  , Build.rect mId .highway (m (-5)) (m (-200)) (m 5) (m 200)
  , Build.region kId .highway fPolygon
  , { Build.rect xId .intersection (m (-5)) (m (-5)) (m 5) (m 5) with ways := some [hId, mId, kId] }
  , { Build.lane hEId (box (-200) (-5) (-5) 0) Build.east (enters := some xId) with ways := some [hId] }
  , { Build.lane hWId (box 5 0 200 5) Build.west (enters := some xId) with ways := some [hId] }
  , { Build.lane cId (box 0 (-200) 5 (-5)) Build.north (enters := some xId) with ways := some [mId] }
  , { Build.lane dId (box (-5) 5 0 200) Build.south (enters := some xId) with ways := some [mId] }
  , { Build.lane fId fPolygon (Units.ratio 3 5, Units.ratio 4 5) (enters := some xId) with ways := some [kId] }
  , Build.rect r3Id .roadway (m (-5)) (m (-200)) (m 5) (m (-5)) ]

/-- `branch_5` (compliant): h and m both have priority at x (only k's approach is stop-controlled).
    s, on c (a lane of m), is at an entrance to the through highway h; a vehicle v on d (also on m)
    approaches so as to pass within the conflict clearance inside the critical gap as s enters x.
    No vehicle of h is about, and the duty toward m's vehicles is no duty of s's, which is on m. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    let narrow : Q × Q × Q := (m 2, cm 80, m 1)
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (cm 90, m (-10 + 2 * (Int.ofNat k))) Build.north
          (Units.metresPerSecond 2) narrow
      , Build.user 2 [.motorVehicle] (cm (-90), m (18 - 5 * (Int.ofNat k))) Build.south
          (Units.metresPerSecond 5) narrow ]
      structures3 [ Build.sign 3 .stopSign [fId] ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_12_070_A_o2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, 2000)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.governs"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant ]

end TrafficSpecWitness.LVMC_11_12_070_A_o2
