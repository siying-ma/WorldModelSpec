/-
  Witnesses for LVMC_11_12_070_A_o2.

  Geometry (metres, +x east, +y north). Intersection x (10) is the square [-10,10]², lying on both
  highways. The through highway h (11) runs east–west ([-150,150]×[-6,6]); the minor highway h2 (12)
  runs north–south ([-6,6]×[-150,150]). Approach lanes:
    - minor lane 20, x∈[0,4], y∈[-150,-10], northbound, enters x, lies on h2, governed by stop sign 30;
    - major lane 21, x∈[-150,-10], y∈[-4,0], eastbound, enters x, lies on h, no device.
  So h is the priority way at x and h2 is not. Bodies are 4 m × 2 m (half-extents 2, 1, 1).
  Three observations at 0, 1000, 2000 ms. The subject s (track 1) drives north on lane 20 at 3 m/s
  with its centre at y = -16, -13, -10: its body first overlaps x at 2000 ms (the entry), still
  overlapping lane 20. The reading's critical gap is 5 s.
    forbid: v (track 2) eastbound on lane 21 at 10 m/s, centre x = -50, -40, -30: at the entry its
      body is 18 m from x, below 10 × 5 = 50 m.
    permit: v at x = -110, -100, -90: 78 m from x at the entry, above 50 m.
    idle: s drives east on lane 21 (on h) into x; no carrier off h.
    blind: forbid with the region geometry masked.
    branch_1: v at 5 m/s, centre x = -14, -9, -4 on y = -2: in lane 21 only, then across lane 21
      and x, then in x only, when s enters.
    branch_2: s alone.
    branch_3: v drove ahead of s on lane 20 (centre y = -9, -4, 1 at 5 m/s), already in x from the
      minor approach: it did not come from h, so s may enter.
    branch_4: the minor approach is a roadway segment 22 (x∈[-4,4], y∈[10,150]) recorded as entering x,
      lying on h2 and governed by stop sign 31; no lane there. s drives south on it (centre
      y = 16, 13, 10) and enters x while v approaches closely as in forbid.
    branch_5: idle, with a roadway 23 beneath lane 21 whose way and entrance are not recorded: lanes
      first, it is no approach carrier, and the rule stays not applicable.
    branch_6: x on three highways (h and hB free, hC stop-controlled); s on lane 21 of h, over an
      unrecorded roadway, enters x at the entrance to hB while v approaches closely on h's lane 24
      (centre x = 50, 40, 30, westbound): v is not on hB, so compliant.
    branch_7: s at rest at centre y = -13 on lane 20 (never in x) while v approaches as in forbid.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_12_070_A_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_12_070_A_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def body : Q × Q × Q := (m 2, m 1, m 1)

def inter : Structure :=
  { Build.rect 10 .intersection (m (-10)) (m (-10)) (m 10) (m 10) with ways := some [11, 12] }
def hwyH : Structure := Build.rect 11 .highway (m (-150)) (m (-6)) (m 150) (m 6)
def hwyH2 : Structure := Build.rect 12 .highway (m (-6)) (m (-150)) (m 6) (m 150)
def minorLane : Structure :=
  { Build.lane 20 [(m 0, m (-150)), (m 4, m (-150)), (m 4, m (-10)), (m 0, m (-10))] Build.north
      (enters := some 10) with ways := some [12] }
def majorLane : Structure :=
  { Build.lane 21 [(m (-150), m (-4)), (m (-10), m (-4)), (m (-10), m 0), (m (-150), m 0)] Build.east
      (enters := some 10) with ways := some [11] }
def stopSign : Device := Build.sign 30 .stopSign [20]

def structures : List Structure := [inter, hwyH, hwyH2, minorLane, majorLane]

/-- The subject on the minor lane, northbound, entering x at k = 2. -/
def sMinor (k : Nat) : RoadUser :=
  Build.user 1 [.motorVehicle] (m 2, m (-16 + 3 * (k : Int))) Build.north (Units.metresPerSecond 3) body

/-- v eastbound on the major lane, centre x = x0 + 10 k. -/
def vMajor (x0 : Int) (k : Nat) : RoadUser :=
  Build.user 2 [.motorVehicle] (m (x0 + 10 * (k : Int)), m (-2)) Build.east (Units.metresPerSecond 10) body

/-- `forbid` (violated): A stop sign governs minor lane c entering x; h is the priority way at x. Vehicle v on a lane of h entering x is close enough that its distance to x is below its speed times p.yield_critical_gap; s enters x from c. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [sMinor k, vMajor (-50) k] structures [stopSign]

/-- `permit` (compliant): Same intersection; v on h is far enough that its distance to x exceeds its speed times p.yield_critical_gap and no vehicle that came from h is in x; s enters x. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [sMinor k, vMajor (-110) k] structures [stopSign]

