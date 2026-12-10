/-
  Witnesses for LVMC_11_52_130_A10.

  Geometry (the witness's own figures, none of them in the rule): a straight east-west street.
  Highway 10 spans x ∈ [-60, 60], y ∈ [-6, 16]; its road edge (curb) 11 is the strip
  y ∈ [-0.2, 0] lying on it; roadway 12 (a travel region) spans y ∈ [0, 10]. Every vehicle heads
  east. Cars are 4.5 m × 1.8 m. v (track 2) stands with its centre at y = 1.2, its right side
  0.3 m from the curb (edge offset -1.2 m); s (track 1) stands abreast at y = 3.5, 0.5 m from v on
  its street side (left). Other traffic is track 3 and 4, devices 40-45, marks 20-21. Each trace
  holds three observations 0.25 s apart; moving bodies move consistently with their speeds.

  Against the reading: v's edge offset 1.2 m ≤ 1.5 m; the gap 0.5 m ≤ 3.0 m; a halted s reads
  0 m/s ≤ 0.1 m/s; a stop mark 0.75 m ≤ 5 m away; a queue gap of 2.5 m ≤ 4 m; an approach from
  behind to centre distance 0 m < 2.5 m within 2.0-2.5 s ≤ 3 s.

  `requiredBy halt` ranges over one small member rule written here: a school crossing guard's stop
  governing a travel region the subject occupies requires it to halt.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_130_A10
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_130_A10

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mm (n : Int) : Q := Units.millimetres n

-- Binders ↦ tracks: s ↦ 1

def carExt : Q × Q × Q := (cm 225, cm 90, cm 75)

def car (id : TrackId) (x y : Q) (speed : Q) : RoadUser :=
  Build.user id [.motorVehicle] (x, y) Build.east speed carExt

/-- v at rest at the curb. -/
def vAtCurb : RoadUser := car 2 Q.zero (cm 120) Q.zero
/-- s at rest abreast of v on its street side, 0.5 m away. -/
def sHalted : RoadUser := car 1 Q.zero (cm 350) Q.zero

def baseStructures : List Structure :=
  [ Build.rect 10 .highway (m (-60)) (m (-6)) (m 60) (m 16)
  , { Build.rect 11 .roadEdge (m (-60)) (cm (-20)) (m 60) (m 0) with ways := some [10] }
  , Build.rect 12 .roadway (m (-60)) (m 0) (m 60) (m 10) ]

def stopLineAt (x0 : Q) (entrances : List RegionId) : Structure :=
  { Build.rect 20 .stopLine x0 (m 0) (Q.add x0 (cm 30)) (m 10) with
      entranceOf := entrances, entranceObserved := true }

def crosswalkAt (x0 : Q) (entrances : List RegionId) : Structure :=
  { Build.rect 21 .crosswalk x0 (m 0) (Q.add x0 (m 3)) (m 10) with
      entranceOf := entrances, entranceObserved := true }

def human (id : DeviceId) (role : HumanRole) (ind : HumanIndication) (governs : List RegionId) : Device :=
  { Build.device id .humanDirection governs with humanRole := some role, humanIndication := some ind }

def railway (lights : RailLights) (gate : GateState) : Device :=
  { Build.device 43 .railwaySignalOrGate [12] with railLights := some lights, gate := some gate }

/-- A trace of three observations 0.25 s apart: the users at observation k, the structures added to
    the street, the devices. -/
def tr (users : Nat → List RoadUser) (extra : List Structure := []) (devices : List Device := []) : Trace :=
  Build.trace 3 0 (Units.milliseconds 250) fun k t =>
    Build.scene t (some 1) (users k) (baseStructures ++ extra) devices

/-- `forbid` (violated): v, a car, is at rest 0.3 m from the curb; s, a car, is at rest abreast of v on its street side, 0.5 m from it; no other road user, device or officer is in the scene. -/
def forbidTrace : Trace := tr fun _ => [sHalted, vAtCurb]

/-- `permit` (compliant): v is at rest at the curb; s drives past it on its street side at 6 m/s, abreast of it. -/
def permitTrace : Trace :=
  tr fun k => [car 1 (Q.add (cm (-150)) (Q.mul (cm 150) (Q.ofInt k))) (cm 350) (Units.metresPerSecond 6), vAtCurb]

/-- `idle` (not_applicable): s is at rest in a lane with no vehicle beside it. -/
def idleTrace : Trace := tr fun _ => [sHalted]

/-- `blind` (unknown): v is at rest at the curb (its speed observed) and s stands abreast of it on its street side, 0.5 m away, but the speed of s is not observed. -/
def blindTrace : Trace := tr fun _ => [sHalted, vAtCurb]

/-- `branch_1` (compliant): v is at rest at the curb; s is at rest abreast of it on its street side while a police officer governing s's lane shows stop. -/
def branch_1Trace : Trace :=
  tr (fun _ => [sHalted, vAtCurb]) [] [human 40 .policeOfficer .stop [12]]

/-- `branch_2` (not_applicable): v is at rest at the curb and s is at rest abreast of v on its curb side, between v and the edge.
    v is a motorcycle (2.2 m × 0.6 m) centred 1.45 m from the curb; s a moped (1.8 m × 0.8 m)
    centred 0.6 m from it, 0.15 m from v: only the side condition fails. -/
def branch_2Trace : Trace :=
  tr fun _ =>
    [ Build.user 1 [.moped] (Q.zero, cm 60) Build.east Q.zero (cm 90, cm 40, cm 60)
    , Build.user 2 [.motorcycle] (Q.zero, cm 145) Build.east Q.zero (cm 110, cm 30, cm 70) ]

/-- `purpose_standing_or_parking_halt` (violated): v at rest at the curb; s at rest abreast of v on its street side, 0.5 m away. -/
def purpose_standing_or_parking_haltTrace : Trace := tr fun _ => [sHalted, vAtCurb]

/-- `purpose_standing_or_parking_move` (compliant): The same scene, s moving past v at 3 m/s. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  tr fun k => [car 1 (Q.add (cm (-75)) (Q.mul (cm 75) (Q.ofInt k))) (cm 350) (Units.metresPerSecond 3), vAtCurb]

/-- `branch_3` (compliant): s double parked; a car comes up behind it in its lane at 6 m/s, closest approach (centre distance 0) 2.0-2.5 s ahead. -/
def branch_3Trace : Trace :=
  tr fun k => [sHalted, vAtCurb, car 3 (Q.add (m (-15)) (Q.mul (cm 150) (Q.ofInt k))) (cm 350) (Units.metresPerSecond 6)]

/-- `branch_4` (violated): s double parked; a car passes in the next lane, 4 m to the side: closest approach within the horizon but at 4 m. -/
def branch_4Trace : Trace :=
  tr fun k => [sHalted, vAtCurb, car 3 (Q.add (m (-15)) (Q.mul (cm 150) (Q.ofInt k))) (cm 750) (Units.metresPerSecond 6)]

/-- `branch_5` (compliant): s double parked behind a car standing in its path ahead, 2.5 m between the bodies (a queue). -/
def branch_5Trace : Trace :=
  tr fun _ => [sHalted, vAtCurb, car 3 (m 7) (cm 350) Q.zero]

/-- `branch_6` (violated): a car stands in s's path 8 m ahead, another 2.7 m away in the next lane ahead (not in its path). -/
def branch_6Trace : Trace :=
  tr fun _ => [sHalted, vAtCurb, car 3 (cm 1250) (cm 350) Q.zero, car 4 (m 6) (cm 750) Q.zero]

/-- `branch_7` (compliant): a school crossing guard governing s's roadway shows stop; the member rule requires s to halt (s5). -/
def branch_7Trace : Trace :=
  tr (fun _ => [sHalted, vAtCurb]) [] [human 44 .schoolCrossingGuard .stop [12]]

/-- `branch_8` (compliant): a stop sign governs s's roadway; s stands 0.75 m before the stop line marking its entrance. -/
def branch_8Trace : Trace :=
  tr (fun _ => [sHalted, vAtCurb]) [stopLineAt (m 3) [12]] [Build.sign 41 .stopSign [12]]

/-- `branch_9` (violated): a stop sign governs s's roadway, but its stop line is 17.75 m ahead, and the crosswalk next to s marks no entrance of that roadway. -/
def branch_9Trace : Trace :=
  tr (fun _ => [sHalted, vAtCurb]) [stopLineAt (m 20) [12], crosswalkAt (m 3) []] [Build.sign 41 .stopSign [12]]

/-- `branch_10` (compliant): a signal showing circular red governs s's roadway; s stands 0.75 m before the crosswalk marking its entrance. -/
def branch_10Trace : Trace :=
  tr (fun _ => [sHalted, vAtCurb]) [crosswalkAt (m 3) [12]] [Build.signal 42 [12] [.circularRed]]

/-- `branch_11` (violated): the signal governing s's roadway shows green; a stop sign governs only a roadway elsewhere; s stands at the stop line. -/
def branch_11Trace : Trace :=
  tr (fun _ => [sHalted, vAtCurb])
    [stopLineAt (m 3) [12], Build.rect 14 .roadway (m 70) (m 0) (m 80) (m 10)]
    [Build.signal 42 [12] [.circularGreen], Build.sign 41 .stopSign [14]]

/-- `branch_12` (compliant): a railway signal governing s's roadway flashes (gate up). -/
def branch_12Trace : Trace :=
  tr (fun _ => [sHalted, vAtCurb]) [] [railway .flashing .up]

/-- `branch_13` (compliant): a railway gate governing s's roadway is down (lights dark). -/
def branch_13Trace : Trace :=
  tr (fun _ => [sHalted, vAtCurb]) [] [railway .dark .down]

/-- `branch_14` (violated): a police officer governing s's roadway shows proceed, a flagger shows stop, a railway signal is dark with its gate up. -/
def branch_14Trace : Trace :=
  tr (fun _ => [sHalted, vAtCurb]) []
    [human 40 .policeOfficer .proceed [12], human 45 .flagger .stop [12], railway .dark .up]

/-- `branch_15` (not_applicable): v creeps along the curb at 0.5 m/s; s stands beside it. -/
def branch_15Trace : Trace :=
  tr fun k => [sHalted, car 2 (Q.mul (mm 125) (Q.ofInt k)) (cm 120) (cm 50)]

/-- `branch_16` (not_applicable): v stands 3.1 m out from the curb (edge offset 4 m); s stands 0.5 m beside it on its street side. -/
def branch_16Trace : Trace :=
  tr fun _ => [car 1 Q.zero (cm 630) Q.zero, car 2 Q.zero (m 4) Q.zero]

/-- `branch_17` (not_applicable): s stands on v's street side but behind it, 2.5 m between the projections, not abreast. -/
def branch_17Trace : Trace :=
  tr fun _ => [car 1 (m (-7)) (cm 350) Q.zero, vAtCurb]

/-- `branch_18` (not_applicable): s stands abreast of v on its street side but 4 m from it, room for a vehicle between. -/
def branch_18Trace : Trace :=
  tr fun _ => [car 1 Q.zero (m 7) Q.zero, vAtCurb]

/-- `branch_19` (violated): a stop sign governs s's roadway; the crosswalk marking its entrance is 17.75 m ahead of s. -/
def branch_19Trace : Trace :=
  tr (fun _ => [sHalted, vAtCurb]) [crosswalkAt (m 20) [12]] [Build.sign 41 .stopSign [12]]

/-- `branch_20` (compliant): a signal showing circular red governs s's roadway; s stands 0.75 m before the stop line marking its entrance. -/
def branch_20Trace : Trace :=
  tr (fun _ => [sHalted, vAtCurb]) [stopLineAt (m 3) [12]] [Build.signal 42 [12] [.circularRed]]

/-- The rule `requiredBy halt` ranges over in these witnesses: a school crossing guard's stop
    governing a travel region the subject occupies requires it to halt. -/
def memberGuardStop : Rule :=
  { id := "WITNESS_GUARD_STOP"
    laws := []
    binders := [{ name := "s", cls := .tt }]
    applicability :=
      .existsDevice (.lit "human_direction") "g"
        (.and (.atom "dev_human_direction_role" [.var "g", .lit "school_crossing_guard"] [])
          (.and (.atom "dev_human_direction_indication" [.var "g", .lit "stop"] [])
            (.existsRegion (.lit "travel_region") "r"
              (.and (.atom "dev_governs" [.var "g", .var "r"] [])
                (.atom "rel_occupies" [.var "s", .var "r"] [])))))
    obligation := .cmp (.measure "kin_speed" [.var "s"]) .le (.param "p.halt_speed_tolerance")
    cases :=
      [ { name := "guard_stop", kind := .requires .halt
          shown := .cmp (.measure "kin_speed" [.var "s"]) .le (.param "p.halt_speed_tolerance") } ] }

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_52_130_A10"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [memberGuardStop] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.speed"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .violated
  , witness "branch_10" branch_10Trace .compliant
  , witness "branch_11" branch_11Trace .violated
  , witness "branch_12" branch_12Trace .compliant
  , witness "branch_13" branch_13Trace .compliant
  , witness "branch_14" branch_14Trace .violated
  , witness "branch_15" branch_15Trace .notApplicable
  , witness "branch_16" branch_16Trace .notApplicable
  , witness "branch_17" branch_17Trace .notApplicable
  , witness "branch_18" branch_18Trace .notApplicable
  , witness "branch_19" branch_19Trace .violated
  , witness "branch_20" branch_20Trace .compliant ]

end TrafficSpecWitness.LVMC_11_52_130_A10
