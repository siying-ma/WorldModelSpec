/-
  Witnesses for NRS_484B_507_1.

  Geometry (world frame, +x east): an eastbound lane (region 10) from x = 0 to 120 m, y = 0 to 3.5 m,
  recorded as entering no intersection; a freight_loading curb zone (region 20) from x = 40 to 60 m,
  y = 0 to 2.5 m along the curb side of the lane. The subject s (track 1, a motor vehicle,
  5 m × 2 m) stands at x = 43 m, y = 1.5 m heading east: its footprint (x 40.5–45.5, y 0.5–2.5)
  overlaps the lane and the zone. Other bodies are 5 m × 2 m.
  - branch_3: a truck (track 2) at rest at x = 35 m, outside the zone, 3.0 m behind s (gap ≤ 12 m).
  - branch_6: a vehicle (track 3) at rest at x = 50 m, 2.0 m ahead of s (gap ≤ 4 m).
  - branch_7: a vehicle (track 3) at x = 34 m driving east at 5 m/s, 4 m behind s: its centre
    reaches s's within 1.8 s (≤ 3 s), to a centre distance of 0 m (< 2.5 m).
  - branch_9/10: the lane (region 10) ends at x = 50 m and enters an intersection (region 30,
    x 50–70 m); a pavement stop line (region 31, x 48.5–49 m) marks the lane's entrance; the zone
    is x 40–48 m; s at x = 45 m (front 47.5 m, 1.0 m short of the line, ≤ 5 m).
  - branch_5: a parking_restricted zone sign governs the lane with a 07:00–09:00 weekday window;
    the civil time is Monday 10:00.
  Timing: s is at rest from the first observation, so the time since it came to rest is the time
  since the first observation (window = the whole trace). 30 s, 300 s, 1500 s and 120 s halts are
  traces sampled every 10, 30, 300 and 30 s.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_507_1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_507_1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def ext : Q × Q × Q := (cm 250, m 1, cm 80)
def yRow : Q := cm 150
def factId : FactId := "fact.carrying_materials_trip"

/-- The subject at `x`, heading east at `speed`, with the doors `doors` open. -/
def subj (x speed : Q) (doors : List DoorSide) : RoadUser :=
  Build.withSignals (Build.user 1 [.motorVehicle] (x, yRow) Build.east speed ext)
    (fun g => { g with doorsOpen := some doors })

def other (track : TrackId) (cls : RoadUserClass) (x speed : Q) : RoadUser :=
  Build.user track [cls] (x, yRow) Build.east speed ext

def laneStraight : Structure :=
  Build.lane 10 [(m 0, m 0), (m 120, m 0), (m 120, cm 350), (m 0, cm 350)] Build.east (entersNone := true)

def zone : Structure :=
  { Build.rect 20 .curbZone (m 40) (m 0) (m 60) (cm 250) with curbKind := some .freightLoading }

def zoneFar : Structure :=
  { Build.rect 20 .curbZone (m 80) (m 0) (m 100) (cm 250) with curbKind := some .freightLoading }

def base : List Structure := [laneStraight, zone]

/-- Approach geometry: the lane enters an intersection with a stop line at its entrance. -/
def laneApproach : Structure :=
  Build.lane 10 [(m 0, m 0), (m 50, m 0), (m 50, cm 350), (m 0, cm 350)] Build.east (enters := some 30)
def junction : Structure := Build.rect 30 .intersection (m 50) (m (-10)) (m 70) (m 15)
def stopLine : Structure :=
  { Build.rect 31 .stopLine (cm 4850) (m 0) (m 49) (cm 350) with
      entranceOf := [10], entranceObserved := true, markedBy := some .pavement,
      position := some (cm 4875, cm 175) }
def zoneShort : Structure :=
  { Build.rect 20 .curbZone (m 40) (m 0) (m 48) (cm 250) with curbKind := some .freightLoading }
def approach : List Structure := [laneApproach, junction, stopLine, zoneShort]

