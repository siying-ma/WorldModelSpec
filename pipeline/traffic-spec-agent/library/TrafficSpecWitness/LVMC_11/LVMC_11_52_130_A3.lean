/-
  Witnesses for LVMC_11_52_130_A3.

  Geometry (the witness's own figures, none of them in the rule): a highway (region 1) from
  x = 0 to 100 m, y = -4 to 10 m; an eastbound lane (region 2) x = 0..100, y = 0..4; where a scene
  needs one, a curb zone (region 3) x = 40..60, y = -1..0.5 along the lane's right edge, and a stop
  line (region 4) x = 54..55 marking the lane's entrance. The car (track 1) is 4.5 m long and 1.8 m
  wide, centred at (50, 1) heading east, so its footprint (y = 0.1..1.9) overlaps the lane, the
  highway and the curb zone; at rest its speed is 0, moving it runs at 5 or 10 m/s. Its front is
  1.75 m short of the stop line (tolerance 5 m). In branch_4 a second car (track 2) at x = 51.5 runs
  south at 2 m/s from y = 6.5, 0.5 s apart: its centre would pass 1.5 m from the car's centre
  (clearance 2.5 m) 1.75–2.75 s ahead (horizon 3 s). Three observations, 1 s apart unless stated.

  The rule reads `requiredBy .halt`; every witness ranges it over one small rule of its own,
  `flaggerHalt`: a flagger directing stop for a travel region s occupies requires s to halt.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_130_A3
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_130_A3

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The set member `requiredBy` ranges over in these witnesses. -/
def flaggerHalt : Rule :=
  { id := "W_FLAGGER_HALT"
    laws := []
    binders := [ { name := "s", cls := .tt } ]
    applicability :=
      .existsDevice (.lit "human_direction") "f"
        (.and (.atom "dev_human_direction_role" [.var "f", .lit "flagger"] [])
          (.and (.atom "dev_human_direction_indication" [.var "f", .lit "stop"] [])
            (.existsRegion (.lit "travel_region") "fr"
              (.and (.atom "dev_governs" [.var "f", .var "fr"] [])
                (.atom "rel_occupies" [.var "s", .var "fr"] [])))))
    obligation := .cmp (.measure "kin_speed" [.var "s"]) .le (.lit Q.zero .metrePerSecond)
    cases :=
      [ { name := "halt_for_flagger", kind := .requires .halt
          shown := .cmp (.measure "kin_speed" [.var "s"]) .le (.lit Q.zero .metrePerSecond) } ] }

def highway : Structure := Build.rect 1 .highway (m 0) (m (-4)) (m 100) (m 10)
def lane : Structure :=
  Build.lane 2 [(m 0, m 0), (m 100, m 0), (m 100, m 4), (m 0, m 4)] Build.east
def curb (kind : CurbZoneKind) (colour : CurbColour) : Structure :=
  { Build.rect 3 .curbZone (m 40) (m (-1)) (m 60) (cm 50) with
    curbKind := some kind, curbColour := some colour }
def stopLine : Structure :=
  { Build.rect 4 .stopLine (m 54) (m 0) (m 55) (m 4) with
    entranceOf := [2], entranceObserved := true, markedBy := some .pavement }

def carExtent : Q × Q × Q := (cm 225, cm 90, cm 75)

/-- The car at rest at (50, 1), doors closed. -/
def carAt (classes : List RoadUserClass := [.motorVehicle]) : RoadUser :=
  Build.withSignals (Build.user 1 classes (m 50, m 1) Build.east Q.zero carExtent)
    (fun g => { g with doorsOpen := some [] })

/-- The car moving east at `v` m/s, at `x` m. -/
def carMoving (x v : Int) : RoadUser :=
  Build.withSignals (Build.user 1 [.motorVehicle] (m x, m 1) Build.east (Units.metresPerSecond v) carExtent)
    (fun g => { g with doorsOpen := some [] })

def signOf (id : DeviceId) (code : SignCode) : Device :=
  { Build.sign id .regulatorySign [2] with code := some code, conditions := some {} }

def noStoppingSign : Device := signOf 10 .noStopping

def police : Device :=
  { Build.device 11 .humanDirection [2] with
    humanRole := some .policeOfficer, humanIndication := some .stop }

def flagger : Device :=
  { Build.device 14 .humanDirection [2] with
    humanRole := some .flagger, humanIndication := some .stop }

/-- `forbid` (violated): A car is at rest in a lane governed by a no_stopping regulatory sign with empty conditions; no other road user, officer, signal or stop sign is in the scene. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [carAt] [highway, lane] [noStoppingSign]

/-- `permit` (compliant): The car is at rest in that lane while a police officer governing the lane indicates stop. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [carAt] [highway, lane] [noStoppingSign, police]

/-- `idle` (not_applicable): The car is at rest in a lane that no stopping, standing or parking sign governs, beside a white curb zone. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [carAt] [highway, lane, curb .passengerLoading .white] []

/-- `blind` (unknown): The car is at rest next to a no_stopping sign; what the sign governs is not observed and no red curb zone is under it. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [carAt] [highway, lane] [noStoppingSign]

/-- `branch_1` (violated): The car is at rest over a red curb zone of kind no_stopping; no sign governs its lane. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [carAt] [highway, lane, curb .noStopping .red] []

/-- `branch_2` (not_applicable): An ambulance (ru.emergency_vehicle) is at rest over a red curb zone of kind restricted_parking; no sign governs its lane. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [{ carAt [.motorVehicle, .emergencyVehicle] with emergencyKind := some .ambulance }]
      [highway, lane, curb .restrictedParking .red] []

/-- `branch_3` (compliant): The car is at rest with its curb door open in a lane governed by a no_parking sign whose conditions hold. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [Build.withSignals carAt (fun g => { g with doorsOpen := some [.curb] })]
      [highway, lane] [signOf 10 .noParking]

/-- `branch_4` (compliant): The car halts in the no_stopping lane while another vehicle cutting in ahead approaches it within the conflict horizon to below the conflict clearance. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ carAt
      , Build.user 2 [.motorVehicle] (cm 5150, Q.sub (cm 650) (m (Int.ofNat k))) Build.south
          (Units.metresPerSecond 2) carExtent ]
      [highway, lane] [noStoppingSign]

