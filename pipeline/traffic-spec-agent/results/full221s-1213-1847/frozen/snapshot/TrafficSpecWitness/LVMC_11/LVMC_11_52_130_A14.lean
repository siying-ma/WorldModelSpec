/-
  Witnesses for LVMC_11_52_130_A14.

  Geometry (the witness's own figures; none appears in the rule): an eastbound general lane L
  (region 100, x 0…53 m, y 0…3.5 m) entering an intersection (103, x 53…70 m), and a bicycle lane B
  (101, x 0…53 m, y 3.5…5 m) on its left. The subject s (track 1) is a car of half-extents
  2.5 × 1 × 0.75 m; centred at y = 4.25 m its body (y 3.25…5.25 m) overlaps both L and B; centred at
  y = 1.75 m (idle) it stays on L alone. A stop line (104, x 52.7…53 m) and a crosswalk
  (105, x 53…56 m) are recorded as marking L's entrance; with s centred at x = 50 m its front is
  0.2 m from the stop line and 0.5 m from the crosswalk, well within the 5 m stop-point tolerance.
  Other road users: a bicycle (track 2) closing on s from behind along B at 5 m/s, reaching it in
  1–2 s (inside the 3 s horizon, closest centre distance 0 m, below 2.5 m); a car (track 3) at rest
  2 m ahead of s's front (queue gap 4 m). The rule-set operator `requiredBy` ranges over one small
  member rule declared here: a lane control signal's red X requires a halt on the region it governs.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_130_A14
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_130_A14

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (cm 250, m 1, cm 75)
def bikeExtent : Q × Q × Q := (cm 90, cm 30, cm 80)

def laneL : Structure :=
  Build.lane 100 [(m 0, m 0), (m 53, m 0), (m 53, cm 350), (m 0, cm 350)] Build.east (enters := some 103)
def bikeB : Structure := Build.rect 101 .bicycleLaneOrPath (m 0) (cm 350) (m 53) (m 5)
def junction : Structure := Build.rect 103 .intersection (m 53) (m (-10)) (m 70) (m 15)
def stopLine : Structure :=
  { Build.rect 104 .stopLine (cm 5270) (m 0) (m 53) (cm 350) with
      entranceOf := [100], entranceObserved := true, markedBy := some .pavement }
def crosswalk : Structure :=
  { Build.rect 105 .crosswalk (m 53) (m (-2)) (m 56) (m 7) with
      entranceOf := [100], entranceObserved := true, marked := some true }
def driveway : Structure := Build.rect 106 .drivewayOrAlleyEntrance (m 48) (m 5) (m 52) (m 15)

def base : List Structure := [laneL, bikeB, junction]

/-- s at rest, straddling L and B. -/
def sRestOnB (x : Q) : RoadUser := Build.user 1 [.motorVehicle] (x, cm 425) Build.east Q.zero carExtent

/-- A scene of `n` observations, 1 s apart, of s at rest on B at `x`, with others and devices. -/
def restScene (x : Q) (others : List RoadUser) (structs : List Structure) (devs : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) (sRestOnB x :: others) structs devs

/-- `forbid` (violated): s, a car, is at rest with its footprint overlapping a bicycle lane; no other road user, device or officer is in the scene. -/
def forbidTrace : Trace := restScene (m 30) [] base []

/-- `permit` (compliant): s crosses the bicycle lane at 4 m/s while turning into a driveway. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m 50, m (2 + 2 * (k : Int))) Build.north (Units.metresPerSecond 4) carExtent ]
      (driveway :: base)
      []

/-- `idle` (not_applicable): s is at rest in a general traffic lane, its footprint on no bicycle lane. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m 30, cm 175) Build.east Q.zero carExtent ]
      base
      []

/-- `blind` (unknown): s is alone with its footprint on a bicycle lane, its speed not observed. -/
def blindTrace : Trace := restScene (m 30) [] base []

