/-
  Witnesses for NRS_484B_257_2_o2.

  Geometry (metres, +x east, +y north): intersection x (10) is the square [-3,3]×[-3,3], lying on
  highway h (20, the east–west way, [-100,100]×[-3,3]) and highway k (21, the north–south way,
  [-3,3]×[-60,60]).
  Approach carriers into x: s's northbound lane (11, [0,3]×[-60,-3]) on k; the east approach of h,
  a westbound lane (12, [3,100]×[0,3]); the west approach of h, an eastbound lane (13,
  [-100,-3]×[-3,0]). Some branches swap a lane for an unlaned roadway approach segment (14 for 11,
  16 for 12), with an exit lane (15, 17) beside it that enters no intersection.
  Devices: stop signs on 11 (100), 13 (101), 12 (102); a yield sign on 11 (103); a police officer's
  direction on 11 and x (104); a stop-and-go signal head on 12 and 13 (105); a stop sign on 14 (106).
  s (track 1) is a car 6 m long and 1.8 m wide, centred at x = 1.5 (or 0.6 on the roadway segment),
  heading north. v (track 2) is a car 4.5 m long (y = 1.5 heading west, or y = -1.5 heading east),
  or a motorcycle 2.2 m long.
  The reading's values (clearance 2.5 m, horizon 3 s, critical gap 5 s, halt tolerance 0.1 m/s)
  enter only the margins: a conflict here has its centres approaching to at most 2.14 m (most
  under 1.8 m) within 2.3 s, and a non-conflict has none ahead (t* < 0) or a centre distance of 6 m.
  Every figure is the witness's own.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_257_2_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_257_2_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mps (n : Int) : Q := Units.metresPerSecond n
/-- Speeds in centimetres per second. -/
def cmps (n : Int) : Q := Units.micrometresPerSecond (n * 10000)

-- Binders ↦ tracks: s ↦ 1

