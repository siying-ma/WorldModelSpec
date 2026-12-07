/-
  Witnesses for NRS_484B_307_4a_o2.

  Geometry (metres, +x east, +y north; every figure here is the witness's own):
  - intersection x (region 10): the square (0,0)–(20,20);
  - lane c (11): the northbound approach x ∈ [10,14], y ∈ [-40,0], entering x; head g (device 1)
    governs it;
  - lane c2 (12): the southbound approach x ∈ [0,10], y ∈ [23,60], entering x;
  - crosswalk k (13): (0,20)–(20,23), marking the entrance of c2 (entrance observed); the
    pedestrian head (device 2) directs crossing on it;
  - lane co (14): the eastbound approach x ∈ [-40,0], y ∈ [10,14], entering x; head g2 (device 3)
    governs it, showing circular_red where present;
  - crosswalk kS (15): (0,-3)–(20,0), over the end of c, marking the entrance of c; the pedestrian
    head directs crossing on it too.
  - s (track 1): a motor vehicle, half-extent 2.4 × 0.9 m, heading north along x = 12; at the first
    instant at y = 1 it overlaps both c and x, later only x.
  - p (track 2): a pedestrian walking west at 1.5 m/s along y = 20.6 inside k.
  - o (track 3): a motor vehicle heading east at 4 m/s along y = 12.
  Instants are 1 s apart from t = 0.

  forbid: s keeps 5 m/s (no deceleration); p from x = 18.5; their closest approach is about 0.6 m,
  within about 3 s from the second instant on (none at the first, about 3.9 s ahead).
  blind: s still wholly on c (y = -9, -4) at 5 m/s, p walking west in kS just ahead of it (closest
  approach about 0.24 m within about 1.5 s): governance masked, the applicability and the duty are
  unknown only through dev.governs. (With s overlapping x, the selection with c := x itself reads
  st_lane_enters of an intersection, which Core leaves unknown, and would add that reason.)
  branch_1: s decelerates at 2 m/s² from 8 m/s and stands at y = 18.6 while p passes about 2 m
  ahead; conflicts arise both while s slows and while it stands.
  branch_2: o within x from x = 4, closest approach to s about 0.6 m within about 2 s.
  branch_4: as branch_2, but o is entering x from co under g2's circular_red (unlawful).
  branch_5: as forbid, but g shows green_arrow(left) together with circular_red: no arrow alone.

  Members of the `lawful` scope (purpose device_instruction), small rules of this witness:
  - W_ped_crossing_signal: a pedestrian in a crosswalk does not cross while a pedestrian head
    directing that crosswalk shows dont_walk_steady;
  - W_vehicle_red_entry: a motor vehicle that has entered an intersection from a carrier whose
    head shows circular_red is out of compliance (obligation ff).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_4a_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_4a_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

-- ------------------------------------------------------------------------------------------
-- The map and the devices
-- ------------------------------------------------------------------------------------------
def xInt : Structure := Build.rect 10 .intersection (m 0) (m 0) (m 20) (m 20)
def laneC : Structure :=
  Build.lane 11 [(m 10, m (-40)), (m 14, m (-40)), (m 14, m 0), (m 10, m 0)] Build.north (enters := some 10)
def laneC2 : Structure :=
  Build.lane 12 [(m 0, m 23), (m 10, m 23), (m 10, m 60), (m 0, m 60)] Build.south (enters := some 10)
def crosswalkK : Structure :=
  { Build.rect 13 .crosswalk (m 0) (m 20) (m 20) (m 23) with entranceOf := [12], entranceObserved := true }
def laneCo : Structure :=
  Build.lane 14 [(m (-40), m 10), (m 0, m 10), (m 0, m 14), (m (-40), m 14)] Build.east (enters := some 10)

def crosswalkS : Structure :=
  { Build.rect 15 .crosswalk (m 0) (m (-3)) (m 20) (m 0) with entranceOf := [11], entranceObserved := true }

def mapS : List Structure := [xInt, laneC, laneC2, crosswalkK, laneCo, crosswalkS]

def headG (shows : List SignalIndication) : Device := Build.signal 1 [11] shows
def pedHead (st : PedSignalState) : Device :=
  { Build.device 2 .pedestrianSignal [] with governsCrossing := some [13, 15], pedState := some st }
def headG2 : Device := Build.signal 3 [14] [.circularRed]

def arrowLeft : List SignalIndication := [.greenArrow .left]

-- ------------------------------------------------------------------------------------------
-- Road users
-- ------------------------------------------------------------------------------------------
/-- s at (12, y) heading north at speed v with longitudinal acceleration a. -/
def subj (y v a : Q) : RoadUser :=
  Build.withKin (Build.user 1 [.motorVehicle] (m 12, y) Build.north v (cm 240, cm 90, cm 75))
    (fun k => { k with accelLongitudinal := some a })

/-- p at instant k: walking west at 1.5 m/s along y = 20.6 from x = 18.5. -/
def ped (k : Nat) : RoadUser :=
  Build.user 2 [.pedestrian] (cm (1850 - 150 * (k : Int)), cm 2060) Build.west (cm 150) (cm 30, cm 30, cm 90)

/-- o at x-position xo (cm) on y = 12 heading east at 4 m/s. -/
def other (xo : Int) : RoadUser :=
  Build.withKin (Build.user 3 [.motorVehicle] (cm xo, m 12) Build.east (Units.metresPerSecond 4) (cm 240, cm 90, cm 75))
    (fun k => { k with accelLongitudinal := some Q.zero })

-- ------------------------------------------------------------------------------------------
-- The set members of `lawful (purpose deviceInstruction)`
-- ------------------------------------------------------------------------------------------
def pedMember : Rule :=
  { id := "W_ped_crossing_signal"
    laws := []
    binders := [{ name := "q", cls := .atom "ru_pedestrian" [.var "q"] [] }]
    applicability := .existsRegion (.lit "crosswalk") "w" (.atom "rel_occupies" [.var "q", .var "w"] [])
    obligation :=
      .forallRegion (.lit "crosswalk") "w"
        (.implies (.atom "rel_occupies" [.var "q", .var "w"] [])
          (.forallDevice (.lit "pedestrian_signal") "d"
            (.implies (.atom "dev_governs_crossing" [.var "d", .var "w"] [])
              (.not (.atom "dev_pedestrian_signal_state" [.var "d", .lit "dont_walk_steady"] [])))))
    purposes := [.deviceInstruction] }

def vehMember : Rule :=
  { id := "W_vehicle_red_entry"
    laws := []
    binders := [{ name := "v", cls := .atom "ru_motor_vehicle" [.var "v"] [] }]
    applicability :=
      .existsRegion (.lit "intersection") "i"
        (.existsRegion (.lit "travel_region") "l"
          (.existsDevice (.lit "traffic_signal") "h"
            (.and (.atom "st_lane_enters" [.var "l", .var "i"] [])
              (.and (.atom "dev_governs" [.var "h", .var "l"] [])
                (.and (.atom "dev_traffic_signal_shows" [.var "h", .lit "circular_red"] [])
                  (.since (.atom "rel_occupies" [.var "v", .var "i"] [])
                          (.atom "rel_occupies" [.var "v", .var "l"] [])))))))
    obligation := .ff
    purposes := [.deviceInstruction] }

def members : List Rule := [pedMember, vehMember]

-- ------------------------------------------------------------------------------------------
-- Traces
-- ------------------------------------------------------------------------------------------
/-- The forbid scenes, with the given devices: s keeps 5 m/s from y = 1, p walks in k. -/
def forbidWith (devs : List Device) : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subj (cm (100 + 500 * (k : Int))) (Units.metresPerSecond 5) Q.zero, ped k ]
      mapS devs

