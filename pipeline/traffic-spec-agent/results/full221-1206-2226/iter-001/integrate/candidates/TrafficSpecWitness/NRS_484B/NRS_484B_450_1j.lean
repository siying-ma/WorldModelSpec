/-
  Witnesses for NRS_484B_450_1j.

  Geometry (metres, +x east, +y north), the same map in every scene:
  - highway h (100): x ∈ [-100, 100], y ∈ [-12, 12];
  - eastbound lane laneS (101): x ∈ [-100, 12], y ∈ [-6, 0], entering the intersection ix;
    westbound lane laneN (102): x ∈ [-100, 12], y ∈ [0, 6], recorded to enter no intersection;
  - road edges: south edgeS (103) y ∈ [-6.2, -6], north edgeN (104) y ∈ [6, 6.2], both x ∈ [-100, 12];
  - the fire station driveway entrance fse (105): x ∈ [-3, 3], y ∈ [-12, -6.2], on the south side;
  - intersection ix (106): x ∈ [12, 24], y ∈ [-6, 6]; stop line sl (107) x ∈ [11.5, 12], y ∈ [-6, 0],
    recorded as marking laneS's entrance.
  Every region lies on h. Vehicles are 5 m × 2 m (half-extents 2.5, 1, 0.75).

  With the reading's 20 ft = 6.096 m and 75 ft = 22.86 m:
  - forbid: s at rest at (-9, -4.5) heading east; body x ∈ [-11.5, -6.5]; nearest gap to fse
    ≈ 3.57 m (inside 20 ft).
  - permit: s at 2 m/s east from x = -9 (x = -9, -7, -5), always within 20 ft.
  - idle: s at rest at (-40, -4.5); gap to fse 34.5 m (beyond 75 ft).
  - branch_3: s at rest at (0, 4.5) heading west at the north curb; gap to fse 9.7 m (beyond 20 ft,
    within 75 ft); fse's lateral offset +10.7 m (left = south), the north edge's −1.5 m.
  - branch_4: s at rest at (-20, -4.5) heading east on the station's side; gap ≈ 14.5 m (beyond
    20 ft, within 75 ft); the north edge's offset +10.5 m exceeds fse's −1.7 m in magnitude.
  - branch_1: a halted vehicle t at (-2, -4.5) ahead of s, gap 2 m (within 4 m).
  - branch_2: a police officer's stop direction governing laneS.
  - branch_5: a vehicle t behind s in laneS closing at 5 m/s, its centre 13, 10.5, 8 m behind s
    at 0.5 s steps: closest approach in 2.6, 2.1, 1.6 s (within 3 s) at centre distance 0.
  - branch_6: a flagger's stop direction governing laneS; the witness's member rule requires s to
    halt there, so requiredBy holds (a flagger is no police officer).
  - branch_7 / branch_8: s at rest at (7, -4.5), body front 2 m short of the stop line (within
    5 m), 1.66 m from fse; a stop sign / a signal head showing circular_red governs laneS.
  - branch_9 / branch_10: s at the forbid place; a railway signal governing laneS with lights
    flashing (no gate) / with lights dark and gate down.
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_450_1j
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_450_1j

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def hId : RegionId := 100
def laneSId : RegionId := 101
def laneNId : RegionId := 102
def edgeSId : RegionId := 103
def edgeNId : RegionId := 104
def fseId : RegionId := 105
def ixId : RegionId := 106
def slId : RegionId := 107

def onH (st : Structure) : Structure := { st with ways := some [hId] }

def structs : List Structure :=
  [ Build.rect hId .highway (m (-100)) (m (-12)) (m 100) (m 12)
  , onH (Build.lane laneSId [(m (-100), m (-6)), (m 12, m (-6)), (m 12, m 0), (m (-100), m 0)]
      Build.east (enters := some ixId))
  , onH (Build.lane laneNId [(m (-100), m 0), (m 12, m 0), (m 12, m 6), (m (-100), m 6)]
      Build.west (entersNone := true))
  , onH (Build.rect edgeSId .roadEdge (m (-100)) (cm (-620)) (m 12) (m (-6)))
  , onH (Build.rect edgeNId .roadEdge (m (-100)) (m 6) (m 12) (cm 620))
  , onH (Build.rect fseId .fireStationEntrance (m (-3)) (m (-12)) (m 3) (cm (-620)))
  , onH (Build.rect ixId .intersection (m 12) (m (-6)) (m 24) (m 6))
  , { onH (Build.rect slId .stopLine (cm 1150) (m (-6)) (m 12) (m 0)) with
      entranceOf := [laneSId], entranceObserved := true } ]

def body : Q × Q × Q := (cm 250, m 1, cm 75)

def veh (track : TrackId) (x y : Q) (h : Vec) (v : Q) : RoadUser :=
  Build.user track [.motorVehicle] (x, y) h v body

/-- s at rest at the forbid place, by the curb on the station's side. -/
def sForbid : RoadUser := veh 1 (m (-9)) (cm (-450)) Build.east Q.zero

def sceneWith (t : Timestamp) (users : List RoadUser) (devices : List Device) : Scene :=
  Build.scene t (some 1) users structs devices

def still (users : List RoadUser) (devices : List Device := []) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => sceneWith t users devices

