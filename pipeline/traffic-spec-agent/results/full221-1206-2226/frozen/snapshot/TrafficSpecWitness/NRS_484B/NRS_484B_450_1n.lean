/-
  Witnesses for NRS_484B_450_1n.

  Geometry (metres, +x east, +y north): a curb runs along y = 0; the travel lane (region 10) is the
  strip y ∈ [0, 3.5], x ∈ [-50, 20], direction east. A driveway entrance (region 20) is the rectangle
  x ∈ [10, 14], y ∈ [-1, 0] on the curb side. Car s (track 1) is 4.5 m × 1.8 m (half extents
  2.25, 0.9, 0.75), heading east with its centre at y = 1.0, so its body spans y ∈ [0.1, 1.9].
  - At rest at x = 7.25 its front is at x = 9.5: the body is about 0.51 m from the entrance, well
    inside 5 ft (1.524 m).
  - In `idle` its centre is at x = -2.25: the front at x = 0, 10 m from the entrance.
  - Device layout (branch_7, branch_8): the driveway entrance (region 21) is x ∈ [12, 16],
    y ∈ [-1, 0]; s rests at x = 15.25 (front at 17.5, 0.1 m from the entrance); a stop line (region 40,
    x ∈ [18, 18.5]) marks the lane's entrance into the intersection (region 30, x ∈ [20, 35]); the lane
    enters it. s is 0.5 m short of the line, inside the 5 m stop-point tolerance.
  - branch_3: a pedestrian (track 2) at x = 9.25 walks south at 1.5 m/s from y = 4.5: its centre
    reaches (9.25, 1.0) — 2.0 m from s's centre, below the 2.5 m clearance — within 2.33 s; its
    lateral offset (≥ 2.0 m) keeps it out of s's path ahead (half the widths' sum is 1.2 m).
  - branch_4: car o (track 3) stands ahead of s at x = 13.75, its rear 2.0 m from s's front (at most
    the 4 m standstill gap), in s's path ahead; neither moves.
  Instants: three scenes 0.5 s apart.
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_450_1n
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_450_1n

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def still : Q := Q.zero
def carExtent : Q × Q × Q := (cm 225, cm 90, cm 75)
def pedExtent : Q × Q × Q := (cm 25, cm 30, cm 90)

/-- Car s at (x, 1.0) heading east at `v`, no door open. -/
def carS (classes : List RoadUserClass) (x : Q) (v : Q) : RoadUser :=
  Build.withSignals (Build.user 1 classes (x, cm 100) Build.east v carExtent)
    (fun g => { g with doorsOpen := some [] })

def privateCar : List RoadUserClass := [.motorVehicle]
def postalVan : List RoadUserClass := [.motorVehicle, .officialVehicle]

def postal (u : RoadUser) : RoadUser := { u with officialKind := some .postal }

/-- The travel lane along the curb; `enters` the intersection where the device layout has one. -/
def laneOf (enters : Option RegionId) : Structure :=
  Build.lane 10 [(m (-50), m 0), (m 20, m 0), (m 20, cm 350), (m (-50), cm 350)] Build.east
    (enters := enters)

def drivewayAt (id : RegionId) (kind : EntranceKind) (x0 x1 : Q) : Structure :=
  { Build.rect id .drivewayOrAlleyEntrance x0 (m (-1)) x1 (m 0) with
      entranceKind := some kind, privateWay := some true }

/-- The plain layout: the lane and the driveway entrance at x ∈ [10, 14]. -/
def plain : List Structure := [laneOf none, drivewayAt 20 .driveway (m 10) (m 14)]

/-- The device layout: lane entering an intersection, a stop line marking that entrance, and a
    driveway entrance at x ∈ [12, 16]. -/
def junction : List Structure :=
  [ laneOf (some 30)
  , drivewayAt 21 .driveway (m 12) (m 16)
  , { Build.rect 40 .stopLine (m 18) (m 0) (cm 1850) (cm 350) with
        entranceOf := [10], entranceObserved := true, markedBy := some .pavement }
  , Build.rect 30 .intersection (m 20) (m (-10)) (m 35) (cm 1350) ]

def dt : Q := Units.milliseconds 500

def staticTrace (users : List RoadUser) (structures : List Structure) (devices : List Device)
    (facts : List DeclaredFact := []) : Trace :=
  Build.trace 3 0 dt fun _k t =>
    Build.scene t (some 1) users structures devices (facts := facts)

def human (id : DeviceId) (role : HumanRole) : Device :=
  { Build.device id .humanDirection [10] with humanRole := some role, humanIndication := some .stop }

def railway (lights : RailLights) (gate : GateState) : Device :=
  { Build.device 103 .railwaySignalOrGate [10] with railLights := some lights, gate := some gate }

/-- `forbid` (violated): Car s, no postal vehicle, stands at rest at the curb with its body 0.5 m from a driveway entrance of kind driveway; no other road user, officer or device; no rule requires it to halt. -/
def forbidTrace : Trace := staticTrace [carS privateCar (cm 725) still] plain []

/-- `permit` (compliant): Same place, but s drives past the driveway entrance at 6 m/s. -/
def permitTrace : Trace :=
  Build.trace 3 0 dt fun k t =>
    Build.scene t (some 1) [carS privateCar (cm (700 + 300 * Int.ofNat k)) (Units.metresPerSecond 6)] plain []

