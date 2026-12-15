/-
  Witnesses for LVMC_11_52_130_A12.

  Geometry (the witness's own figures; none appears in the rule): one eastbound lane (region 100)
  from x = -50 m to 50 m, y = ±1.75 m. s (track 1) is a car, half-extents 2.3 × 0.9 × 0.75 m,
  centred at the origin heading east, so its front bumper is at x = 2.3 m. A marked crosswalk
  (region 200) spans y = ±5 m; its near edge lies at x = 5.3 m (3 m from s's body) unless a
  witness says otherwise. Three instants, one second apart; the rule reads no history, so no window.

  Reading values the scenes keep or break by a clear margin: twenty feet = 6.096 m (the
  applicability), p.halt_speed_tolerance 0.1 m/s, p.queue_standstill_gap 4 m, p.conflict_horizon
  3 s, p.conflict_clearance 2.5 m, p.stop_point_tolerance 5 m.

  `requiredBy halt s` ranges over one small member rule written here (`laneControlMember`): a lane
  control signal showing red_x over the lane s occupies requires s to halt. It holds only in
  `branch_3`; everywhere else no lane control signal exists, so the member's case is false.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_130_A12
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_130_A12

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- A car's half-extents. -/
def carExtent : Q × Q × Q := (cm 230, cm 90, cm 75)

/-- s, a motor vehicle heading east at `x` (centimetres) with speed `v`. -/
def ego (x : Int) (v : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (cm x, Q.zero) Build.east v carExtent

/-- s at rest at the origin. -/
def egoAtRest : RoadUser := ego 0 Q.zero

/-- The eastbound lane. -/
def lane : Structure := Build.rect 100 .lane (m (-50)) (cm (-175)) (m 50) (cm 175)

/-- A crosswalk across the lane from `x0` to `x1` (centimetres), with its marked attribute. -/
def crosswalk (id : Nat) (x0 x1 : Int) (marked : Bool) : Structure :=
  { Build.rect id .crosswalk (cm x0) (m (-5)) (cm x1) (m 5) with marked := some marked }

/-- The marked crosswalk 3 m ahead of s's body, its entrances not recorded. -/
def markedCrosswalk3m : Structure := crosswalk 200 530 830 true

/-- The member rule `requiredBy halt` ranges over in these witnesses: a lane control signal
    showing red_x over the lane the road user occupies requires it to halt. -/
def laneControlMember : Rule :=
  { id := "WITNESS_LANE_CONTROL_RED_X"
    laws := []
    binders := [{ name := "s", cls := .tt }]
    applicability :=
      .existsRegion (.lit "lane") "l"
        (.and (.atom "rel_occupies" [.var "s", .var "l"] [])
          (.existsDevice (.lit "lane_control_signal") "d"
            (.and (.atom "dev_governs" [.var "d", .var "l"] [])
                  (.atom "dev_lane_control_signal_state" [.var "d", .lit "red_x"] []))))
    obligation := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"]
    cases :=
      [ { name := "red_x"
          kind := .requires .halt
          shown := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"] } ] }

/-- `forbid` (violated): s, a car, is at rest 3 m from a marked mid-block crosswalk; no other road user, device or officer is in the scene. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ egoAtRest ]
      [ lane, markedCrosswalk3m ]
      [ ]

/-- `permit` (compliant): s is at rest 4 m from a marked crosswalk while a car stopped 1 m ahead of it lies in its path ahead within the queue gap.
    The crosswalk lies behind s (its far edge 4 m behind s's rear at x = -2.3 m); car 2 stands with
    its rear 1 m ahead of s's front, straight ahead in the lane. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ egoAtRest
      , Build.user 2 [.motorVehicle] (cm 560, Q.zero) Build.east Q.zero carExtent ]
      [ lane, crosswalk 200 (-930) (-630) true ]
      [ ]

/-- `idle` (not_applicable): s is at rest 3 m from a crosswalk whose marked attribute is false, and 30 m from any marked one. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ egoAtRest ]
      [ lane, crosswalk 200 530 830 false, crosswalk 201 3230 3530 true ]
      [ ]

/-- `blind` (unknown): s is alone 3 m from a marked crosswalk, its speed not observed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ egoAtRest ]
      [ lane, markedCrosswalk3m ]
      [ ]

/-- `branch_1` (compliant): s is at rest 1 m short of a marked crosswalk recorded as marking its lane's entrance, while a stop sign governs its lane. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ egoAtRest ]
      [ lane
      , { crosswalk 200 330 630 true with entranceOf := [100], entranceObserved := true } ]
      [ Build.sign 300 .stopSign [100] ]

/-- `branch_2` (compliant): s is at rest 3 m from a marked crosswalk while a police officer governing its lane shows stop. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ egoAtRest ]
      [ lane, markedCrosswalk3m ]
      [ { Build.device 400 .humanDirection [100] with
            humanRole := some .policeOfficer, humanIndication := some .stop } ]

/-- `branch_3` (compliant): s is at rest 3 m from a marked crosswalk while a lane control signal over
    its lane shows red_x, so the member rule requires it to halt (s5, in compliance with law). -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ egoAtRest ]
      [ lane, markedCrosswalk3m ]
      [ { Build.device 500 .laneControlSignal [100] with laneControl := some .redX } ]

/-- `branch_4` (compliant): s is at rest 1 m short of a stop line recorded as marking its lane's
    entrance, a signal head over its lane showing circular_red; the marked crosswalk beyond the line
    (2.3 m from s) is recorded as marking no entrance. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ egoAtRest ]
      [ lane
      , { Build.rect 210 .stopLine (cm 330) (cm (-175)) (cm 360) (cm 175) with
            entranceOf := [100], entranceObserved := true }
      , { crosswalk 200 460 760 true with entranceOf := [], entranceObserved := true } ]
      [ Build.signal 310 [100] [.circularRed] ]

/-- `branch_5` (compliant): s is at rest 3 m from a marked crosswalk on a lane a railway signal
    governs, its lights flashing and its gate up. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ egoAtRest ]
      [ lane, markedCrosswalk3m ]
      [ { Build.device 600 .railwaySignalOrGate [100] with
            railLights := some .flashing, gate := some .up } ]

/-- `branch_6` (compliant): as `branch_5`, the lights dark and the gate down. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ egoAtRest ]
      [ lane, markedCrosswalk3m ]
      [ { Build.device 600 .railwaySignalOrGate [100] with
            railLights := some .dark, gate := some .down } ]

/-- `branch_7` (compliant): s is at rest 3 m from a marked crosswalk while car 2, 2 m to its left
    and coming up from behind at 5 m/s (12, 7, 2 m behind), approaches it within 2.4 s or less to a
    centre distance of 2 m; car 2 is never in s's path ahead. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ egoAtRest
      , Build.user 2 [.motorVehicle] (cm ((-1200 : Int) + 500 * (k : Int)), m 2) Build.east (m 5) carExtent ]
      [ lane, markedCrosswalk3m ]
      [ ]

/-- `purpose_standing_or_parking_halt` (violated): s is alone, at rest 3 m from a marked crosswalk. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ egoAtRest ]
      [ lane, markedCrosswalk3m ]
      [ ]

/-- `purpose_standing_or_parking_move` (compliant): The same scene, s moving at 3 m/s.
    s starts at the origin and advances 3 m each second, toward and onto the crosswalk. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ ego (300 * (k : Int)) (m 3) ]
      [ lane, markedCrosswalk3m ]
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_52_130_A12"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [laneControlMember] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.speed"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.LVMC_11_52_130_A12
