/-
  Witnesses for LVMC_11_40_120.

  Geometry (the witness's own figures, appearing nowhere in the rule): a highway (region 2,
  x 0..100 m, y -5..20 m) carries an eastbound roadway (region 1, y 0..10 m), within which a
  general lane (region 4, y 0..8 m) and a bicycle lane (region 3, y 8..10 m) run east. Every
  region but the highway lies on the highway (`ways := [2]`). The rider (track 1, half-length
  0.9 m, half-width 0.3 m) rides east at 5 m/s, three observations 1 s apart, at y = 3 m in the
  general lane (its body 4.7 m from the bicycle lane, well inside the 10 m reach) or at y = 9 m
  in the bicycle lane. No intersection is built. Devices and signs carry `conditions := some {}`
  (a legend read with no restriction).
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_40_120
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_40_120

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def highway : Structure := Build.rect 2 .highway (m 0) (m (-5)) (m 100) (m 20)
def roadway : Structure := { Build.rect 1 .roadway (m 0) (m 0) (m 100) (m 10) with ways := some [2] }
def generalLane : Structure :=
  { Build.rect 4 .lane (m 0) (m 0) (m 100) (m 8) with
    ways := some [2], lane := some { direction := some Build.east } }
def bikeLane (dir : Vec) : Structure :=
  { Build.rect 3 .bicycleLaneOrPath (m 0) (m 8) (m 100) (m 10) with
    ways := some [2], lane := some { direction := some dir } }

def withPath : List Structure := [highway, roadway, generalLane, bikeLane Build.east]
def noPath : List Structure := [highway, roadway, generalLane]

/-- The rider at lateral position `y`, moving east. -/
def rider (cls : List RoadUserClass) (k : Nat) (y : Int) : RoadUser :=
  Build.user 1 cls (m (20 + 5 * (k : Int)), m y) Build.east (Units.metresPerSecond 5) (cm 90, cm 30, cm 60)

def barricade : Device :=
  { Build.device 1 .temporaryTrafficControl [3] with conditions := some {} }
def noBicyclesSign : Device :=
  { Build.sign 2 .regulatorySign [3] with code := some .bicyclesProhibited, conditions := some {} }

def sceneTrace (cls : List RoadUserClass) (y : Int) (structures : List Structure)
    (devices : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [rider cls k y] structures devices

/-- `forbid` (violated): A bicycle rides in a general lane of the roadway while an open bicycle path lies on the same highway within the reach, with no device closing it. -/
def forbidTrace : Trace := sceneTrace [.bicycle] 3 withPath []

/-- `permit` (compliant): The bicycle rides along that bicycle path. -/
def permitTrace : Trace := sceneTrace [.bicycle] 9 withPath []

/-- `idle` (not_applicable): A bicycle rides on a roadway whose highway carries no bicycle lane or path. -/
def idleTrace : Trace := sceneTrace [.bicycle] 3 noPath []

/-- `blind` (unknown): A bicycle rides on the roadway near a bicycle path, but which highway the path lies on is not observed. -/
def blindTrace : Trace := sceneTrace [.bicycle] 3 withPath []

/-- `branch_1` (not_applicable): The bicycle path beside the roadway is governed by a temporary traffic control barricade closing it; the bicycle rides on the roadway. -/
def branch_1Trace : Trace := sceneTrace [.bicycle] 3 withPath [barricade]

/-- `branch_2` (not_applicable): The path beside the roadway is one-way and the bicycle on the roadway travels against the path's designated direction. -/
def branch_2Trace : Trace :=
  sceneTrace [.bicycle] 3 [highway, roadway, generalLane, bikeLane Build.west] []

/-- `branch_3` (not_applicable): a bicycles_prohibited sign governs the path; the bicycle rides on the roadway. -/
def branch_3Trace : Trace := sceneTrace [.bicycle] 3 withPath [noBicyclesSign]

/-- `branch_4` (violated): the same bicycles_prohibited sign, which does not close the path to an electric scooter riding on the roadway. -/
def branch_4Trace : Trace := sceneTrace [.electricScooter] 3 withPath [noBicyclesSign]

/-- `branch_5` (violated): an electric bicycle rides in the general lane beside the open path. -/
def branch_5Trace : Trace := sceneTrace [.electricBicycle] 3 withPath []

/-- A second, separate bicycle path (region 5, y 12..14 m) beside the roadway, open and eastbound. -/
def sidePath : Structure :=
  { Build.rect 5 .bicycleLaneOrPath (m 0) (m 12) (m 100) (m 14) with
    ways := some [2], lane := some { direction := some Build.east } }

/-- `branch_6` (violated): the bicycle rides in the bicycle lane a barricade closes, while the separate open path is at hand: it uses no usable path. -/
def branch_6Trace : Trace := sceneTrace [.bicycle] 9 (withPath ++ [sidePath]) [barricade]

/-- `branch_7` (violated): the bicycle rides in the bicycle lane a bicycles_prohibited sign closes, while the separate open path is at hand. -/
def branch_7Trace : Trace := sceneTrace [.bicycle] 9 (withPath ++ [sidePath]) [noBicyclesSign]

/-- An intersection (region 6) across the roadway where the rider is. -/
def crossing : Structure :=
  { Build.rect 6 .intersection (m 15) (m 0) (m 40) (m 10) with ways := some [2] }

/-- `branch_8` (not_applicable): the bicycle rides through an intersection on the roadway, beside the open path. -/
def branch_8Trace : Trace := sceneTrace [.bicycle] 3 (withPath ++ [crossing]) []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_40_120"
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
  , witness "blind" blindTrace (.unknown []) ["st.on_way"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .violated
  , witness "branch_8" branch_8Trace .notApplicable ]

end TrafficSpecWitness.LVMC_11_40_120
