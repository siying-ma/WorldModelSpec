/-
  Witnesses for NRS_484B_210_1.

  Geometry (every figure here is the witness's own and appears nowhere in the rule). Travel is
  eastbound (+x); left is north (+y). Observations every 2 s from t = 0. The subject (track 1,
  half-extent 2.5 × 1 × 0.75 m) starts at x = −3 m and moves at `vs` m/s; the overtaken vehicle
  (track 2, same extent) starts at x = 0 and moves at `vv` = vs − 1 m/s, so the bodies stay abreast
  (longitudinal overlap 2–4 m) at every observation and the subject is 1 m/s faster. The overtaken
  vehicle shows its turn indicator off, no hand signal and zero yaw rate unless stated.

  Layout A (two-way, one lane each way, paved shoulder): highway y ∈ [−8, 8]; roadway y ∈ [0, 7];
  lane east y ∈ [0, 3.5], lane west y ∈ [3.5, 7] (count 1 each); paved shoulder y ∈ [−4, 0]. The
  subject drives on the shoulder at y = −2 (footprint y ∈ [−3, −1], touching neither roadway nor
  lane), the overtaken vehicle in the east lane at y = 1.75 (3.75 m to the subject's left). Four
  observations at vs = 15: path 0, 30, 60, 90 m, so at the last one the subject has been on the
  shoulder 90 m (> 200 ft = 60.96 m). A private driveway entrance x ∈ [25, 35], y ∈ [−8, −2] is
  under the subject's footprint at the second observation only.

  Layout B (two-way, wide roadway): roadway y ∈ [−4, 7] with the same two lanes, so y ∈ [−4, 0] is
  roadway no lane marks; shoulder y ∈ [−7, −4]. The subject at y = −2 is in the roadway, outside
  every lane.

  Layout C (two lanes each way): roadway y ∈ [0, 14]; east lanes y ∈ [3.5, 7] (ordinal 1) and
  [0, 3.5] (ordinal 2), west lanes y ∈ [7, 10.5] and [10.5, 14], count 2 each; shoulder y ∈ [−4, 0].
  Subject in the right east lane (y = 1.75), overtaken vehicle in the left one (y = 5.25).

  Layout D (one-way roadway y ∈ [0, 7], two east lanes, count 2); layout E (an intersection
  x ∈ [−30, 100], y ∈ [−4, 7], the subject at y = 0, the overtaken vehicle at y = 3.5 turning left at
  10 deg/s).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_210_1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_210_1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def ext : Q × Q × Q := (cm 250, m 1, cm 75)
def box (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]
def onHighway (st : Structure) : Structure := { st with ways := some [1] }

/-- The subject at observation k (2 s apart), speed vs. -/
def subject (classes : List RoadUserClass) (k : Nat) (vs : Int) (y : Q) : RoadUser :=
  Build.user 1 classes (m (-3 + 2 * vs * (k : Int)), y) Build.east (Units.metresPerSecond vs) ext
    (some (m (2 * vs * (k : Int))))

/-- The overtaken vehicle at observation k, speed vv. -/
def overtaken (k : Nat) (vv : Int) (y : Q) (ti : TurnIndicatorState := .off)
    (hs : HandSignal := .noSignal) (yaw : Q := Units.degrees 0) : RoadUser :=
  let u := Build.user 2 [.motorVehicle] (m (2 * vv * (k : Int)), y) Build.east (Units.metresPerSecond vv) ext
    (some (m (2 * vv * (k : Int))))
  { u with sig := { u.sig with turnIndicator := some ti, handSignal := some hs }
           kin := { u.kin with yawRate := some yaw } }

/-- A vehicle standing, doors closed. -/
def parked (x y : Q) : RoadUser :=
  let u := Build.user 3 [.motorVehicle] (x, y) Build.east (Units.metresPerSecond 0) ext (some (m 0))
  { u with sig := { u.sig with doorsOpen := some [] }, kin := { u.kin with yawRate := some (Units.degrees 0) } }

def window (n : Nat) : Option (Timestamp × Timestamp) := some (0, 2000 * ((n : Int) - 1))

-- Layout A
def highwayA : Structure := Build.rect 1 .highway (m (-200)) (m (-8)) (m 400) (m 8)
def roadwayA : Structure := onHighway (Build.rect 2 .roadway (m (-200)) (m 0) (m 400) (m 7))
def laneEastA : Structure :=
  onHighway (Build.lane 3 (box (m (-200)) (m 0) (m 400) (cm 350)) Build.east none none (some 1) (some 1))
def laneWestA : Structure :=
  onHighway (Build.lane 4 (box (m (-200)) (cm 350) (m 400) (m 7)) Build.west none none (some 1) (some 1))
def shoulderA : Structure :=
  { onHighway (Build.rect 5 .shoulder (m (-200)) (m (-4)) (m 400) (m 0)) with paved := some true }
def privateDriveway (x0 x1 : Int) : Structure :=
  { onHighway (Build.rect 6 .drivewayOrAlleyEntrance (m x0) (m (-8)) (m x1) (m (-2))) with
    entranceKind := some .driveway, privateWay := some true }
def crossingIntersection : Structure :=
  onHighway (Build.rect 7 .intersection (m 25) (m (-4)) (m 35) (m 7))
def shoulderSign : Device :=
  { Build.sign 100 .regulatorySign [5] with code := some .shoulderUsePermitted, conditions := some {} }

structure ShoulderCase where
  classes : List RoadUserClass := [.motorVehicle]
  officialKind : Option OfficialKind := none
  driveway : Bool := true
  intersection : Bool := false
  sign : Bool := false
  parkedOnShoulder : Bool := false
  permit : Option Bool := none
  handSignal : HandSignal := .noSignal

/-- Layout A: the subject on the paved shoulder, 4 observations. -/
def shoulderTrace (c : ShoulderCase) : Trace :=
  Build.trace 4 0 (Units.seconds 2) fun k t =>
    let s0 := subject c.classes k 15 (m (-2))
    let s := { s0 with officialKind := c.officialKind }
    let v := overtaken k 14 (cm 175) (hs := c.handSignal)
    Build.scene t (some 1)
      ([s, v] ++ (if c.parkedOnShoulder then [parked (m 150) (m (-2))] else []))
      ([highwayA, roadwayA, laneEastA, laneWestA, shoulderA]
        ++ (if c.driveway then [privateDriveway 25 35] else [])
        ++ (if c.intersection then [crossingIntersection] else []))
      (if c.sign then [shoulderSign] else [])
      (facts := match c.permit with
        | some b => [Build.fact "fact.emergency_vehicle_permit" [1] b]
        | none => [])

-- Layout B
def highwayB : Structure := Build.rect 1 .highway (m (-200)) (m (-10)) (m 400) (m 8)
def roadwayB : Structure := onHighway (Build.rect 2 .roadway (m (-200)) (m (-4)) (m 400) (m 7))
def shoulderB : Structure :=
  { onHighway (Build.rect 5 .shoulder (m (-200)) (m (-7)) (m 400) (m (-4))) with paved := some true }

/-- Layout B: the subject in the roadway outside every lane. -/
def roadwayTrace (n : Nat) (vs : Int) (dx0 dx1 : Int) (ti : TurnIndicatorState) (withParked : Bool) : Trace :=
  Build.trace n 0 (Units.seconds 2) fun k t =>
    Build.scene t (some 1)
      ([subject [.motorVehicle] k vs (m (-2)), overtaken k (vs - 1) (cm 175) (ti := ti)]
        ++ (if withParked then [parked (m 150) (m (-2))] else []))
      [highwayB, roadwayB, laneEastA, laneWestA, shoulderB, privateDriveway dx0 dx1]
      []

-- Layout C
def highwayC : Structure := Build.rect 1 .highway (m (-200)) (m (-4)) (m 400) (m 15)
def roadwayC : Structure := onHighway (Build.rect 2 .roadway (m (-200)) (m 0) (m 400) (m 14))
def laneE1 : Structure :=
  onHighway (Build.lane 3 (box (m (-200)) (cm 350) (m 400) (m 7)) Build.east none (some 4) (some 1) (some 2))
def laneE2 : Structure :=
  onHighway (Build.lane 4 (box (m (-200)) (m 0) (m 400) (cm 350)) Build.east (some 3) none (some 2) (some 2))
def laneW1 : Structure :=
  onHighway (Build.lane 5 (box (m (-200)) (m 7) (m 400) (cm 1050)) Build.west none (some 6) (some 1) (some 2))
def laneW2 : Structure :=
  onHighway (Build.lane 6 (box (m (-200)) (cm 1050) (m 400) (m 14)) Build.west (some 5) none (some 2) (some 2))
def shoulderC : Structure :=
  { onHighway (Build.rect 7 .shoulder (m (-200)) (m (-4)) (m 400) (m 0)) with paved := some true }
def bareHose : Structure :=
  { Build.rect 8 .obstruction (m (-50)) (m (-1)) (m 50) (cm (-50)) with
    obstructionKind := some .hose, isProtected := some false }

/-- Layout C: two marked lanes each way, 3 observations. -/
def twoLaneTrace (withOther withParked withHose : Bool) : Trace :=
  Build.trace 3 0 (Units.seconds 2) fun k t =>
    Build.scene t (some 1)
      ([subject [.motorVehicle] k 15 (cm 175)]
        ++ (if withOther then [overtaken k 14 (cm 525)] else [])
        ++ (if withParked then [parked (m 150) (cm 175)] else []))
      ([highwayC, roadwayC, laneE1, laneE2, laneW1, laneW2, shoulderC]
        ++ (if withHose then [bareHose] else []))
      []

-- Layout D
def highwayD : Structure := Build.rect 1 .highway (m (-200)) (m (-4)) (m 400) (m 8)
def roadwayD : Structure := onHighway (Build.rect 2 .oneWayRoadway (m (-200)) (m 0) (m 400) (m 7))
def laneD1 : Structure :=
  onHighway (Build.lane 3 (box (m (-200)) (cm 350) (m 400) (m 7)) Build.east none (some 4) (some 1) (some 2))
def laneD2 : Structure :=
  onHighway (Build.lane 4 (box (m (-200)) (m 0) (m 400) (cm 350)) Build.east (some 3) none (some 2) (some 2))

def oneWayTrace : Trace :=
  Build.trace 3 0 (Units.seconds 2) fun k t =>
    Build.scene t (some 1)
      [subject [.motorVehicle] k 15 (cm 175), overtaken k 14 (cm 525)]
      [highwayD, roadwayD, laneD1, laneD2]
      []

-- Layout E
def highwayE : Structure := Build.rect 1 .highway (m (-200)) (m (-8)) (m 400) (m 8)
def intersectionE : Structure := onHighway (Build.rect 7 .intersection (m (-30)) (m (-4)) (m 100) (m 7))

/-- One observation: the turn is caught at the instant it is under way (a second observation would
    have to show the heading the yaw rate turns). -/
def turningTrace : Trace :=
  Build.trace 1 0 (Units.seconds 2) fun k t =>
    Build.scene t (some 1)
      [subject [.motorVehicle] k 15 (m 0), overtaken k 14 (cm 350) (yaw := Units.degrees 10)]
      [highwayE, intersectionE]
      []

/-- `forbid` (violated): On a two-way highway with one lane in each direction, the subject drives on the paved shoulder past a travelling vehicle that lies on its left, faster than it; it has been on the shoulder for well over two hundred feet and its footprint crossed a private driveway entrance on the way. The overtaken vehicle shows no left signal and is not turning, the subject is of no class of subsection four, and no shoulder sign governs the shoulder. -/
def forbidTrace : Trace := shoulderTrace {}

/-- `permit` (compliant): On a highway with two marked lanes in each direction, no standing vehicle and no obstruction near, the subject in the right lane passes a slower travelling vehicle in the left lane. -/
def permitTrace : Trace := twoLaneTrace true false false

/-- `idle` (not_applicable): The subject travels alone on the highway; no other road user is in the scene, so it passes no vehicle. -/
def idleTrace : Trace := twoLaneTrace false false false

/-- `blind` (unknown): As forbid, but neither the projections of the two bodies on the subject's heading nor the bodies' extents are observed, so whether the subject is passing the vehicle is unknown. -/
def blindTrace : Trace := shoulderTrace {}

/-- `branch_1` (compliant): On a two-way highway with one lane in each direction, the subject passes on the right, within the roadway and outside the lane, a travelling vehicle whose left turn indicator is lit. (It travels 90 m there and crosses a private driveway, so (c) fails and (a) decides.) -/
def branch_1Trace : Trace := roadwayTrace 4 15 25 35 .left false

/-- `branch_2` (compliant): As forbid, but the subject is a tow car on a paved shoulder governed by a shoulder_use_permitted sign whose conditions hold for it. -/
def branch_2Trace : Trace := shoulderTrace { classes := [.motorVehicle, .towCar], sign := true }

/-- `branch_3` (compliant): On a one-way roadway with two lanes and no obstruction near, the subject in the right lane passes a slower vehicle in the left lane. -/
def branch_3Trace : Trace := oneWayTrace

/-- `branch_4` (compliant): As forbid, but the subject's footprint crossed no intersection and no private way entrance while on the shoulder, so condition (c)(2) holds although it has travelled more than two hundred feet there. -/
def branch_4Trace : Trace := shoulderTrace { driveway := false }

/-- `branch_5` (compliant): the overtaken vehicle is turning left in an intersection (yaw rate 10 deg/s), the subject passing on its right there; (a) by the turn under way. -/
def branch_5Trace : Trace := turningTrace

/-- `branch_6` (violated): as forbid, but the subject's footprint crossed an intersection, not a driveway, on the shoulder. -/
def branch_6Trace : Trace := shoulderTrace { driveway := false, intersection := true }

/-- `branch_7` (violated): as permit, but a vehicle stands in the subject's lane ahead. -/
def branch_7Trace : Trace := twoLaneTrace true true false

/-- `branch_8` (violated): as branch_4, but a vehicle stands on the shoulder ahead. -/
def branch_8Trace : Trace := shoulderTrace { driveway := false, parkedOnShoulder := true }

/-- `branch_9` (compliant): in the roadway outside every lane, crossing a private driveway, for 32 m only; (c)(1) by the distance. -/
def branch_9Trace : Trace := roadwayTrace 3 8 10 18 .off false

/-- `branch_10` (violated): as branch_9, but a vehicle stands in the roadway's unmarked part ahead. -/
def branch_10Trace : Trace := roadwayTrace 3 8 10 18 .off true

/-- `branch_11` (violated): as permit, but a bare hose lies 1.25 m from the subject's body. -/
def branch_11Trace : Trace := twoLaneTrace true false true

/-- `branch_12` (violated): as forbid, with a shoulder_use_permitted sign governing the shoulder, the subject of no class of subsection 4 and recorded as holding no emergency-vehicle permit. -/
def branch_12Trace : Trace := shoulderTrace { sign := true, permit := some false }

/-- `branch_13` (compliant): as branch_12, the subject an authorized emergency vehicle. -/
def branch_13Trace : Trace := shoulderTrace { classes := [.motorVehicle, .emergencyVehicle], sign := true, permit := some false }

/-- `branch_14` (compliant): as branch_12, the subject holding an emergency-vehicle permit. -/
def branch_14Trace : Trace := shoulderTrace { sign := true, permit := some true }

/-- `branch_15` (compliant): as branch_12, the subject a traffic incident management vehicle. -/
def branch_15Trace : Trace :=
  shoulderTrace { classes := [.motorVehicle, .officialVehicle], officialKind := some .incidentManagement,
                  sign := true, permit := some false }

/-- `branch_16` (compliant): as branch_12, the subject a public transit bus. -/
def branch_16Trace : Trace :=
  shoulderTrace { classes := [.motorVehicle, .bus, .transitBus], sign := true, permit := some false }

/-- `branch_17` (compliant): as forbid, the overtaken driver giving a left arm signal. -/
def branch_17Trace : Trace := shoulderTrace { handSignal := .left }

def witness (name : String) (τ : Trace) (expected : Verdict) (n : Nat)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_210_1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := window n
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated 4
  , witness "permit" permitTrace .compliant 3
  , witness "idle" idleTrace .notApplicable 3
  , witness "blind" blindTrace (.unknown []) 4 ["rel.longitudinal_overlap", "kin.extent"]
  , witness "branch_1" branch_1Trace .compliant 4
  , witness "branch_2" branch_2Trace .compliant 4
  , witness "branch_3" branch_3Trace .compliant 3
  , witness "branch_4" branch_4Trace .compliant 4
  , witness "branch_5" branch_5Trace .compliant 1
  , witness "branch_6" branch_6Trace .violated 4
  , witness "branch_7" branch_7Trace .violated 3
  , witness "branch_8" branch_8Trace .violated 4
  , witness "branch_9" branch_9Trace .compliant 3
  , witness "branch_10" branch_10Trace .violated 3
  , witness "branch_11" branch_11Trace .violated 3
  , witness "branch_12" branch_12Trace .violated 4
  , witness "branch_13" branch_13Trace .compliant 4
  , witness "branch_14" branch_14Trace .compliant 4
  , witness "branch_15" branch_15Trace .compliant 4
  , witness "branch_16" branch_16Trace .compliant 4
  , witness "branch_17" branch_17Trace .compliant 4 ]

end TrafficSpecWitness.NRS_484B_210_1
