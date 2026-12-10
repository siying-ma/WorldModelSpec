/-
  Witnesses for NRS_484B_500.

  Geometry (the witness's own figures, none of them in the rule): one eastbound lane, region 10,
  x from -50 m to 50 m, y from 0 to 4 m. The subject s (track 1) is a motor vehicle 5 m long and
  2 m wide on the lane centre line (y = 2 m), heading east. A hazardous_place zone sign (device 100,
  not an end sign, legend read with no restriction) governs the lane. Three observations, 1 s apart.

  For the device exception the lane enters intersection 30 (x 50..70 m); a stop line (region 40,
  x 40..40.5 m) or a crosswalk (region 41, x 44..48 m) marks the lane's entrance; a stop sign
  (device 300) or a signal head (device 301) governs the lane. A police officer is device 200.

  Against the reading: at rest is speed 0 (tolerance 0.1 m/s), moving is 10 m/s; the queue gap is
  2 m (bound 4 m); the approaching vehicle closes from 25 m behind at 10 m/s (closest approach at
  2.5 s or sooner, horizon 3 s, centre distance 0, clearance 2.5 m); the stop points lie 1.5–2.5 m
  from the body (tolerance 5 m) while the other marks lie at least 8.5 m away.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_500
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_500

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- A motor vehicle on the lane centre line, heading east, at x (cm) and speed. -/
def car (track : TrackId) (xCm : Int) (speed : Q) : RoadUser :=
  Build.user track [.motorVehicle] (cm xCm, m 2) Build.east speed (cm 250, m 1, cm 75)

/-- The eastbound lane, entering intersection 30 or recorded as entering none. -/
def lane (enters : Option RegionId := none) : Structure :=
  Build.lane 10 [(m (-50), m 0), (m 50, m 0), (m 50, m 4), (m (-50), m 4)] Build.east
    (enters := enters) (entersNone := enters.isNone)

def intersection : Structure := Build.rect 30 .intersection (m 50) (m (-10)) (m 70) (m 14)

def stopLine : Structure :=
  { Build.rect 40 .stopLine (m 40) (m 0) (cm 4050) (m 4) with
    entranceOf := [10], entranceObserved := true, markedBy := some .pavement }

def crosswalk : Structure :=
  { Build.rect 41 .crosswalk (m 44) (m 0) (m 48) (m 4) with
    entranceOf := [10], entranceObserved := true, marked := some true }

def hazardSign : Device := Build.zoneSign 100 [10] .hazardousPlace false (some {})
def hazardEndSign : Device := Build.zoneSign 100 [10] .hazardousPlace true (some {})
def blindSign : Device := { hazardSign with governs := [], governsObserved := false }

def police : Device :=
  { Build.device 200 .humanDirection [10] with
    humanRole := some .policeOfficer, humanIndication := some .stop }

def stopSign : Device := Build.sign 300 .stopSign [10]
def redSignal : Device := Build.signal 301 [10] [.circularRed]

def steady (users : List RoadUser) (structures : List Structure) (devices : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => Build.scene t (some 1) users structures devices

/-- `forbid` (violated): s at rest on a lane governed by a hazardous_place zone sign (end false, empty conditions); no other road user, no device directing a halt. -/
def forbidTrace : Trace := steady [car 1 2000 Q.zero] [lane] [hazardSign]

/-- `permit` (compliant): The same lane; s moving above p.halt_speed_tolerance. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [car 1 (2000 + 1000 * Int.ofNat k) (Units.metresPerSecond 10)] [lane] [hazardSign]

/-- `idle` (not_applicable): s at rest on a lane governed by no hazardous_place zone sign. -/
def idleTrace : Trace := steady [car 1 2000 Q.zero] [lane] []

/-- `blind` (unknown): As forbid, but what the zone sign governs is not observed. -/
def blindTrace : Trace := steady [car 1 2000 Q.zero] [lane] [blindSign]

/-- `purpose_standing_or_parking_halt` (violated): s at rest on a lane governed by a hazardous_place zone sign (end false, empty conditions); no other road user, no device directing a halt. -/
def purpose_standing_or_parking_haltTrace : Trace := forbidTrace

/-- `purpose_standing_or_parking_move` (compliant): The same lane and sign; s drives through above p.halt_speed_tolerance. -/
def purpose_standing_or_parking_moveTrace : Trace := permitTrace

/-- `purpose_device_instruction_on` (violated): s at rest on a lane governed by a hazardous_place zone sign (end false, empty conditions); no other road user. -/
def purpose_device_instruction_onTrace : Trace := forbidTrace

/-- `purpose_device_instruction_off` (not_applicable): The same lane and halt, but no zone sign governs the lane. -/
def purpose_device_instruction_offTrace : Trace := idleTrace

/-- `branch_1` (compliant): s at rest 2 m behind a halted vehicle in its path ahead (queued). -/
def branch_1Trace : Trace := steady [car 1 2000 Q.zero, car 2 2700 Q.zero] [lane] [hazardSign]

/-- `branch_2` (compliant): s at rest while a vehicle closes on it from behind at 10 m/s (conflict). -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [car 1 2000 Q.zero, car 2 (-500 + 1000 * Int.ofNat k) (Units.metresPerSecond 10)] [lane] [hazardSign]

/-- `branch_3` (compliant): s at rest under a police officer's stop direction governing its lane. -/
def branch_3Trace : Trace := steady [car 1 2000 Q.zero] [lane] [hazardSign, police]

/-- `branch_4` (compliant): s at rest 2.5 m short of the stop line of its lane, a stop sign governing it. -/
def branch_4Trace : Trace :=
  steady [car 1 3500 Q.zero] [lane (some 30), intersection, stopLine] [hazardSign, stopSign]

/-- `branch_5` (compliant): s at rest 2.5 m short of the crosswalk marking its lane's entrance, a stop sign governing it. -/
def branch_5Trace : Trace :=
  steady [car 1 3900 Q.zero] [lane (some 30), intersection, crosswalk] [hazardSign, stopSign]

/-- `branch_6` (compliant): s at rest 1.5 m short of the intersection its lane enters, a stop sign governing it, no line. -/
def branch_6Trace : Trace :=
  steady [car 1 4600 Q.zero] [lane (some 30), intersection] [hazardSign, stopSign]

/-- `branch_7` (compliant): s at rest 2.5 m short of the stop line, a signal head showing circular red governing its lane. -/
def branch_7Trace : Trace :=
  steady [car 1 3500 Q.zero] [lane (some 30), intersection, stopLine] [hazardSign, redSignal]

/-- `branch_8` (not_applicable): s at rest on the lane, the hazardous_place sign governing it an end sign. -/
def branch_8Trace : Trace := steady [car 1 2000 Q.zero] [lane] [hazardEndSign]

/-- `branch_9` (violated): s at rest 2.5 m short of the stop line, a signal head showing circular green. -/
def branch_9Trace : Trace :=
  steady [car 1 3500 Q.zero] [lane (some 30), intersection, stopLine]
    [hazardSign, Build.signal 301 [10] [.circularGreen]]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_500"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.governs"]
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .notApplicable
  , witness "branch_9" branch_9Trace .violated ]

end TrafficSpecWitness.NRS_484B_500
