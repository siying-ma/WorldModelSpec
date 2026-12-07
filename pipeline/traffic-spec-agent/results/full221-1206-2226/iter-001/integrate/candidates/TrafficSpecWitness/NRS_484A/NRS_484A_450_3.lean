/-
  Witnesses for NRS_484A_450_3.

  Geometry (metres, +x east, +y north), the witness's own:
  - lane 10: the subject's northbound approach, x ∈ [0, 4], y ∈ [-60, 0], entering intersection 20;
  - lane 11: the cross street's eastbound approach, x ∈ [-60, -8], y ∈ [0, 4], entering 20;
  - intersection 20: x ∈ [-8, 8], y ∈ [0, 8];
  - crosswalk 30: x ∈ [-4, 4], y ∈ [-5, -1], marking lane 10's entrance (where built);
  - stop line 40: x ∈ [0, 4], y ∈ [-1.5, -1], marking lane 10's entrance, on the pavement or by a
    sign (where built);
  - yield sign 50 governing lane 10 (or intersection 20 in branch_4).
  The subject (track 1) is a car 4 m long and 2 m wide on x = 2 heading north; samples 1 s apart.
  The cross-street car (track 2) runs east on y = 2 (or west inside the intersection, branch_2);
  the pedestrian (track 3) walks east in the crosswalk on y = -3 (branch_3). Each conflict is
  built so that the predicted closest approach falls within about 2 s at well under a metre; the
  approach starts (the subject more than 5 m short of the place) are recorded, except in
  history_boundary. Halts are at 0 m/s, 0.5 m to 1 m short of the place. In branch_8 to branch_10
  the subject backs out (velocity against its heading) beyond 5 m after the conflict, so a new
  approach starts with no conflict on it.
-/
import TrafficSpec.Rules.NRS_484A.NRS_484A_450_3
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484A_450_3

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- A car 4 m long, 2 m wide. -/
def car (track : TrackId) (x y : Q) (h : Vec) (v : Q) : RoadUser :=
  Build.user track [.motorVehicle] (x, y) h v (m 2, m 1, m 1)

/-- The subject on x = 2, at `y` cm, heading north, moving at `v` cm/s (backing where `v` < 0). -/
def subj (y v : Int) : RoadUser :=
  if v < 0 then
    Build.withKin (car 1 (m 2) (cm y) Build.north (cm (-v))) fun k => { k with velocity := some (Q.zero, cm v) }
  else car 1 (m 2) (cm y) Build.north (cm v)

def lane1 : Structure :=
  Build.lane 10 [(m 0, m (-60)), (m 4, m (-60)), (m 4, m 0), (m 0, m 0)] Build.north (enters := some 20)
def lane2 : Structure :=
  Build.lane 11 [(m (-60), m 0), (m (-8), m 0), (m (-8), m 4), (m (-60), m 4)] Build.east (enters := some 20)
def inter : Structure := Build.rect 20 .intersection (m (-8)) (m 0) (m 8) (m 8)
def walk : Structure :=
  { Build.rect 30 .crosswalk (m (-4)) (m (-5)) (m 4) (m (-1)) with
      entranceOf := [10], entranceObserved := true, marked := some true }
def stopLine (mk : StopLineMarking) : Structure :=
  { Build.rect 40 .stopLine (m 0) (cm (-150)) (m 4) (m (-1)) with
      entranceOf := [10], entranceObserved := true, markedBy := some mk }

structure Setup where
  crosswalk : Bool := true
  line : Option StopLineMarking := none
  governs : List RegionId := [10]
  sign : Bool := true

def structuresOf (c : Setup) : List Structure :=
  [lane1, lane2, inter] ++ (if c.crosswalk then [walk] else []) ++
    (match c.line with | some mk => [stopLine mk] | none => [])

def devicesOf (c : Setup) : List Device :=
  if c.sign then [Build.sign 50 .yieldSign c.governs] else []

/-- A trace: the subject's (y cm, speed cm/s) per second, the other road users per instant. -/
def mkTrace (c : Setup) (subject : List (Int × Int)) (others : Nat → List RoadUser) : Trace :=
  Build.trace subject.length 0 (Units.seconds 1) fun k t =>
    let p := subject.getD k (0, 0)
    Build.scene t (some 1) (subj p.1 p.2 :: others k) (structuresOf c) (devicesOf c)

