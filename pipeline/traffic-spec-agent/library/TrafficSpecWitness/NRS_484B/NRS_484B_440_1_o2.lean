/-
  Witnesses for NRS_484B_440_1_o2.

  Geometry (the witness's own figures; none appears in the rule). A straight highway runs east
  along x ∈ [-200, 200] m (region 10, kind highway). Its roadway (region 11, on highway 10) spans
  the y-range each scene states; a road edge (regions 12, 13, on highway 10) is a strip 0.2 m wide
  just outside each side of the roadway. The subject s (track 1) is a motor vehicle 4.5 m long and
  1.8 m wide (half-extents 2.25, 0.90, 0.75), heading east, its reference point at y = 0, doors
  closed, recorded not disabled unless stated. Three instants 1 s apart. Every scene declares the
  district assumption false.

  - narrow (forbid, blind, branch_2, purpose halt): roadway y ∈ [-1.2, 2.9]: the left edge lies
    2.0 m and the right edge 0.3 m beyond s's body sides (offsets 2.9 and −1.2).
  - wide-right (permit, branch_1): roadway y ∈ [-1.2, 6.9]: right edge 0.3 m, left edge 6.0 m.
    branch_1 adds vehicle 2 standing abreast at y = 2.8 (lateral gap 1.0 m) on s's left.
  - wide-left (branch_3): roadway y ∈ [-6.9, 1.2]: left edge 0.3 m, right edge 6.0 m; vehicle 2
    stands abreast at y = −2.8 (lateral gap 1.0 m) on s's right.
  - moving (idle, purpose move): the narrow scene with s at 10 m/s, x = −10, 0, 10.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_440_1_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_440_1_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def asmOutside : List (AsmId × Bool) := [("asm.in_business_or_residence_district", false)]

/-- A motor vehicle heading east at (x, y), doors closed, its disabled state recorded. -/
def car (track : TrackId) (x y : Q) (speed : Q) (disabled : Bool := false) : RoadUser :=
  { Build.withSignals
      (Build.user track [.motorVehicle] (x, y) Build.east speed (cm 225, cm 90, cm 75))
      (fun g => { g with doorsOpen := some [] })
    with disabled := some disabled }

def highway (y0 y1 : Q) : Structure := Build.rect 10 .highway (m (-200)) y0 (m 200) y1

def roadway (y0 y1 : Q) : Structure :=
  { Build.rect 11 .roadway (m (-200)) y0 (m 200) y1 with ways := some [10] }

def edge (id : RegionId) (y0 y1 : Q) : Structure :=
  { Build.rect id .roadEdge (m (-200)) y0 (m 200) y1 with ways := some [10] }

/-- The narrow carriageway: roadway y ∈ [-1.2, 2.9], edges just outside. -/
def narrowStructures : List Structure :=
  [ highway (m (-5)) (m 6), roadway (cm (-120)) (cm 290)
  , edge 12 (cm 290) (cm 310), edge 13 (cm (-140)) (cm (-120)) ]

/-- The wide carriageway with s near its right edge: roadway y ∈ [-1.2, 6.9]. -/
def wideRightStructures : List Structure :=
  [ highway (m (-5)) (m 10), roadway (cm (-120)) (cm 690)
  , edge 12 (cm 690) (cm 710), edge 13 (cm (-140)) (cm (-120)) ]

/-- The wide carriageway with s near its left edge: roadway y ∈ [-6.9, 1.2]. -/
def wideLeftStructures : List Structure :=
  [ highway (m (-10)) (m 5), roadway (cm (-690)) (cm 120)
  , edge 12 (cm 120) (cm 140), edge 13 (cm (-710)) (cm (-690)) ]

def standScene (t : Timestamp) (users : List RoadUser) (structs : List Structure) : Scene :=
  Build.scene t (some 1) users structs [] (assumptions := asmOutside)

/-- `forbid` (violated): Outside the districts (declared), s stands in the single lane of a narrow two-lane highway; the road edge on its left lies 2.0 m and on its right 0.3 m beyond its body sides, both below p.free_passage_width; no other road user is present, so the duty binds s alone. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    standScene t [ car 1 (m 0) (m 0) Q.zero ] narrowStructures

/-- `permit` (compliant): s stands close to the right edge of a wide roadway; the road edge on its left lies 6 m beyond its body and no road user is abreast. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    standScene t [ car 1 (m 0) (m 0) Q.zero ] wideRightStructures

/-- `idle` (not_applicable): s moves along the narrow highway without halting. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    standScene t [ car 1 (m (10 * (Int.ofNat k) - 10)) (m 0) (Units.metresPerSecond 10) ]
      narrowStructures

/-- `blind` (unknown): As forbid, but s's width is unobserved, so the clear width beside its body is unknown. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [ car 1 (m 0) (m 0) Q.zero ] narrowStructures []
      (occupies := some [(1, 10), (1, 11)]) (assumptions := asmOutside)

/-- `branch_1` (violated): s stands near the right edge of a wide roadway, but another vehicle stands abreast on its left with a lateral surface gap below p.free_passage_width and the right edge lies 0.3 m from s. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    standScene t [ car 1 (m 0) (m 0) Q.zero, car 2 (m 0) (cm 280) Q.zero ] wideRightStructures

/-- `branch_2` (not_applicable): As forbid, but the source records s disabled on the roadway. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    standScene t [ car 1 (m 0) (m 0) Q.zero (disabled := true) ] narrowStructures

/-- `branch_3` (violated): s stands near the left edge (0.3 m) of a wide roadway, the right edge
    6 m beyond its body, but another vehicle stands abreast on its right 1.0 m from it. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    standScene t [ car 1 (m 0) (m 0) Q.zero, car 2 (m 0) (cm (-280)) Q.zero ] wideLeftStructures

/-- `purpose_standing_or_parking_halt` (violated): Outside the districts (declared), s comes to rest in the single lane of a narrow highway, the road edges on either side less than p.free_passage_width beyond its body; no other road user is present. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    standScene t [ car 1 (m 0) (m 0) Q.zero ] narrowStructures

/-- `purpose_standing_or_parking_move` (not_applicable): The same situation, but s keeps moving along the lane without halting: no vehicle stands there. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    standScene t [ car 1 (m (10 * (Int.ofNat k) - 10)) (m 0) (Units.metresPerSecond 10) ]
      narrowStructures

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_440_1_o2"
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
  , witness "blind" blindTrace (.unknown []) ["kin.extent", "rel.longitudinal_overlap", "rel.surface_gap"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .violated
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .notApplicable ]

end TrafficSpecWitness.NRS_484B_440_1_o2