/-- `branch_5` (compliant): The car drives through the no_stopping lane without halting. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [carMoving (20 + 10 * Int.ofNat k) 10] [highway, lane] [noStoppingSign]

/-- `branch_6` (compliant): The car is at rest in the no_stopping lane while a traffic signal governing the lane shows circular red. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [carAt] [highway, lane] [noStoppingSign, Build.signal 12 [2] [.circularRed]]

/-- `branch_7` (compliant): The car is at rest in the no_stopping lane, 1.75 m short of the stop line a stop sign governing the lane marks. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [carAt] [highway, lane, stopLine]
      [noStoppingSign, Build.sign 13 .stopSign [2]]

/-- `branch_8` (compliant): The car is at rest in the no_stopping lane while a flagger governing the lane indicates stop: another rule of the set requires it to halt. -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [carAt] [highway, lane] [noStoppingSign, flagger]

/-- `branch_9` (violated): The car is at rest, doors closed, in a lane governed by a no_standing sign whose conditions hold. -/
def branch_9Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [carAt] [highway, lane] [signOf 10 .noStanding]

/-- `branch_10` (violated): The car is at rest over a red curb zone of kind restricted_parking. -/
def branch_10Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [carAt] [highway, lane, curb .restrictedParking .red] []

/-- `branch_11` (not_applicable): An armored car (official vehicle, kind armored_car) is at rest over a red curb zone of kind restricted_parking. -/
def branch_11Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [{ carAt [.motorVehicle, .officialVehicle] with officialKind := some .armoredCar }]
      [highway, lane, curb .restrictedParking .red] []

/-- `branch_12` (compliant): An armored car, at rest with its curb door open over a red restricted_parking curb zone, in a lane a no_parking sign governs: the curb does not bind it, and it is not standing. -/
def branch_12Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [Build.withSignals
        { carAt [.motorVehicle, .officialVehicle] with officialKind := some .armoredCar }
        (fun g => { g with doorsOpen := some [.curb] })]
      [highway, lane, curb .restrictedParking .red] [signOf 10 .noParking]

/-- `branch_13` (compliant): An ambulance, at rest with its curb door open over a red restricted_parking curb zone, in a lane a no_parking sign governs: the curb does not bind it, and it is not standing. -/
def branch_13Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [Build.withSignals
        { carAt [.motorVehicle, .emergencyVehicle] with emergencyKind := some .ambulance }
        (fun g => { g with doorsOpen := some [.curb] })]
      [highway, lane, curb .restrictedParking .red] [signOf 10 .noParking]

/-- `purpose_standing_or_parking_halt` (violated): A car in a lane governed by a no_stopping sign with empty conditions, no other road user, officer or device present, is at rest. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [carAt] [highway, lane] [noStoppingSign]

/-- `purpose_standing_or_parking_move` (compliant): The same car in the same lane is moving. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [carMoving (40 + 5 * Int.ofNat k) 5] [highway, lane] [noStoppingSign]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_52_130_A3"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [flaggerHalt] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.governs"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .violated
  , witness "branch_10" branch_10Trace .violated
  , witness "branch_11" branch_11Trace .notApplicable
  , witness "branch_12" branch_12Trace .compliant
  , witness "branch_13" branch_13Trace .compliant
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.LVMC_11_52_130_A3
