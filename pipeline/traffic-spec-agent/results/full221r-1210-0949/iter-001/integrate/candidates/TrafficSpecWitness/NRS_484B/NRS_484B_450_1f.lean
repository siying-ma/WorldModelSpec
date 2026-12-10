/-
  Witnesses for NRS_484B_450_1f.

  Geometry (the witness's own figures; none appears in the rule). x east, y north, metres; every
  trace is three observations one second apart. Cars are 4.5 m long and 1.8 m wide (half-extents
  2.25, 0.9, 0.75), heading east.

  Curb scenes (forbid, permit, idle, blind, purpose_*, branch_2, branch_3): a marked crosswalk
  (region 30) spans x ∈ [0, 4], y ∈ [0, 8]; no lane, no device. s (track 1) at y = 2.
    forbid / purpose halt: s at rest, centre x = −6.25, body x ∈ [−8.5, −4]: 4 m from the crosswalk
      (20 ft = 6.096 m).
    idle: s at rest, body x ∈ [−19.5, −15]: 15 m from it.
    permit / purpose move: s at 10 m/s, centre x = −16.25, −6.25, 3.75.
    branch_2: o (track 2) at rest directly ahead of s, gap 2 m (queue gap 4 m).
    branch_3: o at 5 m/s behind s, offset 2 m to the left: closest approach 2 m (< 2.5 m) within
      2.6, 1.6, 0.6 s (horizon 3 s); o is never in s's path ahead.

  Approach scenes (branch_1, branch_4 … branch_9): lane 10 x ∈ [−60, 0], y ∈ [0, 4], eastbound,
  entering intersection 20 (x ∈ [0, 20], y ∈ [−10, 14]).
    A: crosswalk 30 at x ∈ [−4, 0] marks lane 10's entrance; stop line 40 at x ∈ [−5.8, −5.5] too.
    B: no mark at the entrance; a mid-block crosswalk 31 at x ∈ [−12, −8.5] marks no entrance.
    branch_1: A, s at rest with body x ∈ [−10.5, −6] (0.2 m from the stop line, 2 m from the
      crosswalk), signal 100 governing lane 10 shows circular_red.
    branch_4: A without the stop line, a flagger's stop governs lane 10 (a member rule requires the
      halt): s as in branch_1.
    branch_5: as branch_4 with a police officer's stop.
    branch_6: A without the stop line, stop sign governs lane 10, s as in branch_1 (2 m from the
      crosswalk marking the entrance).
    branch_7: B, flashing_red; s body x ∈ [−6.5, −2]: 2 m from the intersection, 2 m from 31.
    branch_8: A, circular_red; s body x ∈ [−5, −0.5] overlaps the crosswalk 30.
    branch_9: B, flashing_red; s body x ∈ [−3.5, 1] overlaps the intersection.
    branch_10: A with the stop line (41) set back to x ∈ [−10, −9.7], circular_red; s body
      x ∈ [−14, −9.5]: 0.2 m from that line, 5.5 m from the crosswalk, 9.5 m from the intersection.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_450_1f
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_450_1f

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def halfCar : Q × Q × Q := (cm 225, cm 90, cm 75)

/-- A car heading east with its centre at (x, y). -/
def car (track : TrackId) (x y : Q) (speed : Q) : RoadUser :=
  Build.user track [.motorVehicle] (x, y) Build.east speed halfCar

/-- The curb scenes' marked crosswalk. -/
def curbCrosswalk : Structure :=
  { Build.rect 30 .crosswalk (m 0) (m 0) (m 4) (m 8) with marked := some true }

def lane10 : Structure :=
  Build.lane 10 [(m (-60), m 0), (m 0, m 0), (m 0, m 4), (m (-60), m 4)] Build.east (enters := some 20)

def junction : Structure := Build.rect 20 .intersection (m 0) (m (-10)) (m 20) (m 14)

def entranceCrosswalk : Structure :=
  { Build.rect 30 .crosswalk (m (-4)) (m 0) (m 0) (m 4) with
      marked := some true, entranceOf := [10], entranceObserved := true }

def stopLine : Structure :=
  { Build.rect 40 .stopLine (cm (-580)) (m 0) (cm (-550)) (m 4) with
      entranceOf := [10], entranceObserved := true }

def midBlockCrosswalk : Structure :=
  { Build.rect 31 .crosswalk (m (-12)) (m 0) (cm (-850)) (m 4) with
      marked := some true, entranceOf := [], entranceObserved := true }

def approachA : List Structure := [lane10, junction, entranceCrosswalk, stopLine]
def approachANoLine : List Structure := [lane10, junction, entranceCrosswalk]
def approachB : List Structure := [lane10, junction, midBlockCrosswalk]

def humanStop (role : HumanRole) : Device :=
  { Build.device 100 .humanDirection [10] with
      humanRole := some role, humanIndication := some .stop }

/-- A member rule of the library for `requiredBy`: a flagger's stop direction governing a travel
    region the road user occupies requires it to halt. -/
def flaggerStop : Rule :=
  let halted : Formula := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"]
  { id := "W_flagger_stop"
    laws := []
    binders := [{ name := "s", cls := .tt }]
    applicability :=
      .existsDevice (.lit "human_direction") "h"
        (.and (.atom "dev_human_direction_role" [.var "h", .lit "flagger"] [])
          (.and (.atom "dev_human_direction_indication" [.var "h", .lit "stop"] [])
            (.existsRegion (.lit "travel_region") "r"
              (.and (.atom "dev_governs" [.var "h", .var "r"] [])
                (.atom "rel_occupies" [.var "s", .var "r"] [])))))
    obligation := halted
    cases := [{ name := "halt_for_flagger", kind := .requires .halt, shown := halted }] }

