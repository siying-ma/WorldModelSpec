/-
  Witnesses for LVMC_11_12_070_B.

  Geometry (the witness's own; nothing here appears in the rule). A T-junction:
  - intersection 1: the square (-5,-5)–(5,5); it lies on both highways;
  - highway 20 (the main street, east–west): (-200,-5)–(200,5); highway 21 (the side street, from
    the south): (-5,-200)–(5,5);
  - lane 10: the main street's eastbound approach, (-200,-5)–(-5,0), direction east, enters 1,
    lies on 20; lane 11: the side street's northbound approach, (0,-200)–(5,-5), direction north,
    enters 1, lies on 21;
  - device 30: a stop sign governing lane 11, so highway 20 is the priority way at 1.
  Vehicles are motor vehicles of half-extent 2 m × 1 m × 1 m. s (track 1) drives east in lane 10
  (y = -2.5); v (track 2) comes north up lane 11 (x = 2.5). A body is in the intersection once its
  front passes x = -5 (s) or y = -5 (v). In forbid, permit and branch_1, s's entry observation has
  its body wholly inside the intersection (centre at x = -2), clear of lane 10: that s occupied
  lane 10 is then read at the observation before, through s occupying x since.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_12_070_B
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_12_070_B

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mps (n : Int) : Q := Units.metresPerSecond n

def body : Q × Q × Q := (m 2, m 1, m 1)

-- Binders ↦ tracks: s ↦ 1 (v ↦ 2, quantified)

def xId : RegionId := 1
def mainLaneId : RegionId := 10
def sideLaneId : RegionId := 11
def mainWayId : RegionId := 20
def sideWayId : RegionId := 21

def structures : List Structure :=
  [ { Build.rect xId .intersection (m (-5)) (m (-5)) (m 5) (m 5) with
        ways := some [mainWayId, sideWayId] }
  , Build.rect mainWayId .highway (m (-200)) (m (-5)) (m 200) (m 5)
  , Build.rect sideWayId .highway (m (-5)) (m (-200)) (m 5) (m 5)
  , { Build.lane mainLaneId
        [(m (-200), m (-5)), (m (-5), m (-5)), (m (-5), m 0), (m (-200), m 0)]
        Build.east (enters := some xId) with
        ways := some [mainWayId] }
  , { Build.lane sideLaneId
        [(m 0, m (-200)), (m 5, m (-200)), (m 5, m (-5)), (m 0, m (-5))]
        Build.north (enters := some xId) with
        ways := some [sideWayId] } ]

def devices : List Device := [Build.sign 30 .stopSign [sideLaneId]]

/-- s eastbound in lane 10 at x-coordinate `px`. -/
def sMain (px : Int) (speed : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (m px, cm (-250)) Build.east speed body

/-- A vehicle northbound in lane 11 (or in the intersection) at y-coordinate `py`. -/
def northbound (track : TrackId) (py : Int) (speed : Q) : RoadUser :=
  Build.user track [.motorVehicle] (cm 250, m py) Build.north speed body

/-- v after leaving the intersection, turned east on the main street. -/
def vGone : RoadUser :=
  Build.user 2 [.motorVehicle] (m 15, cm (-250)) Build.east (mps 5) body

def sc (t : Timestamp) (users : List RoadUser) : Scene :=
  Build.scene t (some 1) users structures devices

/-- `forbid` (violated): v halted at the stop-controlled side street and entered x while s was far up
    the main street, halted 75 m short of x (v complied with LVMC_11_12_070_A_o2); v is still
    crossing when s, on a main-street lane, enters x at t = 8 s. -/
def forbidTrace : Trace :=
  Build.trace 5 0 (Units.seconds 2) fun k t =>
    match k with
    | 0 => sc t [sMain (-80) (mps 0), northbound 2 (-10) (mps 0)]
    | 1 => sc t [sMain (-80) (mps 0), northbound 2 (-3) (mps 2)]
    | 2 => sc t [sMain (-50) (mps 15), northbound 2 0 (mps 1)]
    | 3 => sc t [sMain (-20) (mps 15), northbound 2 0 (mps 1)]
    | _ => sc t [sMain (-2) (mps 8), northbound 2 0 (mps 1)]

/-- `permit` (compliant): the same scene, s waiting short of x (front at x = -8) until v has left it,
    then entering at t = 8 s. -/
def permitTrace : Trace :=
  Build.trace 5 0 (Units.seconds 2) fun k t =>
    match k with
    | 0 => sc t [sMain (-80) (mps 0), northbound 2 (-10) (mps 0)]
    | 1 => sc t [sMain (-80) (mps 0), northbound 2 (-3) (mps 2)]
    | 2 => sc t [sMain (-10) (mps 0), northbound 2 0 (mps 1)]
    | 3 => sc t [sMain (-10) (mps 0), vGone]
    | _ => sc t [sMain (-2) (mps 4), vGone]

/-- `idle` (not_applicable): s enters x from the stop-controlled side-street lane 11, not from the
    through highway. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 2) fun k t =>
    match k with
    | 0 => sc t [northbound 1 (-20) (mps 0)]
    | 1 => sc t [northbound 1 (-10) (mps 3)]
    | _ => sc t [northbound 1 (-3) (mps 3)]

/-- `blind` (unknown): the forbid scene, but which regions the side street's stop sign governs is
    unobserved (dev.governs masked), so whether s's way is the priority way at x is unknown. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): s enters x from the main street with no other road user in the scene. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 2) fun k t =>
    match k with
    | 0 => sc t [sMain (-40) (mps 10)]
    | 1 => sc t [sMain (-20) (mps 10)]
    | _ => sc t [sMain (-2) (mps 8)]

/-- `branch_2` (compliant): the forbid scene, except that v entered x while s, at 15 m/s, was 8 m
    short of x — an immediate hazard: v did not so yield (LVMC_11_12_070_A_o2 violated), and s,
    entering x while v is still in it, owes it no precedence under this node. -/
def branch_2Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    match k with
    | 0 => sc t [sMain (-30) (mps 15), northbound 2 (-10) (mps 0)]
    | 1 => sc t [sMain (-15) (mps 15), northbound 2 (-3) (mps 2)]
    | 2 => sc t [sMain (-5) (mps 10), northbound 2 0 (mps 1)]
    | _ => sc t [sMain (-3) (mps 2), northbound 2 0 (mps 1)]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (window : Option (Timestamp × Timestamp) := none)
    (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_12_070_B"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := window
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated (window := some (0, 8000))
  , witness "permit" permitTrace .compliant (window := some (0, 8000))
  , witness "idle" idleTrace .notApplicable (window := some (0, 4000))
  , witness "blind" blindTrace (.unknown []) ["dev.governs"] (window := some (0, 8000))
  , witness "branch_1" branch_1Trace .compliant (window := some (0, 4000))
  , witness "branch_2" branch_2Trace .compliant (window := some (0, 3000)) ]

end TrafficSpecWitness.LVMC_11_12_070_B