/-- `forbid` (violated): A vehicle s at rest at the curb on the station's side, its body nearer the fire station's driveway entrance than the literal of span p1; no other road user, police direction or halting device is in the scene. -/
def forbidTrace : Trace := still [sForbid]

/-- `permit` (compliant): The same place, s driving past the entrance faster than p.halt_speed_tolerance. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneWith t [veh 1 (m (-9 + 2 * (k : Int))) (cm (-450)) Build.east (Units.metresPerSecond 2)] []

/-- `idle` (not_applicable): s at rest at the curb on the station's side, farther from the entrance than the literal of span p1 and of span p3. -/
def idleTrace : Trace := still [veh 1 (m (-40)) (cm (-450)) Build.east Q.zero]

/-- `blind` (unknown): s at rest near a fire station entrance whose boundary is not recorded, so the distance from s's body to it is unknown. -/
def blindTrace : Trace := still [sForbid]

/-- `purpose_standing_or_parking_halt` (violated): The forbid scene: s at rest near the entrance, alone. -/
def purpose_standing_or_parking_haltTrace : Trace := forbidTrace

/-- `purpose_standing_or_parking_move` (compliant): The same scene with s moving faster than p.halt_speed_tolerance. -/
def purpose_standing_or_parking_moveTrace : Trace := permitTrace

/-- `branch_1` (compliant): s at rest near the entrance, held behind a vehicle halted in its path ahead with the gap between their bodies within p.queue_standstill_gap. -/
def branch_1Trace : Trace := still [sForbid, veh 2 (m (-2)) (cm (-450)) Build.east Q.zero]

/-- `branch_2` (compliant): s at rest near the entrance, a police officer's direction with indication stop governing the lane s occupies. -/
def branch_2Trace : Trace :=
  still [sForbid]
    [{ Build.device 200 .humanDirection [laneSId] with
        humanRole := some .policeOfficer, humanIndication := some .stop }]

/-- `branch_3` (violated): s at rest at the far curb of the highway, across from the entrance, farther from it than the literal of span p1 and nearer than the literal of span p3; alone. -/
def branch_3Trace : Trace := still [veh 1 (m 0) (cm 450) Build.west Q.zero]

/-- `branch_4` (not_applicable): s at rest at the curb on the station's side, farther from the entrance than the literal of span p1 and nearer than the literal of span p3. -/
def branch_4Trace : Trace := still [veh 1 (m (-20)) (cm (-450)) Build.east Q.zero]

/-- `branch_5` (compliant): s at rest near the entrance while a vehicle closes on it from behind,
    reaching it within p.conflict_horizon (s 4, the closest-approach limb). -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    sceneWith t [sForbid, veh 2 (cm (-2200 + 250 * (k : Int))) (cm (-450)) Build.east (Units.metresPerSecond 5)] []

/-- `branch_6` (compliant): s at rest near the entrance, halted at a flagger's stop direction that a
    rule of the witness's set requires it to obey (s 5, in compliance with law). -/
def branch_6Trace : Trace :=
  still [sForbid]
    [{ Build.device 201 .humanDirection [laneSId] with
        humanRole := some .flagger, humanIndication := some .stop }]

/-- s at rest 2 m short of the stop line, near the entrance. -/
def sAtLine : RoadUser := veh 1 (m 7) (cm (-450)) Build.east Q.zero

/-- `branch_7` (compliant): s halted at the stop line of its lane under a stop sign (s 7). -/
def branch_7Trace : Trace := still [sAtLine] [Build.sign 202 .stopSign [laneSId]]

/-- `branch_8` (compliant): s halted at the stop line of its lane under a red signal (s 7). -/
def branch_8Trace : Trace := still [sAtLine] [Build.signal 203 [laneSId] [.circularRed]]

/-- `branch_9` (compliant): s at rest near the entrance on a lane governed by a railway signal whose
    lights flash, no gate (s 7). -/
def branch_9Trace : Trace :=
  still [sForbid]
    [{ Build.device 204 .railwaySignalOrGate [laneSId] with
        railLights := some .flashing, gate := some .none }]

/-- `branch_10` (compliant): s at rest near the entrance on a lane governed by a railway gate that is
    down, its lights dark (s 7). -/
def branch_10Trace : Trace :=
  still [sForbid]
    [{ Build.device 205 .railwaySignalOrGate [laneSId] with
        railLights := some .dark, gate := some .down }]

/-- The set the rule's `requiredBy` ranges over in every witness: one small rule requiring a road
    user to halt where a flagger's stop direction governs a travel region it occupies. -/
def flaggerHalt : Rule :=
  { id := "W_flagger_halt"
    laws := ["W-flagger-halt"]
    binders := [{ name := "s", cls := .tt }]
    applicability :=
      .existsDevice (.lit "human_direction") "d"
        (.and (.atom "dev_human_direction_role" [.var "d", .lit "flagger"] [])
        (.and (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] [])
              (.existsRegion (.lit "travel_region") "r"
                (.and (.atom "dev_governs" [.var "d", .var "r"] [])
                      (.atom "rel_occupies" [.var "s", .var "r"] [])))))
    obligation := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"]
    cases :=
      [ { name := "flagger_stop", kind := .requires .halt
          shown := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"] } ] }

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_450_1j"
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
  , witness "blind" blindTrace (.unknown []) ["st.region_geometry"]
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .compliant ]

end TrafficSpecWitness.NRS_484B_450_1j
