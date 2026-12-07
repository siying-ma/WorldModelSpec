/-
  Witnesses for LVMC_11_52_130_A4.

  Geometry (every figure here is the witness's own and appears nowhere in the rule):
  - an eastbound curb lane 10, x ∈ [-50, 10] m, y ∈ [0, 3.5] m, entering intersection 60
    (x ∈ [10, 25], y ∈ [-3.5, 7]); a highway region 20 covers both (x ∈ [-50, 60], y ∈ [-10, 10]);
  - a fire hydrant 30, a 0.3 m square beside the curb centred at y = -1 (its x per scene);
  - the subject, track 1, a motor vehicle 4.5 m × 1.8 m, centred at y = 1.75 heading east, doors
    observed closed; its body's nearest side is 1.7 m from the hydrant's outline.
  - Distances to the hydrant: "near" (body over the hydrant's x, about 1.7–3.1 m, well inside
    fifteen feet = 4.572 m); "band" (centre 7.5 m past the hydrant: 5.38 m, between fifteen and
    twenty feet = 6.096 m, by about 0.8 m and 0.7 m); "far" (centre 20 m away: about 17.7 m).
  - Three instants one second apart; the rule reads no history, so no window is set.
  The reading's values: halt tolerance 0.1 m/s (rest is 0 m/s, motion 2 m/s), standstill gap 4 m
  (the vehicle ahead is 2 m away), stop-point tolerance 5 m (marks 0.25–2.75 m away when near,
  6.25 m when far).
  Every witness ranges `requiredBy` over one small member rule whose halt case holds nowhere
  (`haltNowhere`), except branch_17, where it holds (`haltHere`).
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_130_A4
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_130_A4

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The library the rule-set operator ranges over: a rule whose halt case holds nowhere. -/
def haltNowhere : Rule :=
  { id := "WITNESS_HALT_CASE_NOWHERE"
    laws := []
    binders := [ { name := "s", cls := .tt } ]
    applicability := .tt
    obligation := .tt
    cases := [ { name := "halt", kind := .requires .halt, shown := .tt, when := .ff } ] }

/-- A member rule whose halt case holds here: some rule requires the subject to halt. -/
def haltHere : Rule :=
  { id := "WITNESS_HALT_CASE_HERE"
    laws := []
    binders := [ { name := "s", cls := .tt } ]
    applicability := .tt
    obligation := .tt
    cases := [ { name := "halt", kind := .requires .halt, shown := .tt, when := .tt } ] }

-- Structures ------------------------------------------------------------------------------------

def lane10 : Structure :=
  Build.lane 10 [(m (-50), m 0), (m 10, m 0), (m 10, cm 350), (m (-50), cm 350)] Build.east
    (enters := some 60)
def highway20 : Structure := Build.rect 20 .highway (m (-50)) (m (-10)) (m 60) (m 10)
def intersection60 : Structure := Build.rect 60 .intersection (m 10) (cm (-350)) (m 25) (m 7)
def hydrant (x : Q) : Structure :=
  { Build.rect 30 .fireHydrant (Q.sub x (cm 15)) (cm (-115)) (Q.add x (cm 15)) (cm (-85)) with
      position := some (x, m (-1)) }

def base (hx : Q) : List Structure := [lane10, highway20, intersection60, hydrant hx]

/-- A parking space along the curb under the subject. -/
def space40 (angleMarked : Bool) : Structure :=
  { Build.rect 40 .parkingSpace (m 0) (m 0) (m 10) (cm 350) with angleMarking := some angleMarked }
/-- A curb zone strip under the subject's curb side. -/
def curb41 (k : CurbZoneKind) (c : CurbColour) : Structure :=
  { Build.rect 41 .curbZone (m 0) (m 0) (m 10) (m 1) with curbKind := some k, curbColour := some c }
/-- A stop line marking lane 10's entrance, from x0 to x1. -/
def stopLine61 (x0 x1 : Q) : Structure :=
  { Build.rect 61 .stopLine x0 (m 0) x1 (cm 350) with entranceOf := [10], entranceObserved := true }
/-- A crosswalk marking lane 10's entrance, from x0 to x1. -/
def crosswalk62 (x0 x1 : Q) : Structure :=
  { Build.rect 62 .crosswalk x0 (m 0) x1 (cm 350) with entranceOf := [10], entranceObserved := true }
/-- A level crossing across the roadway, from x0 to x1. -/
def crossing63 (x0 x1 : Q) : Structure := Build.rect 63 .railwayCrossing x0 (m (-10)) x1 (m 10)

-- Devices ---------------------------------------------------------------------------------------

def police50 : Device :=
  { Build.device 50 .humanDirection [10] with humanRole := some .policeOfficer, humanIndication := some .stop }
def noParking51 : Device :=
  { Build.sign 51 .regulatorySign [10] with code := some .noParking, conditions := some {} }
def angleSign52 (spaces : List RegionId) : Device :=
  { Build.sign 52 .regulatorySign [] with
      code := some .angleParking, conditions := some {}, governsParkingSpace := some spaces }
def stopSign53 : Device := Build.sign 53 .stopSign [10]
def signal54 : Device := Build.signal 54 [10] [.circularRed]
def railway55 (l : RailLights) (g : GateState) : Device :=
  { Build.device 55 .railwaySignalOrGate [10] with railLights := some l, gate := some g }

-- Users -----------------------------------------------------------------------------------------

def car (track : TrackId) (x : Q) (speed : Q) : RoadUser :=
  Build.withSignals
    (Build.user track [.motorVehicle] (x, cm 175) Build.east speed (cm 225, cm 90, cm 75))
    (fun g => { g with doorsOpen := some [] })

/-- The subject at rest at centre x, with the hydrant at hx, the extra structures and devices. -/
def restTrace (x hx : Q) (extra : List Structure := []) (devs : List Device := [])
    (others : List RoadUser := []) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) (car 1 x Q.zero :: others) (base hx ++ extra) devs

