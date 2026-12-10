/-
  Witnesses for NRS_484B_257_2_o2.

  Geometry (the witness's own figures; none appears in the rule):
  - intersection x (10): the square [-5, 5] × [-5, 5] m;
  - s's approach lane c (11): x ∈ [-2, 2], y ∈ [-60, -5], northbound, enters x;
  - the cross road's lane c2 (12): x ∈ [5, 80], y ∈ [-2, 2], westbound, enters x;
  - bodies: half-length 2 m, half-width 1 m; s (track 1) northbound on x = 0, o (track 2)
    westbound on y = 0; occupancy is derived from the footprints.
  - instants 1 s apart. In `forbid`, s (2 m/s, no deceleration) is in c at 0 s, enters x at 1 s
    and crosses; o (10 m/s) is at x = 45 − 10k: at 2 s and 3 s its centres would come within about
    1 m of s's within about 2.5 s and 1.5 s, its body 18 m / 8 m from x (below 10 m/s × the
    critical gap); at 1 s the closest approach lies beyond the horizon.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_257_2_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_257_2_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mps (n : Int) : Q := Units.metresPerSecond n
def acc (n : Int) : Q := Units.metresPerSecondSq n

-- Binders ↦ tracks: s ↦ 1

def half : Q × Q × Q := (m 2, m 1, cm 75)

/-- s on x = 0, northbound, at y, with speed v and longitudinal acceleration a. -/
def sAt (y v a : Q) : RoadUser :=
  Build.withKin (Build.user 1 [.motorVehicle] (m 0, y) Build.north v half)
    fun k => { k with accelLongitudinal := some a }

/-- o on y = 0, westbound, at x, with speed v. -/
def oAt (x v : Q) : RoadUser :=
  Build.withKin (Build.user 2 [.motorVehicle] (x, m 0) Build.west v half)
    fun k => { k with accelLongitudinal := some (acc 0) }

def interX : Structure := Build.rect 10 .intersection (m (-5)) (m (-5)) (m 5) (m 5)
def laneC : Structure :=
  Build.lane 11 [(m (-2), m (-60)), (m 2, m (-60)), (m 2, m (-5)), (m (-2), m (-5))] Build.north (enters := some 10)
def laneC2 : Structure :=
  Build.lane 12 [(m 5, m (-2)), (m 80, m (-2)), (m 80, m 2), (m 5, m 2)] Build.west (enters := some 10)
/-- s's approach as a roadway segment recorded as entering x, with a lane over it that enters no
    intersection. -/
def roadR : Structure :=
  { Build.rect 13 .roadway (m (-3)) (m (-60)) (m 3) (m (-5)) with
    lane := some { direction := some Build.north, entersIntersection := some 10 } }
def laneEnd : Structure :=
  Build.lane 14 [(m (-3), m (-60)), (m 3, m (-60)), (m 3, m (-5)), (m (-3), m (-5))] Build.north (entersNone := true)
/-- o's approach as a roadway segment recorded as entering x, with a lane over it that enters no
    intersection. -/
def roadR2 : Structure :=
  { Build.rect 15 .roadway (m 5) (m (-3)) (m 80) (m 3) with
    lane := some { direction := some Build.west, entersIntersection := some 10 } }
def laneEnd2 : Structure :=
  Build.lane 16 [(m 5, m (-3)), (m 80, m (-3)), (m 80, m 3), (m 5, m 3)] Build.west (entersNone := true)

def baseStructures : List Structure := [interX, laneC, laneC2]

def stopC : Device := Build.sign 20 .stopSign [11]
def stopC2 : Device := Build.sign 21 .stopSign [12]
def yieldC : Device := Build.sign 22 .yieldSign [11]
def yieldC2 : Device := Build.sign 23 .yieldSign [12]
def police (gov : List RegionId) : Device :=
  { Build.device 24 .humanDirection gov with humanRole := some .policeOfficer, humanIndication := some .proceed }
def signalX : Device :=
  { Build.signal 25 [10] [.circularGreen] with uncovered := some true, inoperative := some false }
