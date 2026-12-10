/-
  Witnesses for NRS_484B_450_1i.

  Geometry (the witness's own figures, none of them in the rule): an eastbound lane (region 10,
  y from -2 m to 2 m); a railroad track (region 20) crossing it, its outermost rails the rectangle
  x from 0 m to 2 m, y from -50 m to 50 m; the crossing's railway signal or gate (device 100)
  governs the lane. s (track 1) is a car, half-extents 2.5 m × 1 m × 0.75 m, heading east; "stands
  8 m short of the track" puts its centre at x = -10.5 m (front at -8 m). 50 ft = 15.24 m, so 8 m
  is well within and 30 m well outside. The intersection scenes have the lane enter an
  intersection (region 30) beyond the track, with a stop line (40) or crosswalk (41) marking the
  lane's entrance; s halts with its front at x = 14 m (rear 9 m: 7 m from the rail).
  Instants: three, one second apart (half a second in the conflict scene).
  Every witness carries one small set member (`flaggerHalt`): a rule requiring a halt where a
  railroad flagger directs stop over the lane occupied, so `requiredBy` is decided.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_450_1i
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_450_1i

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The set member of `requiredBy`: a halt required where a railroad flagger directs stop over a
    travel region the road user occupies. -/
def flaggerHalt : Rule :=
  { id := "WITNESS_flagger_halt"
    laws := []
    binders := [ { name := "s", cls := .tt } ]
    applicability :=
      .existsDevice (.lit "human_direction") "h"
        (.and (.atom "dev_human_direction_role" [.var "h", .lit "railroad_flagger"] [])
          (.and (.atom "dev_human_direction_indication" [.var "h", .lit "stop"] [])
            (.existsRegion (.lit "travel_region") "r"
              (.and (.atom "dev_governs" [.var "h", .var "r"] [])
                    (.atom "rel_occupies" [.var "s", .var "r"] [])))))
    obligation := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"]
    cases :=
      [ { name := "flagger_stop", kind := .requires .halt
          shown := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"] } ] }

/-- The car s at `x` (centre, m×100) on the lane's axis, heading east at `speed`. -/
def car (xcm : Int) (speed : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (cm xcm, m 0) Build.east speed (cm 250, cm 100, cm 75)

/-- Another car (track 2). -/
def other (pos : Vec) (heading : Vec) (speed : Q) : RoadUser :=
  Build.user 2 [.motorVehicle] pos heading speed (cm 250, cm 100, cm 75)

/-- The eastbound lane, entering no recorded intersection. -/
def laneFree : Structure :=
  Build.lane 10 [(m (-100), m (-2)), (m 100, m (-2)), (m 100, m 2), (m (-100), m 2)] Build.east

/-- The eastbound lane ending at x = `xe` m, where it enters intersection 30. -/
def laneTo (xe : Int) : Structure :=
  Build.lane 10 [(m (-100), m (-2)), (m xe, m (-2)), (m xe, m 2), (m (-100), m 2)] Build.east
    (enters := some 30)

def intersectionFrom (xe : Int) : Structure :=
  Build.rect 30 .intersection (m xe) (m (-12)) (m (xe + 18)) (m 12)

def railroadTrack : Structure :=
  { Build.rect 20 .railwayTrack (m 0) (m (-50)) (m 2) (m 50) with railwayKind := some .railroad }

def crossing (lights : RailLights) (gate : GateState) : Device :=
  { Build.device 100 .railwaySignalOrGate [10] with railLights := some lights, gate := some gate }

def human (role : HumanRole) : Device :=
  { Build.device 102 .humanDirection [10] with humanRole := some role, humanIndication := some .stop }

/-- A trace of three scenes one second apart, s at `xs k` (cm) moving at `v`. -/
def simple (xs : Nat → Int) (v : Q) (others : List RoadUser) (structures : List Structure)
    (devices : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) (car (xs k) v :: others) structures devices

/-- `forbid` (violated): s, a car, stands 8 m from a railroad track's outer rail; the crossing lights are dark and the gate is up, no other road user is in the scene and no officer directs it: the duty binds s alone and it is violated. -/
def forbidTrace : Trace :=
  simple (fun _ => -1050) (m 0) [] [laneFree, railroadTrack] [crossing .dark .up]

/-- `permit` (compliant): s drives across the railroad track at 6 m/s: within 50 feet of the rail but not at rest. -/
def permitTrace : Trace :=
  simple (fun k => -300 + 600 * (k : Int)) (m 6) [] [laneFree, railroadTrack] [crossing .dark .up]

/-- `idle` (not_applicable): s stands 30 m from the nearest railroad track. -/
def idleTrace : Trace :=
  simple (fun _ => -3250) (m 0) [] [laneFree, railroadTrack] [crossing .dark .up]

/-- `blind` (unknown): As in forbid, but the source records no boundary for the track: the distance to the nearest rail is unknown.
    (The scenes are forbid's; the manifest withholds st.region_geometry, which is how a source
    without the track's outline reads: an outline-less structure beside observed occupancy is no
    trace the adapter produces.) -/
def blindTrace : Trace :=
  simple (fun _ => -1050) (m 0) [] [laneFree, railroadTrack] [crossing .dark .up]

/-- `purpose_standing_or_parking_halt` (violated): The forbid situation: s comes to rest near the railroad track, the crossing lights dark and the gate up, and stays there, no exception holding: it stands at the place, violated. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  simple (fun _ => -1050) (m 0) [] [laneFree, railroadTrack] [crossing .dark .up]

/-- `purpose_standing_or_parking_move` (compliant): The same situation with s creeping forward over the crossing, faster than the halt tolerance: it neither stops, stands nor parks there. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  simple (fun k => -1050 + 100 * (k : Int)) (m 1) [] [laneFree, railroadTrack] [crossing .dark .up]

/-- `branch_1` (compliant): s stands 8 m short of the track, the crossing lights flashing and governing its lane: halted in compliance with the railroad's device. -/
def branch_1Trace : Trace :=
  simple (fun _ => -1050) (m 0) [] [laneFree, railroadTrack] [crossing .flashing .up]

/-- `branch_2` (not_applicable): s stands 5 m from a streetcar track, no railroad track within 50 feet: a streetcar's rails are no railroad's. -/
def branch_2Trace : Trace :=
  simple (fun _ => -750) (m 0) []
    [laneFree, { Build.rect 21 .railwayTrack (m 0) (m (-50)) (m 2) (m 50) with railwayKind := some .streetcar }]
    []

/-- `branch_3` (compliant): as forbid, but the gate is down (its lights dark): halted for the railroad's gate. -/
def branch_3Trace : Trace :=
  simple (fun _ => -1050) (m 0) [] [laneFree, railroadTrack] [crossing .dark .down]

/-- `branch_4` (compliant): as forbid, with a car at rest 2 m directly ahead of s: s is held in a queue. -/
def branch_4Trace : Trace :=
  simple (fun _ => -1050) (m 0) [other (cm (-350), m 0) Build.east (m 0)]
    [laneFree, railroadTrack] [crossing .dark .up]

/-- `branch_5` (compliant): as forbid, with a car crossing southward at 4 m/s on a course through
    s's position, closest approach within 3 s: s halts to avoid conflict with it. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [car (-1050) (m 0), other (cm (-1050), cm (1100 - 200 * (k : Int))) Build.south (m 4)]
      [laneFree, railroadTrack] [crossing .dark .up]

/-- `branch_6` (compliant): as forbid, with a police officer directing stop over s's lane. -/
def branch_6Trace : Trace :=
  simple (fun _ => -1050) (m 0) [] [laneFree, railroadTrack] [crossing .dark .up, human .policeOfficer]

/-- `branch_7` (compliant): as forbid, with a railroad flagger (no police officer) directing stop
    over s's lane; the set member requires the halt: in compliance with law. -/
def branch_7Trace : Trace :=
  simple (fun _ => -1050) (m 0) [] [laneFree, railroadTrack] [crossing .dark .up, human .railroadFlagger]

/-- `branch_8` (compliant): beyond the track the lane enters an intersection at x = 22 m under a
    stop sign; s halts 1 m before the stop line marking the lane's entrance, 7 m past the rail. -/
def branch_8Trace : Trace :=
  simple (fun _ => 1150) (m 0) []
    [ laneTo 22, intersectionFrom 22, railroadTrack
    , { Build.rect 40 .stopLine (m 15) (m (-2)) (cm 1550) (m 2) with
          entranceOf := [10], entranceObserved := true, markedBy := some .pavement } ]
    [crossing .dark .up, Build.sign 103 .stopSign [10]]

/-- `branch_9` (compliant): as branch_8, but a signal head showing circular red governs the lane and
    a crosswalk (x 16–19 m) marks its entrance, no stop line: s halts 2 m before the crosswalk. -/
def branch_9Trace : Trace :=
  simple (fun _ => 1150) (m 0) []
    [ laneTo 22, intersectionFrom 22, railroadTrack
    , { Build.rect 41 .crosswalk (m 16) (m (-2)) (m 19) (m 2) with
          entranceOf := [10], entranceObserved := true, marked := some true } ]
    [crossing .dark .up, Build.signal 104 [10] [.circularRed]]

/-- `branch_10` (compliant): a stop sign governs the lane, which enters an intersection at
    x = 17 m with no stop line or crosswalk; s halts 3 m before the intersection. -/
def branch_10Trace : Trace :=
  simple (fun _ => 1150) (m 0) []
    [laneTo 17, intersectionFrom 17, railroadTrack]
    [crossing .dark .up, Build.sign 103 .stopSign [10]]

/-- `branch_11` (compliant): as branch_1 (lights flashing), with s standing on a streetcar track
    laid along the lane: a streetcar's rails are no railroad's, so s is off the railroad track. -/
def branch_11Trace : Trace :=
  simple (fun _ => -1050) (m 0) []
    [ laneFree, railroadTrack
    , { Build.rect 21 .railwayTrack (m (-60)) (cm (-75)) (m (-3)) (cm 75) with
          railwayKind := some .streetcar } ]
    [crossing .flashing .up]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_450_1i"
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
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .compliant
  , witness "branch_11" branch_11Trace .compliant ]

end TrafficSpecWitness.NRS_484B_450_1i
