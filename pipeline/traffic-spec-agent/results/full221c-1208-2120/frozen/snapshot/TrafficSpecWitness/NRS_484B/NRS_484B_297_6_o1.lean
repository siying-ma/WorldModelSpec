/-
  Witnesses for NRS_484B_297_6_o1.

  Geometry (world frame, +x east, +y north; every figure here is the witness's own):
    highway 10       x 0..100, y -10..10
    sidewalk 11      x 0..40,  y 3..6     (on highway 10)
    impassable 12    x 40..50, y 3..6     (the missing stretch of the sidewalk, on highway 10)
    sidewalk 13      x 50..100, y 3..6    (on highway 10)
    lane 14          x 0..100, y -3..3    (the general lane beside the curb, on highway 10)
  branch_1 replaces the general lane by a bicycle lane 15 (x 0..100, y -1..2) and adds an
  impassable strip of ground 16 (x 35..60, y 2..3) between it and the sidewalk; branch_4 adds a
  curb extension, sidewalk 17 (x 38..42, y 1.5..3), jutting into the lane at the missing stretch.
  The pedestrian (track 1) has a 0.5 m × 0.5 m footprint and walks east; observations 1 s apart.
  Reading values: p.obstruction_reach 3 m, p.detour_side_offset 1 m.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_297_6_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_297_6_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def onHighway (st : Structure) : Structure := { st with ways := some [10] }

def highway : Structure := Build.rect 10 .highway (m 0) (m (-10)) (m 100) (m 10)
def sidewalkWest : Structure := onHighway (Build.rect 11 .sidewalk (m 0) (m 3) (m 40) (m 6))
def missingStretch : Structure := onHighway (Build.rect 12 .impassableSection (m 40) (m 3) (m 50) (m 6))
def sidewalkEast : Structure := onHighway (Build.rect 13 .sidewalk (m 50) (m 3) (m 100) (m 6))
def generalLane : Structure := onHighway (Build.rect 14 .lane (m 0) (m (-3)) (m 100) (m 3))
def bicycleLane : Structure := onHighway (Build.rect 15 .bicycleLaneOrPath (m 0) (m (-1)) (m 100) (m 2))
def impassableStrip : Structure := onHighway (Build.rect 16 .impassableSection (m 35) (m 2) (m 60) (m 3))
def curbExtension : Structure := onHighway (Build.rect 17 .sidewalk (m 38) (cm 150) (m 42) (m 3))

def street : List Structure := [highway, sidewalkWest, missingStretch, sidewalkEast, generalLane]

def ped (p : Vec) : RoadUser :=
  Build.user 1 [.pedestrian] p Build.east (m 1) (cm 25, cm 25, cm 90)

/-- A trace of the pedestrian at the listed positions, one per second, in the given street. -/
def walk (path : List Vec) (structures : List Structure) : Trace :=
  Build.trace path.length 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [ped (path.getD k (m 0, m 0))] structures []

/-- `forbid` (violated): A pedestrian walks on a sidewalk, comes up to an impassable section of it, steps onto the roadway of the same highway and walks in the general lane with its body 3 m from the sidewalk edge and the impassable section; no bicycle lane is there. -/
def forbidTrace : Trace :=
  walk [(m 36, cm 450), (m 39, cm 450), (m 40, m 2), (m 42, cm (-25)), (m 46, cm (-25)), (m 54, cm (-25))]
    street

/-- `permit` (compliant): Same detour, the pedestrian walks in the gutter with its body 0.4 m from the sidewalk edge, within p.detour_side_offset. -/
def permitTrace : Trace :=
  walk [(m 36, cm 450), (m 39, cm 450), (m 40, m 2), (m 45, cm 235), (m 53, cm 235)] street

/-- `idle` (not_applicable): The pedestrian walks on the sidewalk; it has not left it. -/
def idleTrace : Trace :=
  walk [(m 30, cm 450), (m 33, cm 450), (m 36, cm 450)] street

/-- `blind` (unknown): The pedestrian is on the roadway after leaving the sidewalk, but the boundary of the impassable section and of the sidewalk is not recorded, so neither the encounter nor the distance to the sidewalk can be read. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): After leaving the sidewalk at the impassable section, the pedestrian walks in a bicycle lane 2.5 m from the sidewalk; a recorded impassable strip of ground lies between the lane and the sidewalk, on the pedestrian's sidewalk side and nearer than the sidewalk. -/
def branch_1Trace : Trace :=
  walk [(m 36, cm 450), (m 39, cm 450), (m 39, cm 25), (m 45, cm 25), (m 55, cm 25)]
    [highway, sidewalkWest, missingStretch, sidewalkEast, bicycleLane, impassableStrip]

/-- `branch_2` (not_applicable): The pedestrian steps off the sidewalk onto the roadway far from any impassable section (no obstruction encountered) and walks 3 m from the curb. -/
def branch_2Trace : Trace :=
  walk [(m 6, cm 450), (m 9, cm 450), (m 10, m 2), (m 12, cm (-25)), (m 15, cm (-25))] street

/-- `branch_3` (compliant): the pedestrian keeps to the curb around the missing stretch, returns to
    the sidewalk beyond it, and later steps off far from it and walks 3 m out: only the detour is
    judged, the later walk is no detour (it has been on a sidewalk since). -/
def branch_3Trace : Trace :=
  walk [(m 36, cm 450), (m 39, cm 450), (m 40, m 2), (m 45, cm 235), (m 53, cm 235),
        (m 56, cm 450), (m 70, cm 450), (m 72, m 2), (m 75, cm (-25))] street

/-- `branch_4` (not_applicable): at the missing stretch the pedestrian steps off the sidewalk onto a
    curb extension (another sidewalk) jutting into the lane: it is still on a sidewalk. -/
def branch_4Trace : Trace :=
  walk [(m 36, cm 450), (m 39, cm 450), (m 40, m 2)] (street ++ [curbExtension])

def lastMs (τ : Trace) : Timestamp := (τ.length - 1) * 1000

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_297_6_o1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, lastMs τ)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.region_geometry"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .notApplicable ]

end TrafficSpecWitness.NRS_484B_297_6_o1
