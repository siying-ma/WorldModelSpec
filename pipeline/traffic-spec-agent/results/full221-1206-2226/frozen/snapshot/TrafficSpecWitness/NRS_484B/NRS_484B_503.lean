/-
  Witnesses for NRS_484B_503.

  Geometry (witness's own figures): an eastbound lane 10 (x −60…0, y 0…4); a passenger_loading
  curb zone 20 along its curb-side strip (x −40…−1, y 0…2). s (track 1) is a motor vehicle
  5 m × 2 m centred at y = 1.5, normally at x = −25, so its footprint overlaps the lane and the
  curb zone. For the device exceptions the lane enters an intersection 30 (x 0…20) with a pavement
  stop line 40 (x −1…0) marking its entrance, and s halts at x = −5 (front 1.5 m short of the line).
  Another vehicle (track 2) appears where the narrative names one. Doors are observed closed unless
  a scene opens one. Civil time is set only where a zone sign's hours are read.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_503
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_503

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (cm 250, m 1, cm 75)

/-- s at x along y = 1.5 m, heading east, with the doors listed open. -/
def sAt (x : Q) (speed : Q) (doors : List DoorSide := []) : RoadUser :=
  Build.withSignals (Build.user 1 [.motorVehicle] (x, cm 150) Build.east speed carExtent)
    fun g => { g with doorsOpen := some doors }

def laneBox : List Vec := [(m (-60), m 0), (m 0, m 0), (m 0, m 4), (m (-60), m 4)]

def plainLane : Structure := Build.lane 10 laneBox Build.east
def junctionLane : Structure := Build.lane 10 laneBox Build.east (enters := some 30)
def loadingZone : Structure :=
  { Build.rect 20 .curbZone (m (-40)) (m 0) (m (-1)) (m 2) with curbKind := some .passengerLoading }
def junction : Structure := Build.rect 30 .intersection (m 0) (m (-10)) (m 20) (m 14)
def stopLine : Structure :=
  { Build.rect 40 .stopLine (m (-1)) (m 0) (m 0) (m 4) with
      entranceOf := [10], entranceObserved := true, markedBy := some .pavement }

def baseStructures : List Structure := [plainLane, loadingZone]
def junctionStructures : List Structure := [junctionLane, loadingZone, junction, stopLine]

def monday (minute : Nat) : Env :=
  { civilTime := some { year := 2026, month := 12, day := 7, weekday := 0, minuteOfDay := minute } }

def weekdayDaytime : Conditions :=
  { windows := [{ weekdays := [0, 1, 2, 3, 4], startMinute := 480, endMinute := 1080 }] }

/-- s at rest at x = −25 with doors closed, 0…20 s every 5 s, with the given devices and env. -/
def restingTrace (devices : List Device) (env : Env := {}) : Trace :=
  Build.trace 5 0 (Units.seconds 5) fun _k t =>
    Build.scene t (some 1) [sAt (m (-25)) Q.zero] baseStructures devices (env := env)

/-- s at rest at the stop line's stopping place (x = −5), doors closed, with the given devices. -/
def haltedAtLineTrace (devices : List Device) : Trace :=
  Build.trace 5 0 (Units.seconds 5) fun _k t =>
    Build.scene t (some 1) [sAt (m (-5)) Q.zero] junctionStructures devices

/-- `forbid` (violated): s, a vehicle, has been at rest 20 s with its doors closed and none opening during the halt, its footprint overlapping a curb zone of kind passenger_loading; no zone sign governs the region; no other road user is in the scene. -/
def forbidTrace : Trace := restingTrace []

/-- `permit` (compliant): As forbid, but s's curb door is open 10 s into the halt and s moves on 35 s after it came to rest. -/
def permitTrace : Trace :=
  Build.trace 9 0 (Units.seconds 5) fun k t =>
    let u :=
      if k ≤ 6 then
        sAt (m (-25)) Q.zero (if 2 ≤ k ∧ k ≤ 5 then [.curb] else [])
      else
        sAt (Q.add (m (-25)) (Q.ofInt (Int.ofNat (k - 6) * 15))) (Units.metresPerSecond 3)
    Build.scene t (some 1) [u] baseStructures []

/-- `idle` (not_applicable): s is at rest with its doors closed beside the curb, its footprint overlapping no passenger_loading curb zone. -/
def idleTrace : Trace :=
  Build.trace 5 0 (Units.seconds 5) fun _k t =>
    Build.scene t (some 1) [sAt (m (-25)) Q.zero]
      [plainLane, { Build.rect 20 .curbZone (m 10) (m 0) (m 30) (m 2) with curbKind := some .passengerLoading }]
      []

/-- `blind` (unknown): As forbid, but whether s's footprint overlaps the curb zone is not observed. -/
def blindTrace : Trace := restingTrace []

/-- `purpose_standing_or_parking_halt` (violated): s, a vehicle, has been at rest 20 s with its doors closed and none opening during the halt, in a passenger_loading curb zone; no zone sign governs the region; no other road user is in the scene. -/
def purpose_standing_or_parking_haltTrace : Trace := restingTrace []

/-- `purpose_standing_or_parking_move` (compliant): As purpose_standing_or_parking_halt, but s drives along the curb zone at 4 m/s. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 5 0 (Units.seconds 5) fun k t =>
    Build.scene t (some 1)
      [sAt (Q.add (m (-38)) (Q.ofInt (Int.ofNat k * 20))) (Units.metresPerSecond 4)]
      baseStructures []

/-- `branch_1` (violated): As permit, but s stays at rest with its door open for 200 s: no longer expeditious. -/
def branch_1Trace : Trace :=
  Build.trace 21 0 (Units.seconds 10) fun k t =>
    Build.scene t (some 1) [sAt (m (-25)) Q.zero (if 1 ≤ k then [.curb] else [])] baseStructures []

/-- `branch_2` (not_applicable): As forbid, but a parking_restricted zone sign governs the lane s overlaps and its time window does not hold at the observation. -/
def branch_2Trace : Trace :=
  restingTrace [Build.zoneSign 100 [10] .parkingRestricted false (some weekdayDaytime)] (monday 1200)

/-- `branch_3` (compliant): As forbid, but another vehicle at rest lies in s's path ahead 2.0 m from its body: s is held in a queue. -/
def branch_3Trace : Trace :=
  Build.trace 5 0 (Units.seconds 5) fun _k t =>
    Build.scene t (some 1)
      [ sAt (m (-25)) Q.zero
      , Build.user 2 [.motorVehicle] (m (-18), cm 150) Build.east Q.zero carExtent ]
      baseStructures []

/-- `branch_4` (compliant): As forbid, but a police officer directing stop governs the lane s overlaps. -/
def branch_4Trace : Trace :=
  restingTrace [{ Build.device 100 .humanDirection [10] with
                    humanRole := some .policeOfficer, humanIndication := some .stop }]

/-- `branch_5` (compliant): As forbid, but another vehicle closes on s from behind at 5 m/s, 3 m from its body: a conflict s halts for. -/
def branch_5Trace : Trace :=
  Build.trace 2 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ sAt (m (-25)) Q.zero
      , Build.user 2 [.motorVehicle]
          (Q.add (m (-33)) (Q.mul (Q.ofInt (Int.ofNat k)) (cm 250)), cm 150)
          Build.east (Units.metresPerSecond 5) carExtent ]
      baseStructures []

