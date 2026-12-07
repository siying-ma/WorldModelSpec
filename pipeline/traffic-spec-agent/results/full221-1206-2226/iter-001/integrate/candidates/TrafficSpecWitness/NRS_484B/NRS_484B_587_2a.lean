/-
  Witnesses for NRS_484B_587_2a.

  Geometry (every figure the witness's own, none in the rule): an eastbound carriageway along +x.
  Region 10 is the controlled-access region (x −50…1000, y −20…30); lane 11 (y 0…4) is marked
  broken white on its left and solid white on its right; shoulder 12 (y −3…0) is paved; median 13
  (y 4…6) lies left of the lane. Ramp lane 14 (marked) and lane 15 (no painted marking) are used in
  their own branches, in place of lane 11; the ramp lane is marked solid white on its left side
  only (its right side records no painted type, the edge of the ramp). Sign 20 is a regulatory shoulder_use_permitted sign
  governing shoulder 12 with an unrestricted legend; shoulder 16 (x 500…1000, y −3…0, paved)
  continues shoulder 12 unsigned (branch_8). Track 1 is a utility official vehicle in branch_7. The subject (track 1) is a car of half extent
  2 m × 1 m, or a transit bus of 6 m × 1.25 m; its footprint is placed inside the lane
  (centre y = 2), straddling lane and shoulder (y = 0.5), on the shoulder alone (y = −1.5) or
  straddling lane and median (y = 3.5). Three instants one second apart; occupancy is derived
  from the polygons. Every scene declares the emergency and permit facts (false unless stated).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_587_2a
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_587_2a

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def caRegion : Structure := Build.rect 10 .controlledAccess (m (-50)) (m (-20)) (m 1000) (m 30)

def markedLane : Structure :=
  { Build.rect 11 .lane (m 0) (m 0) (m 500) (m 4) with
    lane := some { direction := some Build.east
                   markingLeft := some (MarkingType.broken, MarkingColour.white)
                   markingRight := some (MarkingType.solid, MarkingColour.white) } }

def markedRamp : Structure :=
  { Build.rect 14 .rampLane (m 0) (m 0) (m 500) (m 4) with
    lane := some { direction := some Build.east
                   markingLeft := some (MarkingType.solid, MarkingColour.white)
                   markingRight := some (MarkingType.none, MarkingColour.white) } }

def unmarkedLane : Structure :=
  { Build.rect 15 .lane (m 0) (m 0) (m 500) (m 4) with
    lane := some { direction := some Build.east
                   markingLeft := some (MarkingType.none, MarkingColour.white)
                   markingRight := some (MarkingType.none, MarkingColour.white) } }

def pavedShoulder : Structure :=
  { Build.rect 12 .shoulder (m 0) (m (-3)) (m 500) (m 0) with paved := some true }

def median : Structure := Build.rect 13 .medianOrDivider (m 0) (m 4) (m 500) (m 6)

def shoulderSign : Device :=
  { Build.sign 20 .regulatorySign [12] with
    code := some .shoulderUsePermitted
    conditions := some {} }

def car (x y v : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (x, y) Build.east v (m 2, m 1, cm 75)

def transitBus (x y v : Q) : RoadUser :=
  Build.user 1 [.bus, .transitBus] (x, y) Build.east v (m 6, cm 125, m 2)

def utilityVehicle (x y v : Q) : RoadUser :=
  { Build.user 1 [.motorVehicle, .officialVehicle] (x, y) Build.east v (m 3, m 1, m 1) with
    officialKind := some .utility }

def unsignedShoulder : Structure :=
  { Build.rect 16 .shoulder (m 500) (m (-3)) (m 1000) (m 0) with paved := some true }

def facts (emergency : Bool) : List DeclaredFact :=
  [ Build.fact "fact.emergency_at_hand" [1] emergency
  , Build.fact "fact.emergency_vehicle_permit" [1] false ]

/-- x position at instant k for a body starting at 20 m moving at v m/s. -/
def xAt (k : Nat) (v : Int) : Q := m (20 + v * (Int.ofNat k))

def mkTrace (u : Nat → RoadUser) (structs : List Structure) (devs : List Device)
    (emergency : Bool := false) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [u k] structs devs (facts := facts emergency)

def mainRoad : List Structure := [caRegion, markedLane, pavedShoulder, median]

/-- `forbid` (violated): A car moving at 20 m/s on a controlled-access region drifts so that its footprint overlaps the paved shoulder; no shoulder_use_permitted sign governs the shoulder; the source records no emergency for it (fact.emergency_at_hand false). -/
def forbidTrace : Trace :=
  mkTrace (fun k => car (xAt k 20) (cm 50) (Units.metresPerSecond 20)) mainRoad []

/-- `permit` (compliant): A car moving at 25 m/s on a controlled-access region stays inside a through lane whose sides are marked broken white and solid white; it overlaps no shoulder or median. -/
def permitTrace : Trace :=
  mkTrace (fun k => car (xAt k 25) (m 2) (Units.metresPerSecond 25)) mainRoad []

/-- `idle` (not_applicable): A car drives on the shoulder of an ordinary arterial road that is not a controlled-access region. -/
def idleTrace : Trace :=
  mkTrace (fun k => car (xAt k 15) (cm (-150)) (Units.metresPerSecond 15))
    [markedLane, pavedShoulder] []

/-- `blind` (unknown): A car moves on a road whose occupancy relations are unobserved: whether it is on a controlled-access region and whether it overlaps a shoulder are unknown. -/
def blindTrace : Trace :=
  mkTrace (fun k => car (xAt k 20) (cm 50) (Units.metresPerSecond 20)) mainRoad []

/-- `branch_1` (compliant): A transit bus (ru.transit_bus, bus aggregate) moves on the paved shoulder of a controlled-access region governed by a shoulder_use_permitted sign whose conditions hold for it. -/
def branch_1Trace : Trace :=
  mkTrace (fun k => transitBus (xAt k 15) (cm (-150)) (Units.metresPerSecond 15)) mainRoad [shoulderSign]

/-- `branch_2` (not_applicable): A car moves on the shoulder of a controlled-access region while the source declares an emergency at hand for it (fact.emergency_at_hand true). -/
def branch_2Trace : Trace :=
  mkTrace (fun k => car (xAt k 15) (cm (-150)) (Units.metresPerSecond 15)) mainRoad [] (emergency := true)

/-- `branch_3` (violated): An ordinary car (no listed vehicle, no permit) drives on the paved shoulder governed by the shoulder_use_permitted sign: the signage does not authorize it. -/
def branch_3Trace : Trace :=
  mkTrace (fun k => car (xAt k 15) (cm (-150)) (Units.metresPerSecond 15)) mainRoad [shoulderSign]

/-- `branch_4` (violated): A car drives at 20 m/s with its footprint straddling the marked lane and the median. -/
def branch_4Trace : Trace :=
  mkTrace (fun k => car (xAt k 20) (cm 350) (Units.metresPerSecond 20)) mainRoad []

/-- `branch_5` (compliant): A car drives at 20 m/s inside a marked exit lane (ramp lane) of the controlled-access region. -/
def branch_5Trace : Trace :=
  mkTrace (fun k => car (xAt k 20) (m 2) (Units.metresPerSecond 20)) [caRegion, markedRamp] []

/-- `branch_6` (violated): A car drives at 20 m/s inside a lane of the controlled-access region that carries no painted marking on either side. -/
def branch_6Trace : Trace :=
  mkTrace (fun k => car (xAt k 20) (m 2) (Units.metresPerSecond 20)) [caRegion, unmarkedLane] []

/-- `branch_7` (violated): An official vehicle of kind utility (not incident management or coroner) drives on the signed paved shoulder: it is not a listed vehicle. -/
def branch_7Trace : Trace :=
  mkTrace (fun k => utilityVehicle (xAt k 15) (cm (-150)) (Units.metresPerSecond 15)) mainRoad [shoulderSign]

/-- `branch_8` (violated): A transit bus straddles the end of the signed paved shoulder 12 and the start of the unsigned paved shoulder 16: not every shoulder it overlaps is signed for it. -/
def branch_8Trace : Trace :=
  mkTrace (fun k => transitBus (m (498 + Int.ofNat k)) (cm (-150)) (Units.metresPerSecond 1))
    (mainRoad ++ [unsignedShoulder]) [shoulderSign]

/-- `stop_outside_marked_lane_halt` (compliant): On a controlled-access region a car's footprint overlaps the unsigned paved shoulder; no emergency is declared; the car stands at rest there (speed 0 m/s) throughout. -/
def stop_outside_marked_lane_haltTrace : Trace :=
  mkTrace (fun _ => car (m 20) (cm 50) Q.zero) mainRoad []

/-- `stop_outside_marked_lane_drive` (violated): Same situation: the car's footprint overlaps the unsigned paved shoulder of the controlled-access region, and it drives along it at 15 m/s. -/
def stop_outside_marked_lane_driveTrace : Trace :=
  mkTrace (fun k => car (xAt k 15) (cm 50) (Units.metresPerSecond 15)) mainRoad []

/-- `stop_outside_marked_lane_creep` (violated): Same situation: the car's footprint overlaps the unsigned paved shoulder of the controlled-access region, and it creeps along it at 1 m/s, above the standstill tolerance. -/
def stop_outside_marked_lane_creepTrace : Trace :=
  mkTrace (fun k => car (xAt k 1) (cm 50) (Units.metresPerSecond 1)) mainRoad []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_587_2a"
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
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .violated
  , witness "branch_8" branch_8Trace .violated
  , witness "stop_outside_marked_lane_halt" stop_outside_marked_lane_haltTrace .compliant
  , witness "stop_outside_marked_lane_drive" stop_outside_marked_lane_driveTrace .violated
  , witness "stop_outside_marked_lane_creep" stop_outside_marked_lane_creepTrace .violated ]

end TrafficSpecWitness.NRS_484B_587_2a