/-- `branch_1` (compliant): s is at rest on a bicycle lane while a police officer whose direction governs that lane shows stop. -/
def branch_1Trace : Trace :=
  restScene (m 30) [] base
    [ { Build.device 10 .humanDirection [101] with
          humanRole := some .policeOfficer, humanIndication := some .stop } ]

/-- `branch_2` (compliant): s is at rest on the bicycle lane while a lane control signal over the
    lane it also overlaps shows a red X: a rule of the set requires it to halt there. -/
def branch_2Trace : Trace :=
  restScene (m 30) [] base
    [ { Build.device 11 .laneControlSignal [100] with laneControl := some .redX } ]

/-- `branch_3` (compliant): s is at rest on the bicycle lane while a cyclist closes on it from
    behind along the lane, reaching it within the conflict horizon. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ sRestOnB (m 30)
      , Build.user 2 [.bicycle] (cm (2000 + 250 * (k : Int)), cm 425) Build.east
          (Units.metresPerSecond 5) bikeExtent ]
      base
      []

/-- `branch_4` (compliant): s is at rest on the bicycle lane, queued 2 m behind a car at rest in
    its path ahead. -/
def branch_4Trace : Trace :=
  restScene (m 30)
    [ Build.user 3 [.motorVehicle] (m 37, cm 425) Build.east Q.zero carExtent ]
    base []

/-- `branch_5` (compliant): s is at rest at the stop line of L, which a stop sign governs, its body
    over the bicycle lane. -/
def branch_5Trace : Trace :=
  restScene (m 50) [] (stopLine :: base) [ Build.sign 20 .stopSign [100] ]

/-- `branch_6` (compliant): s is at rest at the crosswalk marking L's entrance, a signal head
    governing L showing circular red, its body over the bicycle lane. -/
def branch_6Trace : Trace :=
  restScene (m 50) [] (crosswalk :: base) [ Build.signal 21 [100] [.circularRed] ]

/-- `branch_7` (compliant): s is at rest while a railway signal governing L flashes (no gate). -/
def branch_7Trace : Trace :=
  restScene (m 30) [] base
    [ { Build.device 22 .railwaySignalOrGate [100] with railLights := some .flashing, gate := some .none } ]

/-- `branch_8` (compliant): s is at rest while a railway gate governing L is down, its lights dark. -/
def branch_8Trace : Trace :=
  restScene (m 30) [] base
    [ { Build.device 22 .railwaySignalOrGate [100] with railLights := some .dark, gate := some .down } ]

/-- `purpose_standing_or_parking_halt` (violated): s is alone, at rest on a bicycle lane. -/
def purpose_standing_or_parking_haltTrace : Trace := restScene (m 30) [] base []

/-- `purpose_standing_or_parking_move` (compliant): The same scene, s moving along the bicycle lane at 3 m/s. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m (27 + 3 * (k : Int)), cm 425) Build.east
          (Units.metresPerSecond 3) carExtent ]
      base
      []

/-- The rule-set member: a lane control signal showing a red X requires a road user on the region
    it governs to halt. -/
def memberRule : Rule :=
  let x : Arg := .var "x"
  let halted : Formula := .cmp (.measure "kin_speed" [x]) .le (.lit Q.zero .metrePerSecond)
  { id := "W_LANE_CONTROL_RED_X"
    laws := []
    binders := [ { name := "x", cls := .tt } ]
    applicability :=
      .existsDevice (.lit "lane_control_signal") "d"
        (.and (.atom "dev_lane_control_signal_state" [.var "d", .lit "red_x"] [])
          (.existsRegion (.lit "travel_region") "c"
            (.and (.atom "dev_governs" [.var "d", .var "c"] [])
                  (.atom "rel_occupies" [x, .var "c"] []))))
    obligation := halted
    cases := [ { name := "red_x_halt", kind := .requires .halt, shown := halted } ] }

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_52_130_A14"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [memberRule] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.speed"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.LVMC_11_52_130_A14