/-- `forbid` (violated): head g governing left-turn lane c of intersection x shows green_arrow(left) alone; s (vehicle) turns left within x having entered it from c, keeping its speed; pedestrian p walks in crosswalk k that marks the entrance of another approach of x, under a pedestrian head showing walk; s's closest approach to p falls within p.pedestrian_crossing_conflict_horizon to below p.pedestrian_crossing_conflict_clearance. -/
def forbidTrace : Trace := forbidWith [headG arrowLeft, pedHead .walk]

/-- `permit` (compliant): head g governing left-turn lane c of x shows green_arrow(left) alone; s enters x from c and turns left; no other road user is in the scene. -/
def permitTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subj (cm (100 + 500 * (k : Int))) (Units.metresPerSecond 5) Q.zero ]
      mapS [headG arrowLeft, pedHead .walk]

/-- `idle` (not_applicable): head g governing c shows circular_red with no arrow; s halts on c. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ subj (m (-4)) Q.zero Q.zero ]
      mapS [headG [.circularRed], pedHead .walk]

/-- `blind` (unknown): as in forbid, but which travel regions head g governs is not observed. -/
def blindTrace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subj (m (-9 + 5 * (k : Int))) (Units.metresPerSecond 5) Q.zero
      , Build.user 2 [.pedestrian] (cm (1450 - 150 * (k : Int)), cm (-150)) Build.west (cm 150) (cm 30, cm 30, cm 90) ]
      mapS [headG arrowLeft, pedHead .walk]