-- Scenarios -------------------------------------------------------------------------------------

/-- `forbid` (violated): The subject, a vehicle, is at rest with its body nearer a fire hydrant than the fifteen feet; no other road user, no device and no officer is in the scene, and no rule requires it to halt: violated on the subject alone. -/
def forbidTrace : Trace := restTrace (m 3) (m 0)

/-- `permit` (compliant): The subject drives past the hydrant at a speed well above the halt tolerance, its body within the fifteen feet of it. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [car 1 (m (1 + 2 * (k : Int))) (Units.metresPerSecond 2)] (base (m 0)) []

/-- `idle` (not_applicable): The subject is at rest with no fire hydrant within the twenty feet of its body. -/
def idleTrace : Trace := restTrace (m (-20)) (m 0)

/-- `blind` (unknown): The subject is at rest near a hydrant, but the source records no body outline for it, so its ground distance to the hydrant is unknown. -/
def blindTrace : Trace := restTrace (m 3) (m 0)

/-- `branch_1` (not_applicable): The subject is at rest within the fifteen feet of a hydrant; another vehicle on the highway is at rest directly in its path ahead with the gap between the bodies below the standstill gap. -/
def branch_1Trace : Trace := restTrace (m 3) (m 0) [] [] [car 2 (cm 950) Q.zero]

/-- `branch_2` (not_applicable): The subject is at rest within the fifteen feet of a hydrant; a police officer governing its lane directs stop. -/
def branch_2Trace : Trace := restTrace (m 3) (m 0) [] [police50]

/-- `branch_3` (violated): The subject is at rest farther than the fifteen feet but within the twenty feet of a hydrant; a no_parking regulatory sign whose conditions hold governs the lane it occupies (no parking is permitted). -/
def branch_3Trace : Trace := restTrace (cm 750) (m 0) [] [noParking51]

/-- `branch_4` (not_applicable): The subject is at rest farther than the fifteen feet but within the twenty feet of a hydrant at a curb where no parking prohibition, no angle_parking sign and no angle-marked space governs its location, all associations observed (parallel parking is permitted). -/
def branch_4Trace : Trace :=
  restTrace (cm 750) (m 0) [space40 false, curb41 .restrictedParking .none] [angleSign52 []]

/-- `branch_5` (violated): The subject is at rest farther than the fifteen feet but within the twenty feet of a hydrant, overlapping a parking space that an angle_parking regulatory sign governs. -/
def branch_5Trace : Trace := restTrace (cm 750) (m 0) [space40 false] [angleSign52 [40]]

/-- `branch_6` (violated): In the band between fifteen and twenty feet, the subject at rest overlaps a parking space whose markings officially indicate angle parking; no sign. -/
def branch_6Trace : Trace := restTrace (cm 750) (m 0) [space40 true]