def box (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

def inter : Structure :=
  { Build.rect 10 .intersection (m (-3)) (m (-3)) (m 3) (m 3) with ways := some [20, 21] }
def laneS : Structure :=
  { Build.lane 11 (box (m 0) (m (-60)) (m 3) (m (-3))) Build.north (enters := some 10) with ways := some [21] }
def laneE : Structure :=
  { Build.lane 12 (box (m 3) (m 0) (m 100) (m 3)) Build.west (enters := some 10) with ways := some [20] }
def laneW : Structure :=
  { Build.lane 13 (box (m (-100)) (m (-3)) (m (-3)) (m 0)) Build.east (enters := some 10) with ways := some [20] }
def roadS : Structure :=
  { Build.lane 14 (box (m 0) (m (-60)) (m 3) (m (-3))) Build.north (enters := some 10) with
      kind := .roadway, ways := some [21] }
def exitS : Structure :=
  { Build.lane 15 (box (m (-3)) (m (-60)) (m 0) (m (-3))) Build.south (entersNone := true) with ways := some [21] }
def roadE : Structure :=
  { Build.lane 16 (box (m 3) (m 0) (m 100) (m 3)) Build.west (enters := some 10) with
      kind := .roadway, ways := some [20] }
def exitE : Structure :=
  { Build.lane 17 (box (m 3) (m (-3)) (m 100) (m 0)) Build.east (entersNone := true) with ways := some [20] }
def hwyH : Structure := Build.rect 20 .highway (m (-100)) (m (-3)) (m 100) (m 3)
def hwyK : Structure := Build.rect 21 .highway (m (-3)) (m (-60)) (m 3) (m 60)

def baseMap : List Structure := [inter, laneS, laneE, laneW, hwyH, hwyK]

def stopS : Device := Build.sign 100 .stopSign [11]
def stopW : Device := Build.sign 101 .stopSign [13]
def stopE : Device := Build.sign 102 .stopSign [12]
def yieldS : Device := Build.sign 103 .yieldSign [11]
def police : Device :=
  { Build.device 104 .humanDirection [11, 10] with
      humanRole := some .policeOfficer, humanIndication := some .proceed }
def signalEW : Device :=
  { Build.signal 105 [12, 13] [.circularGreen] with
      uncovered := some true, inoperative := some false, governsCrossing := some [] }
def stopRoadS : Device := Build.sign 106 .stopSign [14]

/-- s, heading north. -/
def subj (x y : Q) (spd : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (x, y) Build.north spd (cm 300, cm 90, cm 80)
/-- v on the east approach of h, heading west. -/
def carFromEast (x y : Q) (spd : Q) : RoadUser :=
  Build.user 2 [.motorVehicle] (x, y) Build.west spd (cm 225, cm 90, cm 75)
/-- v on the west approach of h, heading east. -/
def carFromWest (x : Q) (spd : Q) : RoadUser :=
  Build.user 2 [.motorVehicle] (x, cm (-150)) Build.east spd (cm 225, cm 90, cm 75)
/-- v, a motorcycle, from the west approach of h, heading east. -/
def motoFromWest (x : Q) (spd : Q) : RoadUser :=
  Build.user 2 [.motorcycle] (x, cm (-150)) Build.east spd (cm 110, cm 40, cm 70)

/-- A trace whose k-th scene holds the k-th list of road users, every scene on one map and devices. -/
def frames (dt : Q) (structs : List Structure) (devs : List Device) (fs : List (List RoadUser)) : Trace :=
  Build.trace fs.length 0 dt fun k t => Build.scene t (some 1) (fs.getD k []) structs devs

/-- s halted at its approach's entrance (t = 0, wholly on its carrier), entering x (t = 1, 2,
    across the entrance) and moving on wholly within x (t = 3), with `v3` in the last scene only. -/
def crossing (x : Q) (v3 : List RoadUser) : List (List RoadUser) :=
  [ [subj x (cm (-650)) (mps 0)]
  , [subj x (cm (-500)) (mps 2)]
  , [subj x (cm (-200)) (mps 3)]
  , subj x (cm 100) (mps 3) :: v3 ]

/-- v at 4.5 m east of s's column on the east approach at 10 m/s as s moves on within x: closest
    approach 0.81 m in 0.43 s. -/
def vEastAt3 : List RoadUser := [carFromEast (cm 600) (cm 150) (mps 10)]

/-- `forbid` (violated): At x, s's approach and the west approach of highway h carry stop signs, the east approach of h carries none (so no highway has priority at x); s halts, then enters and moves across x while car v on h's east approach lane approaches so that their closest approach falls within p.yield_critical_gap at a centre distance below p.conflict_clearance. -/
def forbidTrace : Trace :=
  frames (Units.seconds 1) baseMap [stopS, stopW] (crossing (cm 150) vEastAt3)

/-- `permit` (compliant): Same intersection, no other road user in the scene; s halts and crosses x. -/
def permitTrace : Trace :=
  frames (Units.seconds 1) baseMap [stopS, stopW] (crossing (cm 150) [])

/-- `idle` (not_applicable): Same scene as forbid, but a police officer's direction governs s's lane (and x). -/
def idleTrace : Trace :=
  frames (Units.seconds 1) baseMap [stopS, stopW, police] (crossing (cm 150) vEastAt3)

/-- `blind` (unknown): As forbid, but s's occupancy of x and of its approach lane is unobserved. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): As forbid, but v approaches on h's west approach, which is stop-controlled (so obligated): s moves across x. -/
def branch_1Trace : Trace :=
  frames (Units.seconds 1) baseMap [stopS, stopW]
    [ [subj (cm 150) (cm (-650)) (mps 0), carFromWest (cm (-2600)) (mps 10)]
    , [subj (cm 150) (cm (-500)) (mps 2), carFromWest (cm (-1600)) (mps 10)]
    , [subj (cm 150) (cm (-200)) (mps 3), carFromWest (cm (-600)) (mps 10)] ]

/-- `branch_2` (compliant): As forbid, but s, having entered x, stays at rest until v has passed. -/
def branch_2Trace : Trace :=
  frames (Units.seconds 1) baseMap [stopS, stopW]
    [ [subj (cm 150) (cm (-650)) (mps 0)]
    , [subj (cm 150) (cm (-500)) (mps 2)]
    , [subj (cm 150) (cm (-450)) (mps 0), carFromEast (cm 1600) (cm 150) (mps 10)]
    , [subj (cm 150) (cm (-450)) (mps 0), carFromEast (cm 600) (cm 150) (mps 10)]
    , [subj (cm 150) (cm (-450)) (mps 0), carFromEast (cm (-400)) (cm 150) (mps 10)]
    , [subj (cm 150) (cm (-200)) (mps 3), carFromEast (cm (-1400)) (cm 150) (mps 10)] ]

/-- The paired situation: s with its front in x and its rear on its stop-controlled lane at t = 0,
    v on the unsigned east approach 17, 12 and 7 m east of s's column at 10 m/s (dt 0.5 s); s's
    centre at the y of `ys` (cm), moving at `spd`. -/
def pairFramesAt (x : Q) (ys : List Int) (spd : Q) : List (List RoadUser) :=
  (List.range 3).map fun k =>
    [ subj x (cm (ys.getD k 0)) spd
    , carFromEast (cm ([1850, 1350, 850].getD k 0)) (cm 150) (mps 10) ]

def pairFrames (ys : List Int) (spd : Q) : List (List RoadUser) := pairFramesAt (cm 150) ys spd

/-- `stop_unobligated_vehicle_conflict_halt` (compliant): s has entered x from its stop-controlled lane, no highway having priority at x; car v on the east approach of h, which carries no sign, approaches s within p.yield_critical_gap to a centre distance below p.conflict_clearance; s stays at rest until v has passed. -/
def stop_unobligated_vehicle_conflict_haltTrace : Trace :=
  frames (Units.milliseconds 500) baseMap [stopS, stopW] (pairFrames [-25, -25, -25] (mps 0))

/-- `stop_unobligated_vehicle_conflict_drive` (violated): Same situation; s drives on across x at ordinary speed while v approaches it. -/
def stop_unobligated_vehicle_conflict_driveTrace : Trace :=
  frames (Units.milliseconds 500) baseMap [stopS, stopW] (pairFrames [-25, 75, 175] (mps 2))

/-- `stop_unobligated_vehicle_conflict_creep` (violated): Same situation; s creeps forward slowly, above p.halt_speed_tolerance, while v approaches it. -/
def stop_unobligated_vehicle_conflict_creepTrace : Trace :=
  frames (Units.milliseconds 500) baseMap [stopS, stopW] (pairFrames [-25, 0, 25] (cmps 50))

/-- `purpose_device_instruction_on` (violated): Stop signs govern s's approach and the west approach of h, the east approach carrying none; s has entered x and drives on while car v from the east approach is within p.yield_critical_gap of it at a centre distance below p.conflict_clearance. -/
def purpose_device_instruction_onTrace : Trace :=
  frames (Units.milliseconds 500) baseMap [stopS, stopW] (pairFrames [-25, 75, 175] (mps 2))

/-- `purpose_device_instruction_off` (not_applicable): Same motion of s and v, but no sign governs s's approach: the devices instruct s to do nothing, and the node does not engage. -/
def purpose_device_instruction_offTrace : Trace :=
  frames (Units.milliseconds 500) baseMap [] (pairFrames [-25, 75, 175] (mps 2))

/-- `branch_3` (violated): As the drive witness, but s's approach carries a yield sign instead of a stop sign (s on it at the first observation only). -/
def branch_3Trace : Trace :=
  frames (Units.milliseconds 500) baseMap [yieldS, stopW] (pairFrames [-25, 75, 175] (mps 2))

/-- `branch_4` (not_applicable): As forbid, but the west approach of h carries no sign either: h is a through highway with priority at x. -/
def branch_4Trace : Trace :=
  frames (Units.seconds 1) baseMap [stopS] (crossing (cm 150) vEastAt3)

/-- `branch_5` (not_applicable): As forbid, but a signal head in stop-and-go operation (circular green) governs h's approaches into x. -/
def branch_5Trace : Trace :=
  frames (Units.seconds 1) baseMap [stopS, stopW, signalEW] (crossing (cm 150) vEastAt3)

/-- `branch_6` (violated): s, halted with its front in x, moves on while motorcycle v, having entered x from h's unsigned west approach (the east approach stop-controlled), is wholly within x and its centre approaches s's to 1.5 m within 2.2 s (within p.conflict_horizon). -/
def branch_6Trace : Trace :=
  frames (Units.seconds 1) baseMap [stopS, stopE]
    [ [subj (cm 150) (cm (-550)) (mps 0), motoFromWest (cm (-400)) (cmps 150)]
    , [subj (cm 150) (cm (-550)) (mps 0), motoFromWest (cm (-250)) (cmps 150)]
    , [subj (cm 150) (cm (-500)) (mps 1), motoFromWest (cm (-100)) (cmps 150)] ]

/-- `branch_7` (violated): As the drive witness, but s's approach is an unlaned roadway approach segment with a stop sign, s's body (centred 0.6 m east of the centre line) overlapping the exit lane beside it at the first observation, the only one at which it is on its approach. -/
def branch_7Trace : Trace :=
  frames (Units.milliseconds 500) [inter, roadS, exitS, laneE, laneW, hwyH, hwyK] [stopRoadS, stopW]
    (pairFramesAt (cm 60) [-25, 75, 175] (mps 2))

/-- `branch_8` (violated): As forbid, but v's east approach is an unlaned roadway approach segment carrying no sign, v's body overlapping the exit lane beside it. -/
def branch_8Trace : Trace :=
  frames (Units.seconds 1) [inter, laneS, roadE, exitE, laneW, hwyH, hwyK] [stopS, stopW]
    (crossing (cm 150) [carFromEast (cm 600) (cm 60) (mps 10)])

/-- `branch_9` (compliant): As branch_6, but motorcycle v is wholly within x from the first observation: no approach of it is in the recording, so it is not shown as a vehicle not so obligated. -/
def branch_9Trace : Trace :=
  frames (Units.seconds 1) baseMap [stopS, stopE]
    [ [subj (cm 150) (cm (-550)) (mps 0), motoFromWest (cm (-175)) (cmps 150)]
    , [subj (cm 150) (cm (-500)) (mps 1), motoFromWest (cm (-25)) (cmps 150)] ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_257_2_o2"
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
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "stop_unobligated_vehicle_conflict_halt" stop_unobligated_vehicle_conflict_haltTrace .compliant
  , witness "stop_unobligated_vehicle_conflict_drive" stop_unobligated_vehicle_conflict_driveTrace .violated
  , witness "stop_unobligated_vehicle_conflict_creep" stop_unobligated_vehicle_conflict_creepTrace .violated
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .violated
  , witness "branch_8" branch_8Trace .violated
  , witness "branch_9" branch_9Trace .compliant ]

end TrafficSpecWitness.NRS_484B_257_2_o2