def b1Y : List Int := [100, 800, 1300, 1660, 1860, 1860, 1860]
def b1V : List Int := [8, 6, 4, 2, 0, 0, 0]
def b1A : List Int := [-2, -2, -2, -2, 0, 0, 0]

/-- `branch_1` (compliant): as in forbid, but s halts within x, its speed below p.halt_speed_tolerance, until p has crossed. -/
def branch_1Trace : Trace :=
  Build.trace 7 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subj (cm (b1Y.getD k 0)) (Units.metresPerSecond (b1V.getD k 0)) (Units.metresPerSecondSq (b1A.getD k 0)), ped k ]
      mapS [headG arrowLeft, pedHead .walk]

/-- `branch_2` (violated): head g shows green_arrow(left) alone; s turns left within x keeping its speed; vehicle o, still clearing x lawfully after entering on its own green, is within x and s's closest approach to it falls within p.conflict_horizon to below p.conflict_clearance. -/
def branch_2Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subj (cm (100 + 500 * (k : Int))) (Units.metresPerSecond 5) Q.zero, other (400 + 400 * (k : Int)) ]
      mapS [headG arrowLeft, pedHead .walk, headG2]

/-- `branch_3` (compliant): as in forbid, but p entered k while its pedestrian head showed dont_walk_steady and remains in k, violating a device-instruction rule engaged for it: p is not lawfully within the crosswalk. -/
def branch_3Trace : Trace := forbidWith [headG arrowLeft, pedHead .dontWalkSteady]

/-- `branch_4` (compliant): as branch_2, but o is entering x from its approach co while co's head
    g2 shows circular_red: o does not use the intersection lawfully. -/
def branch_4Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subj (cm (100 + 500 * (k : Int))) (Units.metresPerSecond 5) Q.zero, other (100 + 400 * (k : Int)) ]
      mapS [headG arrowLeft, pedHead .walk, headG2]

/-- `branch_5` (not_applicable): as forbid, but head g shows green_arrow(left) together with
    circular_red: the green turn arrow is not displayed alone. -/
def branch_5Trace : Trace := forbidWith [headG [.greenArrow .left, .circularRed], pedHead .walk]

/-- `purpose_device_instruction_on` (violated): as in forbid: head g showing green_arrow(left) alone governs s's approach lane and s moves into conflict with lawful pedestrian p in the adjacent crosswalk. -/
def purpose_device_instruction_onTrace : Trace := forbidTrace

/-- `purpose_device_instruction_off` (not_applicable): the same scenes as purpose_device_instruction_on with no traffic signal head in the scene. -/
def purpose_device_instruction_offTrace : Trace := forbidWith []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_307_4a_o2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := members }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.governs"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable ]

end TrafficSpecWitness.NRS_484B_307_4a_o2