/-- `idle` (not_applicable): Car s stands at rest at the curb 10 m from the nearest driveway entrance. -/
def idleTrace : Trace := staticTrace [carS privateCar (cm (-225)) still] plain []

/-- `blind` (unknown): Car s stands at rest near a driveway entrance whose boundary is not recorded, so the distance to it is unknown. -/
def blindTrace : Trace := staticTrace [carS privateCar (cm 725) still] plain []

/-- `branch_1` (not_applicable): As forbid, but s is an official vehicle of kind postal and the source declares it on official business. -/
def branch_1Trace : Trace :=
  staticTrace [postal (carS postalVan (cm 725) still)] plain []
    [Build.fact "fact.on_official_business" [1] true]

/-- `branch_2` (violated): As forbid, s an official vehicle of kind postal, but the source holds a record that it is off its run (fact.on_official_business false). -/
def branch_2Trace : Trace :=
  staticTrace [postal (carS postalVan (cm 725) still)] plain []
    [Build.fact "fact.on_official_business" [1] false]

/-- `branch_3` (compliant): As forbid, but a pedestrian walking toward s's front approaches within the conflict horizon to below the conflict clearance. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 dt fun k t =>
    Build.scene t (some 1)
      [ carS privateCar (cm 725) still
      , Build.user 2 [.pedestrian] (cm 925, cm (450 - 75 * Int.ofNat k)) Build.south (cm 150) pedExtent ]
      plain []

/-- `branch_4` (compliant): As forbid, but car o stands directly ahead of s, 2 m from its front: s is held in a queue. -/
def branch_4Trace : Trace :=
  staticTrace
    [ carS privateCar (cm 725) still
    , Build.user 3 [.motorVehicle] (cm 1375, cm 100) Build.east still carExtent ]
    plain []

/-- `branch_5` (compliant): As forbid, but a flagger directs s's lane to stop, and a rule of the set requires s to halt for it (in compliance with law). -/
def branch_5Trace : Trace := staticTrace [carS privateCar (cm 725) still] plain [human 100 .flagger]

/-- `branch_6` (compliant): As forbid, but a police officer directs s's lane to stop. -/
def branch_6Trace : Trace := staticTrace [carS privateCar (cm 725) still] plain [human 100 .policeOfficer]

/-- `branch_7` (compliant): s rests at the stop line of a stop sign's approach, its body by a driveway. -/
def branch_7Trace : Trace :=
  staticTrace [carS privateCar (cm 1525) still] junction [Build.sign 101 .stopSign [10]]

/-- `branch_8` (compliant): as branch_7, but the approach is governed by a signal head showing circular red. -/
def branch_8Trace : Trace :=
  staticTrace [carS privateCar (cm 1525) still] junction [Build.signal 102 [10] [.circularRed]]

/-- `branch_9` (compliant): As forbid, but a railway signal governing s's lane flashes its lights (gate up). -/
def branch_9Trace : Trace :=
  staticTrace [carS privateCar (cm 725) still] plain [railway .flashing .up]

/-- `branch_10` (compliant): As forbid, but a railway gate governing s's lane is down (lights dark). -/
def branch_10Trace : Trace :=
  staticTrace [carS privateCar (cm 725) still] plain [railway .dark .down]

/-- `branch_11` (not_applicable): As forbid, but the entrance is an alley's, not a driveway's. -/
def branch_11Trace : Trace :=
  staticTrace [carS privateCar (cm 725) still] [laneOf none, drivewayAt 20 .alley (m 10) (m 14)] []

/-- `purpose_standing_or_parking_halt` (violated): Car s, no postal vehicle, comes to rest with its body 0.5 m from a driveway entrance; no other road user, officer or device. -/
def purpose_standing_or_parking_haltTrace : Trace := staticTrace [carS privateCar (cm 725) still] plain []

/-- `purpose_standing_or_parking_move` (compliant): Same situation, but s creeps past the driveway entrance at 1 m/s without coming to rest. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 dt fun k t =>
    Build.scene t (some 1) [carS privateCar (cm (800 + 50 * Int.ofNat k)) (Units.metresPerSecond 1)] plain []

/-- The rule the `requiredBy` of s5 ranges over in these witnesses: a vehicle halts where a flagger
    directing stop governs a travel region it occupies. -/
def memberHaltForFlagger : Rule :=
  let atRest : Formula := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"]
  { id := "MEMBER_halt_for_flagger"
    laws := []
    binders := [ { name := "s", cls := .tt } ]
    applicability :=
      .existsDevice (.lit "human_direction") "h"
        (.and (.atom "dev_human_direction_role" [.var "h", .lit "flagger"] [])
          (.and (.atom "dev_human_direction_indication" [.var "h", .lit "stop"] [])
            (.existsRegion (.lit "travel_region") "r"
              (.and (.atom "dev_governs" [.var "h", .var "r"] [])
                    (.atom "rel_occupies" [.var "s", .var "r"] [])))))
    obligation := atRest
    cases := [ { name := "halt_for_flagger", kind := .requires .halt, shown := atRest } ] }

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_450_1n"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [memberHaltForFlagger] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.region_geometry"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .compliant
  , witness "branch_11" branch_11Trace .notApplicable
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.NRS_484B_450_1n
