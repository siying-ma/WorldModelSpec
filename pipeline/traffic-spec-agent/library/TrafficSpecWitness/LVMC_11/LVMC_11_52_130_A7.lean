/-
  Witnesses for LVMC_11_52_130_A7.

  Geometry (the witness's own figures, none of them in the rule). An eastbound street: the highway
  region 30 spans x ∈ [-60, 60], y ∈ [-6, 10]; the curb lane 10 spans y ∈ [0, 4] and the inner lane 11
  y ∈ [-4, 0], both directed east. The driveway entrance 20 meets the curb lane at its north edge:
  x ∈ [-3, 3], y ∈ [4, 6]. The subject (track 1) is a car 4.5 m long and 1.8 m wide (half-extent
  2.25 × 0.9), heading east, doors closed. At rest at (0, 3.5) its body (y ∈ [2.6, 4.4]) overlaps the
  entrance. Three instants one second apart.

  Against the reading: five feet is 1.524 m; the frontage reach 3.5 m; the standstill gap 4 m; the
  stop-point tolerance 5 m; the halt tolerance 0.1 m/s (moving witnesses run at 10 m/s).

  Every witness carries one set member for `requiredBy`: a small rule requiring a halt of a road
  user whose body overlaps a sidewalk (the halt before a sidewalk); it holds only in branch_14.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_130_A7
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_130_A7

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The set member `requiredBy` ranges over in every witness: a halt required of a road user whose
    body overlaps a sidewalk. -/
def memberHaltAtSidewalk : Rule :=
  { id := "member_halt_at_sidewalk"
    laws := []
    binders := [ { name := "s", cls := .tt } ]
    applicability := .existsRegion (.lit "sidewalk") "w" (.atom "rel_occupies" [.var "s", .var "w"] [])
    obligation := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"]
    cases :=
      [ { name := "halt_at_sidewalk", kind := .requires .halt
          shown := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"] } ] }

-- Structures
def highway : Structure := Build.rect 30 .highway (m (-60)) (m (-6)) (m 60) (m 10)

def curbLane (xEnd : Q := m 60) (enters : Option RegionId := none) : Structure :=
  Build.lane 10 [(m (-60), m 0), (xEnd, m 0), (xEnd, m 4), (m (-60), m 4)] Build.east (enters := enters)

def innerLane : Structure :=
  Build.lane 11 [(m (-60), m (-4)), (m 60, m (-4)), (m 60, m 0), (m (-60), m 0)] Build.east

def entrance (kind : EntranceKind := .driveway) (priv : Bool := false) : Structure :=
  { Build.rect 20 .drivewayOrAlleyEntrance (m (-3)) (m 4) (m 3) (m 6) with
      entranceKind := some kind, privateWay := some priv }

def baseStructures (kind : EntranceKind := .driveway) (priv : Bool := false) : List Structure :=
  [highway, curbLane, innerLane, entrance kind priv]

/-- A stop line or a crosswalk marking the curb lane's entrance, from x0 to x1. -/
def mark (id : RegionId) (kind : StructureKind) (x0 x1 : Q) : Structure :=
  { Build.rect id kind x0 (m 0) x1 (m 4) with entranceOf := [10], entranceObserved := true }

-- Road users
def subjectAt (x y : Q) (speed : Q) (classes : List RoadUserClass := [.motorVehicle]) : RoadUser :=
  Build.withSignals (Build.user 1 classes (x, y) Build.east speed (cm 225, cm 90, cm 75))
    fun g => { g with doorsOpen := some [] }

def postal (x y : Q) : RoadUser :=
  { subjectAt x y Q.zero [.motorVehicle, .officialVehicle] with officialKind := some .postal }

def otherCar (x y : Q) : RoadUser :=
  Build.user 2 [.motorVehicle] (x, y) Build.east Q.zero (cm 225, cm 90, cm 75)

/-- A scene of three static instants. -/
def staticTrace (users : List RoadUser) (structs : List Structure) (devs : List Device := [])
    (facts : List DeclaredFact := []) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) users structs devs (facts := facts)

/-- The subject driving east along the curb lane at 10 m/s: x = -20, -10, 0. -/
def drivingTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [subjectAt (m (-20 + 10 * (k : Int))) (cm 350) (m 10)] baseStructures []

/-- `forbid` (violated): The subject, a vehicle of no postal kind, is at rest at the curb across a driveway entrance recorded public, its body overlapping the entrance; no other road user, device or officer is in the scene: violated on the subject alone. -/
def forbidTrace : Trace := staticTrace [subjectAt (m 0) (cm 350) Q.zero] baseStructures

/-- `permit` (compliant): The subject drives along the curb lane past the driveway entrance at a speed well above the halt tolerance. -/
def permitTrace : Trace := drivingTrace

/-- `idle` (not_applicable): The subject is at rest at the curb farther than five feet from any driveway entrance and not abreast of one. -/
def idleTrace : Trace := staticTrace [subjectAt (m (-20)) (cm 350) Q.zero] baseStructures

/-- `blind` (unknown): The subject is at rest near a driveway entrance, but the source records no body outline for it, so its distance to the entrance is unknown. -/
def blindTrace : Trace := staticTrace [subjectAt (m 0) (cm 300) Q.zero] baseStructures

/-- `branch_1` (not_applicable): The subject is at rest across a public driveway entrance; another vehicle on the highway is at rest directly in its path ahead within the standstill gap. -/
def branch_1Trace : Trace :=
  staticTrace [subjectAt (m 0) (cm 350) Q.zero, otherCar (cm 650) (cm 350)] baseStructures

/-- `branch_2` (not_applicable): The subject is at rest across a driveway entrance recorded private, and the trace declares fact.private_way_owner_or_invitee true for the subject and that entrance. -/
def branch_2Trace : Trace :=
  staticTrace [subjectAt (m 0) (cm 350) Q.zero] (baseStructures .driveway true) []
    [Build.fact "fact.private_way_owner_or_invitee" [1] true [20]]

/-- `branch_3` (violated): The same scene as branch_2, but the trace declares fact.private_way_owner_or_invitee false for the subject and that entrance. -/
def branch_3Trace : Trace :=
  staticTrace [subjectAt (m 0) (cm 350) Q.zero] (baseStructures .driveway true) []
    [Build.fact "fact.private_way_owner_or_invitee" [1] false [20]]

/-- `branch_4` (violated): The subject is at rest across a driveway entrance recorded not private (public), and the trace declares fact.private_way_owner_or_invitee true for the subject and that entrance: the exception reaches private driveways only. -/
def branch_4Trace : Trace :=
  staticTrace [subjectAt (m 0) (cm 350) Q.zero] (baseStructures .driveway false) []
    [Build.fact "fact.private_way_owner_or_invitee" [1] true [20]]

/-- `branch_5` (not_applicable): The subject, an ru.official_vehicle of kind postal, is at rest across a public driveway entrance, and the trace declares fact.on_official_business true for it. -/
def branch_5Trace : Trace :=
  staticTrace [postal (m 0) (cm 350)] baseStructures []
    [Build.fact "fact.on_official_business" [1] true]

/-- `branch_6` (violated): The same scene as branch_5, but the trace declares fact.on_official_business false for the postal vehicle. -/
def branch_6Trace : Trace :=
  staticTrace [postal (m 0) (cm 350)] baseStructures []
    [Build.fact "fact.on_official_business" [1] false]

/-- `branch_7` (not_applicable): a police officer governing the curb lane directs the subject, at rest across the entrance, to stop. -/
def branch_7Trace : Trace :=
  staticTrace [subjectAt (m 0) (cm 350) Q.zero] baseStructures
    [{ Build.device 100 .humanDirection [10] with
        humanRole := some .policeOfficer, humanIndication := some .stop }]

/-- `branch_8` (violated): the same officer signals proceed: no direction to halt. -/
def branch_8Trace : Trace :=
  staticTrace [subjectAt (m 0) (cm 350) Q.zero] baseStructures
    [{ Build.device 100 .humanDirection [10] with
        humanRole := some .policeOfficer, humanIndication := some .proceed }]

/-- `branch_9` (not_applicable): a stop sign governs the curb lane; its stop line (x ∈ [4, 4.3]) is 1.75 m ahead of the subject's front. -/
def branch_9Trace : Trace :=
  staticTrace [subjectAt (m 0) (cm 350) Q.zero]
    (baseStructures ++ [mark 41 .stopLine (m 4) (cm 430)])
    [Build.sign 100 .stopSign [10]]

/-- `branch_10` (not_applicable): a signal governing the curb lane shows circular red; the crosswalk marking the lane's entrance (x ∈ [4, 7]) is 1.75 m ahead. -/
def branch_10Trace : Trace :=
  staticTrace [subjectAt (m 0) (cm 350) Q.zero]
    (baseStructures ++ [mark 42 .crosswalk (m 4) (m 7)])
    [Build.signal 100 [10] [.circularRed]]

/-- `branch_11` (violated): the same signal shows circular green at a stop line 1.75 m ahead: no direction to halt. -/
def branch_11Trace : Trace :=
  staticTrace [subjectAt (m 0) (cm 350) Q.zero]
    (baseStructures ++ [mark 41 .stopLine (m 4) (cm 430)])
    [Build.signal 100 [10] [.circularGreen]]

/-- `branch_12` (not_applicable): a stop sign governs the curb lane, which ends at x = 4 entering intersection 40 with no stop line or crosswalk; the subject, 1.75 m short of it, is not in it. -/
def branch_12Trace : Trace :=
  staticTrace [subjectAt (m 0) (cm 350) Q.zero]
    [highway, curbLane (m 4) (some 40), innerLane, entrance,
     Build.rect 40 .intersection (m 4) (m (-6)) (m 30) (m 10)]
    [Build.sign 100 .stopSign [10]]

/-- `branch_13` (not_applicable): a railway signal governing the curb lane flashes, its gate still up; the crossing (x ∈ [6, 9]) lies ahead, the subject not on it. -/
def branch_13Trace : Trace :=
  staticTrace [subjectAt (m 0) (cm 350) Q.zero]
    (baseStructures ++ [Build.rect 43 .railwayCrossing (m 6) (m (-4)) (m 9) (m 4)])
    [{ Build.device 100 .railwaySignalOrGate [10] with
        railLights := some .flashing, gate := some .up }]

/-- `branch_22` (not_applicable): the same crossing, its lights dark and its gate lowering. -/
def branch_22Trace : Trace :=
  staticTrace [subjectAt (m 0) (cm 350) Q.zero]
    (baseStructures ++ [Build.rect 43 .railwayCrossing (m 6) (m (-4)) (m 9) (m 4)])
    [{ Build.device 100 .railwaySignalOrGate [10] with
        railLights := some .dark, gate := some .lowering }]

/-- `branch_21` (not_applicable): the scene of branch_12, with a stop line and a crosswalk that mark the inner lane's entrance only: no mark of the curb lane, so the halt short of the intersection counts. -/
def branch_21Trace : Trace :=
  staticTrace [subjectAt (m 0) (cm 350) Q.zero]
    [highway, curbLane (m 4) (some 40), innerLane, entrance,
     Build.rect 40 .intersection (m 4) (m (-6)) (m 30) (m 10),
     { Build.rect 41 .stopLine (m 4) (m (-4)) (cm 430) (m 0) with entranceOf := [11], entranceObserved := true },
     { Build.rect 42 .crosswalk (cm 430) (m (-4)) (m 7) (m 0) with entranceOf := [11], entranceObserved := true }]
    [Build.sign 100 .stopSign [10]]

/-- `branch_14` (not_applicable): the subject's body overlaps a sidewalk (y ∈ [4.2, 8]) at the entrance: the set member requires it to halt there (in compliance with law). -/
def branch_14Trace : Trace :=
  staticTrace [subjectAt (m 0) (cm 350) Q.zero]
    (baseStructures ++ [Build.rect 44 .sidewalk (m (-60)) (cm 420) (m 60) (m 8)])

/-- `branch_15` (violated): at rest in the curb lane abreast of the entrance, 2.1 m from it (beyond five feet, within the frontage reach): in front of the driveway. -/
def branch_15Trace : Trace := staticTrace [subjectAt (m 0) (m 1) Q.zero] baseStructures

/-- `branch_16` (violated): at rest just east of the entrance, not abreast of it, its body 0.75 m from it: within five feet. -/
def branch_16Trace : Trace := staticTrace [subjectAt (m 6) (cm 350) Q.zero] baseStructures

/-- `branch_17` (not_applicable): at rest in the inner lane abreast of the entrance but 5.6 m from it: beyond the frontage reach and five feet. -/
def branch_17Trace : Trace := staticTrace [subjectAt (m 0) (cm (-250)) Q.zero] baseStructures

/-- `branch_18` (not_applicable): the entrance is an alley's, not a driveway's. -/
def branch_18Trace : Trace := staticTrace [subjectAt (m 0) (cm 350) Q.zero] (baseStructures .alley false)

/-- `branch_19` (violated): another vehicle in the subject's path ahead lies 8 m from it, beyond the standstill gap. -/
def branch_19Trace : Trace :=
  staticTrace [subjectAt (m 0) (cm 350) Q.zero, otherCar (cm 1250) (cm 350)] baseStructures

/-- `branch_20` (violated): a stop sign governs the curb lane, but its stop line (x ∈ [20, 20.3]) is 17.75 m ahead: no halt at the stop point. -/
def branch_20Trace : Trace :=
  staticTrace [subjectAt (m 0) (cm 350) Q.zero]
    (baseStructures ++ [mark 41 .stopLine (m 20) (cm 2030)])
    [Build.sign 100 .stopSign [10]]

/-- `purpose_standing_or_parking_halt` (violated): The situation of the forbid scenario: the subject is at rest with its doors closed at the place the rule names, no other road user, device or officer in the scene and no exception holding. -/
def purpose_standing_or_parking_haltTrace : Trace := forbidTrace

/-- `purpose_standing_or_parking_move` (compliant): The same scene and place as purpose_standing_or_parking_halt, but the subject moves through the place at a speed well above the halt tolerance: it neither stands nor parks there. -/
def purpose_standing_or_parking_moveTrace : Trace := drivingTrace

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_52_130_A7"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [memberHaltAtSidewalk] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.region_geometry"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .notApplicable
  , witness "branch_8" branch_8Trace .violated
  , witness "branch_9" branch_9Trace .notApplicable
  , witness "branch_10" branch_10Trace .notApplicable
  , witness "branch_11" branch_11Trace .violated
  , witness "branch_12" branch_12Trace .notApplicable
  , witness "branch_13" branch_13Trace .notApplicable
  , witness "branch_14" branch_14Trace .notApplicable
  , witness "branch_15" branch_15Trace .violated
  , witness "branch_16" branch_16Trace .violated
  , witness "branch_17" branch_17Trace .notApplicable
  , witness "branch_18" branch_18Trace .notApplicable
  , witness "branch_19" branch_19Trace .violated
  , witness "branch_20" branch_20Trace .violated
  , witness "branch_21" branch_21Trace .notApplicable
  , witness "branch_22" branch_22Trace .notApplicable
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.LVMC_11_52_130_A7
