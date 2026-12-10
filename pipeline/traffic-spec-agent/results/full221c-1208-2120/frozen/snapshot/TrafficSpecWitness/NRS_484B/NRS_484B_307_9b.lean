/-
  Witnesses for NRS_484B_307_9b.

  Geometry (metres, +x east, +y north; a configuration may mirror every x coordinate, heading x
  component and yaw rate, which turns a right turn into a left turn):
    - ways w1 (north–south, x ∈ [-4, 4], y ∈ [-40, 48]) and w2 (east–west, x ∈ [-44, 44],
      y ∈ [0, 8]);
    - intersection X: x ∈ [-4, 4], y ∈ [0, 8], on both ways;
    - c_nb: northbound approach lane x ∈ [0, 4], y ∈ [-40, 0], entering X, on w1;
    - c_nbx: northbound exit lane x ∈ [0, 4], y ∈ [8, 48], entering no intersection, on w1;
    - c_eb: eastbound approach lane x ∈ [-44, -4], y ∈ [0, 4], entering X, on w2 (the
      intersecting way);
    - c_ebx: eastbound exit lane x ∈ [4, 44], y ∈ [0, 4], entering no intersection, on w2;
    - stop line sl: x ∈ [0, 4], y ∈ [-3, -2.8], marking c_nb's entrance; crosswalk cw:
      x ∈ [-4, 4], y ∈ [-2.5, 0], marking c_nb's entrance;
    - head h1 governs c_nb: circular_red with a green arrow (left unless stated) throughout;
      head g2 governs c_eb: circular_green at k = 1 and k = 3, circular_red otherwise (two rises).
  Instants every 50 ms (k = 0, 1, …). The subject (track 1, a motorcycle, half-length 1 m) is at
  rest at (2, -4.2) for k ≤ 4, its front 0.2 m short of the stop line: the wait is complete at
  k = 3. From k = 5 it moves north at 20 m/s (1 m per instant): it enters X at k = 8 and, going
  straight, leaves it at k = 18. Turning, it yaws −600 deg/s at k = 9, 10, 11 (−90° in all) and
  leaves X eastwards at k = 12. A pedestrian (track 2) walks west at 1.5 m/s in cw at y = -2,
  from x = 3.5; a car (track 3) crosses X eastwards at 5 m/s at y = 2, in s's path.
  Reading values used for the margins: clearances 2.5 m / 3 m, horizons 3 s, response
  deceleration 1.5 m/s², halt tolerance 0.1 m/s, stop-point tolerance 5 m, turn 45°.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_9b
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_9b

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mm (n : Int) : Q := Units.millimetres n

-- Binders ↦ tracks: s ↦ 1

/-- A witness configuration. -/
structure Cfg where
  cls : List RoadUserClass := [.motorcycle]
  halfLen : Q := Units.metres 1
  halfWid : Q := Units.centimetres 40
  arrow : ArrowDir := .left
  mir : Bool := false
  turn : Bool := false
  sign : Option (SignCode × RegionId) := none
  ped : Bool := false
  car : Bool := false
  brakeAt : Option Nat := none

def fx (c : Cfg) (q : Q) : Q := if c.mir then Q.neg q else q
def pt (c : Cfg) (x y : Q) : Vec := (fx c x, y)
def hd (c : Cfg) (h : Vec) : Vec := (fx c h.1, h.2)
def box (c : Cfg) (x0 y0 x1 y1 : Q) : List Vec :=
  [pt c x0 y0, pt c x1 y0, pt c x1 y1, pt c x0 y1]

/-- Region ids: the ways, the intersection, the lanes, the marks. -/
def w1 : RegionId := 1
def w2 : RegionId := 2
def rX : RegionId := 10
def cNb : RegionId := 11
def cNbx : RegionId := 12
def cEb : RegionId := 13
def cEbx : RegionId := 14
def rSl : RegionId := 15
def rCw : RegionId := 16
/-- Device ids: c_nb's head, c_eb's head, the regulatory sign. -/
def dH1 : DeviceId := 21
def dG2 : DeviceId := 22
def dSg : DeviceId := 23

