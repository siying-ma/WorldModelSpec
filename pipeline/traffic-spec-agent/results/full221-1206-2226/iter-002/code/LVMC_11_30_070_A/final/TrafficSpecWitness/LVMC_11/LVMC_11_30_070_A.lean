/-
  Witnesses for LVMC_11_30_070_A.

  Geometry (the witness's own figures, +x east, +y north):
    highway h (1): x -100..100, y -12..12.
    roadways: a divided way, two one-way roadways on h, each recorded as the approach segment
      into the intersection ahead of it: 7 eastbound x -40..40, y 0..7, entering x1; 8 westbound
      x -40..40, y -7..0, entering x2, so that in `blind` every carrier's entry is decided and
      the masked governance is what leaves the signal's operation unknown.
    lane 3: eastbound, x -40..40, y 0..4, enters intersection x1; lane 4: westbound, x -40..40,
      y -4..0, enters intersection x2; both on h.
    intersection x1 (10): x 40..60, y -7..7; intersection x2 (11): x -60..-40, y -7..7; both on h.
    signal head 1 governs lane 3 (entering x1), head 2 governs lane 4 (entering x2); each uncovered,
      not inoperative, directing no crosswalk, showing circular_green (head 2 flashing_red in idle).
    pedestrian s (1): half-extent 0.3 × 0.3 × 0.9 m, 1.4 m/s, at x = 0 walking north across lane 3
      (y = 1, 2, 3 at t = 0, 1, 2 s): offset along lane 3 is +40 m to x1 and −40 m to x2; its
      velocity has no component along the lane axis (cosine 0, well below 0.87).
    permit: a marked crosswalk (20), x -2..2, y -7..7, on h, under the pedestrian.
    branch_1: the pedestrian walks east along lane 3 (cosine 1, above 0.87) at y = 2.
    branch_2: a third, unsignalled intersection x3 (12), x 15..25, lies between: lane 3 (x -40..15)
      enters x3, lane 5 (x 25..40, eastbound) enters x1 and is governed by head 1; lane 4 (x -40..15,
      westbound) enters x2, lane 6 (x 25..40, westbound) enters x3. x1 and x2 are not adjacent and
      x3 has no signal in operation.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_30_070_A
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_30_070_A

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def onH (st : Structure) : Structure := { st with ways := some [1] }

def highway : Structure := Build.rect 1 .highway (m (-100)) (m (-12)) (m 100) (m 12)
/-- A one-way roadway recorded as the directed approach segment into intersection `enters`. -/
def oneWay (id : RegionId) (x0 y0 x1 y1 : Q) (dir : Vec) (enters : RegionId) : Structure :=
  { onH (Build.lane id [(x0, y0), (x1, y0), (x1, y1), (x0, y1)] dir (enters := some enters)) with
    kind := .oneWayRoadway }

/-- An intersection on h, spanning the way's width. -/
def junction (id : RegionId) (x0 x1 : Q) : Structure :=
  onH (Build.rect id .intersection x0 (m (-7)) x1 (m 7))

def roadwayE : Structure := oneWay 7 (m (-40)) (m 0) (m 40) (m 7) Build.east 10
def roadwayW : Structure := oneWay 8 (m (-40)) (m (-7)) (m 40) (m 0) Build.west 11
def x1 : Structure := junction 10 (m 40) (m 60)
def x2 : Structure := junction 11 (m (-60)) (m (-40))

def laneEast : Structure :=
  onH (Build.lane 3 [(m (-40), m 0), (m 40, m 0), (m 40, m 4), (m (-40), m 4)] Build.east
    (enters := some 10))
def laneWest : Structure :=
  onH (Build.lane 4 [(m (-40), m (-4)), (m 40, m (-4)), (m 40, m 0), (m (-40), m 0)] Build.west
    (enters := some 11))

def crosswalk : Structure :=
  { onH (Build.rect 20 .crosswalk (m (-2)) (m (-7)) (m 2) (m 7)) with
    marked := some true, entranceObserved := true }

def baseStructures : List Structure := [laneEast, laneWest, highway, roadwayE, roadwayW, x1, x2]

/-- A traffic signal head, uncovered and operative, directing no crosswalk. -/
def head (id : DeviceId) (governs : List RegionId) (shows : List SignalIndication) : Device :=
  { Build.signal id governs shows with
    uncovered := some true, inoperative := some false, governsCrossing := some [] }

def greenHeads : List Device := [head 1 [3] [.circularGreen], head 2 [4] [.circularGreen]]

/-- The pedestrian walking north across lane 3 at x = 0. -/
def crosser (k : Nat) : RoadUser :=
  Build.user 1 [.pedestrian] (m 0, m (1 + Int.ofNat k)) Build.north (cm 140) (cm 30, cm 30, cm 90)

/-- The pedestrian walking east along lane 3 at y = 2. -/
def walker (k : Nat) : RoadUser :=
  Build.user 1 [.pedestrian] (m (Int.ofNat k - 1), m 2) Build.east (cm 140) (cm 30, cm 30, cm 90)

/-- `forbid` (violated): Way h has intersections x1 and x2 with no intersection between them; at each a traffic signal head, uncovered and not inoperative, displays circular_green and governs a lane entering it. Pedestrian s occupies lane l of h between them (offset along l positive to x1, negative to x2), no intersection and no crosswalk, and walks across l at right angles to it. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [crosser k] baseStructures greenHeads

/-- `permit` (compliant): As forbid, but s crosses within a marked mid-block crosswalk it occupies. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [crosser k] (baseStructures ++ [crosswalk]) greenHeads

/-- `idle` (not_applicable): As forbid, but the heads at x2 display only flashing_red: the signals at x2 are not in operation. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [crosser k] baseStructures
      [head 1 [3] [.circularGreen], head 2 [4] [.flashingRed]]

/-- `blind` (unknown): As forbid, but which regions the heads govern is not observed: whether the signals are in operation at x1 and x2 cannot be decided. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [crosser k] baseStructures greenHeads

/-- `branch_1` (not_applicable): As forbid, but s walks along l, its motion close to the lane's axis: it is not crossing. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [walker k] baseStructures greenHeads

-- branch_2 (not_applicable): as forbid, but an unsignalled intersection x3 lies between x1 and x2,
-- so the signalled x1 and x2 are not adjacent and x3 has no signal in operation.
def x3 : Structure := junction 12 (m 15) (m 25)
def roadwayEA : Structure := oneWay 7 (m (-40)) (m 0) (m 15) (m 7) Build.east 12
def roadwayEB : Structure := oneWay 9 (m 25) (m 0) (m 40) (m 7) Build.east 10
def roadwayWA : Structure := oneWay 8 (m (-40)) (m (-7)) (m 15) (m 0) Build.west 11
def roadwayWB : Structure := oneWay 13 (m 25) (m (-7)) (m 40) (m 0) Build.west 12
def laneEastA : Structure :=
  onH (Build.lane 3 [(m (-40), m 0), (m 15, m 0), (m 15, m 4), (m (-40), m 4)] Build.east
    (enters := some 12))
def laneEastB : Structure :=
  onH (Build.lane 5 [(m 25, m 0), (m 40, m 0), (m 40, m 4), (m 25, m 4)] Build.east
    (enters := some 10))
def laneWestA : Structure :=
  onH (Build.lane 4 [(m (-40), m (-4)), (m 15, m (-4)), (m 15, m 0), (m (-40), m 0)] Build.west
    (enters := some 11))
def laneWestB : Structure :=
  onH (Build.lane 6 [(m 25, m (-4)), (m 40, m (-4)), (m 40, m 0), (m 25, m 0)] Build.west
    (enters := some 12))

def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [crosser k]
      [laneEastA, laneEastB, laneWestA, laneWestB, highway, roadwayEA, roadwayEB, roadwayWA,
       roadwayWB, x1, x2, x3]
      [head 1 [5] [.circularGreen], head 2 [4] [.circularGreen]]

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
  , witness "blind" blindTrace (.unknown []) ["dev.governs"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .notApplicable ]

end TrafficSpecWitness.LVMC_11_30_070_A
