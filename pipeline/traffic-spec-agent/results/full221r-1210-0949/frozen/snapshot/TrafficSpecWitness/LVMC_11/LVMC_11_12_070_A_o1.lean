/-
  Witnesses for LVMC_11_12_070_A_o1.

  Geometry (every figure is the witness's own and appears nowhere in the rule):
    - highway 10 (the through highway h), east–west, x ∈ [-100, 100], y ∈ [-10, 10];
    - highway 11 (a minor way), north–south, x ∈ [-10, 10], y ∈ [-100, 100];
    - intersection 20, x ∈ [-10, 10], y ∈ [-10, 10], lying on both ways;
    - lane 30, northbound on way 11, x ∈ [0, 10], y ∈ [-100, -10], entering 20 (the minor approach c);
    - lane 31, eastbound on way 10, x ∈ [-100, -10], y ∈ [-10, 0], entering 20 (an approach of h).
    - device 1: a stop sign governing lane 30 (so h, whose approach no device governs, has priority);
    - device 2 (forbid, permit, blind): a school crossing guard directing lane 30 to stop.
    - branch_2 only: lane 30 replaced by roadway segment 40 (x ∈ [0, 10], y ∈ [-35, -10], entering
      20) fed by lane 33 (y ∈ [-100, -35], entering no intersection); stop sign and guard govern 40.
  The subject (track 1) is a motor vehicle, half-extent 2 m × 1 m × 1 m; three instants 1 s apart.
  Moving: 5 m/s (tolerance 0.1 m/s broken by a wide margin); at rest: 0 m/s.
  The rule-set member is a small rule standing for NRS_484B_350_1a: a vehicle on a lane a school
  crossing guard governs while the guard shows stop is required to halt.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_12_070_A_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_12_070_A_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The library stand-in: a guard's stop direction governing a lane s occupies requires a halt. -/
def guardRule : Rule :=
  { id := "NRS_484B_350_1a"
    laws := ["NRS-484B-350-1(a)"]
    binders := [ { name := "s", cls := .tt } ]
    applicability :=
      .existsDevice (.lit "human_direction") "d"
        (.existsRegion (.lit "travel_region") "c"
          (.and (.atom "rel_occupies" [.var "s", .var "c"] [])
            (.and (.atom "dev_governs" [.var "d", .var "c"] [])
              (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] []))))
    obligation := .cmp (.measure "kin_speed" [.var "s"]) .le (.param "p.halt_speed_tolerance")
    cases :=
      [ { name := "guard_stop"
          kind := .requires .halt
          shown := .cmp (.measure "kin_speed" [.var "s"]) .le (.param "p.halt_speed_tolerance") } ] }

def hThrough : Structure := Build.rect 10 .highway (m (-100)) (m (-10)) (m 100) (m 10)
def hMinor : Structure := Build.rect 11 .highway (m (-10)) (m (-100)) (m 10) (m 100)
def xInt : Structure :=
  { Build.rect 20 .intersection (m (-10)) (m (-10)) (m 10) (m 10) with ways := some [10, 11] }
def laneMinor : Structure :=
  { Build.lane 30 [(m 0, m (-100)), (m 10, m (-100)), (m 10, m (-10)), (m 0, m (-10))] Build.north
      (enters := some 20) with ways := some [11] }
def laneThrough : Structure :=
  { Build.lane 31 [(m (-100), m (-10)), (m (-10), m (-10)), (m (-10), m 0), (m (-100), m 0)] Build.east
      (enters := some 20) with ways := some [10] }

def structures : List Structure := [hThrough, hMinor, xInt, laneMinor, laneThrough]

def stopSign : Device := Build.sign 1 .stopSign [30]
def guard : Device :=
  { Build.device 2 .humanDirection [30] with
      humanRole := some .schoolCrossingGuard
      humanIndication := some .stop }

/-- s northbound on lane 30 at speed `v` (moves 5 m per second when moving). -/
def onMinor (k : Nat) (v : Q) (moving : Bool) : RoadUser :=
  let y : Int := if moving then -40 + 5 * (Int.ofNat k) else -30
  Build.user 1 [.motorVehicle] (m 5, m y) Build.north v (m 2, m 1, m 1)

/-- `forbid` (violated): s occupies a lane c of a minor way that enters intersection x; a stop sign governs c and no device governs the approaches of highway h into x, so h is the priority way at x. A school crossing guard whose direction governs c has shown stop throughout the immediate-stop window, so a requires-halt case of NRS_484B_350_1a holds for s; s keeps moving on c. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ onMinor k (Units.metresPerSecond 5) true ]
      structures
      [ stopSign, guard ]

/-- `permit` (compliant): Same scene and guard direction; s is at rest on c. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ onMinor k Q.zero false ]
      structures
      [ stopSign, guard ]

/-- `idle` (not_applicable): s occupies a lane lying on h itself that enters x: s is not at the entrance to the through highway. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m (-40 + 5 * (Int.ofNat k)), m (-5)) Build.east
          (Units.metresPerSecond 5) (m 2, m 1, m 1) ]
      structures
      [ stopSign, guard ]

/-- `blind` (unknown): Same as forbid but the speed of s is not observed, so whether it is at rest is unknown. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): s at the entrance moves on c while no rule of the library requires it to halt (no guard, no other case): the Code requires no stop there, so the duty is met. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ onMinor k (Units.metresPerSecond 5) true ]
      structures
      [ stopSign ]

/-- The minor approach recorded without lanes: a roadway segment 40 (x ∈ [0, 10], y ∈ [-35, -10])
    entering 20, fed by lane 33 (x ∈ [0, 10], y ∈ [-100, -35]) which enters no intersection. -/
def segMinor : Structure :=
  { Build.rect 40 .roadway (m 0) (m (-35)) (m 10) (m (-10)) with
      lane := some { direction := some Build.north, entersIntersection := some 20 }
      ways := some [11] }
def laneFeeder : Structure :=
  { Build.lane 33 [(m 0, m (-100)), (m 10, m (-100)), (m 10, m (-35)), (m 0, m (-35))] Build.north
      (leadsTo := some [40]) (entersNone := true) with ways := some [11] }

/-- `branch_2` (violated): s straddles the end of lane 33, which enters no intersection, and the
    roadway segment 40, which enters x off h; no lane s occupies enters x, so 40 is its approach
    carrier; a stop sign and the guard's stop govern 40 and s keeps moving (1 m/s). -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m 5, m (-36 + Int.ofNat k)) Build.north
          (Units.metresPerSecond 1) (m 2, m 1, m 1) ]
      [hThrough, hMinor, xInt, laneThrough, segMinor, laneFeeder]
      [ Build.sign 1 .stopSign [40]
      , { Build.device 2 .humanDirection [40] with
            humanRole := some .schoolCrossingGuard
            humanIndication := some .stop } ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_12_070_A_o1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [guardRule] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.speed"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .violated ]

end TrafficSpecWitness.LVMC_11_12_070_A_o1
