/-
  Witnesses for NRS_484B_297_1.

  Geometry (metres, +x east, +y north). Highway h (region 10) spans x 0..100, y -10..40. Lane L
  (11) of h: y 0..3.5, direction east. Sidewalk W (12) of h: y 3.5..6, beside L. Shoulder S (13)
  of h: y -2.5..0, direction east. Bicycle lane B (14) of h: y -4.5..-2.5, direction east.
  Impassable section I (15) of h on W: x 20..24, y 3.5..6. A far sidewalk F (16) of h: y 30..32.
  A second highway h2 (20) with a lane L2 (21) at y 0..3.5, direction east.
  The pedestrian s (track 1) has half-extents 0.3 × 0.3 × 0.9 m and walks at 1 m/s (1.5 m/s in
  branch_3), one observation a second. With p.sidewalk_reach 12 m: W lies at most 6.7 m from s's
  body wherever it is meant to be provided, F at least 26 m away. Speeds 1 m/s against
  p.halt_speed_tolerance 0.1 m/s; motion along east (cosine 1) or north (cosine 0) against
  p.pedestrian_along_way_tolerance 0.87. Every figure here is the witness's own.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_297_1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_297_1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def onWay (st : Structure) (h : RegionId) : Structure := { st with ways := some [h] }

def directed (st : Structure) : Structure := { st with lane := some { direction := some Build.east } }

def hwy : Structure := Build.rect 10 .highway (m 0) (m (-10)) (m 100) (m 40)
def laneL : Structure :=
  onWay (Build.lane 11 [(m 0, m 0), (m 100, m 0), (m 100, cm 350), (m 0, cm 350)] Build.east) 10
def walkW : Structure := onWay (Build.rect 12 .sidewalk (m 0) (cm 350) (m 100) (m 6)) 10
def shoulderS : Structure := onWay (directed (Build.rect 13 .shoulder (m 0) (cm (-250)) (m 100) (m 0))) 10
def bikeB : Structure :=
  onWay (directed (Build.rect 14 .bicycleLaneOrPath (m 0) (cm (-450)) (m 100) (cm (-250)))) 10
def impassableI : Structure := onWay (Build.rect 15 .impassableSection (m 20) (cm 350) (m 24) (m 6)) 10
def farF : Structure := onWay (Build.rect 16 .sidewalk (m 0) (m 30) (m 100) (m 32)) 10
def hwy2 : Structure := Build.rect 20 .highway (m 0) (m (-10)) (m 100) (m 10)
def lane2 : Structure :=
  onWay (Build.lane 21 [(m 0, m 0), (m 100, m 0), (m 100, cm 350), (m 0, cm 350)] Build.east) 20

def body : Q × Q × Q := (cm 30, cm 30, cm 90)

/-- The pedestrian at `(x, y)`, heading `dir`, at `v`. -/
def ped (x y : Q) (dir : Vec) (v : Q) : RoadUser :=
  Build.user 1 [.pedestrian] (x, y) dir v body

def walkSpeed : Q := Units.metresPerSecond 1

/-- `forbid` (violated): s (ru.aggregate pedestrian) overlaps lane L lying on highway h and moves along L, its velocity aligned with L's lane_direction and its speed well above p.halt_speed_tolerance; sidewalk W lies on h a few metres from s's body, well within p.sidewalk_reach; s overlaps no sidewalk; no impassable section is mapped, so no node of NRS-484B-297-6 applies. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ ped (m (10 + k)) (cm 175) Build.east walkSpeed ]
      [ hwy, laneL, walkW ]
      [ ]

/-- `permit` (compliant): s walks along sidewalk W lying on highway h; its footprint overlaps W and no lane, shoulder or bicycle lane; no other road user is in the scene. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ ped (m (10 + k)) (cm 475) Build.east walkSpeed ]
      [ hwy, laneL, walkW ]
      [ ]

/-- `idle` (not_applicable): s walks along lane L of highway h; the only sidewalk on h lies far beyond p.sidewalk_reach from s's body. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ ped (m (10 + k)) (cm 175) Build.east walkSpeed ]
      [ hwy, laneL, farF ]
      [ ]

/-- `blind` (unknown): as in forbid, but L's lane_direction is not observed, so whether s moves along L is unknown. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): sidewalk W on highway h lies within p.sidewalk_reach; s crosses lane L of h at right angles to L's lane_direction and overlaps no sidewalk: s does not walk along L. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ ped (m 20) (cm (80 + 100 * k)) Build.north walkSpeed ]
      [ hwy, laneL, walkW ]
      [ ]

/-- `branch_2` (violated): s walks along shoulder S lying on highway h, its velocity aligned with S's lane_direction, with sidewalk W on h within p.sidewalk_reach; s overlaps no sidewalk and no impassable section is mapped: walking along the shoulder is walking upon the highway. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ ped (m (10 + k)) (cm (-125)) Build.east walkSpeed ]
      [ hwy, laneL, walkW, shoulderS ]
      [ ]

/-- `branch_3` (not_applicable): s walked on sidewalk W lying on highway h, reached an impassable section of W (st.impassable_section) and left W onto lane L beside it, walking along L past the section: NRS_484B_297_6_o1 applies to s, so this duty does not. -/
def branch_3Pos : Nat → Q × Q
  | 0 => (m 15, cm 475)
  | 1 => (m 17, cm 475)
  | 2 => (cm 1930, cm 475)
  | 3 => (cm 1960, cm 310)
  | 4 => (m 21, cm 310)
  | 5 => (cm 2250, cm 310)
  | 6 => (m 24, cm 310)
  | _ => (cm 2550, cm 310)

def branch_3Trace : Trace :=
  Build.trace 8 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ ped (branch_3Pos k).1 (branch_3Pos k).2 Build.east (Units.micrometresPerSecond 1500000) ]
      [ hwy, laneL, walkW, impassableI ]
      [ ]

/-- `branch_4` (violated): s walks along bicycle lane B lying on h, with W on h within reach and no sidewalk overlapped. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ ped (m (10 + k)) (cm (-350)) Build.east walkSpeed ]
      [ hwy, laneL, walkW, bikeB ]
      [ ]

/-- `branch_5` (compliant): s walks along L at the curb, its footprint overlapping both L and sidewalk W. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ ped (m (10 + k)) (cm 350) Build.east walkSpeed ]
      [ hwy, laneL, walkW ]
      [ ]

/-- `branch_6` (compliant): sidewalk W of h is within reach, but s walks along lane L2 of another highway h2 that has no sidewalk: s walks upon no highway whose sidewalk is provided. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ ped (m (10 + k)) (cm 175) Build.east walkSpeed ]
      [ hwy, hwy2, lane2, walkW ]
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_297_1"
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
  , witness "blind" blindTrace (.unknown []) ["st.lane_direction"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .violated
  , { witness "branch_3" branch_3Trace .notApplicable with window := some (3000, 7000) }
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant ]

end TrafficSpecWitness.NRS_484B_297_1
