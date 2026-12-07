/-
  Witnesses for NRS_484B_267_1b_o1.

  The map: a highway (1) x ∈ [-300, 500], y ∈ [-4, 12]; its eastbound roadway (2) y ∈ [0, 8],
  with a right lane (3) y ∈ [0, 4] and a left lane (4) y ∈ [4, 8], both designated east (the
  roadway as a whole carries no direction); in `branch_6` the roadway is unmarked, has no lanes and
  carries the direction east itself; a paved shoulder (5) y ∈ [-3, 0], direction east; the right
  road edge (6), a strip y ∈ [-0.2, 0], and the left road edge (7), y ∈ [8, 8.2]; an intersection
  (8) x ∈ [290, 320]. Every structure lies on the highway. In `branch_5` the vehicle closing on s
  is an official vehicle of a regulatory agency (half-extent 2.5 × 0.95 m) instead of the fire
  engine.

  The bodies: s (track 1), a passenger car (half-extent 2.25 × 0.9 m), heading east; the fire engine
  (track 2), of class emergency_vehicle and fire_apparatus, kind fire (half-extent 5 × 1.25 m),
  heading east (36 − 2k) m behind s at 5 m/s more than s, so that under constant velocities their
  centres are closest (36 − 2k)/5 s ahead (7.2 s at k = 0, 2.4 s at k = 12; the horizon is 8 s), at
  a lateral distance of 0 m (same lane) or 4 m (s pulled over, the engine one lane to its left;
  the clearance is 5 m). Its red flashing front lamp is lit except in `idle`.

  The instants: thirteen observations, k = 0 … 12 at 1 s; the pull-over time (8 s) has elapsed
  from k = 8. A pulling-over s drives in the left lane at 10 m/s for k ≤ 3, moves right during
  k = 4 … 6, and stands still from k = 7 with its centre 1 m left of the right road edge
  (offset −1 m, the bound being −1.5 m) or, in `branch_4`, 1.5 m right of it on the shoulder. In
  `forbid` it stays in the left lane, 6 m left of the right edge.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_267_1b_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_267_1b_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def X0 : Q := m (-300)
def X1 : Q := m 500

def eastDir : LaneInfo := { direction := some Build.east }

/-- The laned map: the lanes carry the designated direction, the roadway as a whole none. -/
def lanes : List Structure :=
  [ { Build.rect 2 .roadway X0 (m 0) X1 (m 8) with ways := some [1] }
  , { Build.lane 3 [(X0, m 0), (X1, m 0), (X1, m 4), (X0, m 4)] Build.east (left := some 4) with
        ways := some [1] }
  , { Build.lane 4 [(X0, m 4), (X1, m 4), (X1, m 8), (X0, m 8)] Build.east (right := some 3) with
        ways := some [1] } ]

/-- The unlaned map (`branch_6`): an unmarked roadway carrying the designated direction itself. -/
def noLanes : List Structure :=
  [ { Build.rect 2 .roadway X0 (m 0) X1 (m 8) with lane := some eastDir, ways := some [1] } ]

def mapWith (carriers : List Structure) : List Structure :=
  [ Build.rect 1 .highway X0 (m (-4)) X1 (m 12) ] ++ carriers ++
  [ { Build.rect 5 .shoulder X0 (m (-3)) X1 (m 0) with
        lane := some eastDir, ways := some [1], paved := some true }
  , { Build.rect 6 .roadEdge X0 (cm (-20)) X1 (m 0) with ways := some [1], paved := some true }
  , { Build.rect 7 .roadEdge X0 (m 8) X1 (cm 820) with ways := some [1] }
  , { Build.rect 8 .intersection (m 290) (m (-3)) (m 320) (m 12) with ways := some [1] } ]

def litLamps : List WarningLamp := [{ colour := .red, mode := .flashing, facing := .front }]

/-- The subject's state at instant k: x, y, speed (heading east throughout). -/
structure Pose where
  x : Q
  y : Q
  speed : Q

/-- s keeps driving in the left lane. -/
def drivePose (k : Nat) : Pose := { x := m (10 * (k : Int)), y := m 6, speed := m 10 }

/-- s pulls over from the left lane to lateral position `yEnd`, starting at `bx`. -/
def pullPose (bx yEnd : Q) (y4 y5 y6 : Q) (k : Nat) : Pose :=
  if k ≤ 3 then { x := Q.add bx (m (10 * (k : Int))), y := m 6, speed := m 10 }
  else if k = 4 then { x := Q.add bx (m 38), y := y4, speed := m 8 }
  else if k = 5 then { x := Q.add bx (m 45), y := y5, speed := m 6 }
  else if k = 6 then { x := Q.add bx (m 50), y := y6, speed := m 4 }
  else { x := Q.add bx (m 52), y := yEnd, speed := Q.zero }

def subject (p : Pose) : RoadUser :=
  Build.user 1 [.motorVehicle] (p.x, p.y) Build.east p.speed (cm 225, cm 90, cm 75)