def structures (c : Cfg) : List Structure :=
  [ { Build.region rX .intersection (box c (m (-4)) (m 0) (m 4) (m 8)) with ways := some [w1, w2] }
  , { Build.lane cNb (box c (m 0) (m (-40)) (m 4) (m 0)) Build.north (enters := some rX) with
        ways := some [w1] }
  , { Build.lane cNbx (box c (m 0) (m 8) (m 4) (m 48)) Build.north (entersNone := true) with
        ways := some [w1] }
  , { Build.lane cEb (box c (m (-44)) (m 0) (m (-4)) (m 4)) (hd c Build.east) (enters := some rX) with
        ways := some [w2] }
  , { Build.lane cEbx (box c (m 4) (m 0) (m 44) (m 4)) (hd c Build.east) (entersNone := true) with
        ways := some [w2] }
  , { Build.region rSl .stopLine (box c (m 0) (cm (-300)) (m 4) (cm (-280))) with
        entranceOf := [cNb], entranceObserved := true, markedBy := some .pavement }
  , { Build.region rCw .crosswalk (box c (m (-4)) (cm (-250)) (m 4) (m 0)) with
        entranceOf := [cNb], entranceObserved := true, marked := some true }
  , Build.region w1 .highway (box c (m (-4)) (m (-40)) (m 4) (m 48))
  , Build.region w2 .highway (box c (m (-44)) (m 0) (m 44) (m 8)) ]

def devices (c : Cfg) (k : Nat) : List Device :=
  [ Build.signal dH1 [cNb] [.circularRed, .greenArrow c.arrow]
  , Build.signal dG2 [cEb] (if k == 1 || k == 3 then [.circularGreen] else [.circularRed]) ]
  ++ (match c.sign with
      | some (code, r) => [{ Build.sign dSg .regulatorySign [r] with code := some code, conditions := some {} }]
      | none => [])

/-- The subject's position, heading, speed and yaw rate at instant k (before mirroring). -/
def motion (c : Cfg) (k : Nat) : Vec × Vec × Q × Q :=
  let y0 : Q := Q.sub (cm (-320)) c.halfLen
  if k ≤ 4 then ((m 2, y0), Build.north, Q.zero, Q.zero)
  else if !c.turn || k ≤ 8 then
    ((m 2, Q.add y0 (m ((k : Int) - 4))), Build.north, Units.metresPerSecond 20, Q.zero)
  else if k == 9 then
    ((cm 260, cm 50), (Units.ratio 3 5, Units.ratio 4 5), Units.metresPerSecond 20, Units.degrees (-600))
  else if k == 10 then
    ((cm 340, m 1), (Units.ratio 4 5, Units.ratio 3 5), Units.metresPerSecond 20, Units.degrees (-600))
  else if k == 11 then
    ((cm 430, cm 120), Build.east, Units.metresPerSecond 20, Units.degrees (-600))
  else
    ((Q.add (cm 430) (m ((k : Int) - 11)), cm 120), Build.east, Units.metresPerSecond 20, Q.zero)

def subjectAt (c : Cfg) (k : Nat) : RoadUser :=
  let (p, h, v, yaw) := motion c k
  let a : Q := if c.brakeAt == some k then Units.metresPerSecondSq (-3) else Q.zero
  Build.withKin (Build.user 1 c.cls (pt c p.1 p.2) (hd c h) v (c.halfLen, c.halfWid, cm 70))
    (fun kn => { kn with yawRate := some (fx c yaw), accelLongitudinal := some a })

/-- A pedestrian walking west in the crosswalk across c_nb, ahead of the subject. -/
def pedAt (k : Nat) : RoadUser :=
  Build.withKin
    (Build.user 2 [.pedestrian] (mm (3500 - 75 * (k : Int)), m (-2)) Build.west (Units.ratio 3 2)
      (cm 25, cm 25, cm 90))
    (fun kn => { kn with accelLongitudinal := some Q.zero, yawRate := some Q.zero })

/-- A car crossing X eastwards in the subject's path. -/
def carAt (k : Nat) : RoadUser :=
  Build.withKin
    (Build.user 3 [.motorVehicle] (mm (-550 + 250 * (k : Int)), m 2) Build.east (Units.metresPerSecond 5)
      (cm 220, cm 90, cm 75))
    (fun kn => { kn with accelLongitudinal := some Q.zero, yawRate := some Q.zero })

def envC : Env :=
  { civilTime := some { year := 2026, month := 3, day := 4, weekday := 2, minuteOfDay := 600 } }

