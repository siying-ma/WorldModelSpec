/-
  Witnesses for NRS_484B_257_2_o2.

  Geometry (the witness's own figures; none appears in the rule). +x east, +y north.
  - Highway h (region 1) runs east–west, y ∈ [-3.5, 3.5]; highway h2 (region 2) runs north–south,
    x ∈ [-3.5, 3.5]. The intersection x (region 100) is the square [-3.5, 3.5]², on both ways.
  - Approach lanes into x: s's northbound lane (10) x ∈ [0, 3.5], y ∈ [-40, -3.5], on h2; h's east
    approach (11, westbound) x ∈ [3.5, 40], y ∈ [0, 3.5]; h's west approach (12, eastbound)
    x ∈ [-40, -3.5], y ∈ [-3.5, 0]. Each records that it enters x.
  - Devices: stop sign 20 on lane 10 (a yield sign in branch_5), stop sign 21 on lane 12; lane 11
    carries none, so no highway has priority at x (h has a signed approach, h2's only approach is
    signed).
  - s (track 1) is a 5.5 m car (half-length 2.75 m) heading north at x = 1.75; at the first instant
    its centre is at y = -1.0, its body straddling the entrance (on lane 10 and in x).
  - v (track 2) is a 4.5 m car on lane 11 at y = 1.0, heading west at 15 m/s from x = 20 m, never
    reaching x in the three instants (0, 0.4, 0.8 s).
  Closest approach of centres (constant velocities), with v as above:
    s at rest: in 1.22 s at 2.0 m; s at 3 m/s: in 1.20 s at 1.62 m; s at 0.5 m/s: in 1.22 s at
    1.39 m — every one within p.yield_critical_gap (5 s) below p.conflict_clearance (2.5 m).
  branch_1: v eastbound on lane 12 at y = -0.5 from x = -20 m at 15 m/s, s at 1 m/s: in 1.45 s at
    0.95 m. branch_3: v westbound at 5 m/s straddling x's east entrance (centre x = 5.0), s at
    3 m/s: in 0.65 s at 0.04 m, within p.conflict_horizon (3 s).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_257_2_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_257_2_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
/-- A speed in centimetres per second. -/
def cmps (n : Int) : Q := Q.mk' n 100

-- Binders ↦ tracks: s ↦ 1

def hId : RegionId := 1
def h2Id : RegionId := 2
def laneS : RegionId := 10
def laneE : RegionId := 11
def laneW : RegionId := 12
def xId : RegionId := 100

def box (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

def hwyH : Structure := Build.rect hId .highway (m (-40)) (cm (-350)) (m 40) (cm 350)
def hwyH2 : Structure := Build.rect h2Id .highway (cm (-350)) (m (-40)) (cm 350) (m 40)
def interX : Structure :=
  { Build.rect xId .intersection (cm (-350)) (cm (-350)) (cm 350) (cm 350) with ways := some [hId, h2Id] }
def laneSouth : Structure :=
  { Build.lane laneS (box (cm 0) (m (-40)) (cm 350) (cm (-350))) Build.north (enters := some xId) with
      ways := some [h2Id] }
def laneEast : Structure :=
  { Build.lane laneE (box (cm 350) (cm 0) (m 40) (cm 350)) Build.west (enters := some xId) with
      ways := some [hId] }
def laneWest : Structure :=
  { Build.lane laneW (box (m (-40)) (cm (-350)) (cm (-350)) (cm 0)) Build.east (enters := some xId) with
      ways := some [hId] }
/-- branch_4: s's approach and h's east approach recorded as directed roadway segments, no lanes. -/
def roadSouth : Structure :=
  { Build.rect laneS .roadway (cm 0) (m (-40)) (cm 350) (cm (-350)) with
      lane := some { direction := some Build.north, entersIntersection := some xId }
      ways := some [h2Id] }
def roadEast : Structure :=
  { Build.rect laneE .roadway (cm 350) (cm 0) (m 40) (cm 350) with
      lane := some { direction := some Build.west, entersIntersection := some xId }
      ways := some [hId] }

/-- Departure lanes, recorded as entering no intersection: southbound south of x, eastbound east
    of x. -/
def departSouth : Structure :=
  { Build.lane 14 (box (cm (-350)) (m (-40)) (cm 0) (cm (-350))) Build.south (entersNone := true) with
      ways := some [h2Id] }
def departEast : Structure :=
  { Build.lane 15 (box (cm 350) (cm (-350)) (m 40) (cm 0)) Build.east (entersNone := true) with
      ways := some [hId] }
/-- Directed roadway segments recorded beneath an approach lane, entering x. -/
def roadBelowSouth : Structure :=
  { Build.rect 13 .roadway (cm 0) (m (-40)) (cm 350) (cm (-350)) with
      lane := some { direction := some Build.north, entersIntersection := some xId }
      ways := some [h2Id] }
def roadBelowEast : Structure :=
  { Build.rect 16 .roadway (cm 350) (cm 0) (m 40) (cm 350) with
      lane := some { direction := some Build.west, entersIntersection := some xId }
      ways := some [hId] }

def structs : List Structure := [hwyH, hwyH2, interX, laneSouth, laneEast, laneWest]
def roadStructs : List Structure := [hwyH, hwyH2, interX, roadSouth, roadEast, laneWest]

def stopS : Device := Build.sign 20 .stopSign [laneS]
def yieldS : Device := Build.sign 20 .yieldSign [laneS]
def stopW : Device := Build.sign 21 .stopSign [laneW]
def police : Device :=
  { Build.device 30 .humanDirection [laneS, xId] with
      humanRole := some .policeOfficer, humanIndication := some .proceed }
def greenS : Device :=
  { Build.signal 40 [laneS] [.circularGreen] with uncovered := some true, inoperative := some false }

def signs : List Device := [stopS, stopW]

def halfS : Q × Q × Q := (cm 275, cm 90, cm 75)
def halfV : Q × Q × Q := (cm 225, cm 90, cm 75)

/-- p0 + k·step. -/
def lin (p0 step : Q) (k : Nat) : Q := Q.add p0 (Q.mul (Q.ofInt (k : Int)) step)

/-- s heading north at x = `x0`, from y = -1.0 m, moving `step` per instant at `speed`. -/
def sMoveAt (x0 step speed : Q) (k : Nat) : RoadUser :=
  Build.user 1 [.motorVehicle] (x0, lin (cm (-100)) step k) Build.north speed halfS

def sMove (step speed : Q) (k : Nat) : RoadUser := sMoveAt (cm 175) step speed k

def sHalt : Nat → RoadUser := sMove Q.zero Q.zero
def sDrive : Nat → RoadUser := sMove (cm 120) (m 3)
def sCreep : Nat → RoadUser := sMove (cm 20) (cmps 50)
def sSlow : Nat → RoadUser := sMove (cm 40) (m 1)

/-- v on h's east approach, westbound at 15 m/s, not in x. -/
def vEast (k : Nat) : List RoadUser :=
  [Build.user 2 [.motorVehicle] (lin (m 20) (cm (-600)) k, cm 100) Build.west (m 15) halfV]
/-- v on h's west approach (stop-controlled), eastbound at 15 m/s, not in x. -/
def vWest (k : Nat) : List RoadUser :=
  [Build.user 2 [.motorVehicle] (lin (m (-20)) (cm 600) k, cm (-50)) Build.east (m 15) halfV]
/-- v straddling x's east entrance, westbound at 5 m/s. -/
def vInside (k : Nat) : List RoadUser :=
  [Build.user 2 [.motorVehicle] (lin (cm 500) (cm (-200)) k, cm 100) Build.west (m 5) halfV]
def nobody (_k : Nat) : List RoadUser := []
/-- branch_8: s at x = 0.5 m at 1 m/s (its body over the departure lane too); v westbound at
    y = 0.3 m (its body over the east departure lane too). -/
def sOffset : Nat → RoadUser := sMoveAt (cm 50) (cm 40) (m 1)
def vEastLow (k : Nat) : List RoadUser :=
  [Build.user 2 [.motorVehicle] (lin (m 20) (cm (-600)) k, cm 30) Build.west (m 15) halfV]

def mk (s : Nat → RoadUser) (others : Nat → List RoadUser) (ss : List Structure) (ds : List Device) : Trace :=
  Build.trace 3 0 (Units.milliseconds 400) fun k t =>
    Build.scene t (some 1) (s k :: others k) ss ds

/-- `forbid` (violated): At x, s's approach and the west approach of highway h carry stop signs, the east approach of h carries none (so no highway has priority at x); s halts, then enters and moves across x while car v on h's east approach lane approaches so that their closest approach falls within p.yield_critical_gap at a centre distance below p.conflict_clearance. (s's halt precedes the recording; it is recorded moving across x at 3 m/s.) -/
def forbidTrace : Trace := mk sDrive vEast structs signs

/-- `permit` (compliant): Same intersection, no other road user in the scene; s halts and crosses x. -/
def permitTrace : Trace := mk sDrive nobody structs signs

/-- `idle` (not_applicable): Same scene as forbid, but a police officer's direction governs s's lane (and x). -/
def idleTrace : Trace := mk sDrive vEast structs (police :: signs)

/-- `blind` (unknown): As forbid, but s's occupancy of x and of its approach lane is unobserved. -/
def blindTrace : Trace := mk sDrive vEast structs signs

/-- `branch_1` (compliant): As forbid, but v approaches on h's west approach, which is stop-controlled (so obligated): s moves across x. -/
def branch_1Trace : Trace := mk sSlow vWest structs signs

/-- `branch_2` (compliant): As forbid, but s, having entered x, stays at rest until v has passed. -/
def branch_2Trace : Trace := mk sHalt vEast structs signs

/-- `branch_3` (violated): v is already within x, having entered from h's unsigned east approach, and approaches s within p.conflict_horizon; s moves across x. -/
def branch_3Trace : Trace := mk sDrive vInside structs signs

/-- `branch_4` (violated): as forbid, s's approach and h's east approach being directed roadway segments (no lanes): the carriers are travel regions of another kind. -/
def branch_4Trace : Trace := mk sDrive vEast roadStructs signs

/-- `branch_5` (violated): as forbid, s's approach carrying a yield sign instead of a stop sign. -/
def branch_5Trace : Trace := mk sDrive vEast structs [yieldS, stopW]

/-- `branch_6` (not_applicable): as forbid, a traffic-control signal in stop-and-go operation (circular green) governs s's approach into x. -/
def branch_6Trace : Trace := mk sDrive vEast structs (greenS :: signs)

/-- `branch_7` (not_applicable): as forbid, h's west approach carrying no sign: h is a through highway at x. -/
def branch_7Trace : Trace := mk sDrive vEast structs [stopS]

/-- `branch_8` (violated): s's approach and h's east approach are directed roadway segments (s's
    signed, v's not); each body also overlaps a departure lane that enters no intersection, so the
    roadway segments are the approach carriers; v approaches within p.yield_critical_gap (closest
    approach in 1.3 s at 0 m) while s moves at 1 m/s. -/
def branch_8Trace : Trace :=
  mk sOffset vEastLow [hwyH, hwyH2, interX, roadSouth, roadEast, laneWest, departSouth, departEast] signs

/-- `branch_9` (not_applicable): s's lane into x carries no sign; a roadway segment recorded beneath
    it, also entering x, carries a stop sign: lanes first, s's approach is the unsigned lane. -/
def branch_9Trace : Trace :=
  mk sDrive vEast (structs ++ [roadBelowSouth]) [Build.sign 22 .stopSign [13], stopW]

/-- `branch_10` (compliant): as forbid, but v's lane (h's east approach) carries a stop sign, the
    roadway segment recorded beneath it none: lanes first, v is so obligated; s moves across x. -/
def branch_10Trace : Trace :=
  mk sDrive vEast (structs ++ [roadBelowEast]) [stopS, stopW, Build.sign 23 .stopSign [laneE]]

/-- `stop_unobligated_vehicle_conflict_halt` (compliant): s has entered x from its stop-controlled lane, no highway having priority at x; car v on the east approach of h, which carries no sign, approaches s within p.yield_critical_gap to a centre distance below p.conflict_clearance; s stays at rest until v has passed. -/
def stop_unobligated_vehicle_conflict_haltTrace : Trace := mk sHalt vEast structs signs

/-- `stop_unobligated_vehicle_conflict_drive` (violated): Same situation; s drives on across x at ordinary speed while v approaches it. -/
def stop_unobligated_vehicle_conflict_driveTrace : Trace := mk sDrive vEast structs signs

/-- `stop_unobligated_vehicle_conflict_creep` (violated): Same situation; s creeps forward slowly, above p.halt_speed_tolerance, while v approaches it. -/
def stop_unobligated_vehicle_conflict_creepTrace : Trace := mk sCreep vEast structs signs

/-- `purpose_device_instruction_on` (violated): Stop signs govern s's approach and the west approach of h, the east approach carrying none; s has entered x and drives on while car v from the east approach is within p.yield_critical_gap of it at a centre distance below p.conflict_clearance. -/
def purpose_device_instruction_onTrace : Trace := mk sDrive vEast structs signs

/-- `purpose_device_instruction_off` (not_applicable): Same motion of s and v, but no sign governs s's approach: the devices instruct s to do nothing, and the node does not engage. -/
def purpose_device_instruction_offTrace : Trace := mk sDrive vEast structs []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_257_2_o2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, 800)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .notApplicable
  , witness "branch_7" branch_7Trace .notApplicable
  , witness "branch_8" branch_8Trace .violated
  , witness "branch_9" branch_9Trace .notApplicable
  , witness "branch_10" branch_10Trace .compliant
  , witness "stop_unobligated_vehicle_conflict_halt" stop_unobligated_vehicle_conflict_haltTrace .compliant
  , witness "stop_unobligated_vehicle_conflict_drive" stop_unobligated_vehicle_conflict_driveTrace .violated
  , witness "stop_unobligated_vehicle_conflict_creep" stop_unobligated_vehicle_conflict_creepTrace .violated
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable ]

end TrafficSpecWitness.NRS_484B_257_2_o2
