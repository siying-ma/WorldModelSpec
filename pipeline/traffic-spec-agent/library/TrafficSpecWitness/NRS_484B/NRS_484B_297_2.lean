/-
  Witnesses for NRS_484B_297_2.

  Geometry: a two-way highway (region 1) along x, from x = -100 m to 200 m, y = -20 m … 20 m.
  Its roadway (2) spans y = -3.5 … 3.5 m and is written with lanes, so it carries no direction;
  lane 3 (y = -3.5 … 0) runs east, lane 4 (y = 0 … 3.5) runs west; the south shoulder (5,
  y = -6 … -3.5) runs east, the north shoulder (6, y = 3.5 … 6) runs west. All lie on highway 1.
  The pedestrian (track 1) has half-extents 0.3 × 0.3 × 0.9 m and walks at 1.4 m/s.
  Instants: one per second. Every figure here is the witness's own.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_297_2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_297_2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def walkSpeed : Q := cm 140
def pedExtent : Q × Q × Q := (cm 30, cm 30, cm 90)

/-- A pedestrian at (x, y) walking in `dir`. -/
def ped (x y : Q) (dir : Vec) : RoadUser :=
  Build.user 1 [.pedestrian] (x, y) dir walkSpeed pedExtent

/-- A strip along x of kind `kind` lying on highway 1, between y0 and y1, with a designated
    direction where one is given. -/
def strip (id : RegionId) (kind : StructureKind) (y0 y1 : Q) (dir : Option Vec) : Structure :=
  { Build.rect id kind (m (-100)) y0 (m 200) y1 with
      lane := dir.map (fun d => { direction := some d }),
      ways := some [1] }

def highway : Structure := Build.rect 1 .highway (m (-100)) (m (-20)) (m 200) (m 20)
def roadwayWithLanes : Structure := strip 2 .roadway (cm (-350)) (cm 350) none
def laneSouth : Structure := strip 3 .lane (cm (-350)) (m 0) (some Build.east)
def laneNorth : Structure := strip 4 .lane (m 0) (cm 350) (some Build.west)
def shoulderSouth : Structure := strip 5 .shoulder (m (-6)) (cm (-350)) (some Build.east)
def shoulderNorth : Structure := strip 6 .shoulder (cm 350) (m 6) (some Build.west)

def twoWay : List Structure :=
  [highway, roadwayWithLanes, laneSouth, laneNorth, shoulderSouth, shoulderNorth]

/-- `forbid` (violated): pedestrian s walks at 1.4 m/s along the right-hand shoulder of a two-way highway with no sidewalk mapped on it, its velocity aligned with the shoulder's st.lane_direction -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ ped (Q.add (m 20) (Q.mul walkSpeed (Q.ofInt k))) (m (-5)) Build.east ]
      twoWay
      [ ]

/-- `permit` (compliant): as forbid, but s walks on the opposite shoulder, its velocity against that shoulder's st.lane_direction -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ ped (Q.add (m 20) (Q.mul walkSpeed (Q.ofInt k))) (m 5) Build.east ]
      twoWay
      [ ]

/-- `idle` (not_applicable): s walks along a lane of a highway with a sidewalk 4 m from its body on the same highway -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ ped (Q.add (m 20) (Q.mul walkSpeed (Q.ofInt k))) (cm (-170)) Build.east ]
      (twoWay ++ [strip 7 .sidewalk (m (-10)) (m (-6)) none])
      [ ]

/-- `blind` (unknown): as forbid, but s's kin.velocity is not observed -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (not_applicable): s left a sidewalk at an impassable section and walks with traffic on the adjacent lane around it, so NRS_484B_297_6_o1 applies to s.
    A sidewalk (7) x = 0 … 10, y = -10 … -3.5 abuts lane 3; an impassable section (8) x = 10 … 14 on the
    same strip ends it; no sidewalk beyond. s stands on the sidewalk at k = 0, steps into lane 3 just
    beside the impassable section at k = 1, then walks east with traffic; from k = 11 its body is more
    than 13 m from the sidewalk, so only the exception keeps the rule from applying. -/
def branch_1Trace : Trace :=
  Build.trace 14 0 (Units.seconds 1) fun k t =>
    let pos : Q × Q :=
      if k == 0 then (cm 820, m (-5))
      else (Q.add (cm 960) (Q.mul walkSpeed (Q.ofInt (k - 1))), m (-3))
    Build.scene t (some 1)
      [ ped pos.1 pos.2 Build.east ]
      [ highway, roadwayWithLanes, laneSouth, laneNorth
      , { Build.rect 7 .sidewalk (m 0) (m (-10)) (m 10) (cm (-350)) with ways := some [1] }
      , { Build.rect 8 .impassableSection (m 10) (m (-10)) (m 14) (cm (-350)) with ways := some [1] } ]
      [ ]

/-- `branch_2` (compliant): s walks west against the eastbound direction of a roadway written
    without lanes (so the roadway is the carrier). -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ ped (Q.sub (m 50) (Q.mul walkSpeed (Q.ofInt k))) (m (-2)) Build.west ]
      [ highway, strip 2 .roadway (cm (-350)) (cm 350) (some Build.east) ]
      [ ]

/-- `branch_3` (compliant): s walks east in the westbound lane 4, facing its traffic; the roadway
    beneath it carries no direction and is no carrier, since s overlaps a lane. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ ped (Q.add (m 20) (Q.mul walkSpeed (Q.ofInt k))) (cm 150) Build.east ]
      twoWay
      [ ]

/-- `branch_4` (not_applicable): as forbid, but s's body overlaps a sidewalk (7) that lies on another
    highway (9), so s is on a sidewalk; no sidewalk lies on highway 1. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ ped (Q.add (m 20) (Q.mul walkSpeed (Q.ofInt k))) (m (-5)) Build.east ]
      (twoWay ++
        [ Build.rect 9 .highway (m (-100)) (m (-30)) (m 200) (cm (-510))
        , { Build.rect 7 .sidewalk (m (-100)) (m (-8)) (m 200) (cm (-510)) with ways := some [9] } ])
      [ ]

/-- `branch_5` (violated): as forbid, with a sidewalk (7) 3 m from s's body that lies on another
    highway (9), a frontage way, and not on the highway s walks along, whose own sidewalk (10,
    y = 18 … 20) lies about 23 m from s's body: no sidewalk is provided there, and s walks with the
    shoulder's traffic. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ ped (Q.add (m 20) (Q.mul walkSpeed (Q.ofInt k))) (m (-5)) Build.east ]
      (twoWay ++
        [ Build.rect 9 .highway (m (-100)) (m (-30)) (m 200) (m (-7))
        , { Build.rect 7 .sidewalk (m (-100)) (m (-10)) (m 200) (cm (-830)) with ways := some [9] }
        , strip 10 .sidewalk (m 18) (m 20) none ])
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_297_2"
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
  , witness "blind" blindTrace (.unknown []) ["kin.velocity"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .violated ]

end TrafficSpecWitness.NRS_484B_297_2
