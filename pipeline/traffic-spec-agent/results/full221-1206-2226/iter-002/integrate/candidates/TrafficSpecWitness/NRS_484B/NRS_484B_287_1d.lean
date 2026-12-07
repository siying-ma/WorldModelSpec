/-
  Witnesses for NRS_484B_287_1d.

  Geometry (metres, +x east, +y north): a right-angle junction, intersection 10 the square
  [-10, 10]²; four approach lanes, each recording that it enters 10: 21 northbound (x 0..4, south
  of it), 22 eastbound (y -4..0, west of it), 23 southbound (x -4..0, north of it), 24 westbound
  (y 0..4, east of it). A highway region 1 covers the whole scene; a sidewalk 30 lies at
  x 12..16, y -60..-12, outside the intersection. Pedestrians are 0.5 m squares (half extents
  25 cm); the vehicle is 4.6 m × 1.8 m.

  Courses: diagonal (3/5, 4/5) at 1.5 m/s — its cosine to the east-west axis 0.6, to the
  north-south axis 0.8, so neither along (≥ 0.87) nor across (≤ 0.26) any lane; east at 1.5 m/s —
  across lanes 21/23, along 22/24; askew (5/13, 12/13) — cosine 0.92 to north (along 21/23),
  0.38 to east (neither along nor across 22/24).

  Scenes with a vehicle are sampled every 0.2 s so that the vehicle's front stays within about
  0.2–0.8 m of the blind pedestrian's body throughout (rel.surface_gap computed from the bodies).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_287_1d
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_287_1d

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1; the vehicle of NRS 484B.290 is track 2.

def pedExtent : Q × Q × Q := (cm 25, cm 25, cm 90)
def carExtent : Q × Q × Q := (cm 230, cm 90, cm 75)

def diag : Vec := (Units.ratio 3 5, Units.ratio 4 5)
def askew : Vec := (Units.ratio 5 13, Units.ratio 12 13)
def walk : Q := Units.ratio 3 2
def dtSlow : Q := Units.seconds 1
def dtFast : Q := Units.milliseconds 200

/-- The position reached from `p` after `k` steps of `dt` seconds along `h` at speed `sp`. -/
def adv (p : Vec) (h : Vec) (sp dt : Q) (k : Nat) : Vec :=
  let d := Q.mul sp (Q.mul dt (Q.ofInt (Int.ofNat k)))
  (Q.add p.1 (Q.mul h.1 d), Q.add p.2 (Q.mul h.2 d))

def sighted : List RoadUserClass := [.pedestrian]
def blindPed : List RoadUserClass := [.pedestrian, .pedestrianWithWhiteCaneOrGuideAnimal]

def highway : Structure := Build.rect 1 .highway (m (-60)) (m (-60)) (m 60) (m 60)
def junction : Structure := Build.rect 10 .intersection (m (-10)) (m (-10)) (m 10) (m 10)
def laneN : Structure :=
  Build.lane 21 [(m 0, m (-60)), (m 4, m (-60)), (m 4, m (-10)), (m 0, m (-10))] Build.north (enters := some 10)
def laneE : Structure :=
  Build.lane 22 [(m (-60), m (-4)), (m (-10), m (-4)), (m (-10), m 0), (m (-60), m 0)] Build.east (enters := some 10)
def laneS : Structure :=
  Build.lane 23 [(m (-4), m 10), (m 0, m 10), (m 0, m 60), (m (-4), m 60)] Build.south (enters := some 10)
def laneW : Structure :=
  Build.lane 24 [(m 10, m 0), (m 60, m 0), (m 60, m 4), (m 10, m 4)] Build.west (enters := some 10)
def sidewalk : Structure := Build.rect 30 .sidewalk (m 12) (m (-60)) (m 16) (m (-12))
/-- A marked crosswalk laid diagonally across the junction, along the line x = 3y/4, 4 m wide. -/
def diagonalCrosswalk : Structure :=
  { Build.region 40 .crosswalk
      [(Units.ratio (-19) 2, m (-10)), (Units.ratio (-11) 2, m (-10)),
       (Units.ratio 19 2, m 10), (Units.ratio 11 2, m 10)] with marked := some true }

def world : List Structure := [highway, junction, laneN, laneE, laneS, laneW, sidewalk]

/-- An oblique junction: the northbound lane 21 and a lane 25 approaching on the course (3/5, 4/5). -/
def laneOblique : Structure :=
  Build.lane 25 [(m (-30), m (-40)), (m (-26), m (-40)), (m (-6), m (-10)), (m (-10), m (-10))]
    diag (enters := some 10)
def obliqueWorld : List Structure := [highway, junction, laneN, laneOblique]

/-- `forbid` (violated): A sighted pedestrian walks from one corner of a right-angle intersection to the opposite corner, across the middle of the junction, no crosswalk marked there. -/
def forbidTrace : Trace :=
  Build.trace 3 0 dtSlow fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 sighted (adv (m (-3), m (-4)) diag walk dtSlow k) diag walk pedExtent ]
      world
      [ ]