def sc (t : Timestamp) (users : List RoadUser) (structs : List Structure) (devs : List Device)
    (facts : List DeclaredFact := []) (env : Env := {}) : Scene :=
  Build.scene t (some 1) users structs devs (env := env) (facts := facts)

/-- `forbid` (violated): s, a vehicle, has been at rest 30 s with its doors closed and none opening during the halt, its footprint overlapping a curb zone of kind freight_loading; no zone sign governs the region; no other road user is in the scene. -/
def forbidTrace : Trace :=
  Build.trace 4 0 (Units.seconds 10) fun _k t =>
    sc t [subj (m 43) Q.zero []] base []

/-- `permit` (compliant): As forbid, but the trace declares fact.carrying_materials_trip true of s, its curb door is open, and it has been at rest 300 s. -/
def permitTrace : Trace :=
  Build.trace 11 0 (Units.seconds 30) fun _k t =>
    sc t [subj (m 43) Q.zero [.curb]] base [] [Build.fact factId [1] true]

/-- `idle` (not_applicable): s is at rest with its doors closed beside the curb, its footprint overlapping no freight_loading curb zone. -/
def idleTrace : Trace :=
  Build.trace 4 0 (Units.seconds 10) fun _k t =>
    sc t [subj (m 43) Q.zero []] [laneStraight, zoneFar] []

/-- `blind` (unknown): As forbid, but whether s's footprint overlaps the curb zone is not observed. -/
def blindTrace : Trace := forbidTrace

/-- `purpose_standing_or_parking_halt` (violated): s, a vehicle, has been at rest with its doors closed, in a freight_loading curb zone; no zone sign governs the region; no other road user is in the scene. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun _k t =>
    sc t [subj (m 43) Q.zero []] base []

/-- `purpose_standing_or_parking_move` (compliant): As purpose_standing_or_parking_halt, but s drives along the curb zone at 4 m/s. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    sc t [subj (m (41 + 4 * k)) (Units.metresPerSecond 4) []] base []

/-- `branch_1` (violated): As permit, but s has been at rest 1500 s with its door open: no longer expeditious. -/
def branch_1Trace : Trace :=
  Build.trace 6 0 (Units.seconds 300) fun _k t =>
    sc t [subj (m 43) Q.zero [.curb]] base [] [Build.fact factId [1] true]

/-- `branch_2` (compliant): The trace declares fact.carrying_materials_trip false of s; s has been at rest 30 s with its curb door open while a passenger alights; no other road user is in the scene. -/
def branch_2Trace : Trace :=
  Build.trace 4 0 (Units.seconds 10) fun _k t =>
    sc t [subj (m 43) Q.zero [.curb]] base [] [Build.fact factId [1] false]

/-- `branch_3` (violated): As branch_2, but a motor vehicle declared fact.carrying_materials_trip true is at rest outside the zone 3.0 m behind s, with s in its path ahead: the passenger stop interferes with it. -/
def branch_3Trace : Trace :=
  Build.trace 4 0 (Units.seconds 10) fun _k t =>
    sc t [subj (m 43) Q.zero [.curb], other 2 .truck (m 35) Q.zero] base []
      [Build.fact factId [1] false, Build.fact factId [2] true]

/-- `branch_4` (violated): As branch_2, but s stays at rest with its door open for 120 s: the passenger stop is no longer temporary. -/
def branch_4Trace : Trace :=
  Build.trace 5 0 (Units.seconds 30) fun _k t =>
    sc t [subj (m 43) Q.zero [.curb]] base [] [Build.fact factId [1] false]

/-- `branch_5` (not_applicable): As forbid, but a parking_restricted zone sign governs the lane s overlaps and its time window does not hold at the observation. -/
def branch_5Trace : Trace :=
  Build.trace 4 0 (Units.seconds 10) fun _k t =>
    sc t [subj (m 43) Q.zero []] base
      [Build.zoneSign 70 [10] .parkingRestricted false
        (some { windows := [{ weekdays := [0, 1, 2, 3, 4], startMinute := 420, endMinute := 540 }] })]
      [] { civilTime := some { year := 2026, month := 12, day := 7, weekday := 0, minuteOfDay := 600 } }

