/-
  Witnesses for NRS_484B_297_6_o2.

  Geometry (all figures are the witness's own and appear nowhere in the rule):
    highway 10: x ∈ [-50, 150], y ∈ [-10, 10].
    roadway 11: x ∈ [-50, 150], y ∈ [-8, 0], lying on 10.
    sidewalk 12: x ∈ [-50, 18], y ∈ [0, 3], lying on 10 (before the impassable section).
    impassable section 13: x ∈ [18, 28], y ∈ [0, 3], lying on 10.
    sidewalk 14: x ∈ [28, 150], y ∈ [0, 3], lying on 10 (beyond the section).
  The pedestrian (track 1) is 0.5 m × 0.5 m, heading east. On the sidewalk it walks at y = 1.5; on
  the roadway at y = -1.5 (its body 1.25 m from the sidewalk edge and from the section's edge).
  Observations every 1 s from t = 0.
    forbid: k = 0 on sidewalk 12 at x = 16; from k = 1 on the roadway at x = 17 + 2(k-1) (left the
      sidewalk 1.46 m from the section); from k = 9 (x = 33) more than 4.7 m past the section with
      sidewalk 14 1.25 m away, up to k = 24 (x = 63): 15 s off the sidewalk with it at hand.
    permit: k = 0 on sidewalk 12 at x = 16; from k = 1 on the roadway at x = 16 + k up to x = 26,
      always within about 1.3 m of the section.
    idle: on sidewalk 12 at x = k, k = 0 … 9.
    blind: the forbid trace with st.region_geometry masked.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_297_6_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_297_6_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def hwyId : RegionId := 10
def roadwayId : RegionId := 11
def sidewalkBeforeId : RegionId := 12
def sectionId : RegionId := 13
def sidewalkBeyondId : RegionId := 14

def onHwy (st : Structure) : Structure := { st with ways := some [hwyId] }

def structures : List Structure :=
  [ Build.rect hwyId .highway (m (-50)) (m (-10)) (m 150) (m 10)
  , onHwy (Build.rect roadwayId .roadway (m (-50)) (m (-8)) (m 150) (m 0))
  , onHwy (Build.rect sidewalkBeforeId .sidewalk (m (-50)) (m 0) (m 18) (m 3))
  , onHwy (Build.rect sectionId .impassableSection (m 18) (m 0) (m 28) (m 3))
  , onHwy (Build.rect sidewalkBeyondId .sidewalk (m 28) (m 0) (m 150) (m 3)) ]

def ped (x y : Q) : RoadUser :=
  Build.user 1 [.pedestrian] (x, y) Build.east (Units.micrometresPerSecond 1400000)
    (cm 25, cm 25, cm 90)

def sidewalkY : Q := cm 150
def roadwayY : Q := cm (-150)

/-- `forbid` (violated): A pedestrian leaves the sidewalk at an impassable section, walks past it on the roadway, and then keeps walking on the roadway beside a passable sidewalk 1 m away, 20 m beyond the section, for 15 s. -/
def forbidTrace : Trace :=
  Build.trace 25 0 (Units.seconds 1) fun k t =>
    let u := if k == 0 then ped (m 16) sidewalkY
             else ped (m (17 + 2 * ((k : Int) - 1))) roadwayY
    Build.scene t (some 1) [u] structures []

/-- `permit` (compliant): The detouring pedestrian is still walking on the roadway alongside the impassable section, within p.obstruction_reach of it. -/
def permitTrace : Trace :=
  Build.trace 11 0 (Units.seconds 1) fun k t =>
    let u := if k == 0 then ped (m 16) sidewalkY
             else ped (m (16 + (k : Int))) roadwayY
    Build.scene t (some 1) [u] structures []

/-- `idle` (not_applicable): The pedestrian walks on the sidewalk; it has not left it. -/
def idleTrace : Trace :=
  Build.trace 10 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [ped (m (k : Int)) sidewalkY] structures []

/-- `blind` (unknown): The pedestrian is on the roadway after leaving the sidewalk, but the boundaries of the impassable section and of the sidewalk are not recorded, so neither the encounter nor the distances can be read. -/
def blindTrace : Trace := forbidTrace

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (window : Option (Timestamp × Timestamp) := none) : Scenario :=
  { name := name
    rule := "NRS_484B_297_6_o2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := window
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated (window := some (0, 24000))
  , witness "permit" permitTrace .compliant (window := some (0, 10000))
  , witness "idle" idleTrace .notApplicable (window := some (0, 9000))
  , witness "blind" blindTrace (.unknown []) ["st.region_geometry"] (window := some (0, 24000)) ]

end TrafficSpecWitness.NRS_484B_297_6_o2