/-- A cross-street car on y = 2 heading east at `v` cm/s, at x = `x0` cm at instant `k0`. -/
def crossCar (x0 v : Int) (k0 : Nat) : Nat → List RoadUser := fun k =>
  [car 2 (cm (x0 + v * ((k : Int) - (k0 : Int)))) (m 2) Build.east (cm v)]

def nobody : Nat → List RoadUser := fun _ => []

-- Subject motions (y cm, speed cm/s), one sample a second.
/-- 4 m/s throughout; the front enters the crosswalk at the last sample. -/
def forbidM : List (Int × Int) := [(-1800, 400), (-1400, 400), (-1000, 400), (-600, 400)]
/-- Halts with its front 1 m short of the crosswalk, waits, then enters it. -/
def permitM : List (Int × Int) :=
  [(-1800, 400), (-1400, 400), (-1000, 400), (-800, 0), (-800, 0), (-800, 0), (-750, 100), (-500, 400)]
/-- Slows to 2 m/s and enters the crosswalk. -/
def idleM : List (Int × Int) := [(-1800, 400), (-1400, 400), (-1000, 400), (-700, 200), (-500, 200)]
/-- Begins 3 m short of the crosswalk, halts, enters. -/
def histM : List (Int × Int) := [(-1000, 400), (-800, 0), (-800, 0), (-800, 0), (-750, 100), (-500, 400)]
/-- 4 m/s throughout; the front enters the intersection at the last sample. -/
def lineViolM : List (Int × Int) := [(-1700, 400), (-1300, 400), (-900, 400), (-500, 400), (-100, 400)]
/-- Halts with its front 0.5 m short of the stop line, then enters the intersection. -/
def lineOkM : List (Int × Int) :=
  [(-1600, 400), (-1200, 400), (-800, 400), (-500, 200), (-400, 0), (-400, 0), (-350, 100), (-100, 400)]
/-- Halts with its front 1 m short of the intersection, then enters it. -/
def edgeOkM : List (Int × Int) :=
  [(-1500, 400), (-1100, 400), (-700, 400), (-400, 200), (-300, 0), (-300, 0), (-250, 100), (0, 400)]

/-- The forbid conflict: a car on lane 11 at 7 m/s, at x = -12 when the subject enters. -/
def forbidOthers : Nat → List RoadUser := crossCar (-1200) 700 3

/-- `forbid` (violated): A car approaches on a lane governed by a yield sign, its entrance marked by a crosswalk; a car on the cross street, on a carrier entering x, is predicted to come within one metre of it within two seconds; the car enters the crosswalk at 4 m/s without having been at rest. -/
def forbidTrace : Trace := mkTrace {} forbidM forbidOthers

/-- `permit` (compliant): The same conflict; the car halts one metre short of the crosswalk, lets the cross-street car pass, then proceeds. -/
def permitTrace : Trace := mkTrace {} permitM (crossCar (-900) 400 2)

/-- `idle` (not_applicable): The same yield-sign approach with no other road user in the scene; the car slows and enters without halting. -/
def idleTrace : Trace := mkTrace {} idleM nobody

/-- `blind` (unknown): The conflict of the forbid scenario, with the subject's speed unobserved from the approach start to the entry. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (violated): No crosswalk marks the lane but a pavement stop line does; the cross-street conflict holds and the car crosses the line and enters x without halting. -/
def branch_1Trace : Trace :=
  mkTrace { crosswalk := false, line := some .pavement } lineViolM (crossCar (-1025) 700 3)

/-- `history_boundary` (compliant): The recording begins with the car inside the crosswalk's stopping zone while a cross-street car is in conflict; the car comes to rest short of the crosswalk, then enters it once the conflict has passed. The approach start lies before the recording, but the recorded halt decides the duty met. -/
def history_boundaryTrace : Trace := mkTrace {} histM (crossCar (-900) 400 0)

/-- `purpose_device_instruction_on` (violated): A car on a lane governed by a yield sign, its entrance marked by a crosswalk, a cross-street car in conflict with it, enters the crosswalk without having been at rest on the approach. -/
def purpose_device_instruction_onTrace : Trace := mkTrace {} forbidM forbidOthers

