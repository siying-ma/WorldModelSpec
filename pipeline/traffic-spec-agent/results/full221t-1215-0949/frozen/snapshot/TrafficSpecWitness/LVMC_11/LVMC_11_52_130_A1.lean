/-
  Witnesses for LVMC_11_52_130_A1.

  Geometry (every figure here is the witness's own and appears nowhere in the rule):
  - Lane 10: x 0…100 m, y 0…4 m, direction east. Curb zone 20 (where built): a 1 m strip along the
    lane's south edge, y −1…0. Highway 40 (branch_3 only): x 0…100, y −2…6, holding both.
  - s (track 1): a car, half-extents 2.25 × 0.90 × 0.75 m, heading east, centred at (50, 2) in the
    lane, or at (50, 0.8) where it must overlap the curb strip (footprint y −0.1…1.7).
  - Devices govern lane 10. Signs with no restriction carry `conditions := some {}`.
  - Another car (track 2), where built: behind s closing at 5 m/s (branch_5), or at rest 2 m ahead
    of s's front (branch_6).
  - Stop line 30 at x 54…54.3, crosswalk 31 at x 54…57, each recorded as marking lane 10's
    entrance; s's front (x 52.25) is 1.75 m from them, or 21.75 m at x = 30 (branch_19).
  - Instants: 1 s apart unless stated; branch_2/branch_16 run 0…90 s at 30 s; branch_15 runs
    0…1500 s at 300 s (the dwell window, 1200 s, is sampled at most half its length apart).
  - Every witness carries one small member rule for `requiredBy halt`: a flagger's stop direction
    governing a travel region s occupies requires a halt of s (it holds in branch_7 only).
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_130_A1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_130_A1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The library `requiredBy halt` ranges over in these witnesses: a flagger's stop direction. -/
def flaggerHalt : Rule :=
  { id := "W_LVMC_11_52_130_A1_flagger_halt"
    laws := []
    binders := [ { name := "s", cls := .tt } ]
    applicability :=
      .existsDevice (.lit "human_direction") "d"
        (.and (.atom "dev_human_direction_role" [.var "d", .lit "flagger"] [])
          (.and (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] [])
            (.existsRegion (.lit "travel_region") "c"
              (.and (.atom "dev_governs" [.var "d", .var "c"] [])
                (.atom "rel_occupies" [.var "s", .var "c"] [])))))
    obligation := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"]
    cases :=
      [ { name := "flagger_stop", kind := .requires .halt
          shown := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"] } ] }

def carDims : Q × Q × Q := (cm 225, cm 90, cm 75)

/-- Speed zero. -/
def still : Q := Units.metresPerSecond 0

/-- s, a car, at (x, y) heading east at `speed`, with the doors listed open. -/
def car (x y : Q) (speed : Q) (doors : List DoorSide) : RoadUser :=
  Build.withSignals (Build.user 1 [.motorVehicle] (x, y) Build.east speed carDims)
    (fun g => { g with doorsOpen := some doors })

def laneR : Structure :=
  Build.lane 10 [(m 0, m 0), (m 100, m 0), (m 100, m 4), (m 0, m 4)] Build.east

def curb (k : CurbZoneKind) (col : CurbColour := .none) : Structure :=
  { Build.rect 20 .curbZone (m 0) (m (-1)) (m 100) (m 0) with curbKind := some k, curbColour := some col }

def regSign (id : DeviceId) (code : SignCode) (cond : Conditions := {}) : Device :=
  { Build.sign id .regulatorySign [10] with code := some code, conditions := some cond }

def noStopping : Device := regSign 100 .noStopping

/-- A scene of s alone (or with `others`) at instant t. -/
def at1 (t : Timestamp) (s : RoadUser) (structures : List Structure) (devices : List Device)
    (others : List RoadUser := []) (facts : List DeclaredFact := []) : Scene :=
  Build.scene t (some 1) (s :: others) structures devices (facts := facts)

/-- `forbid` (violated): s, a car, is at rest with no door open in a lane governed by a no_stopping regulatory sign with empty conditions; no other road user, device or officer is in the scene. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    at1 t (car (m 50) (m 2) still []) [laneR] [noStopping]

/-- `permit` (compliant): s is at rest with its curb-side door open for 20 s in a lane governed by a
    no_parking regulatory sign: temporary loading, not parking. The sign's legend states a two-hour
    limit (the planned "empty conditions" leave the duration limit of the period limb (iv) unknown,
    see node_report.json); 20 s at rest is far below it. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 10) fun _k t =>
    at1 t (car (m 50) (m 2) still [.curb]) [laneR]
      [regSign 100 .noParking { durationLimit := some (Units.hours 2) }]

/-- `idle` (not_applicable): s is at rest in a lane that no sign governs, on no curb zone. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    at1 t (car (m 50) (m 2) still []) [laneR] []

/-- `blind` (unknown): s is alone in a lane governed by a no_stopping sign with empty conditions, its speed not observed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    at1 t (car (m 50) (m 2) still []) [laneR] [noStopping]

/-- `branch_1` (not_applicable): s, an official vehicle of kind postal declared on official business, is at rest under a no_stopping sign. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    let u := car (m 50) (m 2) still []
    at1 t { u with classes := some [.motorVehicle, .officialVehicle], officialKind := some .postal }
      [laneR] [noStopping] (facts := [Build.fact "fact.on_official_business" [1] true])

/-- `branch_2` (violated): s has been at rest with no door open for 90 s in a lane governed by a parking_permitted sign whose conditions state a 60 s duration limit. -/
def branch_2Trace : Trace :=
  Build.trace 4 0 (Units.seconds 30) fun _k t =>
    at1 t (car (m 50) (m 2) still []) [laneR]
      [regSign 100 .parkingPermitted { durationLimit := some (Units.seconds 60) }]

/-- `branch_3` (not_applicable): s is at rest alongside a red curb zone of kind no_stopping posted with a no_stopping sign, where LVMC_11_52_130_A3 applies to s. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    at1 t (car (m 50) (cm 80) still [])
      [laneR, curb .noStopping .red, Build.rect 40 .highway (m 0) (m (-2)) (m 100) (m 6)] [noStopping]

/-- `branch_4` (violated): s is standing with no door open on a curb zone of kind passenger_loading. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    at1 t (car (m 50) (cm 80) still []) [laneR, curb .passengerLoading] []

/-- `purpose_standing_or_parking_halt` (violated): s at rest with no door open under a no_stopping sign with empty conditions. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    at1 t (car (m 10) (m 2) still []) [laneR] [noStopping]

/-- `purpose_standing_or_parking_move` (compliant): The same scene, s moving at 3 m/s. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    at1 t (car (m (10 + 3 * k)) (m 2) (Units.metresPerSecond 3) []) [laneR] [noStopping]

/-- `branch_5` (compliant): under a no_stopping sign, s halts as a car closes on it from behind at
    5 m/s (closest approach within the horizon, centre distance below the clearance). -/
def branch_5Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    at1 t (car (m 50) (m 2) still []) [laneR] [noStopping]
      (others := [Build.user 2 [.motorVehicle] (m (40 + 5 * k), m 2) Build.east (Units.metresPerSecond 5) carDims])

/-- `branch_6` (compliant): under a no_stopping sign, s is held behind a car at rest 2 m ahead in its path. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    at1 t (car (m 50) (m 2) still []) [laneR] [noStopping]
      (others := [Build.user 2 [.motorVehicle] (cm 5650, m 2) Build.east still carDims])

/-- `branch_7` (compliant): under a no_stopping sign, a flagger's stop direction governs s's lane:
    another rule requires the halt (s5). -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    at1 t (car (m 50) (m 2) still []) [laneR]
      [noStopping, { Build.device 101 .humanDirection [10] with humanRole := some .flagger, humanIndication := some .stop }]

/-- `branch_8` (compliant): under a no_stopping sign, a police officer directs s's lane to stop. -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    at1 t (car (m 50) (m 2) still []) [laneR]
      [noStopping, { Build.device 101 .humanDirection [10] with humanRole := some .policeOfficer, humanIndication := some .stop }]

def stopLine : Structure :=
  { Build.rect 30 .stopLine (m 54) (m 0) (cm 5430) (m 4) with entranceOf := [10], entranceObserved := true }

def crosswalkR : Structure :=
  { Build.rect 31 .crosswalk (m 54) (m 0) (m 57) (m 4) with entranceOf := [10], entranceObserved := true }

/-- `branch_9` (compliant): under a no_stopping sign, s halts 1.75 m short of the stop line a stop sign governing its lane requires. -/
def branch_9Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    at1 t (car (m 50) (m 2) still []) [laneR, stopLine] [noStopping, Build.sign 102 .stopSign [10]]

/-- `branch_10` (compliant): under a no_stopping sign, s halts 1.75 m short of the crosswalk marking its lane's entrance, its signal showing circular red. -/
def branch_10Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    at1 t (car (m 50) (m 2) still []) [laneR, crosswalkR] [noStopping, Build.signal 103 [10] [.circularRed]]

/-- `branch_11` (compliant): under a no_stopping sign, a railway signal governing s's lane flashes, its gate up. -/
def branch_11Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    at1 t (car (m 50) (m 2) still []) [laneR]
      [noStopping, { Build.device 104 .railwaySignalOrGate [10] with railLights := some .flashing, gate := some .up }]

/-- `branch_12` (compliant): under a no_stopping sign, a railway gate governing s's lane is down, its lights dark. -/
def branch_12Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    at1 t (car (m 50) (m 2) still []) [laneR]
      [noStopping, { Build.device 104 .railwaySignalOrGate [10] with railLights := some .dark, gate := some .down }]

/-- `branch_13` (violated): s stands (no door open) under a no_standing sign. -/
def branch_13Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    at1 t (car (m 50) (m 2) still []) [laneR] [regSign 100 .noStanding]

/-- `branch_14` (violated): s stands (no door open) under a no_parking sign. -/
def branch_14Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    at1 t (car (m 50) (m 2) still []) [laneR] [regSign 100 .noParking]

/-- `branch_15` (violated): s is at rest with a door open under a no_parking sign for 1500 s, longer than the loading dwell. -/
def branch_15Trace : Trace :=
  Build.trace 6 0 (Units.seconds 300) fun _k t =>
    at1 t (car (m 50) (m 2) still [.curb]) [laneR] [regSign 100 .noParking]

/-- `branch_16` (violated): s is at rest for 90 s in a parking_restricted zone whose sign states a 60 s limit. -/
def branch_16Trace : Trace :=
  Build.trace 4 0 (Units.seconds 30) fun _k t =>
    at1 t (car (m 50) (m 2) still []) [laneR]
      [Build.zoneSign 105 [10] .parkingRestricted false (some { durationLimit := some (Units.seconds 60) })]

/-- `branch_17` (violated): s is at rest on a no_stopping curb zone, no sign posted. -/
def branch_17Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    at1 t (car (m 50) (cm 80) still [.curb]) [laneR, curb .noStopping] []

/-- `branch_18` (violated): s stands (no door open) on a no_parking curb zone, no sign posted. -/
def branch_18Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    at1 t (car (m 50) (cm 80) still []) [laneR, curb .noParking] []

/-- `branch_19` (violated): as branch_9, but s halts 21.75 m short of the stop line. -/
def branch_19Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    at1 t (car (m 30) (m 2) still []) [laneR, stopLine] [noStopping, Build.sign 102 .stopSign [10]]

def witness (name : String) (τ : Trace) (expected : Verdict) (last : Timestamp)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_52_130_A1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, last)
    boundary := boundary
    setMembers := [flaggerHalt] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated 2000
  , witness "permit" permitTrace .compliant 20000
  , witness "idle" idleTrace .notApplicable 2000
  , witness "blind" blindTrace (.unknown []) 2000 ["kin.speed"]
  , witness "branch_1" branch_1Trace .notApplicable 2000
  , witness "branch_2" branch_2Trace .violated 90000
  , witness "branch_3" branch_3Trace .notApplicable 2000
  , witness "branch_4" branch_4Trace .violated 2000
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated 2000
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant 2000
  , witness "branch_5" branch_5Trace .compliant 1000
  , witness "branch_6" branch_6Trace .compliant 2000
  , witness "branch_7" branch_7Trace .compliant 2000
  , witness "branch_8" branch_8Trace .compliant 2000
  , witness "branch_9" branch_9Trace .compliant 2000
  , witness "branch_10" branch_10Trace .compliant 2000
  , witness "branch_11" branch_11Trace .compliant 2000
  , witness "branch_12" branch_12Trace .compliant 2000
  , witness "branch_13" branch_13Trace .violated 2000
  , witness "branch_14" branch_14Trace .violated 2000
  , witness "branch_15" branch_15Trace .violated 1500000
  , witness "branch_16" branch_16Trace .violated 90000
  , witness "branch_17" branch_17Trace .violated 2000
  , witness "branch_18" branch_18Trace .violated 2000
  , witness "branch_19" branch_19Trace .violated 2000 ]

end TrafficSpecWitness.LVMC_11_52_130_A1
