/-
  Witnesses for LVMC_11_52_130_A7.

  Geometry (the witness's own figures, none in the rule): an eastbound curb lane (region 10) from
  x = −50 m to x = 50 m, y ∈ [0, 3.5] m, the curb at y = 0. A driveway entrance (region 20, kind
  driveway, recorded public unless a witness says otherwise) south of the curb, x ∈ [−2, 2] m,
  y ∈ [−4, −1.9] m. The subject s (track 1) is a car, half-extents 2.25 × 0.9 × 0.75 m, its
  reference point at y = 1 m, so its body covers y ∈ [0.1, 1.9] m: 2.0 m from the driveway's
  outline across the curb. At rest at x = 0 it is abreast of the driveway (gap along the lane 0).
  Three instants 1 s apart unless a witness says otherwise.

  The rule-set operator `requiredBy halt` ranges, in every witness, over one small member rule:
  a road user occupying a crosswalk is required to halt. No witness but branch_7 has s on a
  crosswalk, so the operator is decidedly false there.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_130_A7
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_130_A7

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The member of the `requiredBy` set: a road user on a crosswalk is required to halt. -/
def memberHaltOnCrosswalk : Rule :=
  { id := "MEMBER_HALT_ON_CROSSWALK"
    laws := ["MEMBER-HALT-ON-CROSSWALK"]
    binders := [ { name := "x", cls := .tt } ]
    applicability := .existsRegion (.lit "crosswalk") "w" (.atom "rel_occupies" [.var "x", .var "w"] [])
    obligation := .cmp (.measure "kin_speed" [.var "x"]) .le (.lit Q.zero .metrePerSecond)
    cases :=
      [ { name := "halt_on_crosswalk"
          kind := .requires .halt
          shown := .cmp (.measure "kin_speed" [.var "x"]) .le (.lit Q.zero .metrePerSecond) } ] }

/-- Car half-extents. -/
def ext : Q × Q × Q := (cm 225, cm 90, cm 75)

/-- The subject at x, heading east, at a speed. -/
def car (x : Q) (speed : Q) : RoadUser := Build.user 1 [.motorVehicle] (x, m 1) Build.east speed ext

/-- The subject at rest abreast of the driveway. -/
def parked : RoadUser := car Q.zero Q.zero

/-- The curb lane, from x = −50 m to x1; the entrance it runs into, if any. -/
def laneTo (x1 : Q) (enters : Option RegionId := none) : Structure :=
  Build.lane 10 [(m (-50), m 0), (x1, m 0), (x1, cm 350), (m (-50), cm 350)] Build.east
    (enters := enters) (entersNone := enters.isNone)

def lane : Structure := laneTo (m 50)

/-- A paved shoulder along the curb (eastbound), y ∈ [0, 2.5] m, and the travel lane beside it,
    y ∈ [2.5, 6] m: s at the curb overlaps the shoulder and no lane. -/
def shoulder : Structure :=
  { Build.lane 11 [(m (-50), m 0), (m 50, m 0), (m 50, cm 250), (m (-50), cm 250)] Build.east
      (entersNone := true) with kind := .shoulder }

def laneBeside : Structure :=
  Build.lane 12 [(m (-50), cm 250), (m 50, cm 250), (m 50, m 6), (m (-50), m 6)] Build.east
    (entersNone := true)

/-- The driveway entrance; `priv` its recorded private attribute. -/
def driveway (priv : Bool := false) : Structure :=
  { Build.rect 20 .drivewayOrAlleyEntrance (m (-2)) (m (-4)) (m 2) (cm (-190)) with
      entranceKind := some .driveway, privateWay := some priv }

def sc (t : Timestamp) (users : List RoadUser) (structs : List Structure) (devs : List Device := [])
    (facts : List DeclaredFact := []) : Scene :=
  Build.scene t (some 1) users structs devs (facts := facts)

/-- Three still scenes, 1 s apart. -/
def still (users : List RoadUser) (structs : List Structure) (devs : List Device := [])
    (facts : List DeclaredFact := []) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => sc t users structs devs facts

/-- `forbid` (violated): s, an ordinary car, is at rest at the curb abreast of a driveway entrance of kind driveway, 2 m from its outline; no fact is declared for s; no other road user, device or police officer is in the scene. -/
def forbidTrace : Trace := still [parked] [lane, driveway]

/-- `permit` (compliant): s drives past the driveway entrance without halting (x = −10, 0, 10 m at 10 m/s). -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sc t [car (m (-10 + 10 * (k : Int))) (Units.metresPerSecond 10)] [lane, driveway]

/-- `idle` (not_applicable): s is at rest at the curb 10 m along the lane from the nearest driveway entrance (body x ∈ [12, 16.5] m). -/
def idleTrace : Trace := still [car (cm 1425) Q.zero] [lane, driveway]

/-- `blind` (unknown): s is at rest at the curb near a driveway entrance whose outline is not recorded (st.region_geometry masked); no fact, other road user, device or officer. -/
def blindTrace : Trace := forbidTrace

/-- `purpose_standing_or_parking_halt` (violated): The situation of forbid: s at rest at the place the paragraph lists, no exception holding. -/
def purpose_standing_or_parking_haltTrace : Trace := forbidTrace

/-- `purpose_standing_or_parking_move` (compliant): The same scene as purpose_standing_or_parking_halt, every other road user and device unchanged, but s moves through the place at a speed above p.halt_speed_tolerance. -/
def purpose_standing_or_parking_moveTrace : Trace := permitTrace

/-- `branch_1` (not_applicable): As forbid, but the driveway is recorded private, s stands with every door closed, and the source declares fact.owner_or_invitee_of_region true for s and the driveway. -/
def branch_1Trace : Trace :=
  still [Build.withSignals parked (fun g => { g with doorsOpen := some [] })] [lane, driveway true] []
    [Build.fact "fact.owner_or_invitee_of_region" [1] true [20]]

/-- `branch_2` (violated): As branch_1, but s is at rest with its curb-side door open: it is stopping or standing to load, not parking, so the owner's exception does not apply. -/
def branch_2Trace : Trace :=
  still [Build.withSignals parked (fun g => { g with doorsOpen := some [.curb] })] [lane, driveway true] []
    [Build.fact "fact.owner_or_invitee_of_region" [1] true [20]]

/-- `branch_3` (not_applicable): As forbid, but s is an official vehicle of kind postal and the source declares fact.on_official_business true for it. -/
def branch_3Trace : Trace :=
  still [{ parked with classes := some [.motorVehicle, .officialVehicle], officialKind := some .postal }]
    [lane, driveway] [] [Build.fact "fact.on_official_business" [1] true]

/-- `branch_4` (violated): as forbid, but s stands on a shoulder along the curb and overlaps no
    lane (the travel lane lies beside it): the place is read along the shoulder. -/
def branch_4Trace : Trace := still [parked] [shoulder, laneBeside, driveway]

/-- `branch_5` (compliant): as forbid, but a car (track 2) stands 2 m ahead of s in the lane: s is
    held in a queue. -/
def branch_5Trace : Trace :=
  still [parked, Build.user 2 [.motorVehicle] (cm 650, m 1) Build.east Q.zero ext] [lane, driveway]

/-- `branch_6` (compliant): as forbid, but a car (track 2) comes at s along the lane at 10 m/s from
    20 m ahead (instants 0.2 s apart): it closes on s within the conflict horizon. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 200) fun k t =>
    sc t [parked, Build.user 2 [.motorVehicle] (m (20 - 2 * (k : Int)), m 1) Build.west
            (Units.metresPerSecond 10) ext] [lane, driveway]