/-- `branch_6` (compliant): As forbid, but a vehicle stands 2.0 m ahead of s in its path: s is held in a queue. -/
def branch_6Trace : Trace :=
  Build.trace 4 0 (Units.seconds 10) fun _k t =>
    sc t [subj (m 43) Q.zero [], other 3 .motorVehicle (m 50) Q.zero] base []

/-- `branch_7` (compliant): As forbid, at one observation, but a vehicle 4 m behind s drives at it at 5 m/s: their centres would meet within the conflict horizon. -/
def branch_7Trace : Trace :=
  Build.trace 1 0 (Units.seconds 1) fun _k t =>
    sc t [subj (m 43) Q.zero [], other 3 .motorVehicle (m 34) (Units.metresPerSecond 5)] base []

def officer : Device :=
  { Build.device 50 .humanDirection [10] with humanRole := some .policeOfficer, humanIndication := some .stop }

/-- `branch_8` (compliant): As forbid, but a police officer directing the lane s overlaps signals stop. -/
def branch_8Trace : Trace :=
  Build.trace 4 0 (Units.seconds 10) fun _k t =>
    sc t [subj (m 43) Q.zero []] base [officer]

/-- `branch_9` (compliant): s halts with its doors closed 1.0 m short of the stop line of its lane's entrance into an intersection, the lane governed by a stop sign, its footprint overlapping the freight zone. -/
def branch_9Trace : Trace :=
  Build.trace 4 0 (Units.seconds 10) fun _k t =>
    sc t [subj (m 45) Q.zero []] approach [Build.sign 40 .stopSign [10]]

/-- `branch_10` (compliant): As branch_9, but the lane is governed by a traffic signal showing circular red instead of a stop sign. -/
def branch_10Trace : Trace :=
  Build.trace 4 0 (Units.seconds 10) fun _k t =>
    sc t [subj (m 45) Q.zero []] approach [Build.signal 41 [10] [.circularRed]]

/-- `branch_11` (compliant): As forbid, but a level-crossing signal governing the lane s overlaps flashes its lights, its gate up. -/
def branch_11Trace : Trace :=
  Build.trace 4 0 (Units.seconds 10) fun _k t =>
    sc t [subj (m 43) Q.zero []] base
      [{ Build.device 60 .railwaySignalOrGate [10] with railLights := some .flashing, gate := some .up }]

/-- `branch_12` (compliant): As forbid, but a level-crossing gate governing the lane s overlaps is down, its lights dark. -/
def branch_12Trace : Trace :=
  Build.trace 4 0 (Units.seconds 10) fun _k t =>
    sc t [subj (m 43) Q.zero []] base
      [{ Build.device 60 .railwaySignalOrGate [10] with railLights := some .dark, gate := some .down }]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (endMs : Nat := 0) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_507_1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, endMs)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated (endMs := 30000)
  , witness "permit" permitTrace .compliant (endMs := 300000)
  , witness "idle" idleTrace .notApplicable (endMs := 30000)
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"] (endMs := 30000)
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated (endMs := 3000)
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant (endMs := 3000)
  , witness "branch_1" branch_1Trace .violated (endMs := 1500000)
  , witness "branch_2" branch_2Trace .compliant (endMs := 30000)
  , witness "branch_3" branch_3Trace .violated (endMs := 30000)
  , witness "branch_4" branch_4Trace .violated (endMs := 120000)
  , witness "branch_5" branch_5Trace .notApplicable (endMs := 30000)
  , witness "branch_6" branch_6Trace .compliant (endMs := 30000)
  , witness "branch_7" branch_7Trace .compliant (endMs := 0)
  , witness "branch_8" branch_8Trace .compliant (endMs := 30000)
  , witness "branch_9" branch_9Trace .compliant (endMs := 30000)
  , witness "branch_10" branch_10Trace .compliant (endMs := 30000)
  , witness "branch_11" branch_11Trace .compliant (endMs := 30000)
  , witness "branch_12" branch_12Trace .compliant (endMs := 30000) ]

end TrafficSpecWitness.NRS_484B_507_1
