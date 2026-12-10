/-
  Witnesses for NRS_484B_477_1a.

  Geometry (every figure is the witness's own and appears nowhere in the rule):
  - The alley (region 10): x 0..60 m, y 0..6 m. The subject s (track 1) is a car (or, loading, a
    truck) 4.5 m long and 1.8 m wide; at (20, 3) heading east it lies wholly inside the alley.
  - A street (roadway 20) at y -20..-10 m, away from the alley (idle).
  - A cross street (roadway 30) at x 55..75 m; s at (55, 3) straddles the alley mouth and it
    (police and railway branches).
  - A northbound lane 31 (x 60..64, y -20..11) entering intersection 32 (x 50..80, y 11..30), its
    entrance marked by stop line 33 (y 10..10.5); s at (60, 5) heading north overlaps the alley and
    the lane, its front 2.75 m short of the line (stop-sign and signal branches).
  - Conflict: another car o (track 2) heading west at 6 m/s, 2 m to the side of s, closing on it
    from 12 m (closest centre distance 2 m in 2 s); queue: o at rest 7 m ahead of s's centre in its
    path (surface gap 2.5 m).
  - Loading: 5 minutes at rest with the curb door open (permit); 24 minutes (branch_1), the
    1200 s dwell window filled from t = 1200 s on.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_477_1a
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_477_1a

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (cm 225, cm 90, cm 75)

def asmForbid : List (AsmId × Bool) :=
  [("asm.in_business_district", true), ("asm.local_ordinance_on_alley_halting", false)]

def alley : Structure := Build.rect 10 .alley (m 0) (m 0) (m 60) (m 6)
def street : Structure := Build.rect 20 .roadway (m 0) (m (-20)) (m 60) (m (-10))
def crossStreet : Structure := Build.rect 30 .roadway (m 55) (m (-20)) (m 75) (m 26)

def approachLane : Structure :=
  Build.lane 31 [(m 60, m (-20)), (m 64, m (-20)), (m 64, m 11), (m 60, m 11)] Build.north
    (enters := some 32)
def junction : Structure := Build.rect 32 .intersection (m 50) (m 11) (m 80) (m 30)
def stopLine : Structure :=
  { Build.rect 33 .stopLine (m 60) (m 10) (m 64) (cm 1050) with
      entranceOf := [31], entranceObserved := true }

/-- A car at a position, heading and speed, all doors closed. -/
def car (track : TrackId) (pos : Vec) (heading : Vec) (speed : Q) : RoadUser :=
  Build.withSignals (Build.user track [.motorVehicle] pos heading speed carExtent)
    fun g => { g with doorsOpen := some [] }

/-- s at rest in the alley, doors closed. -/
def sInAlley : RoadUser := car 1 (m 20, m 3) Build.east Q.zero

/-- `forbid` (violated): asm.in_business_district declared, asm.local_ordinance_on_alley_halting declared not to hold; car s stands at rest in an alley with all doors closed; no other road user, officer or device. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sInAlley] [alley] [] (assumptions := asmForbid)

/-- The truck unloading at rest in the alley, curb door open. -/
def truckUnloading : RoadUser :=
  Build.withSignals (Build.user 1 [.truck] (m 20, m 3) Build.east Q.zero (cm 400, cm 125, cm 175))
    fun g => { g with doorsOpen := some [.curb] }

/-- `permit` (compliant): Same alley; s, a truck, stands at rest with its curb door open for 5 minutes, unloading goods. -/
def permitTrace : Trace :=
  Build.trace 6 0 (Units.seconds 60) fun _k t =>
    Build.scene t (some 1) [truckUnloading] [alley] [] (assumptions := asmForbid)

/-- `idle` (not_applicable): Same assumptions; car s stands at rest on a street, overlapping no alley. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car 1 (m 20, m (-15)) Build.east Q.zero] [alley, street] []
      (assumptions := asmForbid)