/-- `permit` (compliant): A pedestrian crosses one leg of the intersection at right angles to its lanes. -/
def permitTrace : Trace :=
  Build.trace 3 0 dtSlow fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 sighted (adv (m (-5), m 2) Build.east walk dtSlow k) Build.east walk pedExtent ]
      world
      [ ]

/-- `idle` (not_applicable): A pedestrian walks on the sidewalk beside the intersection, its footprint overlapping no intersection. -/
def idleTrace : Trace :=
  Build.trace 3 0 dtSlow fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 sighted (adv (m 14, m (-40)) Build.north walk dtSlow k) Build.north walk pedExtent ]
      world
      [ ]

/-- `blind` (unknown): As in forbid, but the designated directions of the lanes entering the intersection are not observed, so the angle of the pedestrian's course to them is unknown. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): A pedestrian walks diagonally across the intersection within a marked diagonal crosswalk. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 dtSlow fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 sighted (adv (m (-3), m (-4)) diag walk dtSlow k) diag walk pedExtent ]
      (world ++ [diagonalCrosswalk])
      [ ]

/-- `branch_2` (not_applicable): A blind pedestrian walks diagonally across the intersection while a vehicle approaches it: NRS_484B_290_o1 applies with this pedestrian as its protected person, so the exception lifts the duty. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 dtFast fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 blindPed (adv (m 1, Units.ratio (-47) 5) diag walk dtFast k) diag walk pedExtent
      , Build.user 2 [.motorVehicle] (adv (Units.ratio 7 4, Units.ratio (-123) 10) Build.north (m 1) dtFast k)
          Build.north (Units.metresPerSecond 1) carExtent ]
      world
      [ ]

/-- `no_effect_1_target` (not_applicable): A blind pedestrian in the intersection lies in a vehicle's path ahead within the encounter reach: NRS_484B_290_o2 applies, this node does not. -/
def no_effect_1_targetTrace : Trace :=
  Build.trace 3 0 dtFast fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 blindPed (Units.ratio 7 4, Units.ratio (-46) 5) Build.east Q.zero pedExtent
      , Build.user 2 [.motorVehicle] (adv (Units.ratio 7 4, Units.ratio (-25) 2) Build.north (m 1) dtFast k)
          Build.north (Units.metresPerSecond 1) carExtent ]
      world
      [ ]

/-- `no_effect_1_node` (violated): A sighted pedestrian walks diagonally through the intersection with no vehicle in the scene: this node applies, NRS_484B_290_o2 does not. -/
def no_effect_1_nodeTrace : Trace :=
  Build.trace 3 0 dtSlow fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 sighted (adv (m 2, m (-3)) diag walk dtSlow k) diag walk pedExtent ]
      world
      [ ]

/-- `no_effect_2_target` (not_applicable): A vehicle that halted for a blind pedestrian in the intersection moves on: NRS_484B_290_o3 applies, this node does not. -/
def no_effect_2_targetTrace : Trace :=
  Build.trace 3 0 dtFast fun k t =>
    let carY : Q := if k == 0 then Units.ratio (-62) 5 else Q.add (Units.ratio (-62) 5) (Units.ratio (Int.ofNat k) 5)
    let carSpeed : Q := if k == 0 then Q.zero else Units.metresPerSecond 1
    Build.scene t (some 1)
      [ Build.user 1 blindPed (adv (Units.ratio 31 10, Units.ratio (-93) 10) Build.east (Units.ratio 6 5) dtFast k)
          Build.east (Units.ratio 6 5) pedExtent
      , Build.user 2 [.motorVehicle] (Units.ratio 7 4, carY) Build.north carSpeed carExtent ]
      world
      [ ]

/-- `no_effect_2_node` (compliant): A sighted pedestrian stands at rest in the intersection: this node applies, NRS_484B_290_o3 does not. -/
def no_effect_2_nodeTrace : Trace :=
  Build.trace 3 0 dtSlow fun _k t =>
    Build.scene t (some 1)
      [ Build.user 1 sighted (m 2, m 2) Build.east Q.zero pedExtent ]
      world
      [ ]

/-- `branch_3` (compliant): A pedestrian walks through the intersection on a course slightly askew of
    the north-south lanes, along them though not at right angles to the east-west ones. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 dtSlow fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 sighted (adv (m (-2), m (-5)) askew walk dtSlow k) askew walk pedExtent ]
      world
      [ ]

/-- `branch_4` (compliant): At an oblique junction a pedestrian walks east, at right angles to the
    northbound lane and neither along nor across the oblique approach. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 dtSlow fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 sighted (adv (m (-5), m 2) Build.east walk dtSlow k) Build.east walk pedExtent ]
      obliqueWorld
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_287_1d"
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
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "no_effect_1_target" no_effect_1_targetTrace .notApplicable
  , witness "no_effect_1_node" no_effect_1_nodeTrace .violated
  , witness "no_effect_2_target" no_effect_2_targetTrace .notApplicable
  , witness "no_effect_2_node" no_effect_2_nodeTrace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant ]

end TrafficSpecWitness.NRS_484B_287_1d
