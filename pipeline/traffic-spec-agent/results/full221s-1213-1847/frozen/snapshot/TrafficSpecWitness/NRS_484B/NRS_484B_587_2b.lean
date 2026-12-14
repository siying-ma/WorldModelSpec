/-
  Witnesses for NRS_484B_587_2b.

  Geometry (every figure the witness's own, none in the rule): a carriageway running east (+x),
  x ∈ [-50, 150]. Looking east, left is north (+y).
    - lane 10, the through (marked traffic) lane: y ∈ [0, 3.5], direction east, right neighbour 11;
    - lane 11, the entrance/exit lane (`ramp_lane`): y ∈ [-2.5, 0], direction east, left neighbour 10;
      the line between them is lane 11's left marking and lane 10's right marking;
    - region 20, the controlled-access region: y ∈ [-10, 10] (absent from `idle`);
    - region 30, a paved shoulder right of lane 11: y ∈ [-5.5, -2.5] (exception witnesses only),
      governed by regulatory sign 40, `shoulder_use_permitted`, legend unconditional.
  The subject (track 1) heads east at 25 m/s; scenes at t = 0, 1, 2 s.
    Entering (half-width 1 m): centre y = -1.25 (lane 11 only), -0.5 (lanes 11 and 10: the body
    reaches lane 10 at t = 1 s), 1.75 (lane 10 only).
    Exiting (branch_7): the mirror, from lane 10 into lane 11 across lane 10's right marking.
    Wide body (half-width 1.5 m, exception witnesses): centre y = -2.0 (lane 11, shoulder),
    -1.25 (lane 11, shoulder and lane 10: the body reaches lane 10 while on the signed shoulder),
    1.75 (lane 10 only).
  Occupancy is derived from the polygons.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_587_2b
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_587_2b

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def x0 : Q := m (-50)
def x1 : Q := m 150

def rectPoly (ya yb : Q) : List Vec := [(x0, ya), (x1, ya), (x1, yb), (x0, yb)]

/-- The through lane 10, with its right marking. -/
def throughLane (right : MarkingType × MarkingColour) : Structure :=
  let l := Build.lane 10 (rectPoly (m 0) (cm 350)) Build.east none (some 11) (some 1) (some 2)
  { l with lane := l.lane.map fun li =>
      { li with markingLeft := some (.solid, .yellow), markingRight := some right } }

/-- Lane 11, an entrance/exit lane (or a plain lane, for `idle`), with its left marking. -/
def rampLane (isRamp : Bool) (left : MarkingType × MarkingColour) : Structure :=
  let l := Build.lane 11 (rectPoly (cm (-250)) (m 0)) Build.east (some 10) none (some 2) (some 2)
  { l with kind := (if isRamp then StructureKind.rampLane else StructureKind.lane),
           lane := l.lane.map fun li =>
             { li with markingLeft := some left, markingRight := some (.solid, .white) } }

def controlledAccess : Structure := Build.rect 20 .controlledAccess x0 (m (-10)) x1 (m 10)

def shoulder : Structure :=
  { Build.rect 30 .shoulder x0 (cm (-550)) x1 (cm (-250)) with paved := some true }

def shoulderSign : Device :=
  { Build.sign 40 .regulatorySign [30] with
      code := some .shoulderUsePermitted, conditions := some {} }

def civil : Env :=
  { civilTime := some { year := 2026, month := 6, day := 3, weekday := 2, minuteOfDay := 600 } }

def speed : Q := Units.metresPerSecond 25

/-- Centre y of the narrow body, entering lane 10 from lane 11. -/
def yEnter : Nat → Q
  | 0 => cm (-125)
  | 1 => cm (-50)
  | _ => cm 175

/-- Centre y of the narrow body, leaving lane 10 for lane 11. -/
def yExit : Nat → Q
  | 0 => cm 175
  | 1 => cm 50
  | _ => cm (-125)

/-- Centre y of the wide body, entering lane 10 from lane 11 while on the shoulder. -/
def yWide : Nat → Q
  | 0 => cm (-200)
  | 1 => cm (-125)
  | _ => cm 175

def car (classes : List RoadUserClass) (k : Nat) (y : Nat → Q) (halfWid : Q) : RoadUser :=
  Build.user 1 classes (Q.add (m 0) (Q.mul (m 25) (Q.ofInt k)), y k) Build.east speed
    (cm 250, halfWid, cm 75)

def noEmergency : DeclaredFact := Build.fact "fact.emergency_at_hand" [1] false
def noPermit : DeclaredFact := Build.fact "fact.emergency_vehicle_permit" [1] false

/-- A crossing scene: entering lane 10 from lane 11 (narrow body). -/
def crossTrace (isRamp ca : Bool) (rampLeft : MarkingType × MarkingColour)
    (facts : List DeclaredFact) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car [.motorVehicle] k yEnter (m 1) ]
      ([ throughLane (.solid, .white), rampLane isRamp rampLeft ] ++
        (if ca then [controlledAccess] else []))
      []
      (facts := facts)