def stopR : Device := Build.sign 26 .stopSign [13]
def stopR2 : Device := Build.sign 27 .stopSign [15]

/-- A trace of s and o over the given structures and devices. -/
def crossing (n : Nat) (sPath oPath : Nat → RoadUser) (structures : List Structure) (devices : List Device) : Trace :=
  Build.trace n 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [sPath k, oPath k] structures devices

/-- s at 2 m/s steady from y = −8 m: in c at 0 s, entering x at 1 s, in x after. -/
def sSteady (k : Nat) : RoadUser := sAt (m (-8 + 2 * (k : Int))) (mps 2) (acc 0)
/-- o at 10 m/s from x = 45 m on c2. -/
def oFast (k : Nat) : RoadUser := oAt (m (45 - 10 * (k : Int))) (mps 10)

def forbidOn (devices : List Device) (structures : List Structure := baseStructures) : Trace :=
  crossing 4 sSteady oFast structures devices

/-- `forbid` (violated): A stop sign governs s's lane c into x; the cross road's lane c2 is governed by no sign. After entering x, s moves across at steady speed while vehicle o on c2 has a body distance to x below its speed times p.yield_critical_gap and approaches s within p.conflict_horizon to below p.conflict_clearance. -/
def forbidTrace : Trace := forbidOn [stopC]

/-- s for `permit`: enters at 1 s, decelerates at 2 m/s² at 2 s, holds at rest at y = −4 m from
    3 s to 5 s while o passes, then crosses. -/
def sPermit (k : Nat) : RoadUser :=
  match k with
  | 0 => sAt (m (-8)) (mps 2) (acc 0)
  | 1 => sAt (m (-6)) (mps 2) (acc 0)
  | 2 => sAt (m (-5)) (mps 2) (acc (-2))
  | 3 | 4 | 5 => sAt (m (-4)) (mps 0) (acc 0)
  | 6 => sAt (m (-3)) (mps 2) (acc 0)
  | 7 => sAt (m (-1)) (mps 2) (acc 0)
  | _ => sAt (m 1) (mps 2) (acc 0)

/-- `permit` (compliant): Same, but s holds at rest in x until o has passed, then crosses. -/
def permitTrace : Trace := crossing 9 sPermit oFast baseStructures [stopC]

/-- `idle` (not_applicable): No stop or yield sign governs any entrance of x; s crosses x. -/
def idleTrace : Trace := forbidOn []

/-- `blind` (unknown): As forbid, but what each sign governs is unobserved (dev.governs absent): whether s is the driver obligated to stop and whether o is not so obligated are unknown. -/
def blindTrace : Trace := forbidOn [stopC]

/-- `branch_1` (compliant): As forbid, but a stop sign also governs o's lane c2 (all-way stop): o is so obligated, and no vehicle not so obligated is in conflict with s. -/
def branch_1Trace : Trace := forbidOn [stopC, stopC2]

/-- `branch_2` (violated): as forbid, but a yield sign, not a stop sign, governs c. -/
def branch_2Trace : Trace := forbidOn [yieldC]

/-- `branch_3` (compliant): as forbid, with a yield sign governing o's lane c2: o is so obligated. -/
def branch_3Trace : Trace := forbidOn [stopC, yieldC2]

/-- `branch_4` (not_applicable): as forbid, but a police officer directs traffic at x. -/
def branch_4Trace : Trace := forbidOn [stopC, police [10]]

/-- `branch_5` (not_applicable): as forbid, but a police officer directs the traffic of s's lane c. -/
def branch_5Trace : Trace := forbidOn [stopC, police [11]]

/-- `branch_6` (not_applicable): as forbid, but a traffic signal showing circular green governs x. -/
def branch_6Trace : Trace := forbidOn [stopC, signalX]

/-- s for `branch_7`/`branch_8`: enters x at 1 s decelerating, then moves on at 2 m/s. -/
def sSlowEntry (k : Nat) : RoadUser :=
  match k with
  | 0 => sAt (m (-8)) (mps 2) (acc 0)
  | 1 => sAt (m (-6)) (mps 2) (acc (-2))
  | _ => sAt (m (-4)) (mps 2) (acc 0)