def sceneAt (c : Cfg) (k : Nat) (t : Timestamp) : Scene :=
  Build.scene t (some 1)
    ([subjectAt c k] ++ (if c.ped then [pedAt k] else []) ++ (if c.car then [carAt k] else []))
    (structures c) (devices c k) (env := envC)

def traceOf (c : Cfg) (n : Nat) : Trace :=
  Build.trace n 0 (Units.milliseconds 50) fun k t => sceneAt c k t

/-- `permit` (compliant): A motorcycle halts at c's stop line under circular_red with green_arrow(left), waits while the intersecting way's heads turn green twice and c's head never changes, then with no pedestrian or other traffic present proceeds straight through x. -/
def permitTrace : Trace := traceOf {} 19

/-- `idle` (not_applicable): A passenger car (no class of the subject) waits at c under circular_red with green_arrow(left). The car carries no class the subject's aggregates include or leave unresolved. -/
def idleTrace : Trace := traceOf { cls := [], halfLen := cm 220, halfWid := cm 90 } 5

/-- `blind` (unknown): As permit, but the state of c's head is not observed. -/
def blindTrace : Trace := permitTrace

/-- The motorcycle turns right (opposite the left arrow) through X; a no_right_turn sign governs c_nb. -/
def signRightTrace : Trace := traceOf { turn := true, sign := some (.noRightTurn, cNb) } 13

/-- Mirrored: the head shows green_arrow(right), the motorcycle turns left; a no_left_turn sign governs X. -/
def signLeftTrace : Trace :=
  traceOf { turn := true, mir := true, arrow := .right, sign := some (.noLeftTurn, rX) } 13

/-- The motorcycle turns right (opposite the left arrow) with no sign. -/
def turnTrace : Trace := traceOf { turn := true } 13

/-- The head shows circular_red with green_arrow(u_turn). -/
def uTurnArrowTrace : Trace := traceOf { arrow := .uTurn } 5

/-- A pedestrian crosses in cw ahead of the motorcycle. -/
def pedTrace : Trace := traceOf { ped := true } 7

/-- A car crosses X in the motorcycle's path; the motorcycle brakes at k = 6 only. -/
def carTrace : Trace := traceOf { car := true, brakeAt := some 6 } 7

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (window : Option (Timestamp × Timestamp) := none) : Scenario :=
  { name := name
    rule := "NRS_484B_307_9b"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := window
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.traffic_signal"]
    -- branch_1: inside X (k = 12), still under the unchanged red with the arrow: compliant.
  , witness "branch_1" permitTrace .compliant (window := some (600, 600))
    -- branch_2: at the observation the motorcycle leaves X straight (k = 18): compliant.
  , witness "branch_2" permitTrace .compliant (window := some (900, 900))
    -- branch_3: leaving X after a right turn, a no_right_turn sign governing c_nb: not applicable.
  , witness "branch_3" signRightTrace .notApplicable (window := some (600, 600))
    -- branch_4: mirrored, leaving X after a left turn, a no_left_turn sign governing X: not applicable.
  , witness "branch_4" signLeftTrace .notApplicable (window := some (600, 600))
    -- branch_5: the same mirrored trace with green_arrow(right), halted after the wait (k = 4): compliant.
  , witness "branch_5" signLeftTrace .compliant (window := some (200, 200))
    -- branch_6: circular_red with green_arrow(u_turn), the wait complete: compliant.
  , witness "branch_6" uTurnArrowTrace .compliant
    -- branch_7: a pedestrian in the crosswalk approaches while the motorcycle is at rest (k = 4): compliant.
  , witness "branch_7" pedTrace .compliant (window := some (200, 200))
    -- branch_8: the motorcycle moves off towards the pedestrian without braking (k = 5): not applicable.
  , witness "branch_8" pedTrace .notApplicable (window := some (250, 250))
    -- branch_9: a car in X in the motorcycle's path, the motorcycle not braking (k = 5): not applicable.
  , witness "branch_9" carTrace .notApplicable (window := some (250, 250))
    -- branch_10: the same, the motorcycle braking at 3 m/s² (k = 6): compliant.
  , witness "branch_10" carTrace .compliant (window := some (300, 300))
    -- branch_11: a right turn opposite the left arrow with no sign, read at leaving X: compliant.
  , witness "branch_11" turnTrace .compliant (window := some (600, 600)) ]

end TrafficSpecWitness.NRS_484B_307_9b
