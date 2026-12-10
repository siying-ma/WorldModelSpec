/-
  Witnesses for LVMC_11_52_130_A8.

  Geometry (the witness's own figures): an eastbound lane L (region 1) along y ∈ [0, 4], x from
  -100 m to 100 m; a railroad track (region 2) crossing it north–south at x ∈ [20, 23]; the level
  crossing (region 3) where the track meets the lane, x ∈ [20, 23], y ∈ [0, 4]. The subject s
  (track 1) is a motor vehicle 4 m long and 2 m wide, its centre on y = 2. At x = 10 its front is
  at x = 12: 8 m from the track and from the crossing, inside fifty feet (15.24 m) and inside the
  crossing queue reach (30 m). At x = -12 its body is 30 m from the track. Marks used by branch
  scenes: a stop line (region 5) at x ∈ [14, 15] and a crosswalk (region 4) at x ∈ [14, 17], each
  2 m ahead of s's front; an intersection (region 6) from x = 14 on; a roadway (region 7).
  Instants: three scenes, one second apart (one scene where the other road user moves).
  A small set-member rule (a flagger's stop direction requires a halt) stands for the library that
  `requiredBy` reads, so that s5 decides in every witness.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_130_A8
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_130_A8

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The subject: a motor vehicle heading east at `x`, centre on y = 2. -/
def subj (x : Q) (v : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (x, m 2) Build.east v (m 2, m 1, m 1)

/-- Lane L, eastbound, from x = -100 to `x1`. -/
def laneL (x1 : Int := 100) (enters : Option RegionId := none) : Structure :=
  Build.lane 1 [(m (-100), m 0), (m x1, m 0), (m x1, m 4), (m (-100), m 4)] Build.east
    (enters := enters) (entersNone := enters.isNone)

def track (k : RailwayKind) (id : RegionId) (x0 : Int) : Structure :=
  { Build.rect id .railwayTrack (m x0) (m (-50)) (m (x0 + 3)) (m 50) with railwayKind := some k }

def railTrack : Structure := track .railroad 2 20

def crossing : Structure :=
  { Build.rect 3 .railwayCrossing (m 20) (m 0) (m 23) (m 4) with crossingKind := some .railroad }

def stopLine (carrier : RegionId) : Structure :=
  { Build.rect 5 .stopLine (m 14) (m 0) (m 15) (m 4) with
      entranceOf := [carrier], entranceObserved := true, markedBy := some .pavement }

def crosswalk (carrier : RegionId) : Structure :=
  { Build.rect 4 .crosswalk (m 14) (m 0) (m 17) (m 4) with
      entranceOf := [carrier], entranceObserved := true, marked := some true }

def railDevice (l : RailLights) (g : GateState) : Device :=
  { Build.device 1 .railwaySignalOrGate [1] with railLights := some l, gate := some g }

def human (role : HumanRole) : Device :=
  { Build.device 1 .humanDirection [1] with humanRole := some role, humanIndication := some .stop }

/-- Three static scenes. -/
def still (users : List RoadUser) (structs : List Structure) (devs : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => Build.scene t (some 1) users structs devs

/-- `forbid` (violated): s is at rest at the curb with its body 8 m from a railroad track's outline; the crossing devices are dark and up; no other road user or officer is in the scene. -/
def forbidTrace : Trace :=
  still [subj (m 10) Q.zero] [laneL, railTrack, crossing] [railDevice .dark .up]

/-- `permit` (compliant): s is at rest in a lane 8 m short of a railroad crossing whose railway signal, governing that lane, shows lights flashing and gate down; s's footprint does not overlap the crossing and its body lies within p.crossing_queue_reach of it. -/
def permitTrace : Trace :=
  still [subj (m 10) Q.zero] [laneL, railTrack, crossing] [railDevice .flashing .down]

/-- `idle` (not_applicable): s is at rest with its body 30 m from the nearest railroad track. -/
def idleTrace : Trace :=
  still [subj (m (-12)) Q.zero] [laneL, railTrack, crossing] []

/-- `blind` (unknown): s is at rest near a railroad track whose outline is not recorded; no device, other road user or officer. -/
def blindTrace : Trace :=
  still [subj (m 10) Q.zero] [laneL, railTrack] []

/-- `purpose_standing_or_parking_halt` (violated): The situation of forbid: s at rest at the place the paragraph lists, no exception holding. -/
def purpose_standing_or_parking_haltTrace : Trace := forbidTrace

/-- `purpose_standing_or_parking_move` (compliant): The same scene as purpose_standing_or_parking_halt, every other road user and device unchanged, but s moves through the place at a speed above p.halt_speed_tolerance. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [subj (m (6 + 2 * (k : Int))) (Units.metresPerSecond 2)]
      [laneL, railTrack, crossing]
      [railDevice .dark .up]

/-- `branch_1` (not_applicable): s is at rest with its body 8 m from a streetcar track (kind streetcar) and 30 m from any railroad track. -/
def branch_1Trace : Trace :=
  still [subj (m 10) Q.zero] [laneL, track .streetcar 8 20, track .railroad 2 42] []

/-- `branch_2` (compliant): s at rest, held by a motor vehicle standing 1 m ahead in its path (s4, the queue limb). -/
def branch_2Trace : Trace :=
  still [subj (m 10) Q.zero, Build.user 2 [.motorVehicle] (m 15, m 2) Build.east Q.zero (m 2, m 1, m 1)]
    [laneL, railTrack, crossing] []

/-- `branch_3` (compliant): s at rest; a motor vehicle 5 m ahead in its path comes at it at 5 m/s, closing to below the conflict clearance within the horizon (s4, the conflict limb). -/
def branch_3Trace : Trace :=
  Build.trace 1 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [subj (m 10) Q.zero, Build.user 2 [.motorVehicle] (m 19, m 2) Build.west (Units.metresPerSecond 5) (m 2, m 1, m 1)]
      [laneL, railTrack, crossing] []

/-- `branch_4` (compliant): s at rest in the lane a flagger directs to stop: a rule of the set requires the halt (s5); a flagger is no police officer. -/
def branch_4Trace : Trace :=
  still [subj (m 10) Q.zero] [laneL, railTrack, crossing] [human .flagger]

/-- `branch_5` (compliant): s at rest in the lane a police officer directs to stop (s6). -/
def branch_5Trace : Trace :=
  still [subj (m 10) Q.zero] [laneL, railTrack, crossing] [human .policeOfficer]

/-- `branch_6` (compliant): a stop sign governs the lane; s halts 2 m short of the stop line marking the lane's entrance (s7 a). -/
def branch_6Trace : Trace :=
  still [subj (m 10) Q.zero] [laneL, railTrack, crossing, stopLine 1] [Build.sign 1 .stopSign [1]]

/-- `branch_7` (compliant): a signal head showing circular red governs the lane; s halts 2 m short of the crosswalk marking the lane's entrance (s7 a). -/
def branch_7Trace : Trace :=
  still [subj (m 10) Q.zero] [laneL, railTrack, crossing, crosswalk 1] [Build.signal 1 [1] [.circularRed]]

/-- `branch_8` (compliant): a stop sign governs the lane; no stop line or crosswalk; s halts 2 m short of the intersection the lane enters (s7 a). -/
def branch_8Trace : Trace :=
  still [subj (m 10) Q.zero]
    [laneL 14 (some 6), railTrack, Build.rect 6 .intersection (m 14) (m (-10)) (m 30) (m 14)]
    [Build.sign 1 .stopSign [1]]

/-- `branch_9` (compliant): s overlaps no lane but a roadway governed by a stop sign; it halts 2 m short of the stop line marking the roadway's entrance (s7 a, a carrier other than a lane). -/
def branch_9Trace : Trace :=
  still [subj (m 10) Q.zero]
    [Build.rect 7 .roadway (m (-100)) (m 0) (m 100) (m 8), railTrack, stopLine 7]
    [Build.sign 1 .stopSign [7]]

/-- `branch_10` (violated): s at rest inside an intersection governed by a red signal head, 8 m from the track; the intersection is no carrier of s7. -/
def branch_10Trace : Trace :=
  still [subj (m 10) Q.zero]
    [Build.rect 6 .intersection (m 0) (m (-10)) (m 18) (m 14), railTrack]
    [Build.signal 1 [6] [.circularRed]]

/-- `branch_11` (compliant): the railway signal's lights flash, its gate is up (s7 b). -/
def branch_11Trace : Trace :=
  still [subj (m 10) Q.zero] [laneL, railTrack, crossing] [railDevice .flashing .up]

/-- `branch_12` (compliant): the railway signal's lights are dark, its gate is lowering (s7 b). -/
def branch_12Trace : Trace :=
  still [subj (m 10) Q.zero] [laneL, railTrack, crossing] [railDevice .dark .lowering]

/-- `branch_13` (violated): s at rest on the crossing itself while the lights flash and the gate is down: no crossing it stands short of. -/
def branch_13Trace : Trace :=
  still [subj (m 21) Q.zero] [laneL, railTrack, crossing] [railDevice .flashing .down]

/-- `branch_14` (compliant): as branch_8, but the scene holds a stop line and a crosswalk recorded as marking the entrance of the neighbouring lane (region 9), not of L: the halt short of the intersection L enters still counts (s7 a). -/
def branch_14Trace : Trace :=
  let other : List Vec := [(m (-100), m 4), (m 14, m 4), (m 14, m 8), (m (-100), m 8)]
  still [subj (m 10) Q.zero]
    [ laneL 14 (some 6), Build.lane 9 other Build.east (enters := some 6), railTrack
    , Build.rect 6 .intersection (m 14) (m (-10)) (m 30) (m 14)
    , { Build.rect 5 .stopLine (m 13) (m 4) (m 14) (m 8) with
          entranceOf := [9], entranceObserved := true, markedBy := some .pavement }
    , { Build.rect 4 .crosswalk (m 11) (m 4) (m 13) (m 8) with
          entranceOf := [9], entranceObserved := true, marked := some true } ]
    [Build.sign 1 .stopSign [1]]

/-- `branch_15` (violated): s at rest in lane L, which lies on a roadway (region 7); the stop sign and the stop line belong to the roadway, not to the lane s overlaps, so the roadway is no carrier of s7. -/
def branch_15Trace : Trace :=
  still [subj (m 10) Q.zero]
    [laneL, Build.rect 7 .roadway (m (-100)) (m 0) (m 100) (m 8), railTrack, stopLine 7]
    [Build.sign 1 .stopSign [7]]

/-- The set member `requiredBy` reads: a flagger's direction to stop, governing a travel region the
    vehicle overlaps, requires it to halt. -/
def flaggerStop : Rule :=
  let s : Arg := .var "s"
  let atRest : Formula := .derived "drv_motion_at_rest" [s] [.param "p.halt_speed_tolerance"]
  { id := "W_LVMC_11_52_130_A8_flagger_stop"
    laws := []
    binders := [ { name := "s", cls := .atom "ru_aggregate" [s, .lit "DEF-NRS-484A-320::vehicle"] [] } ]
    applicability :=
      .existsDevice (.lit "human_direction") "h"
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "dev_human_direction_role" [.var "h", .lit "flagger"] [])
            (.and (.atom "dev_human_direction_indication" [.var "h", .lit "stop"] [])
              (.and (.atom "dev_governs" [.var "h", .var "r"] [])
                (.atom "rel_occupies" [s, .var "r"] [])))))
    obligation := atRest
    cases := [ { name := "flagger_stop", kind := .requires .halt, shown := atRest } ] }

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_52_130_A8"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [flaggerStop] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.region_geometry"]
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .violated
  , witness "branch_11" branch_11Trace .compliant
  , witness "branch_12" branch_12Trace .compliant
  , witness "branch_13" branch_13Trace .violated
  , witness "branch_14" branch_14Trace .compliant
  , witness "branch_15" branch_15Trace .violated ]

end TrafficSpecWitness.LVMC_11_52_130_A8