/-- `branch_7` (violated): In the band, the subject at rest overlaps a no_parking curb zone (curb unpainted). -/
def branch_7Trace : Trace := restTrace (cm 750) (m 0) [curb41 .noParking .none]

/-- `branch_8` (violated): In the band, the subject at rest overlaps a red-painted passenger-loading curb zone. -/
def branch_8Trace : Trace := restTrace (cm 750) (m 0) [curb41 .passengerLoading .red]

/-- `branch_9` (not_applicable): Near a hydrant, the subject is at rest 0.25 m before the stop line marking its lane's entrance, a stop sign governing its lane. -/
def branch_9Trace : Trace := restTrace (m 5) (m 5) [stopLine61 (cm 750) (m 8)] [stopSign53]

/-- `branch_10` (not_applicable): Near a hydrant, the subject is at rest 0.75 m before the crosswalk marking its lane's entrance, its lane's signal showing circular red. -/
def branch_10Trace : Trace := restTrace (m 5) (m 5) [crosswalk62 (m 8) (m 10)] [signal54]

/-- `branch_11` (not_applicable): Near a hydrant, with no stop line or crosswalk marking its lane's entrance, the subject is at rest 2.75 m before the intersection its lane enters, a stop sign governing its lane. -/
def branch_11Trace : Trace := restTrace (m 5) (m 5) [] [stopSign53]

/-- `branch_12` (violated): Near a hydrant, a stop sign governing its lane, the subject is at rest 0.75 m before the intersection but 6.25 m past the stop line that marks its lane's entrance: not at the halt place. -/
def branch_12Trace : Trace := restTrace (m 7) (m 7) [stopLine61 (m (-2)) (cm (-150))] [stopSign53]

/-- `branch_13` (violated): As branch_12 with a crosswalk marking the entrance 6.25 m behind the subject in place of the stop line. -/
def branch_13Trace : Trace := restTrace (m 7) (m 7) [crosswalk62 (m (-4)) (cm (-150))] [stopSign53]

/-- `branch_14` (not_applicable): Near a hydrant, a railway signal with flashing lights (gate up) governs the subject's lane; the subject is off the level crossing. -/
def branch_14Trace : Trace := restTrace (m 3) (m 0) [crossing63 (m 30) (m 35)] [railway55 .flashing .up]

/-- `branch_15` (not_applicable): As branch_14 with the lights dark and the gate down. -/
def branch_15Trace : Trace := restTrace (m 3) (m 0) [crossing63 (m 30) (m 35)] [railway55 .dark .down]

/-- `branch_16` (violated): As branch_14, but the subject is at rest on the level crossing. -/
def branch_16Trace : Trace := restTrace (m 3) (m 0) [crossing63 (m 0) (m 6)] [railway55 .flashing .up]

/-- `branch_17` (not_applicable): The forbid scene, where a rule of the library requires the subject to halt. -/
def branch_17Trace : Trace := restTrace (m 3) (m 0)

/-- `purpose_standing_or_parking_halt` (violated): The situation of the forbid scenario: the subject is at rest with its doors closed at the place the rule names, no other road user, device or officer in the scene and no exception holding. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car 1 (m 3) Q.zero] (base (m 0)) []

/-- `purpose_standing_or_parking_move` (compliant): The same scene and place as purpose_standing_or_parking_halt, but the subject moves through the place at a speed well above the halt tolerance: it neither stands nor parks there. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [car 1 (m (1 + 2 * (k : Int))) (Units.metresPerSecond 2)] (base (m 0)) []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (members : List Rule := [haltNowhere]) : Scenario :=
  { name := name
    rule := "LVMC_11_52_130_A4"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := members }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.region_geometry"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .violated
  , witness "branch_8" branch_8Trace .violated
  , witness "branch_9" branch_9Trace .notApplicable
  , witness "branch_10" branch_10Trace .notApplicable
  , witness "branch_11" branch_11Trace .notApplicable
  , witness "branch_12" branch_12Trace .violated
  , witness "branch_13" branch_13Trace .violated
  , witness "branch_14" branch_14Trace .notApplicable
  , witness "branch_15" branch_15Trace .notApplicable
  , witness "branch_16" branch_16Trace .violated
  , witness "branch_17" branch_17Trace .notApplicable (members := [haltHere])
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.LVMC_11_52_130_A4
