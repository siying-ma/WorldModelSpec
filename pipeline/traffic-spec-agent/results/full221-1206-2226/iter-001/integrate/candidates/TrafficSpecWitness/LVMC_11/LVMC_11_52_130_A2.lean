/-
  Witnesses for LVMC_11_52_130_A2.

  Geometry (the witness's own figures, none of them in the rule): a highway region (1) from
  x = -60 to 60 m, y = -5 to 10 m; an eastbound curb lane (2) from x = -60 to 15 m, y = 0 to 3.5 m,
  recorded as entering the intersection (5), x = 15 to 35 m; a fire-lane curb zone (3) along the
  curb, x = -30 to 14 m, y = 0 to 2 m. The subject (track 1) is a motor vehicle 4.5 m long and
  1.8 m wide, centred at y = 1.75 m, its doors closed. At x = -10 m its body spans x = -12.25 to
  -7.75; at x = 11 m (the device branches) it spans x = 8.75 to 13.25, 1.75 m short of the
  intersection. Three instants, one second apart; the rule reads no history.

  Reading: p.halt_speed_tolerance 0.1 m/s (halts at 0, moves at 10 m/s);
  p.queue_standstill_gap 4 m (branch_1 gap 2 m); p.stop_point_tolerance 5 m (near marks 0.75 m,
  far marks 8.45 m or more, intersection 1.75 m).

  The rule-set operator `requiredBy .halt` ranges over one small member rule: a vehicle whose
  occupied travel region a flagger governs, showing stop, is required to halt (`flaggerHalt`).
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_130_A2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_130_A2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The member rule `requiredBy` reads in every witness: a flagger directing stop over a travel
    region a vehicle occupies requires it to halt. -/
def flaggerHalt : Rule :=
  { id := "W_LVMC_11_52_130_A2_FLAGGER_HALT"
    laws := []
    binders := [ { name := "s", cls := .atom "ru_aggregate" [.var "s", .lit "DEF-NRS-484A-320::vehicle"] [] } ]
    applicability :=
      .existsDevice (.lit "human_direction") "d"
        (.and (.atom "dev_human_direction_role" [.var "d", .lit "flagger"] [])
        (.and (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] [])
              (.existsRegion (.lit "travel_region") "r"
                (.and (.atom "dev_governs" [.var "d", .var "r"] [])
                      (.atom "rel_occupies" [.var "s", .var "r"] [])))))
    obligation := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"]
    cases := [ { name := "halt", kind := .requires .halt
                 shown := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"] } ] }

-- Structures
def highway : Structure := Build.rect 1 .highway (m (-60)) (m (-5)) (m 60) (m 10)
def curbLane : Structure :=
  Build.lane 2 [(m (-60), m 0), (m 15, m 0), (m 15, cm 350), (m (-60), cm 350)] Build.east
    (enters := some 5)
def fireLane : Structure := { Build.rect 3 .curbZone (m (-30)) (m 0) (m 14) (m 2) with curbKind := some .fireLane }
def loadingZone : Structure :=
  { Build.rect 3 .curbZone (m (-30)) (m 0) (m 14) (m 2) with curbKind := some .passengerLoading }
def intersection : Structure := Build.rect 5 .intersection (m 15) (m (-5)) (m 35) (m 10)
def base : List Structure := [highway, curbLane, fireLane, intersection]

def stopLineAt (x0 : Q) : Structure :=
  { Build.rect 4 .stopLine x0 (m 0) (Q.add x0 (cm 30)) (cm 350) with
      markedBy := some .pavement, entranceOf := [2], entranceObserved := true }
def crosswalkAt (x0 : Q) : Structure :=
  { Build.rect 6 .crosswalk x0 (m 0) (Q.add x0 (m 1)) (cm 350) with
      marked := some true, entranceOf := [2], entranceObserved := true }
def railCrossing : Structure := Build.rect 7 .railwayCrossing (m 16) (m (-5)) (m 20) (m 10)

-- Road users
def subjectAt (x : Q) (speed : Q) : RoadUser :=
  Build.withSignals (Build.user 1 [.motorVehicle] (x, cm 175) Build.east speed (cm 225, cm 90, cm 75))
    fun g => { g with doorsOpen := some [] }

/-- The subject at rest at x = -10 m, in the fire lane. -/
def haltedSubject : RoadUser := subjectAt (m (-10)) (Units.metresPerSecond 0)
/-- The subject at rest at x = 11 m, in the fire lane, 1.75 m short of the intersection. -/
def haltedNearJunction : RoadUser := subjectAt (m 11) (Units.metresPerSecond 0)

-- Devices
def stopSign : Device := Build.sign 10 .stopSign [2]
def redSignal : Device := Build.signal 11 [2] [.circularRed]
def officer (role : HumanRole) : Device :=
  { Build.device 12 .humanDirection [2] with humanRole := some role, humanIndication := some .stop }
def railDevice (lights : RailLights) (gate : GateState) : Device :=
  { Build.device 13 .railwaySignalOrGate [2] with railLights := some lights, gate := some gate }

def still (users : List RoadUser) (structures : List Structure) (devices : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => Build.scene t (some 1) users structures devices

/-- The subject drives east along the curb lane at 10 m/s from x = -25 m, in the fire lane at
    every instant. -/
def moving : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subjectAt (Q.add (m (-25)) (Q.mul (m 10) (Q.ofInt (Int.ofNat k)))) (Units.metresPerSecond 10) ]
      base []

/-- `forbid` (violated): at rest in the fire lane, nothing else in the scene. -/
def forbidTrace : Trace := still [haltedSubject] base []

/-- `permit` (compliant): drives through the fire lane at 10 m/s. -/
def permitTrace : Trace := moving

/-- `idle` (not_applicable): at rest at a passenger_loading curb zone, no fire lane. -/
def idleTrace : Trace := still [haltedSubject] [highway, curbLane, loadingZone, intersection] []

/-- `blind` (unknown): at rest at the fire lane; occupancy unobserved (masked). -/
def blindTrace : Trace := still [haltedSubject] base []

/-- `branch_1` (not_applicable): another motor vehicle at rest 2 m ahead in the subject's path. -/
def branch_1Trace : Trace :=
  still [ haltedSubject
        , Build.user 2 [.motorVehicle] (cm (-350), cm 175) Build.east (Units.metresPerSecond 0) (cm 225, cm 90, cm 75) ]
    base []

/-- `branch_2` (not_applicable): a police officer governing the curb lane directs stop. -/
def branch_2Trace : Trace := still [haltedSubject] base [officer .policeOfficer]

/-- `branch_3` (not_applicable): a flagger governing the curb lane directs stop; the member rule
    requires the halt (a5), and a flagger is no police officer (a6 does not hold). -/
def branch_3Trace : Trace := still [haltedSubject] base [officer .flagger]

/-- `branch_4` (not_applicable): a stop sign governs the curb lane; the subject halts 0.75 m before
    the lane's stop line. -/
def branch_4Trace : Trace := still [haltedNearJunction] (base ++ [stopLineAt (m 14)]) [stopSign]

/-- `branch_5` (not_applicable): a signal head showing circular red governs the curb lane; the
    subject halts 0.75 m before the lane's crosswalk. -/
def branch_5Trace : Trace := still [haltedNearJunction] (base ++ [crosswalkAt (m 14)]) [redSignal]

/-- `branch_6` (not_applicable): a stop sign governs the curb lane, which has no stop line and no
    crosswalk; the subject halts 1.75 m before the intersection. -/
def branch_6Trace : Trace := still [haltedNearJunction] base [stopSign]

/-- `branch_7` (violated): a stop sign governs the curb lane, whose stop line lies 8.45 m behind
    the subject: not the place the sign directs the halt. -/
def branch_7Trace : Trace := still [haltedNearJunction] (base ++ [stopLineAt (m 0)]) [stopSign]

/-- `branch_8` (violated): a stop sign governs the curb lane, whose crosswalk lies 8.75 m behind
    the subject: not the place the sign directs the halt. -/
def branch_8Trace : Trace := still [haltedNearJunction] (base ++ [crosswalkAt (m (-1))]) [stopSign]

/-- `branch_9` (not_applicable): a railway signal governing the curb lane flashes (gate up); the
    subject halts short of the level crossing. -/
def branch_9Trace : Trace :=
  still [haltedNearJunction] (base ++ [railCrossing]) [railDevice .flashing .up]

/-- `branch_10` (not_applicable): a railway gate governing the curb lane is down (lights dark);
    the subject halts short of the level crossing. -/
def branch_10Trace : Trace :=
  still [haltedNearJunction] (base ++ [railCrossing]) [railDevice .dark .down]

/-- `purpose_standing_or_parking_halt` (violated): the forbid situation, at rest, doors closed. -/
def purpose_standing_or_parking_haltTrace : Trace := still [haltedSubject] base []

/-- `purpose_standing_or_parking_move` (compliant): the same scene, the subject moving through. -/
def purpose_standing_or_parking_moveTrace : Trace := moving

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_52_130_A2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [flaggerHalt] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .notApplicable
  , witness "branch_7" branch_7Trace .violated
  , witness "branch_8" branch_8Trace .violated
  , witness "branch_9" branch_9Trace .notApplicable
  , witness "branch_10" branch_10Trace .notApplicable
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.LVMC_11_52_130_A2