/-- `branch_6` (compliant): s at rest 1.5 m short of the stop line of its lane, which a stop sign governs, still in the loading zone. -/
def branch_6Trace : Trace := haltedAtLineTrace [Build.sign 100 .stopSign [10]]

/-- `branch_7` (compliant): as branch_6, but a traffic signal showing circular red governs the lane instead of a stop sign. -/
def branch_7Trace : Trace := haltedAtLineTrace [Build.signal 100 [10] [.circularRed]]

/-- `branch_8` (compliant): As forbid, but a railway signal with flashing lights (gate up) governs the lane s overlaps. -/
def branch_8Trace : Trace :=
  restingTrace [{ Build.device 100 .railwaySignalOrGate [10] with
                    railLights := some .flashing, gate := some .up }]

/-- `branch_9` (compliant): As forbid, but a railway gate down (lights dark) governs the lane s overlaps. -/
def branch_9Trace : Trace :=
  restingTrace [{ Build.device 100 .railwaySignalOrGate [10] with
                    railLights := some .dark, gate := some .down }]

/-- `branch_10` (violated): As branch_2, but the observation falls inside the sign's time window. -/
def branch_10Trace : Trace :=
  restingTrace [Build.zoneSign 100 [10] .parkingRestricted false (some weekdayDaytime)] (monday 600)

def lastT (τ : Trace) : Timestamp := (τ.getLast?.map (·.t)).getD 0

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_503"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, lastT τ)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"]
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .violated ]

end TrafficSpecWitness.NRS_484B_503
