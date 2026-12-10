/-
  Witnesses for NRS_484B_307_8a_o1.

  Geometry (metres, +x east). An intersection X (30) spans x 100..120, y -10..14. The subject's
  carrier is an eastbound lane L (10), x 0..100, y 0..4, recorded as entering X (layouts 0–2), or
  in layout 3 a one-way roadway segment R (11) on the same strip recorded as entering X, beside an
  occupied lane 12 (y -3..1.5) recorded as entering no intersection and an unoccupied lane 13
  (y -8..-4) entering X. Every layout carries a westbound lane 15 (y 4..8, entering none), a
  northbound cross lane 16 (x 104..108, y -30..-10) entering X, with its own stop line 22 and
  crosswalk 23, and a cross-street head 41 governing lane 16 showing circular_green.
    layout 0: stop line 20 (x 97..98) marking L; layout 1: crosswalk 21 (x 97..100) marking L;
    layout 2: no mark of L (the place is X); layout 3: stop line 24 (x 97..98) marking R.
  The head 40 governs the subject's carrier. The subject (track 1) is a motor vehicle 4 m long,
  2 m wide, centred on y = 2, heading east; each step gives its reference point relative to the
  front edge of the place (97 for a line or crosswalk, 100 for X) and its speed, one second apart.
  The reading's p.stop_point_tolerance (5 m) and p.halt_speed_tolerance (0.1 m/s): a halt is made
  at rel -5 (body 3 m short of the place) at speed 0; the approach start is at rel -10 or farther
  (body 8 m short); a moving subject runs at 1 m/s or more.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_8a_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_8a_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- Structures every layout carries. -/
def common : List Structure :=
  [ Build.rect 30 .intersection (m 100) (m (-10)) (m 120) (m 14)
  , Build.lane 15 [(m 0, m 4), (m 100, m 4), (m 100, m 8), (m 0, m 8)] Build.west (entersNone := true)
  , Build.lane 16 [(m 104, m (-30)), (m 108, m (-30)), (m 108, m (-10)), (m 104, m (-10))] Build.north
      (enters := some 30)
  , { Build.rect 22 .stopLine (m 104) (m (-15)) (m 108) (m (-14)) with
      entranceOf := [16], entranceObserved := true, markedBy := some .pavement }
  , { Build.rect 23 .crosswalk (m 102) (m (-13)) (m 110) (m (-10)) with
      entranceOf := [16], entranceObserved := true, marked := some true } ]

def laneL : Structure :=
  Build.lane 10 [(m 0, m 0), (m 100, m 0), (m 100, m 4), (m 0, m 4)] Build.east (enters := some 30)

/-- The structures of a layout. -/
def structuresOf : Nat → List Structure
  | 0 => laneL ::
      { Build.rect 20 .stopLine (m 97) (m 0) (m 98) (m 4) with
        entranceOf := [10], entranceObserved := true, markedBy := some .pavement } :: common
  | 1 => laneL ::
      { Build.rect 21 .crosswalk (m 97) (m 0) (m 100) (m 4) with
        entranceOf := [10], entranceObserved := true, marked := some true } :: common
  | 2 => laneL :: common
  | _ =>
      { Build.rect 11 .oneWayRoadway (m 0) (m 0) (m 100) (m 4) with
        lane := some { direction := some Build.east, entersIntersection := some 30 } } ::
      Build.lane 12 [(m 0, m (-3)), (m 100, m (-3)), (m 100, cm 150), (m 0, cm 150)] Build.east
        (entersNone := true) ::
      Build.lane 13 [(m 0, m (-8)), (m 100, m (-8)), (m 100, m (-4)), (m 0, m (-4))] Build.east
        (enters := some 30) ::
      { Build.rect 24 .stopLine (m 97) (m 0) (m 98) (m 4) with
        entranceOf := [11], entranceObserved := true, markedBy := some .pavement } :: common

/-- The front edge of the place in a layout. -/
def markOf : Nat → Int
  | 2 => 100
  | _ => 97

/-- The subject's carrier in a layout. -/
def carrierOf : Nat → RegionId
  | 3 => 11
  | _ => 10

/-- The heads: 40 on the subject's carrier showing `shows`, 41 on the cross lane showing green. -/
def heads (layout : Nat) (shows : List SignalIndication) : List Device :=
  [ Build.signal 40 [carrierOf layout] shows, Build.signal 41 [16] [.circularGreen] ]

/-- A trace from steps (reference point relative to the place's front edge, speed), 1 s apart. -/
def motion (layout : Nat) (devices : List Device) (steps : List (Int × Int)) : Trace :=
  Build.trace steps.length 0 (Units.seconds 1) fun k t =>
    let (rel, v) := steps.getD k (0, 0)
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m (markOf layout + rel), m 2) Build.east
          (Units.metresPerSecond v) (m 2, m 1, m 1) ]
      (structuresOf layout) devices

/-- Through the place without a halt; the approach start at rel -10 (body 8 m short). -/
def forbidSteps : List (Int × Int) := [(-30, 10), (-20, 10), (-10, 10), (0, 10), (10, 10), (20, 10)]
/-- A halt 3 m short of the place, a creep, then through. -/
def permitSteps : List (Int × Int) :=
  [(-30, 10), (-20, 10), (-10, 6), (-5, 0), (-5, 0), (-3, 2), (0, 4), (10, 10)]
