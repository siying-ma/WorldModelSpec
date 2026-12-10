/-
  Witnesses for NRS_484B_450_1n.

  Geometry (the witness's own figures, none of them in the rule): an eastbound lane (region 10)
  x ∈ [-100, 0] m, y ∈ [0, 4] m, its curb at y = 0. Driveway entrances (region 11) lie south of the
  curb, y ∈ [-3, 0]. The subject s (track 1) is a car, half-extents 2 m × 0.9 m × 0.75 m, its centre
  at y = 1.9 m, so its body lies 1.0 m from the curb and from an entrance beside it (5 ft = 1.524 m).
  Every trace is three scenes one second apart. In the device witnesses the lane enters an
  intersection (region 20) x ∈ [0, 20], y ∈ [-10, 10]; a stop line (40) or crosswalk (41), recorded as
  marking the lane's entrance, lies 1 m ahead of s's front, s standing 10 m from the intersection.
  The rule-set operator `requiredBy` ranges over one small member rule declaring a case that
  requires a halt: its case holds nowhere except in `branch_6`.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_450_1n
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_450_1n

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The member rule `requiredBy .halt` ranges over: a case requiring a halt, holding where `holds`. -/
def haltMember (holds : Bool) : Rule :=
  { id := if holds then "member_halt_required" else "member_halt_not_required"
    laws := ["member"]
    binders := [ { name := "s", cls := .tt } ]
    applicability := .tt
    obligation := .tt
    cases :=
      [ { name := "halt_here"
          kind := .requires .halt
          shown := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"]
          when := if holds then .tt else .ff } ] }

/-- The subject car, centre at (x, 1.9 m), heading east at `speed`. -/
def car (x : Q) (speed : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (x, cm 190) Build.east speed (m 2, cm 90, cm 75)

/-- The same car as an official vehicle of the Postal Service. -/
def postalCar (x : Q) : RoadUser :=
  { car x Q.zero with classes := some [.motorVehicle, .officialVehicle], officialKind := some .postal }

/-- Another car (track 2), centre at (x, y), heading east at `speed`. -/
def other (x y : Q) (speed : Q) : RoadUser :=
  Build.user 2 [.motorVehicle] (x, y) Build.east speed (m 2, cm 90, cm 75)

/-- An entrance south of the curb between x0 and x1. -/
def entrance (x0 x1 : Q) (kind : EntranceKind) : Structure :=
  { Build.rect 11 .drivewayOrAlleyEntrance x0 (m (-3)) x1 (m 0) with entranceKind := some kind }

/-- The eastbound lane, entering intersection 20 where `enters`. -/
def lane (enters : Bool) : Structure :=
  Build.lane 10 [(m (-100), m 0), (m 0, m 0), (m 0, m 4), (m (-100), m 4)] Build.east
    (enters := if enters then some 20 else none)

def intersection : Structure := Build.rect 20 .intersection (m 0) (m (-10)) (m 20) (m 10)

def stopLine : Structure :=
  { Build.rect 40 .stopLine (m (-9)) (m 0) (cm (-850)) (m 4) with
      entranceOf := [10], entranceObserved := true, markedBy := some .pavement }

def crosswalk : Structure :=
  { Build.rect 41 .crosswalk (m (-9)) (m 0) (m (-6)) (m 4) with
      entranceOf := [10], entranceObserved := true, marked := some true }

/-- A scene of the subject alone beside a driveway entrance at x ∈ [-32, -28]. -/
def curbScene (t : Timestamp) (s : RoadUser) (kind : EntranceKind := .driveway) : Scene :=
  Build.scene t (some 1) [s] [lane false, entrance (m (-32)) (m (-28)) kind] []

/-- `forbid` (violated): s, an ordinary car, stands at the curb 1 m from a driveway entrance; no other road user is in the scene and no device or officer directs it: the duty binds s alone and it is violated. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => curbScene t (car (m (-30)) Q.zero)

/-- `permit` (compliant): s drives past the driveway entrance at 8 m/s, 1 m from it. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    curbScene t (car (m (8 * (k : Int) - 38)) (Units.metresPerSecond 8))

/-- `idle` (not_applicable): s stands 10 m from the nearest driveway entrance. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car (m (-30)) Q.zero] [lane false, entrance (m (-18)) (m (-14)) .driveway] []

/-- `blind` (unknown): As in forbid, but the source records no outline for the entrance: the distance to it is unknown. -/
def blindTrace : Trace := forbidTrace

/-- `purpose_standing_or_parking_halt` (violated): The forbid situation: s, an ordinary car, comes to rest at the curb beside the driveway entrance and stays there, no exception holding: it parks at the place, violated. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => curbScene t (car (m (-30)) Q.zero)

/-- `purpose_standing_or_parking_move` (compliant): The same situation with s creeping forward past the driveway entrance, faster than the halt tolerance: it neither stops, stands nor parks there. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    curbScene t (car (cm (50 * (k : Int) - 3000)) (cm 50))

/-- `branch_1` (not_applicable): s, an official vehicle of kind postal for which the source declares fact.on_official_business true, stands 1 m from a driveway entrance: paragraph (n) does not apply to it. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.withFacts (curbScene t (postalCar (m (-30)))) [Build.fact "fact.on_official_business" [1] true]

/-- `branch_2` (violated): The same postal vehicle and place as branch_1, the source declaring fact.on_official_business false: the exemption does not hold. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.withFacts (curbScene t (postalCar (m (-30)))) [Build.fact "fact.on_official_business" [1] false]

/-- `branch_3` (not_applicable): s stands 1 m from an alley entrance, no driveway entrance within 5 feet: an alley is no driveway. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => curbScene t (car (m (-30)) Q.zero) .alley

/-- `branch_4` (compliant): s halts beside the driveway behind a standing car 2 m ahead of it in its path (s5, queue). -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car (m (-30)) Q.zero, other (m (-24)) (cm 190) Q.zero]
      [lane false, entrance (m (-32)) (m (-28)) .driveway] []