/-- `branch_7` (compliant): as forbid, but s also stands on a crosswalk, where the member rule
    requires it to halt: a halt in compliance with law. -/
def branch_7Trace : Trace :=
  still [parked] [lane, driveway, Build.rect 32 .crosswalk (m (-1)) (m 0) (m 1) (cm 350)]

/-- `branch_8` (compliant): as forbid, but a police officer governing the lane directs s to stop. -/
def branch_8Trace : Trace :=
  still [parked] [lane, driveway]
    [{ Build.device 50 .humanDirection [10] with
        humanRole := some .policeOfficer, humanIndication := some .stop }]

/-- `branch_9` (compliant): as forbid, but a stop sign governs the lane and s's body is 1.75 m
    from the stop line marking the lane's entrance. -/
def branch_9Trace : Trace :=
  still [parked]
    [lane, driveway,
     { Build.rect 30 .stopLine (cm 400) (m 0) (cm 450) (cm 350) with
        entranceOf := [10], entranceObserved := true }]
    [Build.sign 51 .stopSign [10]]

/-- `branch_10` (compliant): as forbid, but a signal head governing the lane shows circular red and
    s's body is 1.75 m from the crosswalk marking the lane's entrance. -/
def branch_10Trace : Trace :=
  still [parked]
    [lane, driveway,
     { Build.rect 31 .crosswalk (cm 400) (m 0) (m 7) (cm 350) with
        entranceOf := [10], entranceObserved := true }]
    [Build.signal 52 [10] [.circularRed]]

