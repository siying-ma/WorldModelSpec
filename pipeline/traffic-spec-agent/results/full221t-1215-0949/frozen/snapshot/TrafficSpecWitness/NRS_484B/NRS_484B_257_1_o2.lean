/-
  Witnesses for NRS_484B_257_1_o2.

  Geometry (every figure is the witness's own and appears nowhere in the rule):
  - intersection x (10): the square [-4, 4] × [-4, 4], lying on highways h (20, east–west) and
    g (21, north–south);
  - approach carriers, each entering x: hW (30) eastbound on h, [-80, -4] × [-4, 0]; hE (31)
    westbound on h, [4, 80] × [0, 4]; gS (40) northbound on g, [0, 4] × [-80, -4]; gN (41)
    southbound on g, [-4, 0] × [4, 80]. They are lanes (the roadway world makes them roadway
    segments with the same records);
  - stop signs 100 on gS and 101 on gN (yield signs in branch_5); h's approaches carry none, so h
    is the way with priority at x;
  - s (track 1), a motor vehicle 4 m × 2 m, heading north on gS at x = 2, its centre at y = -3 at
    the first instant, so its body straddles gS and x (it has just entered x);
  - v (track 2), a motor vehicle 4 m × 2 m, eastbound along y = -2.
  Instants: three, 200 ms apart (0, 200, 400 ms).
  - Limb (a) (v within x): v at x = -4, -2, 0 at 10 m/s (straddling hW and x at the first
    instant). With s at rest at (2, -3), at 1 m/s or at 3 m/s northwards, the centres approach
    within 0.6 s to 1 m, 0.4 m or 0.77 m: below 2.5 m within 3 s in all three.
  - Limb (b) (v on hW, not in x): v at x = -12.5, -9.5, -6.5 at 15 m/s; with s at rest at (2, -3)
    the closest approach is 1 m within 1.1 s; with s moving at 2 m/s, 0.73 m within 0.8 s: below
    2.5 m within 5 s.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_257_1_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_257_1_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def xId : RegionId := 10
def hId : RegionId := 20
def gId : RegionId := 21
def hWId : RegionId := 30
def hEId : RegionId := 31
def gSId : RegionId := 40
def gNId : RegionId := 41
def gSRoadId : RegionId := 42

def box (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

def carrier (id : RegionId) (b : List Vec) (dir : Vec) (way : RegionId) (k : StructureKind) : Structure :=
  { Build.lane id b dir (enters := some xId) with ways := some [way], kind := k }

def base : List Structure :=
  [ { Build.rect xId .intersection (m (-4)) (m (-4)) (m 4) (m 4) with ways := some [hId, gId] }
  , Build.rect hId .highway (m (-80)) (m (-4)) (m 80) (m 4)
  , Build.rect gId .highway (m (-4)) (m (-80)) (m 4) (m 80) ]

/-- The four approaches, of kind `k` (lanes, or roadway segments). -/
def approaches (k : StructureKind) : List Structure :=
  [ carrier hWId (box (m (-80)) (m (-4)) (m (-4)) (m 0)) Build.east hId k
  , carrier hEId (box (m 4) (m 0) (m 80) (m 4)) Build.west hId k
  , carrier gSId (box (m 0) (m (-80)) (m 4) (m (-4))) Build.north gId k
  , carrier gNId (box (m (-4)) (m 4) (m 0) (m 80)) Build.south gId k ]

def laneWorld : List Structure := base ++ approaches .lane
/-- The approaches hW, gS and gN are roadway segments; hE stays a lane entering x. Over gS and hW
    lie lanes 43 and 44, recorded as entering no intersection: s and v occupy them, and they are no
    approach into x, so the roadway segments beneath are the approach carriers. -/
def roadwayWorld : List Structure :=
  base ++
  [ carrier hWId (box (m (-80)) (m (-4)) (m (-4)) (m 0)) Build.east hId .roadway
  , carrier hEId (box (m 4) (m 0) (m 80) (m 4)) Build.west hId .lane
  , carrier gSId (box (m 0) (m (-80)) (m 4) (m (-4))) Build.north gId .roadway
  , carrier gNId (box (m (-4)) (m 4) (m 0) (m 80)) Build.south gId .roadway
  , { Build.lane 43 (box (m 0) (m (-80)) (m 4) (m (-4))) Build.north (entersNone := true) with ways := some [gId] }
  , { Build.lane 44 (box (m (-80)) (m (-4)) (m (-4)) (m 0)) Build.east (entersNone := true) with ways := some [hId] } ]
/-- gS a lane carrying no sign, and beneath it a roadway segment recorded entering x, governed by
    the stop sign 102. -/
def mixedWorld : List Structure :=
  laneWorld ++ [carrier gSRoadId (box (m 0) (m (-80)) (m 4) (m (-4))) Build.north gId .roadway]

def stopSigns : List Device := [Build.sign 100 .stopSign [gSId], Build.sign 101 .stopSign [gNId]]
def yieldSigns : List Device := [Build.sign 100 .yieldSign [gSId], Build.sign 101 .yieldSign [gNId]]
def mixedSigns : List Device := [Build.sign 102 .stopSign [gSRoadId], Build.sign 101 .stopSign [gNId]]
def police : Device :=
  { Build.device 300 .humanDirection [xId] with humanRole := some .policeOfficer,
                                                humanIndication := some .proceed }
def stopGoSignal : Device :=
  { Build.signal 200 [gSId] [.circularRed] with uncovered := some true, inoperative := some false }

def ext : Q × Q × Q := (m 2, m 1, cm 75)

/-- s on gS heading north: centre y and speed per instant. -/
def sAt (y : Q) (speed : Q) : RoadUser := Build.user 1 [.motorVehicle] (m 2, y) Build.north speed ext

def sRest (_k : Nat) : RoadUser := sAt (cm (-300)) Q.zero
def sDrive (k : Nat) : RoadUser := sAt (cm (-300 + 60 * (Int.ofNat k))) (Units.metresPerSecond 3)
def sCreep (k : Nat) : RoadUser := sAt (cm (-300 + 20 * (Int.ofNat k))) (Units.metresPerSecond 1)
/-- Halted at the first instant, then moving off at 2 m/s. -/
def sGo (k : Nat) : RoadUser :=
  match k with
  | 0 => sAt (cm (-300)) Q.zero
  | 1 => sAt (cm (-280)) (Units.metresPerSecond 2)
  | _ => sAt (cm (-240)) (Units.metresPerSecond 2)
/-- s travelling east on hW itself, through x. -/
def sThrough (k : Nat) : RoadUser :=
  Build.user 1 [.motorVehicle] (m (-4 + Int.ofNat k), m (-2)) Build.east (Units.metresPerSecond 5) ext

/-- Limb (a): v entered x from hW and is within x. -/
def vIn (k : Nat) : RoadUser :=
  Build.user 2 [.motorVehicle] (m (-4 + 2 * Int.ofNat k), m (-2)) Build.east (Units.metresPerSecond 10) ext
/-- Limb (b): v on hW approaching x, not yet in it. -/
def vNear (k : Nat) : RoadUser :=
  Build.user 2 [.motorVehicle] (cm (-1250 + 300 * Int.ofNat k), m (-2)) Build.east (Units.metresPerSecond 15) ext

def mk (sOf : Nat → RoadUser) (others : Nat → List RoadUser) (world : List Structure)
    (devices : List Device) : Trace :=
  Build.trace 3 0 (Units.milliseconds 200) fun k t =>
    Build.scene t (some 1) (sOf k :: others k) world devices

def noOne (_k : Nat) : List RoadUser := []
def withVIn (k : Nat) : List RoadUser := [vIn k]
def withVNear (k : Nat) : List RoadUser := [vNear k]

/-- `forbid` (violated): Highway h crosses x with no device on its approaches; s halts at the stop line of its stop-controlled lane, then enters and moves across x while a car v on h's lane entering x approaches so that their closest approach falls within p.yield_critical_gap at a centre distance below p.conflict_clearance. -/
def forbidTrace : Trace := mk sGo withVNear laneWorld stopSigns

/-- `permit` (compliant): Same intersection, no other road user in the scene; s halts and crosses x. -/
def permitTrace : Trace := mk sGo noOne laneWorld stopSigns

/-- `idle` (not_applicable): s travels on h itself, its lane governed by no sign, and crosses x. -/
def idleTrace : Trace := mk sThrough noOne laneWorld stopSigns

/-- `blind` (unknown): As forbid, but s's occupancy of x and of its approach lane is unobserved. -/
def blindTrace : Trace := mk sGo withVNear laneWorld stopSigns

/-- `branch_1` (violated): Car v entered x from h and is within x; s enters x and moves while v and s approach within p.conflict_horizon to a centre distance below p.conflict_clearance. -/
def branch_1Trace : Trace := mk sDrive withVIn laneWorld stopSigns

/-- `branch_2` (compliant): As forbid, but s, having just entered x, stays at rest until v has passed. -/
def branch_2Trace : Trace := mk sRest withVNear laneWorld stopSigns

/-- `stop_through_vehicle_conflict_halt` (compliant): s has entered x from its stop-controlled lane; car v, which entered x from h, is within x and approaches s within p.conflict_horizon to a centre distance below p.conflict_clearance; s stays at rest until v has passed. -/
def stop_through_vehicle_conflict_haltTrace : Trace := mk sRest withVIn laneWorld stopSigns

/-- `stop_through_vehicle_conflict_drive` (violated): Same situation; s drives on across x at ordinary speed while v approaches it. -/
def stop_through_vehicle_conflict_driveTrace : Trace := mk sDrive withVIn laneWorld stopSigns

/-- `stop_through_vehicle_conflict_creep` (violated): Same situation; s creeps forward slowly, above p.halt_speed_tolerance, while v approaches it. -/
def stop_through_vehicle_conflict_creepTrace : Trace := mk sCreep withVIn laneWorld stopSigns

/-- `purpose_device_instruction_on` (violated): A stop sign governs s's lane entering x, the cross highway h carrying none; s has entered x and drives on while car v, which entered x from h, approaches it within p.conflict_horizon to a centre distance below p.conflict_clearance. -/
def purpose_device_instruction_onTrace : Trace := mk sDrive withVIn laneWorld stopSigns

/-- `purpose_device_instruction_off` (not_applicable): Same motion of s and v, but no sign governs s's lane: the devices instruct s to do nothing, and the node does not engage. -/
def purpose_device_instruction_offTrace : Trace := mk sDrive withVIn laneWorld []

/-- `branch_3` (not_applicable): as the drive witness, but a police officer directs traffic in x. -/
def branch_3Trace : Trace := mk sDrive withVIn laneWorld (stopSigns ++ [police])

/-- `branch_4` (not_applicable): as the drive witness, but a signal head in stop-and-go operation
    governs s's lane into x. -/
def branch_4Trace : Trace := mk sDrive withVIn laneWorld (stopSigns ++ [stopGoSignal])

/-- `branch_5` (violated): as the drive witness, with yield signs in place of the stop signs. -/
def branch_5Trace : Trace := mk sDrive withVIn laneWorld yieldSigns

/-- `branch_6` (violated): as the drive witness, s and v approaching on roadway segments (the lanes
    they occupy enter no intersection), a lane of h entering x being occupied by no one. -/
def branch_6Trace : Trace := mk sDrive withVIn roadwayWorld stopSigns

/-- `branch_7` (violated): as forbid, in the roadway world of branch_6 (v approaching on h's roadway
    segment, not yet in x). -/
def branch_7Trace : Trace := mk sGo withVNear roadwayWorld stopSigns

/-- `branch_8` (not_applicable): as the drive witness, but s's lane gS carries no sign; only the
    roadway segment beneath it is recorded governed: the lane is the approach, and it is ungoverned. -/
def branch_8Trace : Trace := mk sDrive withVIn mixedWorld mixedSigns

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_257_1_o2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, 400)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .compliant
  , witness "stop_through_vehicle_conflict_halt" stop_through_vehicle_conflict_haltTrace .compliant
  , witness "stop_through_vehicle_conflict_drive" stop_through_vehicle_conflict_driveTrace .violated
  , witness "stop_through_vehicle_conflict_creep" stop_through_vehicle_conflict_creepTrace .violated
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .violated
  , witness "branch_8" branch_8Trace .notApplicable ]

end TrafficSpecWitness.NRS_484B_257_1_o2