/-- `branch_5` (compliant): s halts beside the driveway while a car passes close beside it at 8 m/s, closest approach 2.2 m within the horizon (s5, conflict). -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [car (m (-30)) Q.zero, other (m (8 * (k : Int) - 50)) (cm 410) (Units.metresPerSecond 8)]
      [lane false, entrance (m (-32)) (m (-28)) .driveway] []

/-- `branch_6` (compliant): s halts beside the driveway where another rule requires it to halt (s6). -/
def branch_6Trace : Trace := forbidTrace

/-- `branch_7` (compliant): s halts beside the driveway as a police officer directing the lane signals stop (s7). -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car (m (-30)) Q.zero] [lane false, entrance (m (-32)) (m (-28)) .driveway]
      [ { Build.device 30 .humanDirection [10] with
            humanRole := some .policeOfficer, humanIndication := some .stop } ]

/-- `branch_8` (compliant): s halts beside a driveway 1 m before a stop line marking its lane's entrance, under a stop sign, 10 m from the intersection (s8, stop sign, stop line). -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car (m (-12)) Q.zero]
      [lane true, intersection, stopLine, entrance (m (-14)) (m (-10)) .driveway]
      [Build.sign 31 .stopSign [10]]

/-- `branch_9` (compliant): s halts beside a driveway 1 m before a crosswalk marking its lane's entrance, the signal showing circular red, 10 m from the intersection (s8, signal, crosswalk). -/
def branch_9Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car (m (-12)) Q.zero]
      [lane true, intersection, crosswalk, entrance (m (-14)) (m (-10)) .driveway]
      [Build.signal 32 [10] [.circularRed]]

/-- `branch_10` (compliant): s halts beside a driveway 2 m before the intersection its lane enters, no line or crosswalk, the signal flashing red (s8, the intersection itself). -/
def branch_10Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car (m (-4)) Q.zero]
      [lane true, intersection, entrance (m (-6)) (m (-2)) .driveway]
      [Build.signal 32 [10] [.flashingRed]]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") (lawRequiresHalt : Bool := false) : Scenario :=
  { name := name
    rule := "NRS_484B_450_1n"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [haltMember lawRequiresHalt] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.region_geometry"]
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant (lawRequiresHalt := true)
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .compliant ]

end TrafficSpecWitness.NRS_484B_450_1n
