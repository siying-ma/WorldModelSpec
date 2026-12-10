/-
  Witnesses for NRS_484B_450_1e.

  Geometry (every figure the witness's own). An eastbound lane 10, y 0…4, running from x = 0 to
  the intersection 30 it enters (x 60…80, y −10…14, in the base layout). The crosswalk 20 marks
  lane 10's entrance (x 54…58). Subject s (track 1) is a motor vehicle, half-extents 2 m × 1 m × 1 m,
  heading east along y = 2. At rest is speed zero; moving is 5 m/s with positions advancing 1 m per
  0.2 s observation.

  Layouts for the device exception: a mid-block crosswalk 21 (x 44…48) that marks no carrier's
  entrance, with s at x = 46 on it (body x 44…48):
    - branch_6: stop line 22 (x 51…52) marking lane 10's entrance, 3 m ahead of s's body; stop sign.
    - branch_7: crosswalk 20 moved to x 52…56, 4 m ahead; signal showing red_arrow(straight).
    - branch_8: lane 10 ending at x 50, intersection 30 from x 50, 2 m ahead; signal flashing_red.
  branch_9: s at x = 61 (body 59…63) across the end of lane 10 into intersection 30, on a crosswalk
  23 (x 60…64) inside it that marks no entrance; a stop sign governs lane 10.

  Every witness carries one small member rule (setMembers) for `requiredBy .halt`: a vehicle halts
  for another road user sounding a siren. It holds only in branch_5.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_450_1e
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_450_1e

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The member rule `requiredBy .halt` ranges over here: a vehicle is to halt while another road
    user sounds a siren (case `halt_for_siren`). -/
def sirenMember : Rule :=
  { id := "W_halt_for_siren"
    laws := []
    binders := [ { name := "s", cls := .atom "ru_aggregate" [.var "s", .lit "DEF-NRS-484A-320::vehicle"] [] } ]
    applicability :=
      .existsUser "e" (.and (.not (.same (.var "s") (.var "e"))) (.atom "sig_siren" [.var "e"] []))
    obligation := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"]
    cases :=
      [ { name := "halt_for_siren", kind := .requires .halt
          shown := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"] } ] }

def halfExt : Q × Q × Q := (m 2, m 1, m 1)

def box (x0 y0 x1 y1 : Int) : List Vec := [(m x0, m y0), (m x1, m y0), (m x1, m y1), (m x0, m y1)]

/-- Lane 10 eastbound from x = 0 to `xEnd`, entering intersection 30. -/
def lane10 (xEnd : Int) : Structure := Build.lane 10 (box 0 0 xEnd 4) Build.east (enters := some 30)

def intersection30 (x0 : Int) : Structure := Build.rect 30 .intersection (m x0) (m (-10)) (m (x0 + 20)) (m 14)

def crosswalk (id : RegionId) (x0 x1 : Int) (marks : List RegionId) : Structure :=
  { Build.rect id .crosswalk (m x0) (m 0) (m x1) (m 4) with
    marked := some true, entranceOf := marks, entranceObserved := true }

/-- The base layout: lane 10, crosswalk 20 marking its entrance, intersection 30. -/
def baseStructures : List Structure := [lane10 60, crosswalk 20 54 58 [10], intersection30 60]

def sAt (x : Int) (speed : Q) : RoadUser := Build.user 1 [.motorVehicle] (m x, m 2) Build.east speed halfExt

def dt : Q := Units.milliseconds 200

/-- `forbid` (violated): s is at rest with its footprint on a marked crosswalk; no other road user, police officer or device is in the scene and no rule requires it to halt, so the duty binds s alone. -/
def forbidTrace : Trace :=
  Build.trace 5 0 dt fun _k t =>
    Build.scene t (some 1) [sAt 56 Q.zero] baseStructures []

/-- `permit` (compliant): s drives across the crosswalk without halting. -/
def permitTrace : Trace :=
  Build.trace 5 0 dt fun k t =>
    Build.scene t (some 1) [sAt (54 + (k : Int)) (Units.metresPerSecond 5)] baseStructures []

/-- `idle` (not_applicable): s is at rest short of the crosswalk; its footprint overlaps no crosswalk. -/
def idleTrace : Trace :=
  Build.trace 5 0 dt fun _k t =>
    Build.scene t (some 1) [sAt 40 Q.zero] baseStructures []

/-- `blind` (unknown): s is on the crosswalk, its speed unobserved. -/
def blindTrace : Trace :=
  Build.trace 5 0 dt fun _k t =>
    Build.scene t (some 1) [Build.withKin (sAt 56 Q.zero) fun k => { k with speed := none }]
      baseStructures []

/-- `branch_1` (compliant): s is at rest on the crosswalk, queued behind a vehicle in its path ahead at a body gap below p.queue_standstill_gap. The vehicle ahead (track 2) is at x = 61, body 59…63: 1 m gap. -/
def branch_1Trace : Trace :=
  Build.trace 5 0 dt fun _k t =>
    Build.scene t (some 1)
      [sAt 56 Q.zero, Build.user 2 [.motorVehicle] (m 61, m 2) Build.east Q.zero halfExt]
      baseStructures []

/-- `branch_2` (violated): s is at rest on the crosswalk marking its lane's entrance while the signal head governing its lane displays circular_red: the device directs a halt before the crosswalk, not on it. -/
def branch_2Trace : Trace :=
  Build.trace 5 0 dt fun _k t =>
    Build.scene t (some 1) [sAt 56 Q.zero] baseStructures
      [Build.signal 40 [10] [.circularRed]]

/-- `branch_3` (compliant): s is at rest on the crosswalk while a vehicle (track 2) comes south
    across its front at 4 m/s, its centre reaching s's within the conflict horizon: the approach
    limb of s5, with no road user in s's path ahead. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 250) fun k t =>
    Build.scene t (some 1)
      [sAt 56 Q.zero, Build.user 2 [.motorVehicle] (m 56, m (10 - (k : Int))) Build.south (Units.metresPerSecond 4) halfExt]
      baseStructures []

/-- `branch_4` (compliant): s is at rest on the crosswalk as a police officer directing traffic
    signals stop to lane 10, which s occupies (s7). -/
def branch_4Trace : Trace :=
  Build.trace 5 0 dt fun _k t =>
    Build.scene t (some 1) [sAt 56 Q.zero] baseStructures
      [{ Build.device 41 .humanDirection [10] with
          humanRole := some .policeOfficer, humanIndication := some .stop }]

/-- `branch_5` (compliant): s is at rest on the crosswalk while an emergency vehicle (track 3),
    standing behind it, sounds its siren: the member rule requires s to halt (s6). -/
def branch_5Trace : Trace :=
  Build.trace 5 0 dt fun _k t =>
    Build.scene t (some 1)
      [ sAt 56 Q.zero
      , Build.withSignals (Build.user 3 [.emergencyVehicle, .motorVehicle] (m 30, m 2) Build.east Q.zero halfExt)
          fun g => { g with siren := some true } ]
      baseStructures []

/-- `branch_6` (compliant): s halts on a mid-block crosswalk 3 m short of the stop line of its
    lane, which a stop sign governs: the halt the device directs, at the stop line (s8). -/
def branch_6Trace : Trace :=
  Build.trace 5 0 dt fun _k t =>
    Build.scene t (some 1) [sAt 46 Q.zero]
      [ lane10 60, crosswalk 21 44 48 []
      , { Build.rect 22 .stopLine (m 51) (m 0) (m 52) (m 4) with
            entranceOf := [10], entranceObserved := true, markedBy := some .pavement }
      , intersection30 60 ]
      [Build.sign 42 .stopSign [10]]

/-- `branch_7` (compliant): s halts on a mid-block crosswalk 4 m short of the crosswalk marking
    its lane's entrance, under a red straight arrow governing the lane (s8, crosswalk mark). -/
def branch_7Trace : Trace :=
  Build.trace 5 0 dt fun _k t =>
    Build.scene t (some 1) [sAt 46 Q.zero]
      [lane10 60, crosswalk 21 44 48 [], crosswalk 20 52 56 [10], intersection30 60]
      [Build.signal 40 [10] [.redArrow .straight]]

/-- `branch_8` (compliant): s halts on a crosswalk that marks no entrance, 2 m short of the
    intersection its lane enters, under a flashing red signal governing the lane (s8, intersection). -/
def branch_8Trace : Trace :=
  Build.trace 5 0 dt fun _k t =>
    Build.scene t (some 1) [sAt 46 Q.zero]
      [lane10 50, crosswalk 21 44 48 [], intersection30 50]
      [Build.signal 40 [10] [.flashingRed]]

/-- `branch_9` (violated): s halts across the end of its lane into the intersection the lane
    enters, on a crosswalk inside it; a stop sign governs the lane: a halt inside the intersection
    is no halt the device directs. -/
def branch_9Trace : Trace :=
  Build.trace 5 0 dt fun _k t =>
    Build.scene t (some 1) [sAt 61 Q.zero]
      [lane10 60, crosswalk 23 60 64 [], intersection30 60]
      [Build.sign 42 .stopSign [10]]

/-- `purpose_standing_or_parking_halt` (violated): s comes to rest with its footprint on a marked crosswalk; no other road user, police officer or device is in the scene. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 5 0 dt fun _k t =>
    Build.scene t (some 1) [sAt 56 Q.zero] baseStructures []

/-- `purpose_standing_or_parking_move` (compliant): The same situation, but s keeps moving across the crosswalk without halting. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 5 0 dt fun k t =>
    Build.scene t (some 1) [sAt (54 + (k : Int)) (Units.metresPerSecond 5)] baseStructures []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_450_1e"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [sirenMember] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.speed"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .violated
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.NRS_484B_450_1e