/-- The subject eastbound on the major lane (on h), entering x at k = 2. -/
def sMajor (k : Nat) : RoadUser :=
  Build.user 1 [.motorVehicle] (m (-16 + 3 * (k : Int)), m (-2)) Build.east (Units.metresPerSecond 3) body

/-- `idle` (not_applicable): s travels on a lane of h itself into x; it is not at the entrance to the through highway. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [sMajor k] structures [stopSign]

/-- `blind` (unknown): As forbid, but the body outline of v and the boundary of x are not recorded, so the distance from v to x is unknown and the hazard cannot be decided. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (violated): Vehicle v entered x from a lane of h and is still in x, crossing; s enters x from c. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sMinor k
      , Build.user 2 [.motorVehicle] (m (-14 + 5 * (k : Int)), m (-2)) Build.east (Units.metresPerSecond 5) body ]
      structures [stopSign]

/-- `branch_2` (compliant): No other road user is in the scene; s enters x from c. The duty binds s alone and is met. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [sMinor k] structures [stopSign]

/-- `branch_3` (compliant): a vehicle that entered x from the minor lane ahead of s, not from h, is in
    x; s enters x behind it. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sMinor k
      , Build.user 2 [.motorVehicle] (m 2, m (-9 + 5 * (k : Int))) Build.north (Units.metresPerSecond 5) body ]
      structures [stopSign]

/-- A minor approach recorded as a roadway segment entering x from the north (no lane there). -/
def minorRoadway : Structure :=
  { Build.rect 22 .roadway (m (-4)) (m 10) (m 4) (m 150) with
      lane := some { entersIntersection := some 10 }, ways := some [12] }
def stopSignNorth : Device := Build.sign 31 .stopSign [22]

/-- `branch_4` (violated): s on a minor roadway approach (no lane) enters x while v approaches
    closely on h. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m 0, m (16 - 3 * (k : Int))) Build.south (Units.metresPerSecond 3) body
      , vMajor (-50) k ]
      (structures ++ [minorRoadway]) [stopSign, stopSignNorth]

/-- A roadway beneath the major lane whose way and entrance the source does not record. -/
def roadwayUnderMajor : Structure := Build.rect 23 .roadway (m (-150)) (m (-6)) (m (-10)) (m 0)

/-- `branch_5` (not_applicable): as idle, with an unrecorded roadway beneath s's lane on h: lanes
    first, it is no approach carrier. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [sMajor k] (structures ++ [roadwayUnderMajor]) [stopSign]

/-- A second intersection layout: x (10) on three highways, h (11) east–west, hB (14) south, hC (13)
    north. Lane 21 (on h) and lane 24 (on h, westbound from the east) are free; lane 25 (on hB,
    northbound from the south) is free; lane 26 (on hC, southbound from the north) has stop sign 32.
    So h and hB are both priority ways at x and hC is not. -/
def inter3 : Structure :=
  { Build.rect 10 .intersection (m (-10)) (m (-10)) (m 10) (m 10) with ways := some [11, 13, 14] }
def hwyC : Structure := Build.rect 13 .highway (m (-6)) (m 10) (m 6) (m 150)
def hwyB : Structure := Build.rect 14 .highway (m (-6)) (m (-150)) (m 6) (m (-10))
def majorLaneW : Structure :=
  { Build.lane 24 [(m 10, m 0), (m 150, m 0), (m 150, m 4), (m 10, m 4)] Build.west
      (enters := some 10) with ways := some [11] }
def laneB : Structure :=
  { Build.lane 25 [(m 0, m (-150)), (m 4, m (-150)), (m 4, m (-10)), (m 0, m (-10))] Build.north
      (enters := some 10) with ways := some [14] }
def laneC : Structure :=
  { Build.lane 26 [(m (-4), m 10), (m 0, m 10), (m 0, m 150), (m (-4), m 150)] Build.south
      (enters := some 10) with ways := some [13] }
def stopSignC : Device := Build.sign 32 .stopSign [26]

/-- `branch_6` (compliant): s on lane 21 of h, with a roadway beneath it whose way and entrance are
    not recorded, enters x, at the entrance to the other priority way hB; a vehicle approaches
    closely on h itself (oncoming on lane 24), not on hB: nothing on hB to yield to. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sMajor k
      , Build.user 2 [.motorVehicle] (m (50 - 10 * (k : Int)), m 2) Build.west (Units.metresPerSecond 10) body ]
      [inter3, hwyH, hwyB, hwyC, majorLane, majorLaneW, laneB, laneC, roadwayUnderMajor] [stopSignC]

/-- `branch_7` (compliant): s waits at rest at the end of the stop-controlled lane, not entering x,
    while v approaches closely on h. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m 2, m (-13)) Build.north Q.zero body, vMajor (-50) k ]
      structures [stopSign]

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
  , witness "blind" blindTrace (.unknown []) ["st.region_geometry"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant ]

end TrafficSpecWitness.LVMC_11_12_070_A_o2
