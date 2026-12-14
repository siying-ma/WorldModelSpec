/-
  Witnesses for NRS_484B_270_3_o2.

  Geometry (x east, y north, metres): a bicycle lane (region 10) is the rectangle x ∈ [-100, 200],
  y ∈ [0, 2]; a general lane (region 11) lies north of it, y ∈ [2, 5.5]. Where a witness needs an
  entrance (region 12), it is x ∈ [40, 46], y ∈ [-3, 0], south of the bicycle lane. The subject
  (track 1) is a car of half-extent 2.25 × 0.9 × 0.75 m, recorded not disabled unless a witness
  says otherwise; every scene declares fact.on_official_business and fact.emergency_at_hand false
  for it unless a witness declares one true. Observations are 1 s apart from t = 0. A device, when
  present, is device 20 and governs the bicycle lane. Every figure here is the witness's own and
  appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_270_3_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_270_3_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (cm 225, cm 90, cm 75)

/-- The subject car, recorded not disabled. -/
def car (pos : Vec) (h : Vec) (v : Q) (disabled : Bool := false) : RoadUser :=
  { Build.user 1 [.motorVehicle] pos h v carExtent with disabled := some disabled }

def bikeLane : Structure := Build.rect 10 .bicycleLaneOrPath (m (-100)) (m 0) (m 200) (m 2)
def generalLane : Structure := Build.rect 11 .lane (m (-100)) (m 2) (m 200) (cm 550)

def entrance (kind : EntranceKind) (priv : Bool) : Structure :=
  { Build.rect 12 .drivewayOrAlleyEntrance (m 40) (m (-3)) (m 46) (m 0) with
      entranceKind := some kind, privateWay := some priv }

def facts (official emergency : Bool := false) : List DeclaredFact :=
  [ Build.fact "fact.on_official_business" [1] official
  , Build.fact "fact.emergency_at_hand" [1] emergency ]

def sc (t : Timestamp) (users : List RoadUser) (structures : List Structure := [bikeLane, generalLane])
    (devices : List Device := []) (official emergency : Bool := false) : Scene :=
  Build.scene t (some 1) users structures devices (facts := facts official emergency)

def stopSign : Device := Build.sign 20 .stopSign [10]
def redSignal : Device := Build.signal 20 [10] [.circularRed]
def officer (i : HumanIndication) : Device :=
  { Build.device 20 .humanDirection [10] with
      humanRole := some .policeOfficer, humanIndication := some i }

/-- `forbid` (violated): A car drives along a bicycle lane at 8 m/s for 50 m with no driveway or alley entrance near, no conflict, no officer, no declared official business or emergency, and nothing disabled. -/
def forbidTrace : Trace :=
  Build.trace 7 0 (Units.seconds 1) fun k t =>
    sc t [car (m (8 * (k : Int)), m 1) Build.east (Units.metresPerSecond 8)]

/-- `permit` (compliant): A car crosses the bicycle lane and 2 s later its footprint overlaps a private driveway entrance it turns into. -/
def permitTrace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t =>
    sc t [car (m 43, cm (450 - 200 * (k : Int))) Build.south (Units.metresPerSecond 2)]
      [bikeLane, generalLane, entrance .driveway true]

/-- `idle` (not_applicable): A car drives in a general lane beside the bicycle lane; its footprint never overlaps the bicycle lane. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sc t [car (m (8 * (k : Int)), cm 375) Build.east (Units.metresPerSecond 8)]

/-- `blind` (unknown): A car drives near the bicycle lane edge, but whether its footprint overlaps the lane is not observed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sc t [car (m (8 * (k : Int)), cm 230) Build.east (Units.metresPerSecond 8)]

/-- `branch_1` (compliant): A car recorded disabled (ru.disabled true) stands in the bicycle lane. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sc t [car (m 0, m 1) Build.east Q.zero (disabled := true)]