/-- A halt 3 m short, then back beyond the tolerance (a new approach start), then through. -/
def reverseSteps : List (Int × Int) := [(-30, 10), (-20, 10), (-5, 0), (-15, 3), (-10, 5), (0, 10), (10, 10)]
/-- A halt 3 m short, into the place, back out, then into it again without a new halt. -/
def reentrySteps : List (Int × Int) := [(-30, 10), (-20, 10), (-5, 0), (0, 1), (-5, 1), (0, 5), (10, 10)]
/-- The recording begins inside the stopping zone, moving; no halt. -/
def historySteps : List (Int × Int) := [(-6, 2), (-4, 2), (-3, 2), (0, 3), (10, 10)]

/-- `forbid` (violated): s approaches on a lane whose head displays circular_red only, passes the stop line marking the lane without halting and enters the intersection. -/
def forbidTrace : Trace := motion 0 (heads 0 [.circularRed]) forbidSteps

/-- `permit` (compliant): The same approach; s halts just short of the stop line within the stop-point tolerance, then, still under red alone, crosses it to turn right. -/
def permitTrace : Trace := motion 0 (heads 0 [.circularRed]) permitSteps

/-- `idle` (not_applicable): The head governing the lane displays circular_green; s passes the stop line without halting. -/
def idleTrace : Trace := motion 0 (heads 0 [.circularGreen]) forbidSteps

/-- `blind` (unknown): As in forbid, but the state of the head governing the lane is not observed when s crosses the line. -/
def blindTrace : Trace := motion 0 (heads 0 [.circularRed]) forbidSteps

/-- `history_boundary` (violated): The recording begins with s already on the lane within the stopping zone, moving, under red alone; it crosses the stop line a few observations later and no halt is recorded. -/
def history_boundaryTrace : Trace := motion 0 (heads 0 [.circularRed]) historySteps

/-- `purpose_device_instruction_on` (violated): A head displaying circular_red only governs s's lane; s passes the stop line without halting and enters the intersection. -/
def purpose_device_instruction_onTrace : Trace := motion 0 (heads 0 [.circularRed]) forbidSteps

/-- `purpose_device_instruction_off` (not_applicable): The same conduct, but no signal head governs s's lane: there is no device instruction to stop. -/
def purpose_device_instruction_offTrace : Trace := motion 0 [] forbidSteps

-- branch_1 (violated): stop line; a halt, then back beyond the tolerance, then through without a new halt.
def branch_1Trace : Trace := motion 0 (heads 0 [.circularRed]) reverseSteps
-- branch_2 (violated): stop line; a halt, over the line and back, then over it again without a new halt.
def branch_2Trace : Trace := motion 0 (heads 0 [.circularRed]) reentrySteps
-- branch_3 (violated): no stop line, a crosswalk marks the lane; through it without a halt.
def branch_3Trace : Trace := motion 1 (heads 1 [.circularRed]) forbidSteps
-- branch_4 (compliant): crosswalk; a halt 3 m short of it, then through.
def branch_4Trace : Trace := motion 1 (heads 1 [.circularRed]) permitSteps
-- branch_5 (violated): crosswalk; a halt, then back beyond the tolerance, then through.
def branch_5Trace : Trace := motion 1 (heads 1 [.circularRed]) reverseSteps
-- branch_6 (violated): crosswalk; a halt, into it and back, then into it again without a new halt.
def branch_6Trace : Trace := motion 1 (heads 1 [.circularRed]) reentrySteps
-- branch_7 (violated): no stop line or crosswalk marks the lane; into the intersection without a halt.
def branch_7Trace : Trace := motion 2 (heads 2 [.circularRed]) forbidSteps
-- branch_8 (compliant): no mark; a halt 3 m short of the intersection, then into it.
def branch_8Trace : Trace := motion 2 (heads 2 [.circularRed]) permitSteps
-- branch_9 (violated): no mark; a halt, then back beyond the tolerance, then into the intersection.
def branch_9Trace : Trace := motion 2 (heads 2 [.circularRed]) reverseSteps
-- branch_10 (violated): no mark; a halt, into the intersection and back, then into it again.
def branch_10Trace : Trace := motion 2 (heads 2 [.circularRed]) reentrySteps
-- branch_11 (violated): the carrier is a one-way roadway segment (no occupied lane enters X); its stop line passed without a halt.
def branch_11Trace : Trace := motion 3 (heads 3 [.circularRed]) forbidSteps
-- branch_12 (not_applicable): the head shows circular_red with a green right arrow: not red alone.
def branch_12Trace : Trace := motion 0 (heads 0 [.circularRed, .greenArrow .right]) forbidSteps

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_307_8a_o1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, Int.ofNat ((τ.length - 1) * 1000))
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.traffic_signal"]
  , witness "history_boundary" history_boundaryTrace .violated (boundary := "the approach start and any halt before the first observation of the recording")
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .violated
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .violated
  , witness "branch_10" branch_10Trace .violated
  , witness "branch_11" branch_11Trace .violated
  , witness "branch_12" branch_12Trace .notApplicable ]

end TrafficSpecWitness.NRS_484B_307_8a_o1