/-- `blind` (unknown): As forbid, but whether s's footprint overlaps the alley is not observed. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (violated): As permit, but s has been at rest with its door open throughout the last p.commercial_loading_dwell_time. -/
def branch_1Trace : Trace :=
  Build.trace 25 0 (Units.seconds 60) fun _k t =>
    Build.scene t (some 1) [truckUnloading] [alley] [] (assumptions := asmForbid)

/-- `branch_2` (not_applicable): As forbid, but asm.local_ordinance_on_alley_halting is declared to hold. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sInAlley] [alley] []
      (assumptions := [("asm.in_business_district", true), ("asm.local_ordinance_on_alley_halting", true)])

/-- `branch_3` (compliant): As forbid, but s drives through the alley at 4 m/s. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [car 1 (m (10 + 4 * k), m 3) Build.east (Units.metresPerSecond 4)] [alley] []
      (assumptions := asmForbid)

/-- `purpose_standing_or_parking_halt` (violated): Assumptions as forbid; car s comes to rest in the alley with all doors closed; no other road user, officer or device. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sInAlley] [alley] [] (assumptions := asmForbid)

/-- `purpose_standing_or_parking_move` (compliant): Same situation, but s creeps through the alley at 1 m/s without coming to rest. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [car 1 (m (20 + k), m 3) Build.east (Units.metresPerSecond 1)] [alley] []
      (assumptions := asmForbid)

/-- `branch_4` (compliant): as forbid, but another car closes on s from ahead, 2 m to its side, at
    6 m/s: s is halted to avoid a conflict (closest approach). -/
def branch_4Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [sInAlley, car 2 (m (32 - 6 * k), m 5) Build.west (Units.metresPerSecond 6)] [alley] []
      (assumptions := asmForbid)

/-- `branch_5` (compliant): as forbid, but another car stands in s's path ahead, 2.5 m from its
    front: s is held in a queue. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sInAlley, car 2 (m 27, m 3) Build.east Q.zero] [alley] []
      (assumptions := asmForbid)

/-- s at rest at the alley mouth, across the alley and the cross street. -/
def sAtMouth : RoadUser := car 1 (m 55, m 3) Build.east Q.zero

/-- `branch_6` (compliant): s halted at the alley mouth as a police officer directing the cross
    street it overlaps signals stop. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sAtMouth] [alley, crossStreet]
      [{ Build.device 40 .humanDirection [30] with
          humanRole := some .policeOfficer, humanIndication := some .stop }]
      (assumptions := asmForbid)

/-- s at rest heading north, across the alley and the approach lane, short of the stop line. -/
def sAtStopLine : RoadUser := car 1 (m 60, m 5) Build.north Q.zero

/-- `branch_7` (compliant): s halted at the stop line of a lane governed by a stop sign. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sAtStopLine] [alley, approachLane, junction, stopLine]
      [Build.sign 41 .stopSign [31]] (assumptions := asmForbid)

/-- `branch_8` (compliant): s halted at the stop line of a lane whose signal head shows red. -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sAtStopLine] [alley, approachLane, junction, stopLine]
      [Build.signal 42 [31] [.circularRed]] (assumptions := asmForbid)

/-- `branch_9` (compliant): s halted at the alley mouth as the railway signal governing the cross
    street flashes (gate up). -/
def branch_9Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sAtMouth] [alley, crossStreet]
      [{ Build.device 43 .railwaySignalOrGate [30] with railLights := some .flashing, gate := some .up }]
      (assumptions := asmForbid)

/-- `branch_10` (compliant): s halted at the alley mouth as the railway gate governing the cross
    street is down (lights dark). -/
def branch_10Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sAtMouth] [alley, crossStreet]
      [{ Build.device 43 .railwaySignalOrGate [30] with railLights := some .dark, gate := some .down }]
      (assumptions := asmForbid)

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (window : Option (Timestamp × Timestamp) := none) : Scenario :=
  { name := name
    rule := "NRS_484B_477_1a"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := window
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant (window := some (0, 300000))
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"]
  , witness "branch_1" branch_1Trace .violated (window := some (0, 1440000))
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .compliant
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .compliant ]

end TrafficSpecWitness.NRS_484B_477_1a
