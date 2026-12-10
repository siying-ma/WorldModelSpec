/-
  Witnesses for NRS_484B_250_4_o2.

  Geometry (x east, y north, metres). Intersection X (region 10): the square [-3.5, 3.5]². The
  eastbound approach lane C (11): x ≤ -3.5, y ∈ [-3.5, 0], direction east, entering X. The northbound
  approach lane E (12): x ∈ [0, 3.5], y ≤ -3.5, direction north, entering X. Pavement stop lines:
  on C (13) x ∈ [-5, -4.5]; on E (14) y ∈ [-5, -4.5]. A signal head (device 100), uncovered.

  Cars are 4.6 m × 1.8 m (half-extents 2.3, 0.9). The subject s (track 1) drives east along
  y = -1.75, sampled every second: it decelerates from 4 m/s, is at rest at x = -7.5 (front 0.2 m short
  of its line) at t = 5 s and 6 s, moves off at t = 7 s, enters X at t = 8 s (front at -2.2) and
  crosses at 3 m/s. The waiting car o (track 2) on E moves at t = 0 and is at rest from t = 1 s at
  y = -7.5 (front 0.2 m short of its line).

  Other scenes: s halting 0.2 m short of a crosswalk marking C (15, x ∈ [-6.5, -3.5]) with only a
  sign-indicated stop line on C (16) and the pavement line of E; s halting 0.3 m short of X with no
  stop line and only a crosswalk marking E (17); s approaching on a roadway segment (20) recorded as
  an approach to X, straddling the centre line into a westbound lane (21) that enters no
  intersection, with its own pavement line (22). Every figure here is the witness's own and appears
  nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_250_4_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_250_4_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mps (n : Int) : Q := Units.metresPerSecond n

def carExtent : Q × Q × Q := (cm 230, cm 90, cm 75)
def pedExtent : Q × Q × Q := (cm 30, cm 30, cm 90)

-- Regions
def inter : Structure := Build.rect 10 .intersection (cm (-350)) (cm (-350)) (cm 350) (cm 350)
def laneC : Structure :=
  Build.lane 11 [(m (-80), cm (-350)), (cm (-350), cm (-350)), (cm (-350), m 0), (m (-80), m 0)]
    Build.east (enters := some 10)
def laneE : Structure :=
  Build.lane 12 [(m 0, m (-80)), (cm 350, m (-80)), (cm 350, cm (-350)), (m 0, cm (-350))]
    Build.north (enters := some 10)
def stopLine (id : RegionId) (x0 y0 x1 y1 : Q) (carrier : RegionId) (by_ : StopLineMarking) : Structure :=
  { Build.rect id .stopLine x0 y0 x1 y1 with
    entranceOf := [carrier], entranceObserved := true, markedBy := some by_ }
def lineC : Structure := stopLine 13 (m (-5)) (cm (-350)) (cm (-450)) (m 0) 11 .pavement
def lineE : Structure := stopLine 14 (m 0) (m (-5)) (cm 350) (cm (-450)) 12 .pavement
def crosswalkC : Structure :=
  { Build.rect 15 .crosswalk (cm (-650)) (cm (-350)) (cm (-350)) (cm 350) with
    entranceOf := [11], entranceObserved := true }
def signLineC : Structure := stopLine 16 (m (-12)) (cm (-350)) (cm (-1150)) (m 0) 11 .sign
def crosswalkE : Structure :=
  { Build.rect 17 .crosswalk (cm (-350)) (cm (-650)) (cm 350) (cm (-350)) with
    entranceOf := [12], entranceObserved := true }
def roadwayR : Structure :=
  { Build.rect 20 .roadway (m (-80)) (cm (-350)) (cm (-350)) (m 0) with
    lane := some { direction := some Build.east, entersIntersection := some 10 } }
def laneWL : Structure :=
  Build.lane 21 [(m (-80), m 0), (cm (-350), m 0), (cm (-350), cm 350), (m (-80), cm 350)]
    Build.west (entersNone := true)
def lineR : Structure := stopLine 22 (m (-5)) (cm (-350)) (cm (-450)) (m 0) 20 .pavement

def mapLine : List Structure := [inter, laneC, laneE, lineC, lineE]

-- Devices
def head (governs : List RegionId) (shows : List SignalIndication) (inop : Bool) : Device :=
  { Build.signal 100 governs shows with uncovered := some true, inoperative := some inop }
def deadHead (governs : List RegionId) : Device := head governs [.dark] true
def greenHead (governs : List RegionId) : Device := head governs [.circularGreen] false

-- Road users
def subj (x y v : Int) : RoadUser :=
  Build.user 1 [.motorVehicle] (cm x, cm y) Build.east (mps v) carExtent

/-- s's x (cm) and speed (m/s): halts at its stop line at t = 5, 6 s, enters X at t = 8 s. -/
def haltLineX : Nat → Int × Int
  | 0 => (-1950, 4) | 1 => (-1550, 4) | 2 => (-1200, 3) | 3 => (-950, 2) | 4 => (-800, 1)
  | 5 => (-750, 0) | 6 => (-750, 0) | 7 => (-650, 2) | 8 => (-450, 2) | 9 => (-200, 3)
  | _ => (100, 3)
def sHaltLine (k : Nat) : RoadUser := subj (haltLineX k).1 (-175) (haltLineX k).2

/-- s halts 0.2 m short of the crosswalk marking C at t = 5, 6 s, enters X at t = 9 s. -/
def haltCrosswalkX : Nat → Int × Int
  | 0 => (-2100, 4) | 1 => (-1700, 4) | 2 => (-1350, 3) | 3 => (-1100, 2) | 4 => (-950, 1)
  | 5 => (-900, 0) | 6 => (-900, 0) | 7 => (-800, 2) | 8 => (-600, 2) | 9 => (-350, 3)
  | _ => (-50, 3)