/-- A scene at a fixed geometry. -/
def still (users : List RoadUser) (structures : List Structure) (devices : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) users structures devices

/-- `forbid` (violated): s is at rest along the curb with its body 4 m from a marked crosswalk; no other road user, police officer or device is in the scene and no rule requires it to halt, so the duty binds s alone. -/
def forbidTrace : Trace :=
  still [car 1 (cm (-625)) (m 2) Q.zero] [curbCrosswalk] []

/-- s at 10 m/s along the curb, passing the crosswalk. -/
def movingTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [car 1 (Q.add (cm (-1625)) (m (10 * (k : Int)))) (m 2) (m 10)]
      [curbCrosswalk]
      []

/-- `permit` (compliant): s drives past the crosswalk without halting. -/
def permitTrace : Trace := movingTrace

/-- `idle` (not_applicable): s is at rest along the curb with its body 15 m from the nearest crosswalk. -/
def idleTrace : Trace :=
  still [car 1 (cm (-1725)) (m 2) Q.zero] [curbCrosswalk] []

/-- `blind` (unknown): As forbid, but the crosswalk's outline is unobserved, so the distance to it is unknown. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): s is at rest at the stop line marking its lane's entrance, 2 m short of the crosswalk, while the signal head governing its lane displays circular_red. -/
def branch_1Trace : Trace :=
  still [car 1 (cm (-825)) (m 2) Q.zero] approachA [Build.signal 100 [10] [.circularRed]]

/-- `purpose_standing_or_parking_halt` (violated): s comes to rest along the curb, its body 4 m from a marked crosswalk; no other road user, police officer or device is in the scene. -/
def purpose_standing_or_parking_haltTrace : Trace := forbidTrace

/-- `purpose_standing_or_parking_move` (compliant): The same situation, but s keeps moving past the crosswalk without halting. -/
def purpose_standing_or_parking_moveTrace : Trace := movingTrace

/-- `branch_2` (compliant): s at rest 4 m from the crosswalk, a car at rest 2 m directly ahead of
    it (s5, the path-ahead limb). -/
def branch_2Trace : Trace :=
  still [car 1 (cm (-625)) (m 2) Q.zero, car 2 (cm 25) (m 2) Q.zero] [curbCrosswalk] []

/-- `branch_3` (compliant): s at rest 4 m from the crosswalk, a car closing on it from behind,
    offset 2 m to the left, closest approach 2 m within the horizon (s5, the approach limb). -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 1 (cm (-625)) (m 2) Q.zero
      , car 2 (Q.add (cm (-1925)) (m (5 * (k : Int)))) (m 4) (m 5) ]
      [curbCrosswalk]
      []

/-- `branch_4` (compliant): s at rest 2 m short of the crosswalk, a flagger's stop governing its
    lane, which a rule of the library requires it to obey (s6). -/
def branch_4Trace : Trace :=
  still [car 1 (cm (-825)) (m 2) Q.zero] approachANoLine [humanStop .flagger]

/-- `branch_5` (compliant): as branch_4, a police officer's stop direction (s7). -/
def branch_5Trace : Trace :=
  still [car 1 (cm (-825)) (m 2) Q.zero] approachANoLine [humanStop .policeOfficer]

/-- `branch_6` (compliant): s at rest 2 m short of the crosswalk marking its lane's entrance, a stop
    sign governing its lane, no stop line (s8, stop sign at the crosswalk). -/
def branch_6Trace : Trace :=
  still [car 1 (cm (-825)) (m 2) Q.zero] approachANoLine [Build.sign 100 .stopSign [10]]

/-- `branch_7` (compliant): no mark at the entrance; s at rest 2 m short of the intersection under a
    flashing_red head, 2 m past a mid-block crosswalk (s8, at the intersection). -/
def branch_7Trace : Trace :=
  still [car 1 (cm (-425)) (m 2) Q.zero] approachB [Build.signal 100 [10] [.flashingRed]]

/-- `branch_8` (violated): s at rest on the crosswalk marking its lane's entrance under circular_red. -/
def branch_8Trace : Trace :=
  still [car 1 (cm (-275)) (m 2) Q.zero] approachA [Build.signal 100 [10] [.circularRed]]

/-- `branch_9` (violated): no mark at the entrance; s at rest with its front in the intersection
    under flashing_red, 5 m past a mid-block crosswalk. -/
def branch_9Trace : Trace :=
  still [car 1 (cm (-125)) (m 2) Q.zero] approachB [Build.signal 100 [10] [.flashingRed]]

/-- A stop line set back 5.7 m from the crosswalk marking lane 10's entrance. -/
def setBackStopLine : Structure :=
  { Build.rect 41 .stopLine (m (-10)) (m 0) (cm (-970)) (m 4) with
      entranceOf := [10], entranceObserved := true }

/-- `branch_10` (compliant): s at rest at a set-back stop line under circular_red, its body 5.5 m
    from the crosswalk (beyond the stop-point tolerance, within 20 feet): the stop line alone fixes
    the place (s8, at the stop line). -/
def branch_10Trace : Trace :=
  still [car 1 (cm (-1175)) (m 2) Q.zero] [lane10, junction, entranceCrosswalk, setBackStopLine]
    [Build.signal 100 [10] [.circularRed]]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_450_1f"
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
  , witness "branch_1" branch_1Trace .compliant
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .violated
  , witness "branch_9" branch_9Trace .violated
  , witness "branch_10" branch_10Trace .compliant ]

end TrafficSpecWitness.NRS_484B_450_1f