/-- `purpose_device_instruction_off` (not_applicable): The same scenes with the yield sign removed. -/
def purpose_device_instruction_offTrace : Trace := mkTrace { sign := false } forbidM forbidOthers

/-- `branch_2` (violated): the only conflict is a car inside the intersection, on no approach,
    heading west at 2 m/s; the subject enters the crosswalk without halting. -/
def branch_2Trace : Trace :=
  mkTrace {} forbidM fun k => [car 2 (cm (600 - 200 * ((k : Int) - 3))) (m 2) Build.west (cm 200)]

/-- `branch_3` (violated): the only conflict is a pedestrian walking east in the crosswalk; the
    subject enters the crosswalk without halting. -/
def branch_3Trace : Trace :=
  mkTrace {} forbidM fun k =>
    [Build.user 3 [.pedestrian] (cm (50 + 200 * ((k : Int) - 3)), cm (-300)) Build.east (cm 200) (cm 30, cm 30, cm 90)]

/-- `branch_4` (violated): the yield sign governs the intersection, not the lane; forbid otherwise. -/
def branch_4Trace : Trace := mkTrace { governs := [20] } forbidM forbidOthers

/-- `branch_5` (compliant): a pavement stop line marks the lane, no crosswalk; the subject halts
    0.5 m short of the line while the cross-street car passes, then enters the intersection. -/
def branch_5Trace : Trace :=
  mkTrace { crosswalk := false, line := some .pavement } lineOkM (crossCar (-800) 400 2)

/-- `branch_6` (violated): only a stop line indicated by a sign marks the lane, so the place is the
    intersection's edge; the subject enters the intersection at 4 m/s in conflict. -/
def branch_6Trace : Trace :=
  mkTrace { crosswalk := false, line := some .sign } lineViolM (crossCar (-1025) 700 3)

/-- `branch_7` (compliant): as branch_6, the subject halts 1 m short of the intersection while the
    cross-street car passes, then enters. -/
def branch_7Trace : Trace :=
  mkTrace { crosswalk := false, line := some .sign } edgeOkM (crossCar (-700) 400 2)

/-- `branch_8` (not_applicable): the conflict of permit while the subject halts 1 m short of the
    crosswalk; it then backs out 6 m short (a new approach starts), and enters the crosswalk with no
    conflict on that approach. -/
def branch_8Trace : Trace :=
  mkTrace {} [(-1800, 400), (-1400, 400), (-1000, 400), (-800, 0), (-800, 0), (-900, -200),
    (-1150, -300), (-1300, 0), (-1200, 200), (-900, 400), (-500, 400)] (crossCar (-900) 400 2)

/-- `branch_9` (not_applicable): as branch_8 at a pavement stop line: halt 0.5 m short of the line
    in conflict, back out 5.5 m short, enter the intersection with no conflict. -/
def branch_9Trace : Trace :=
  mkTrace { crosswalk := false, line := some .pavement } [(-1600, 400), (-1200, 400), (-800, 400),
    (-500, 200), (-400, 0), (-500, -200), (-750, -300), (-900, 0), (-800, 200), (-500, 400),
    (-100, 400)] (crossCar (-800) 400 2)

/-- `branch_10` (not_applicable): as branch_8 at the intersection's edge (a sign-indicated stop
    line only): halt 1 m short in conflict, back out 6 m short, enter with no conflict. -/
def branch_10Trace : Trace :=
  mkTrace { crosswalk := false, line := some .sign } [(-1500, 400), (-1100, 400), (-700, 400),
    (-400, 200), (-300, 0), (-400, -200), (-650, -300), (-800, 0), (-700, 200), (-400, 400),
    (0, 400)] (crossCar (-700) 400 2)

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484A_450_3"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.speed"]
  , witness "branch_1" branch_1Trace .violated
  , witness "history_boundary" history_boundaryTrace .compliant (boundary := "the approach start (the car's last observation outside the crosswalk's stopping zone upstream) lies before the first observation of the recording")
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .notApplicable
  , witness "branch_9" branch_9Trace .notApplicable
  , witness "branch_10" branch_10Trace .notApplicable ]

end TrafficSpecWitness.NRS_484A_450_3