/-- `branch_2` (compliant): A car in the bicycle lane is at rest while a traffic signal head governing the lane it overlaps displays circular_red. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sc t [car (m 0, m 1) Build.east Q.zero] (devices := [redSignal])

/-- `branch_3` (violated): Same as branch_2 but the car creeps forward at 1 m/s under the red indication, no exception holding. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sc t [car (m (k : Int), m 1) Build.east (Units.metresPerSecond 1)] (devices := [redSignal])

/-- `stop_halted_for_device_in_bicycle_lane_halt` (compliant): A car overlaps the bicycle lane; a stop sign governs the bicycle lane it overlaps; no exception (a) to (f) holds; the car is at rest. -/
def stop_halted_for_device_in_bicycle_lane_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sc t [car (m 0, m 1) Build.east Q.zero] (devices := [stopSign])

/-- `stop_halted_for_device_in_bicycle_lane_drive` (violated): The same situation, the car drives on at 6 m/s within the lane. -/
def stop_halted_for_device_in_bicycle_lane_driveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sc t [car (m (6 * (k : Int)), m 1) Build.east (Units.metresPerSecond 6)] (devices := [stopSign])

/-- `stop_halted_for_device_in_bicycle_lane_creep` (violated): The same situation, the car creeps at 0.5 m/s within the lane. -/
def stop_halted_for_device_in_bicycle_lane_creepTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sc t [car (cm (50 * (k : Int)), m 1) Build.east (cm 50)] (devices := [stopSign])

/-- `branch_4` (compliant): A car in the general lane meets a wrong-way car head-on (closest
    approach 0 m in 2 s) and swerves into the bicycle lane; the conflict 1–2 s earlier excepts it. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    let y := if k == 0 then cm 375 else m 1
    sc t [ car (m (5 * (k : Int)), y) Build.east (Units.metresPerSecond 5)
         , Build.user 2 [.motorVehicle] (m (20 - 5 * (k : Int)), cm 375) Build.west
             (Units.metresPerSecond 5) carExtent ]

/-- `branch_5` (compliant): A car drives along the bicycle lane on declared official business. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sc t [car (m (8 * (k : Int)), m 1) Build.east (Units.metresPerSecond 8)] (official := true)

/-- `branch_6` (compliant): A car stands in the bicycle lane as a police officer governing it directs stop. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sc t [car (m 0, m 1) Build.east Q.zero] (devices := [officer .stop])

/-- `branch_7` (compliant): A car moves at 3 m/s in the bicycle lane as a police officer governing it directs proceed. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sc t [car (m (3 * (k : Int)), m 1) Build.east (Units.metresPerSecond 3)]
      (devices := [officer .proceed])

/-- `branch_8` (compliant): A car drives along the bicycle lane with an emergency declared at hand for it. -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sc t [car (m (8 * (k : Int)), m 1) Build.east (Units.metresPerSecond 8)] (emergency := true)

/-- `branch_9` (compliant): A car exits a public alley northward across the bicycle lane; its last
    bicycle-lane observation follows its alley-entrance overlap by 1 s. -/
def branch_9Trace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t =>
    sc t [car (m 43, cm (-350 + 200 * (k : Int))) Build.north (Units.metresPerSecond 2)]
      [bikeLane, generalLane, entrance .alley false]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") (last : Timestamp := 2000) : Scenario :=
  { name := name
    rule := "NRS_484B_270_3_o2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, last)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated (last := 6000)
  , witness "permit" permitTrace .compliant (last := 4000)
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .violated
  , witness "stop_halted_for_device_in_bicycle_lane_halt" stop_halted_for_device_in_bicycle_lane_haltTrace .compliant
  , witness "stop_halted_for_device_in_bicycle_lane_drive" stop_halted_for_device_in_bicycle_lane_driveTrace .violated
  , witness "stop_halted_for_device_in_bicycle_lane_creep" stop_halted_for_device_in_bicycle_lane_creepTrace .violated
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant (last := 4000) ]

end TrafficSpecWitness.NRS_484B_270_3_o2