/-- `branch_11` (compliant): as forbid, but the lane ends at x = 4 m entering an intersection, a
    stop sign governs it, the only stop line and crosswalk (far behind) are observed to mark no
    carrier, and s's body is 1.75 m from the intersection. -/
def branch_11Trace : Trace :=
  still [parked]
    [laneTo (m 4) (enters := some 40), driveway,
     Build.rect 40 .intersection (m 4) (m (-10)) (m 20) (m 10),
     { Build.rect 30 .stopLine (m (-31)) (m 0) (cm (-3050)) (cm 350) with
        entranceOf := [], entranceObserved := true },
     { Build.rect 31 .crosswalk (m (-30)) (m 0) (m (-27)) (cm 350) with
        entranceOf := [], entranceObserved := true }]
    [Build.sign 51 .stopSign [10]]

/-- The railway crossing 7.75 m ahead of s's body, across the lane. -/
def crossing : Structure := Build.rect 41 .railwayCrossing (m 10) (m 0) (m 15) (cm 350)

/-- `branch_12` (compliant): as forbid, but a railway signal governing the lane flashes (gate up)
    and s's body is 7.75 m short of the crossing. -/
def branch_12Trace : Trace :=
  still [parked] [lane, driveway, crossing]
    [{ Build.device 53 .railwaySignalOrGate [10] with railLights := some .flashing, gate := some .up }]

/-- `branch_13` (compliant): as branch_12, but the lights are dark and the gate is down. -/
def branch_13Trace : Trace :=
  still [parked] [lane, driveway, crossing]
    [{ Build.device 53 .railwaySignalOrGate [10] with railLights := some .dark, gate := some .down }]

/-- `branch_14` (compliant): as branch_4 (s on the shoulder, on no lane), but a stop sign governs
    the shoulder and s's body is 1.75 m from the stop line marking its entrance. -/
def branch_14Trace : Trace :=
  still [parked]
    [shoulder, laneBeside, driveway,
     { Build.rect 30 .stopLine (cm 400) (m 0) (cm 450) (cm 250) with
        entranceOf := [11], entranceObserved := true }]
    [Build.sign 51 .stopSign [11]]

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
    setMembers := [memberHaltOnCrosswalk] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.region_geometry"]
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .compliant
  , witness "branch_11" branch_11Trace .compliant
  , witness "branch_12" branch_12Trace .compliant
  , witness "branch_13" branch_13Trace .compliant
  , witness "branch_14" branch_14Trace .compliant ]

end TrafficSpecWitness.LVMC_11_52_130_A7
