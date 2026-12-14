/-
  Witnesses for NRS_484B_473_2.

  Geometry: a highway region 100 m long and 20 m wide, x ∈ [-50, 50], y ∈ [-10, 10]. Car s
  (track 1, a motor vehicle, half-extent 2.5 m × 1 m × 0.75 m) heads east at y = -7, by the
  south edge, wholly inside the highway. Parked scenes have it at speed 0 (far under the
  halt-speed tolerance) with no door open; `branch_1` drives it at 15 m/s; `branch_3` has it at
  rest with the curb door open for 1300 s, longer than the 1200 s commercial loading dwell, at
  observations 10 s apart, judged over its last 50 s. Darkness is observed in every scene (true
  but in `idle`). The rule-set operator `lawful (purpose standing_or_parking)` ranges over one
  member: a no-parking curb-zone rule; no curb zone is built, so it is engaged nowhere and s is
  lawfully parked. Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_473_2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_473_2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The set member `lawful (purpose standing_or_parking)` ranges over: no stopping at rest in a
    no-parking curb zone the road user occupies. -/
def memberNoParkingZone : Rule :=
  { id := "member_no_parking_curb_zone"
    laws := ["member"]
    binders := [ { name := "s", cls := .tt } ]
    applicability :=
      .existsRegion (.lit "curb_zone") "z"
        (.and (.atom "rel_occupies" [.var "s", .var "z"] [])
              (.atom "st_curb_zone_kind" [.var "z", .lit "no_parking"] []))
    obligation := .not (.derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"])
    purposes := [.standingOrParking] }

def highway : Structure := Build.rect 100 .highway (m (-50)) (m (-10)) (m 50) (m 10)

/-- Car s at the south edge, heading east, at the given speed, with the given lamps and doors. -/
def car (speed : Q) (lamp : HeadlampState) (doors : List DoorSide) : RoadUser :=
  Build.withSignals (Build.user 1 [.motorVehicle] (m 0, m (-7)) Build.east speed (cm 250, m 1, cm 75))
    fun g => { g with headlamp := some lamp, positionLamp := some true, doorsOpen := some doors }

def sceneOf (t : Timestamp) (u : RoadUser) (dark : Bool) : Scene :=
  Build.scene t (some 1) [u] [highway] [] (env := { darkness := some dark })

/-- `forbid` (violated): At night (darkness), car s stands at rest with doors closed at a curb of a highway where no parking or standing rule restricts it, its headlamps on high beam. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => sceneOf t (car Q.zero .highBeam []) true

/-- `permit` (compliant): Same scene, headlamps on low beam. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => sceneOf t (car Q.zero .lowBeam []) true

/-- `idle` (not_applicable): Same parked car with headlamps on high beam in daylight (no darkness). -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => sceneOf t (car Q.zero .highBeam []) false

/-- `blind` (unknown): As forbid, but the headlamp state is not observed. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (not_applicable): At night, car s on high beam drives along the highway at 15 m/s. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf t
      (Build.withKin (car (Units.metresPerSecond 15) .highBeam [])
        fun kin => { kin with position := some (m (15 * (Int.ofNat k) - 20), m (-7)) })
      true

/-- `branch_2` (not_applicable): At night, car s parked with headlamps off and only its position lamps lit. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => sceneOf t (car Q.zero .off []) true

/-- `branch_3` (violated): at night, car s at rest on the highway with its curb door open for
    1300 s (no longer temporary loading), headlamps on high beam: parked by the dwell limb. -/
def branch_3Trace : Trace :=
  Build.trace 131 0 (Units.seconds 10) fun _k t => sceneOf t (car Q.zero .highBeam [.curb]) true

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (window : Option (Timestamp × Timestamp) := none) : Scenario :=
  { name := name
    rule := "NRS_484B_473_2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := window
    boundary := boundary
    setMembers := [memberNoParkingZone] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["sig.headlamp"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .violated (window := some (1250000, 1300000)) ]

end TrafficSpecWitness.NRS_484B_473_2
