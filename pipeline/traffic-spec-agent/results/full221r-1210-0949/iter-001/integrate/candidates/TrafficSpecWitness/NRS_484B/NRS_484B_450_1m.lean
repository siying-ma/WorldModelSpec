/-
  Witnesses for NRS_484B_450_1m.

  Geometry (world frame, +x east): the bridge (or tunnel) is the elevated_structure rectangle
  x ∈ [0, 100], y ∈ [-10, 10] (the tunnel of branch_1/branch_2 x ∈ [0, 200]). The subject, track 1,
  is a car (half-extents 2.5 m × 1 m × 0.75 m) heading east, at rest (0 m/s) unless the narrative
  moves it. Three observations one second apart. Every witness ranges `requiredBy` over one small
  member rule, `haltMember`, which requires a halt of a road user occupying a railway crossing: it
  holds only in branch_4, where a railway crossing lies under the subject on the bridge.

  Exception branches (s at rest on the bridge at x = 50, or at x = 95 for the device ones, front at
  97.5): branch_3 a car closing from 30 m behind at 12 m/s (closest approach 0 m within 2.5 s);
  branch_5 a police officer directing stop governs the lane s occupies; branch_6 a stop sign governs
  the lane, which enters an intersection starting at x = 105 (7.5 m from s's front), and a stop
  line at x ∈ [99, 99.5] marks the lane's entrance (1.5 m); branch_7 a signal head showing circular
  red, with a crosswalk at x ∈ [99, 102] marking the entrance; branch_8 a stop sign, no line, the
  intersection starting at x = 100 (2.5 m from s's front). Every figure is the witness's own.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_450_1m
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_450_1m

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExt : Q × Q × Q := (cm 250, m 1, cm 75)

def subjectAt (x : Q) (speed : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (x, m 0) Build.east speed carExt

def bridge : Structure := Build.rect 100 .elevatedStructure (m 0) (m (-10)) (m 100) (m 10)
def tunnel : Structure := Build.rect 100 .elevatedStructure (m 0) (m (-10)) (m 200) (m 10)

/-- The member rule `requiredBy` ranges over: a halt is required of a road user occupying a
    railway crossing. -/
def haltMember : Rule :=
  { id := "WITNESS_halt_at_railway_crossing"
    laws := ["WITNESS-halt-at-railway-crossing"]
    binders := [ { name := "s", cls := .tt } ]
    applicability := .existsRegion (.lit "railway_crossing") "r"
      (.atom "rel_occupies" [.var "s", .var "r"] [])
    obligation := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"]
    cases :=
      [ { name := "halt_at_crossing"
          kind := .requires .halt
          shown := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"] } ] }

/-- `forbid` (violated): s, a car, stands on a bridge with no other road user in the scene and no device or officer directing it: the duty binds s alone and it is violated. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ subjectAt (m 50) (Units.metresPerSecond 0) ]
      [ bridge ]
      [ ]

/-- `permit` (compliant): s drives across the bridge at 12 m/s. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subjectAt (m (20 + 12 * (k : Int))) (Units.metresPerSecond 12) ]
      [ bridge ]
      [ ]

/-- `idle` (not_applicable): s stands on an ordinary roadway 100 m from any bridge or tunnel. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ subjectAt (cm 20250) (Units.metresPerSecond 0) ]
      [ bridge, Build.rect 101 .roadway (m 150) (m (-10)) (m 400) (m 10) ]
      [ ]

/-- `blind` (unknown): As in forbid, but whether s's footprint overlaps the bridge is not observed. -/
def blindTrace : Trace := forbidTrace

/-- `purpose_standing_or_parking_halt` (violated): The forbid situation: s comes to rest on the bridge and stays there, no exception holding: it stands at the place, violated. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ subjectAt (m 50) (Units.metresPerSecond 0) ]
      [ bridge ]
      [ ]

/-- `purpose_standing_or_parking_move` (compliant): The same situation with s creeping forward across the bridge, faster than the halt tolerance: it neither stops, stands nor parks there. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subjectAt (m (50 + (k : Int))) (Units.metresPerSecond 1) ]
      [ bridge ]
      [ ]

/-- `branch_1` (compliant): s stands within a highway tunnel 2 m behind a halted car directly in its path ahead: halted to avoid conflict with other traffic. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ subjectAt (m 100) (Units.metresPerSecond 0)
      , Build.user 2 [.motorVehicle] (m 107, m 0) Build.east (Units.metresPerSecond 0) carExt ]
      [ tunnel ]
      [ ]