/-- Who closes on s: the fire engine, or (`branch_5`) a regulatory agency's official vehicle. -/
inductive Chaser
  | fireEngine
  | regulatory

/-- The chaser (36 − 2k) m behind s, at most 4 m to its left, 5 m/s faster. -/
def chaserUser (who : Chaser) (lamps : List WarningLamp) (p : Pose) (k : Nat) : RoadUser :=
  let ey := if Q.lt (Q.add p.y (m 4)) (m 6) then Q.add p.y (m 4) else m 6
  let pos : Vec := (Q.sub p.x (m (36 - 2 * (k : Int))), ey)
  let v := Q.add p.speed (m 5)
  let u : RoadUser := match who with
    | .fireEngine =>
      { Build.user 2 [.emergencyVehicle, .fireApparatus] pos Build.east v (m 5, cm 125, cm 150) with
          emergencyKind := some .fire }
    | .regulatory =>
      { Build.user 2 [.motorVehicle, .officialVehicle] pos Build.east v (cm 250, cm 95, cm 80) with
          officialKind := some .regulatoryAgency }
  Build.withSignals u (fun g => { g with warningLamps := some lamps })

def mkTrace (lamps : List WarningLamp) (pose : Nat → Pose) (devices : List Device := [])
    (who : Chaser := .fireEngine) (carriers : List Structure := lanes) : Trace :=
  Build.trace 13 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [subject (pose k), chaserUser who lamps (pose k) k] (mapWith carriers) devices

def toEdge : Nat → Pose := pullPose (m 0) (m 1) (cm 450) (m 3) (cm 150)

/-- `forbid` (violated): A fire engine of the authorized emergency vehicle class, red flashing front lamp lit, closes on s from behind in s's lane; for longer than the pull-over time s keeps driving in the left lane of a four-lane highway, 6 m from the right edge. -/
def forbidTrace : Trace := mkTrace litLamps drivePose

/-- `permit` (compliant): Same; within the pull-over time s moves to the right lane and stands parallel to it with the right road edge 1 m to its right, outside any intersection. -/
def permitTrace : Trace := mkTrace litLamps toEdge

/-- `idle` (not_applicable): The fire engine's lamps are dark. -/
def idleTrace : Trace := mkTrace [] drivePose

/-- `blind` (unknown): As forbid at the end of the pull-over time, but the road edge geometry is not recorded, so s's lateral offset from the right edge is unknown, while s is parallel and outside any intersection. -/
-- Built on the pull-over geometry: with st.road_edge masked the manifest blanks only whether the
-- right edge strip (6) is a road edge, never its geometry; s stands 1 m left of it, parallel and
-- outside any intersection, so whether the right-hand-edge condition holds turns on that kind alone
-- (observed, the scene is compliant; masked, unknown). In the left-lane geometry of `forbid` the
-- offset bound fails whatever the strip's kind, and the mask would decide nothing.
def blindTrace : Trace := mkTrace litLamps toEdge

/-- `branch_1` (violated): s pulls to the right edge but stops within the intersection it was crossing. -/
def branch_1Trace : Trace := mkTrace litLamps (pullPose (m 250) (m 1) (cm 450) (m 3) (cm 150))

/-- `branch_2` (not_applicable): A person in the role police_officer governing s's lane directs s to proceed. -/
def officer : Device :=
  { Build.device 1 .humanDirection [4] (some (m 200, m 6)) with
      humanRole := some .policeOfficer, humanIndication := some .proceed }

def branch_2Trace : Trace := mkTrace litLamps drivePose [officer]

/-- `branch_3` (compliant): The paved shoulder beside s carries a shoulder_use_permitted sign; within the pull-over time s stops in the right lane with the road edge 1 m to its right, parallel, outside any intersection, keeping off the signed shoulder. -/
def shoulderSign : Device :=
  { Build.sign 2 .regulatorySign [5] with code := some .shoulderUsePermitted, conditions := some {} }

def branch_3Trace : Trace := mkTrace litLamps toEdge [shoulderSign]

/-- `branch_4` (compliant): within the pull-over time s leaves the roadway and stands parallel on the shoulder, the right road edge 1.5 m to its left, outside any intersection. -/
def branch_4Trace : Trace := mkTrace litLamps (pullPose (m 0) (cm (-150)) (m 4) (m 2) (m 0))

/-- `branch_5` (violated): an official vehicle of a regulatory agency, red flashing front lamp lit, closes on s from behind in s's lane; for longer than the pull-over time s keeps driving in the left lane, 6 m from the right edge. -/
def branch_5Trace : Trace := mkTrace litLamps drivePose (who := .regulatory)

/-- `branch_6` (compliant): on an unmarked roadway that carries the designated direction itself, s pulls over within the pull-over time and stands parallel to the roadway with the right road edge 1 m to its right, outside any intersection. -/
def branch_6Trace : Trace := mkTrace litLamps toEdge (carriers := noLanes)

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_267_1b_o1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, 12000)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.road_edge"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .compliant ]

end TrafficSpecWitness.NRS_484B_267_1b_o1