/-- `forbid` (violated): On a controlled-access region a car in an acceleration lane (ramp lane) whose left marking is solid white moves into the adjacent through lane: its body reaches the through lane across the solid white line; no emergency is declared. -/
def forbidTrace : Trace := crossTrace true true (.solid, .white) [noEmergency, noPermit]

/-- `permit` (compliant): On a controlled-access region a car in an acceleration lane whose left marking is broken white moves into the adjacent through lane. -/
def permitTrace : Trace := crossTrace true true (.broken, .white) [noEmergency, noPermit]

/-- `idle` (not_applicable): A car changes lanes across a solid white line on an ordinary arterial road that is not a controlled-access region. -/
def idleTrace : Trace := crossTrace false false (.solid, .white) [noEmergency, noPermit]

/-- `blind` (unknown): On a controlled-access region a car moves from a ramp lane into the adjacent through lane; the lane markings are unobserved. -/
def blindTrace : Trace := crossTrace true true (.solid, .white) [noEmergency, noPermit]

/-- `branch_1` (not_applicable): As in forbid, but the source declares an emergency at hand for the car (fact.emergency_at_hand true). -/
def branch_1Trace : Trace :=
  crossTrace true true (.solid, .white) [Build.fact "fact.emergency_at_hand" [1] true, noPermit]

/-- A listed (or not) wide vehicle crossing the solid white line from the ramp lane into the
    through lane while its body overlaps the paved shoulder governed by the shoulder-use sign. -/
def shoulderTrace (u : Nat → RoadUser) (facts : List DeclaredFact) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ u k ]
      [ throughLane (.solid, .white), rampLane true (.solid, .white), controlledAccess, shoulder ]
      [ shoulderSign ]
      (env := civil)
      (facts := facts)

/-- `branch_2` (compliant): an authorized emergency vehicle on the signed paved shoulder. -/
def branch_2Trace : Trace :=
  shoulderTrace (fun k => car [.motorVehicle, .emergencyVehicle] k yWide (cm 150))
    [noEmergency, noPermit]

/-- `branch_3` (compliant): a vehicle holding the declared emergency-vehicle permit on the signed shoulder. -/
def branch_3Trace : Trace :=
  shoulderTrace (fun k => car [.motorVehicle] k yWide (cm 150))
    [noEmergency, Build.fact "fact.emergency_vehicle_permit" [1] true]

/-- `branch_4` (compliant): a traffic incident management vehicle on the signed shoulder. -/
def branch_4Trace : Trace :=
  shoulderTrace (fun k =>
      { car [.motorVehicle, .officialVehicle] k yWide (cm 150) with
          officialKind := some .incidentManagement })
    [noEmergency, noPermit]

/-- `branch_5` (compliant): a tow car on the signed shoulder. -/
def branch_5Trace : Trace :=
  shoulderTrace (fun k => car [.motorVehicle, .towCar] k yWide (cm 150))
    [noEmergency, noPermit]

/-- `branch_6` (compliant): a public transit motor bus on the signed shoulder. -/
def branch_6Trace : Trace :=
  shoulderTrace (fun k => car [.motorVehicle, .bus, .transitBus] k yWide (cm 150))
    [noEmergency, noPermit]

/-- `branch_7` (violated): a car leaves the through lane into the exit lane on its right across
    the solid white right marking of the through lane. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car [.motorVehicle] k yExit (m 1) ]
      [ throughLane (.solid, .white), rampLane true (.solid, .white), controlledAccess ]
      []
      (facts := [noEmergency, noPermit])

/-- `branch_8` (violated): an ordinary car (no listed class) crossing while on the signed shoulder. -/
def branch_8Trace : Trace :=
  shoulderTrace (fun k => car [.motorVehicle] k yWide (cm 150))
    [noEmergency, noPermit]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_587_2b"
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
  , witness "blind" blindTrace (.unknown []) ["st.lane_marking"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .violated
  , witness "branch_8" branch_8Trace .violated ]

end TrafficSpecWitness.NRS_484B_587_2b