/-- `branch_2` (violated): s stands within a highway tunnel, alone in the scene. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ subjectAt (m 100) (Units.metresPerSecond 0) ]
      [ tunnel ]
      [ ]

/-- `branch_3` (compliant): s stands on the bridge while a car closes on it from behind at 12 m/s,
    its centre reaching s's within the conflict horizon: a conflict with other traffic. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subjectAt (m 50) (Units.metresPerSecond 0)
      , Build.user 2 [.motorVehicle] (m (20 + 12 * (k : Int)), m 0) Build.east
          (Units.metresPerSecond 12) carExt ]
      [ bridge ]
      [ ]

/-- `branch_4` (compliant): s stands on the bridge over a railway crossing, where the member rule
    requires it to halt: in compliance with law. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ subjectAt (m 50) (Units.metresPerSecond 0) ]
      [ bridge, Build.rect 102 .railwayCrossing (m 45) (m (-10)) (m 55) (m 10) ]
      [ ]

/-- `branch_5` (compliant): s stands on the bridge in a lane a police officer directing stop governs. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ subjectAt (m 50) (Units.metresPerSecond 0) ]
      [ bridge, Build.rect 110 .lane (m 0) (m (-2)) (m 100) (m 2) ]
      [ { Build.device 22 .humanDirection [110] with
          humanRole := some .policeOfficer, humanIndication := some .stop } ]

def laneTo (xEnd : Int) : Structure :=
  Build.lane 110 [(m 0, m (-2)), (m xEnd, m (-2)), (m xEnd, m 2), (m 0, m 2)] Build.east
    (enters := some 120)

/-- `branch_6` (compliant): s stands 1.5 m behind the stop line marking its lane's entrance into an
    intersection; a stop sign governs the lane. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ subjectAt (m 95) (Units.metresPerSecond 0) ]
      [ bridge, laneTo 105
      , Build.rect 120 .intersection (m 105) (m (-10)) (m 125) (m 10)
      , { Build.rect 130 .stopLine (m 99) (m (-2)) (cm 9950) (m 2) with
          entranceOf := [110], entranceObserved := true } ]
      [ Build.sign 20 .stopSign [110] ]

/-- `branch_7` (compliant): s stands 1.5 m behind the crosswalk marking its lane's entrance into an
    intersection; a signal head governing the lane shows circular red. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ subjectAt (m 95) (Units.metresPerSecond 0) ]
      [ bridge, laneTo 105
      , Build.rect 120 .intersection (m 105) (m (-10)) (m 125) (m 10)
      , { Build.rect 131 .crosswalk (m 99) (m (-10)) (m 102) (m 10) with
          entranceOf := [110], entranceObserved := true } ]
      [ Build.signal 21 [110] [.circularRed] ]

/-- `branch_8` (compliant): s stands 2.5 m short of the intersection its lane enters, no line
    marked; a stop sign governs the lane. -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ subjectAt (m 95) (Units.metresPerSecond 0) ]
      [ bridge, laneTo 100
      , Build.rect 120 .intersection (m 100) (m (-10)) (m 120) (m 10) ]
      [ Build.sign 20 .stopSign [110] ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_450_1m"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [haltMember] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"]
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant ]

end TrafficSpecWitness.NRS_484B_450_1m
