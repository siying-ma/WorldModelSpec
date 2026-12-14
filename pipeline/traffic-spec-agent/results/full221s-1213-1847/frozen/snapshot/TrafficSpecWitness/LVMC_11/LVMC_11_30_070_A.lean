/-
  Witnesses for LVMC_11_30_070_A.

  Geometry (metres, +x east, +y north). Highway 1 spans x ∈ [-100, 100], y ∈ [-10, 10]; roadway 2
  spans x ∈ [-100, 100], y ∈ [-5, 5]. Intersection 20 (x1) is x ∈ [40, 60], intersection 21 (x2)
  x ∈ [-60, -40], both y ∈ [-5, 5]. Between them, lane 10 runs east (y ∈ [-5, 0]) and enters x1,
  lane 11 runs west (y ∈ [0, 5]) and enters x2. Every lane, roadway and intersection lies on way 1.
  Signal head 1 at x1 governs lane 10, head 2 at x2 governs lane 11; both uncovered, operative,
  showing circular_green, directing no crosswalk.
  Pedestrian 1 (half extent 0.3 × 0.3 × 0.9 m) stands at x = 0 in lane 10 and walks north at
  1.2 m/s across it (y = -3.5, -2.3, -1.1 at t = 0, 1, 2 s): offset along lane 10 is +40 m to x1 and
  -40 m to x2. Its motion is perpendicular to the lane (alignment 0 < 0.87), speed 1.2 > 0.1 m/s.
  permit adds a marked crosswalk 30, x ∈ [-3, 3], y ∈ [-5, 5]. idle sets head 2 to flashing_red.
  branch_1 has the pedestrian walking east along lane 10. branch_2 inserts intersection 22 (x3),
  x ∈ [-10, 10], with no head associated, the lanes split at it, and the pedestrian at x = -25.
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_30_070_A
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_30_070_A

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def onWay (st : Structure) : Structure := { st with ways := some [1] }

def highway : Structure := Build.rect 1 .highway (m (-100)) (m (-10)) (m 100) (m 10)
def roadway : Structure := onWay (Build.rect 2 .roadway (m (-100)) (m (-5)) (m 100) (m 5))
def x1 : Structure := onWay (Build.rect 20 .intersection (m 40) (m (-5)) (m 60) (m 5))
def x2 : Structure := onWay (Build.rect 21 .intersection (m (-60)) (m (-5)) (m (-40)) (m 5))
def x3 : Structure := onWay (Build.rect 22 .intersection (m (-10)) (m (-5)) (m 10) (m 5))

def laneRect (id : RegionId) (x0 y0 x1 y1 : Q) (dir : Vec) (enters : RegionId) : Structure :=
  onWay (Build.lane id [(x0, y0), (x1, y0), (x1, y1), (x0, y1)] dir (enters := some enters))

/-- The lanes between x2 and x1. -/
def laneEast : Structure := laneRect 10 (m (-40)) (m (-5)) (m 40) (m 0) Build.east 20
def laneWest : Structure := laneRect 11 (m (-40)) (m 0) (m 40) (m 5) Build.west 21

def crosswalk : Structure :=
  { onWay (Build.rect 30 .crosswalk (m (-3)) (m (-5)) (m 3) (m 5)) with
      marked := some true, entranceObserved := true }

def head (id : DeviceId) (governs : List RegionId) (shows : List SignalIndication) : Device :=
  { Build.signal id governs shows with
      uncovered := some true, inoperative := some false, governsCrossing := some [] }

def heads : List Device :=
  [ head 1 [10] [.circularGreen], head 2 [11] [.circularGreen] ]

def ext : Q × Q × Q := (cm 30, cm 30, cm 90)

/-- The pedestrian walking north across lane 10 at x = `x`. -/
def crosser (x : Int) (k : Nat) : RoadUser :=
  Build.user 1 [.pedestrian] (m x, cm (-350 + 120 * (Int.ofNat k))) Build.north (cm 120) ext

/-- `forbid` (violated): Way h has intersections x1 and x2 with no intersection between them; at each a traffic signal head, uncovered and not inoperative, displays circular_green and governs a lane entering it (the lanes, not the intersections, are governed). Pedestrian s occupies lane l of h between them (offset along l positive to x1, negative to x2), no intersection and no crosswalk, and walks across l at right angles to it. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ crosser 0 k ]
      [ highway, roadway, x1, x2, laneEast, laneWest ]
      heads

/-- `permit` (compliant): As forbid, but s crosses within a marked mid-block crosswalk it occupies. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ crosser 0 k ]
      [ highway, roadway, x1, x2, laneEast, laneWest, crosswalk ]
      heads

/-- `idle` (not_applicable): As forbid, but the heads at x2 display only flashing_red: the signals at x2 are not in operation. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ crosser 0 k ]
      [ highway, roadway, x1, x2, laneEast, laneWest ]
      [ head 1 [10] [.circularGreen], head 2 [11] [.flashingRed] ]

/-- `blind` (unknown): As forbid, with what each head governs observed (the lanes only, no intersection), but which intersection each carrier enters is not observed: whether the heads governing those lanes control x1 and x2, and so whether signals are in operation at them, cannot be decided. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ crosser 0 k ]
      [ highway, roadway, x1, x2, laneEast, laneWest ]
      heads

/-- `branch_1` (not_applicable): As forbid, but s walks along l, its motion close to the lane's axis: it is not crossing. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.pedestrian] (cm (-120 + 120 * (Int.ofNat k)), cm (-250)) Build.east (cm 120) ext ]
      [ highway, roadway, x1, x2, laneEast, laneWest ]
      heads

/-- Lanes split at x3 for branch_2. -/
def lanesSplit : List Structure :=
  [ laneRect 12 (m (-40)) (m (-5)) (m (-10)) (m 0) Build.east 22
  , laneRect 13 (m 10) (m (-5)) (m 40) (m 0) Build.east 20
  , laneRect 14 (m (-40)) (m 0) (m (-10)) (m 5) Build.west 21
  , laneRect 15 (m 10) (m 0) (m 40) (m 5) Build.west 22 ]

/-- `branch_2` (not_applicable): As forbid, but a third intersection x3 of h, at which no signal head is associated, lies between x1 and x2 along l, s between x2 and x3: x1 and x2 are not adjacent, and x3 has no signal in operation. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ crosser (-25) k ]
      ([ highway, roadway, x1, x2, x3 ] ++ lanesSplit)
      [ head 1 [13] [.circularGreen], head 2 [14] [.circularGreen] ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_30_070_A"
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
  , witness "blind" blindTrace (.unknown []) ["st.lane_enters"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .notApplicable ]

end TrafficSpecWitness.LVMC_11_30_070_A