/-- o at 3 m/s: in c2 at 0 s, entering x at 1 s, wholly within x at 2 s. -/
def oSlow (k : Nat) : RoadUser :=
  match k with
  | 0 => oAt (cm 850) (mps 3)
  | 1 => oAt (cm 550) (mps 3)
  | _ => oAt (cm 250) (mps 3)

/-- `branch_7` (violated): o, having entered x from the unsigned lane c2, is within x and in
    conflict with s, which moves on without decelerating. -/
def branch_7Trace : Trace := crossing 3 sSlowEntry oSlow baseStructures [stopC]

/-- `branch_8` (compliant): as branch_7, but a stop sign governs c2: o, within x, entered it from a
    governed carrier and is so obligated. -/
def branch_8Trace : Trace := crossing 3 sSlowEntry oSlow baseStructures [stopC, stopC2]

/-- `branch_9` (violated): s approaches through a stop-signed roadway segment (the lane over it
    enters no intersection) and crosses as in forbid. -/
def branch_9Trace : Trace := forbidOn [stopR] [interX, roadR, laneEnd, laneC2]

/-- `branch_10` (compliant): as forbid, but o approaches through a stop-signed roadway segment (the
    lane over it enters no intersection): o is so obligated. -/
def branch_10Trace : Trace := forbidOn [stopC, stopR2] [interX, laneC, roadR2, laneEnd2]

/-- s for `branch_11`: crosses slowly and comes to rest at y = −1 m inside x from 4 s. -/
def sHalt (k : Nat) : RoadUser :=
  match k with
  | 0 => sAt (m (-8)) (mps 2) (acc 0)
  | 1 => sAt (m (-6)) (mps 2) (acc 0)
  | 2 => sAt (m (-4)) (mps 2) (acc 0)
  | 3 => sAt (m (-2)) (mps 1) (acc (-1))
  | _ => sAt (m (-1)) (mps 0) (acc 0)
/-- o at 10 m/s from x = 65 m on c2. -/
def oLate (k : Nat) : RoadUser := oAt (m (65 - 10 * (k : Int))) (mps 10)

/-- `branch_11` (compliant): s is at rest in x while o, not so obligated, approaches to within the
    conflict clearance: s's halt meets the duty. -/
def branch_11Trace : Trace := crossing 6 sHalt oLate baseStructures [stopC]

/-- A second intersection region x2 (17) recorded over the same junction square, with its own
    approach lane c3 (18) over c, stop-signed: s enters x and x2 at once. -/
def interX2 : Structure := Build.rect 17 .intersection (m (-5)) (m (-5)) (m 5) (m 5)
def laneC3 : Structure :=
  Build.lane 18 [(m (-2), m (-60)), (m 2, m (-60)), (m 2, m (-5)), (m (-2), m (-5))] Build.north (enters := some 17)
def stopC3 : Device := Build.sign 28 .stopSign [18]

/-- `branch_12` (compliant): as forbid, but s also enters a second intersection region x2 through a
    stop-signed lane c3, and a police officer directs traffic at x: the duty at x is lifted, and at
    x2 no vehicle is in conflict. -/
def branch_12Trace : Trace :=
  forbidOn [stopC, stopC3, police [10]] [interX, laneC, laneC2, interX2, laneC3]

/-- `branch_13` (compliant): as branch_12, but the police officer directs the traffic of s's lane c
    into x. -/
def branch_13Trace : Trace :=
  forbidOn [stopC, stopC3, police [11]] [interX, laneC, laneC2, interX2, laneC3]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_257_2_o2"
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
  , witness "blind" blindTrace (.unknown []) ["dev.governs"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .notApplicable
  , witness "branch_7" branch_7Trace .violated
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .violated
  , witness "branch_10" branch_10Trace .compliant
  , witness "branch_11" branch_11Trace .compliant
  , witness "branch_12" branch_12Trace .compliant
  , witness "branch_13" branch_13Trace .compliant ]

end TrafficSpecWitness.NRS_484B_257_2_o2
