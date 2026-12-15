/-
  Witnesses for LVMC_11_52_130_A6.

  The street: an eastbound curb lane (region 10, x −60…60, y 0…4), the sidewalk south of it
  (region 20, y −3…0), and a driveway (region 30, x 5…15, y −12…−3) behind the sidewalk. The
  vehicle s (track 1) is a passenger car, half-extent 2.5 m × 1.0 m × 0.75 m. At (0, 0.5) heading
  east its body spans y −0.5…1.5: across the curb into the sidewalk, and on the lane. Occupancy is
  derived from the footprints. Scenes are 1 s apart; s at rest has speed 0 (tolerance 0.1 m/s).

  Exceptions (each a branch on the forbid position unless said otherwise):
  - branch_1: s heading north out of the driveway at (10, −4) (body y −6.5…−1.5, over the sidewalk),
    a pedestrian at rest at (10, 1) in the lane ahead: body gap 2.2 m (≤ 4 m).
  - branch_2: a bicycle at (9, 0.5) riding west at 5 m/s straight at s: body gap 5.6 m (> 4 m),
    centres meet in 1.8 s (< 3 s) at distance 0 (< 2.5 m). One scene.
  - branch_3: an emergency vehicle at rest behind s with its siren on; the set member requires a
    vehicle to halt where another road user sounds a siren.
  - branch_4: a police officer directing stop, governing lane 10.
  - branch_5: a stop sign governs lane 10; a stop line marking lane 10's entrance at x 5…5.3
    (2.5 m from s's front).
  - branch_6: a signal head showing circular_red governs lane 10; a crosswalk marking its entrance
    at x 5…8.
  - branch_7: lane 10 ends at x 6 and enters intersection 70 (x 6…20); a stop sign governs it; the
    only stop line and crosswalk mark the westbound lane 11's entrance, far east; s's front is
    3.5 m from the intersection.
  - branch_8: s on a shoulder (15, y 0…3, an approach entering intersection 70) and the sidewalk,
    on no lane; a stop sign governs the shoulder; the intersection lies 3.5 m ahead.
  - branch_9 / branch_10: a railway signal governs lane 10 with lights flashing (gate up), or gate
    down (lights dark); a railway crossing at x 15…20, 12.5 m ahead.
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_130_A6
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_130_A6

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The vehicle's half-extent. -/
def carExt : Q × Q × Q := (cm 250, cm 100, cm 75)

/-- s at rest across the curb, heading east. -/
def sAtCurb : RoadUser := Build.user 1 [.motorVehicle] (m 0, cm 50) Build.east Q.zero carExt

/-- s at rest clear of the sidewalk, in the lane. -/
def sInLane : RoadUser := Build.user 1 [.motorVehicle] (m 0, m 2) Build.east Q.zero carExt

def box (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

def curbLane : Structure := Build.lane 10 (box (m (-60)) (m 0) (m 60) (m 4)) Build.east
def sidewalk : Structure := Build.rect 20 .sidewalk (m (-60)) (m (-3)) (m 60) (m 0)
def driveway : Structure := Build.rect 30 .drivewayOrAlleyEntrance (m 5) (m (-12)) (m 15) (m (-3))
def street : List Structure := [curbLane, sidewalk, driveway]

/-- The set member `requiredBy` ranges over in these witnesses: a vehicle halts where another road
    user sounds a siren. -/
def sirenMember : Rule :=
  { id := "WITNESS_MEMBER_HALT_FOR_SIREN"
    laws := ["WITNESS-MEMBER"]
    binders := [ { name := "s", cls := .atom "ru_aggregate" [.var "s", .lit "DEF-NRS-484A-320::vehicle"] [] } ]
    applicability := .existsUser "e" (.and (.not (.same (.var "s") (.var "e"))) (.atom "sig_siren" [.var "e"] []))
    obligation := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"]
    cases := [ { name := "halt_for_siren", kind := .requires .halt,
                 shown := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"] } ] }

def still (users : List RoadUser) (structures : List Structure) (devices : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => Build.scene t (some 1) users structures devices

/-- `forbid` (violated): s is at rest with part of its footprint overlapping a sidewalk; no other road user, device or police officer is in the scene. -/
def forbidTrace : Trace := still [sAtCurb] street []

/-- `permit` (compliant): s crosses the sidewalk area into a driveway without halting. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m 10, Q.sub (m 1) (m (3 * k))) Build.south (Units.metresPerSecond 3) carExt ]
      street
      [ ]

/-- `idle` (not_applicable): s is at rest in the curb lane with its footprint overlapping no sidewalk. -/
def idleTrace : Trace := still [sInLane] street []

/-- `blind` (unknown): s is at rest at the curb; whether its footprint overlaps the sidewalk is not observed; no other road user, device or officer. -/
def blindTrace : Trace := still [sAtCurb] street []

/-- `purpose_standing_or_parking_halt` (violated): The situation of forbid: s at rest at the place the paragraph lists, no exception holding. -/
def purpose_standing_or_parking_haltTrace : Trace := still [sAtCurb] street []

/-- `purpose_standing_or_parking_move` (compliant): The same scene as purpose_standing_or_parking_halt, every other road user and device unchanged, but s moves through the place at a speed above p.halt_speed_tolerance. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (Q.add (m (-2)) (m (2 * k)), cm 50) Build.east (Units.metresPerSecond 2) carExt ]
      street
      [ ]

/-- `branch_1` (compliant): s is at rest across the sidewalk at a driveway exit, waiting for a pedestrian at rest in its path ahead at a body gap below p.queue_standstill_gap. -/
def branch_1Trace : Trace :=
  still
    [ Build.user 1 [.motorVehicle] (m 10, m (-4)) Build.north Q.zero carExt
    , Build.user 2 [.pedestrian] (m 10, m 1) Build.west Q.zero (cm 30, cm 30, cm 90) ]
    street []

/-- `branch_2` (compliant): s at rest across the curb, a bicycle riding straight at it, closing to
    centres meeting within the horizon though the body gap exceeds the standstill gap. -/
def branch_2Trace : Trace :=
  Build.trace 1 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ sAtCurb
      , Build.user 2 [.bicycle] (m 9, cm 50) Build.west (Units.metresPerSecond 5) (cm 90, cm 30, cm 80) ]
      street []

/-- `branch_3` (compliant): s at rest across the curb while an emergency vehicle behind it sounds
    its siren; a rule of the set requires the halt. -/
def branch_3Trace : Trace :=
  still
    [ sAtCurb
    , Build.withSignals (Build.user 2 [.emergencyVehicle, .motorVehicle] (m (-12), m 2) Build.east Q.zero carExt)
        (fun g => { g with siren := some true }) ]
    street []

/-- `branch_4` (compliant): s at rest across the curb, a police officer directing stop on its lane. -/
def branch_4Trace : Trace :=
  still [sAtCurb] street
    [ { Build.device 50 .humanDirection [10] (some (m 6, m 5)) with
        humanRole := some .policeOfficer, humanIndication := some .stop } ]

/-- `branch_5` (compliant): s halted for a stop sign at the stop line marking its lane's entrance. -/
def branch_5Trace : Trace :=
  still [sAtCurb]
    (street ++ [ { Build.rect 40 .stopLine (m 5) (m 0) (cm 530) (m 4) with
                   entranceOf := [10], entranceObserved := true, markedBy := some .pavement } ])
    [ Build.sign 60 .stopSign [10] ]

/-- `branch_6` (compliant): s halted for a red signal at the crosswalk marking its lane's entrance. -/
def branch_6Trace : Trace :=
  still [sAtCurb]
    (street ++ [ { Build.rect 41 .crosswalk (m 5) (m 0) (m 8) (m 4) with
                   entranceOf := [10], entranceObserved := true, marked := some true } ])
    [ Build.signal 61 [10] [.circularRed] ]

/-- Streets ending at intersection 70 (x 6…20), for branches 7 and 8. -/
def junction : Structure := Build.rect 70 .intersection (m 6) (m 0) (m 20) (m 10)
def shortSidewalk : Structure := Build.rect 20 .sidewalk (m (-60)) (m (-3)) (m 6) (m 0)

/-- `branch_7` (compliant): s halted for a stop sign at the intersection its lane enters, no stop
    line or crosswalk marking that lane. -/
def branch_7Trace : Trace :=
  still [sAtCurb]
    [ Build.lane 10 (box (m (-60)) (m 0) (m 6) (m 4)) Build.east (enters := some 70)
    , Build.lane 11 (box (m 20) (m 4) (m 60) (m 8)) Build.west (enters := some 70)
    , shortSidewalk, junction
    , { Build.rect 42 .stopLine (cm 2050) (m 4) (m 21) (m 8) with
        entranceOf := [11], entranceObserved := true, markedBy := some .pavement }
    , { Build.rect 43 .crosswalk (m 21) (m 0) (m 24) (m 8) with
        entranceOf := [11], entranceObserved := true, marked := some true } ]
    [ Build.sign 60 .stopSign [10] ]

/-- `branch_8` (compliant): s on the shoulder and the sidewalk, on no lane, halted for a stop sign
    governing the shoulder at the intersection the shoulder enters. -/
def branch_8Trace : Trace :=
  still [sAtCurb]
    [ { Build.rect 15 .shoulder (m (-60)) (m 0) (m 6) (m 3) with
        lane := some { direction := some Build.east, entersIntersection := some 70 } }
    , Build.lane 16 (box (m (-60)) (m 3) (m 6) (m 7)) Build.east (enters := some 70)
    , shortSidewalk, junction ]
    [ Build.sign 60 .stopSign [15] ]

def railCrossing : Structure := Build.rect 44 .railwayCrossing (m 15) (m 0) (m 20) (m 8)

/-- `branch_9` (compliant): s halted short of a railway crossing whose signal lights flash. -/
def branch_9Trace : Trace :=
  still [sAtCurb] (street ++ [railCrossing])
    [ { Build.device 62 .railwaySignalOrGate [10] with railLights := some .flashing, gate := some .up } ]

/-- `branch_10` (compliant): s halted short of a railway crossing whose gate is down. -/
def branch_10Trace : Trace :=
  still [sAtCurb] (street ++ [railCrossing])
    [ { Build.device 62 .railwaySignalOrGate [10] with railLights := some .dark, gate := some .down } ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_52_130_A6"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [sirenMember] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"]
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .compliant ]

end TrafficSpecWitness.LVMC_11_52_130_A6