/-- s halts 0.3 m short of X at t = 5, 6 s, enters X at t = 7 s. -/
def haltEdgeX : Nat → Int × Int
  | 0 => (-1810, 4) | 1 => (-1410, 4) | 2 => (-1060, 3) | 3 => (-810, 2) | 4 => (-660, 1)
  | 5 => (-610, 0) | 6 => (-610, 0) | 7 => (-510, 2) | 8 => (-260, 3)
  | _ => (40, 3)

/-- The car on E: moving at t = 0, at rest 0.2 m short of its line from t = 1 s. -/
def waiting (k : Nat) : RoadUser :=
  if k = 0 then Build.user 2 [.motorVehicle] (cm 175, cm (-850)) Build.north (mps 2) carExtent
  else Build.user 2 [.motorVehicle] (cm 175, cm (-750)) Build.north (mps 0) carExtent

-- Binders ↦ tracks: s ↦ 1

/-- `forbid` (violated): The head is inoperative; a car on the cross approach came to rest at its stop line 4 s before s halted at its own and is still at rest; s, having halted, enters the intersection first. -/
def forbidTrace : Trace :=
  Build.trace 11 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [sHaltLine k, waiting k] mapLine [deadHead [11]]

/-- `permit` (compliant): s halts at its stop line with no other road user in the scene and enters the intersection. (The dark head governs the intersection itself.) -/
def permitTrace : Trace :=
  Build.trace 11 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [sHaltLine k] mapLine [deadHead [10]]

/-- `idle` (not_applicable): s enters while the head governing its lane shows circular_green. -/
def idleTrace : Trace :=
  Build.trace 11 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [sHaltLine k] mapLine [greenHead [11]]

/-- `blind` (unknown): s halts and enters while whether the governing head is inoperative is not recorded. (The car on E waits as in `forbid`.) -/
def blindTrace : Trace :=
  Build.trace 11 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [sHaltLine k, waiting k] mapLine [deadHead [11]]

/-- `branch_1` (violated): s halts, then enters while a vehicle already in the intersection closes on it within the conflict horizon below the conflict clearance. -/
def branch_1Trace : Trace :=
  Build.trace 9 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sHaltLine k
      , Build.user 3 [.motorVehicle] (cm (-175), cm (200 + 200 * (8 - (k : Int)))) Build.south (mps 2) carExtent ]
      mapLine [deadHead [11]]

/-- `branch_2` (not_applicable): The head is inoperative and s enters the intersection without having halted at any place of its approach. -/
def branch_2Trace : Trace :=
  Build.trace 8 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [subj (-2500 + 400 * (k : Int)) (-175) 4] mapLine [deadHead [11]]

/-- `branch_3` (compliant): no pavement line marks C (only a sign-indicated one; the pavement line marks E); s halts short of the crosswalk marking C and enters. -/
def branch_3Trace : Trace :=
  Build.trace 11 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [subj (haltCrosswalkX k).1 (-175) (haltCrosswalkX k).2]
      [inter, laneC, laneE, crosswalkC, signLineC, lineE] [deadHead [11]]

/-- `branch_4` (compliant): no stop line and no crosswalk marks C (a crosswalk marks E); s halts short of the intersection and enters. -/
def branch_4Trace : Trace :=
  Build.trace 10 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [subj (haltEdgeX k).1 (-175) (haltEdgeX k).2]
      [inter, laneC, laneE, crosswalkE] [deadHead [11]]

/-- `branch_5` (not_applicable): s halts at its line and enters while the head governing the intersection itself shows circular_green. -/
def branch_5Trace : Trace :=
  Build.trace 11 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [sHaltLine k] mapLine [greenHead [10]]

/-- `branch_6` (violated): s approaches on a roadway segment recorded as an approach to X (no lane of its own enters X; it straddles a westbound lane that enters none), halts at its line, and enters before the car that has waited on E since before s's halt. -/
def branch_6Trace : Trace :=
  Build.trace 11 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [subj (haltLineX k).1 (-50) (haltLineX k).2, waiting k]
      [inter, roadwayR, laneWL, laneE, lineR, lineE] [deadHead [20]]

/-- `branch_7` (compliant): s halts and enters while two vehicles in the intersection do not conflict with it: one moving away north, one westbound passing 3.5 m clear. -/
def branch_7Trace : Trace :=
  Build.trace 11 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sHaltLine k
      , Build.user 4 [.motorVehicle] (cm 175, cm (500 + 300 * ((k : Int) - 8))) Build.north (mps 3) carExtent
      , Build.user 5 [.motorVehicle] (cm (200 - 300 * ((k : Int) - 8)), cm 175) Build.west (mps 3) carExtent ]
      mapLine [deadHead [11]]

/-- `branch_8` (violated): s halts and enters with no conflict at its entry; one second later, while it crosses, it closes on a pedestrian standing in its path beyond the intersection. -/
def branch_8Trace : Trace :=
  Build.trace 11 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sHaltLine k
      , Build.user 6 [.pedestrian] (cm 500, cm (-175)) Build.north (mps 0) pedExtent ]
      mapLine [deadHead [11]]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_250_4_o2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := match τ.head?, τ.getLast? with
      | some a, some b => some (a.t, b.t)
      | _, _ => none
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.inoperative"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .violated ]

end TrafficSpecWitness.NRS_484B_250_4_o2
