/-
  Witnesses for LVMC_11_22_100.

  Geometry: one eastbound lane (region 10), x ∈ [0, 200] m, y ∈ [0, 4] m, entering no
  intersection. The subject (track 1, half-extent 2 m × 1 m × 1 m) starts at (20, 2) heading east
  and moves along the lane centre at its speed: 10 m/s (driving), 1 m/s (creeping, ten times the
  halt tolerance of 0.1 m/s) or 0 m/s (at rest). Three instants 1 s apart.
  Devices beside the lane, each recorded as governing lane 10: barricades (20, temporary traffic
  control), a flagger showing stop (21, human direction), a closed_to_traffic regulatory sign (22).
  The paving-work fact for (track 1, lane 10) is declared false, except in `branch_1` where it is
  declared true. Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_22_100
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_22_100

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def driveSpeed : Q := Units.metresPerSecond 10
def creepSpeed : Q := Units.metresPerSecond 1
def restSpeed : Q := Q.zero

/-- The lane the subject travels on. -/
def lane10 : Structure :=
  Build.lane 10 [(m 0, m 0), (m 200, m 0), (m 200, m 4), (m 0, m 4)] Build.east (entersNone := true)

/-- Barricades recorded as governing the lane. -/
def barricade : Device := Build.device 20 .temporaryTrafficControl [10] (some (m 60, m 5))

/-- Barricades beside the lane whose governed regions the source does not record. -/
def barricadeUnobserved : Device := { barricade with governs := [], governsObserved := false }

/-- A flagger showing stop, recorded as governing the lane. -/
def flagger : Device :=
  { Build.device 21 .humanDirection [10] (some (m 60, m 5)) with
    humanRole := some .flagger, humanIndication := some .stop }

/-- A closed-to-traffic sign recorded as governing the lane. -/
def closureSign : Device :=
  { Build.sign 22 .regulatorySign [10] with
    position := some (m 60, m 5), code := some .closedToTraffic, conditions := some {} }

def workFact (v : Bool) : DeclaredFact :=
  Build.fact "fact.paving_or_repair_work_on_region" [1] v [10]

/-- The subject on the lane at instant `k`, moving east at `speed`. -/
def subjectAt (cls : List RoadUserClass) (speed : Q) (k : Nat) : RoadUser :=
  Build.user 1 cls (Q.add (m 20) (Q.mul speed (Q.ofInt (Int.ofNat k))), m 2) Build.east speed
    (m 2, m 1, m 1)

def mkTrace (cls : List RoadUserClass) (speed : Q) (devices : List Device) (work : Bool) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subjectAt cls speed k ]
      [ lane10 ]
      devices
      (facts := [workFact work])

/-- `forbid` (violated): A car drives along a lane that barricades (dev.temporary_traffic_control) are recorded as governing; it is no work vehicle (fact declared false). -/
def forbidTrace : Trace := mkTrace [.motorVehicle] driveSpeed [barricade] false

/-- `permit` (compliant): A car is at rest on the barricaded lane (speed below the halt tolerance), fact declared false. -/
def permitTrace : Trace := mkTrace [.motorVehicle] restSpeed [barricade] false

/-- `idle` (not_applicable): A car drives on a lane that no barrier, flagger or closure sign governs. -/
def idleTrace : Trace := mkTrace [.motorVehicle] driveSpeed [] false

/-- `blind` (unknown): A car drives on a lane beside barricades; which regions the barricades govern is not observed. -/
def blindTrace : Trace := mkTrace [.motorVehicle] driveSpeed [barricadeUnobserved] false

/-- `branch_1` (not_applicable): A paving crew's truck moves on the barricaded lane, with fact.paving_or_repair_work_on_region declared true for it and the lane. -/
def branch_1Trace : Trace := mkTrace [.motorVehicle, .truck] driveSpeed [barricade] true

/-- `branch_2` (violated): A flagger (dev.human_direction, indication stop) governs the lane and a car drives over it. -/
def branch_2Trace : Trace := mkTrace [.motorVehicle] driveSpeed [flagger] false

/-- `branch_3` (violated): A closed_to_traffic regulatory sign governs the lane and a car drives over it. -/
def branch_3Trace : Trace := mkTrace [.motorVehicle] driveSpeed [closureSign] false

/-- `stop_on_marked_pavement_halt` (compliant): A car on a lane barricades govern, fact declared false, is at rest. -/
def stop_on_marked_pavement_haltTrace : Trace := mkTrace [.motorVehicle] restSpeed [barricade] false

/-- `stop_on_marked_pavement_drive` (violated): The same car on the same barricaded lane moves at ordinary driving speed. -/
def stop_on_marked_pavement_driveTrace : Trace := mkTrace [.motorVehicle] driveSpeed [barricade] false

/-- `stop_on_marked_pavement_creep` (violated): The same car on the same barricaded lane creeps at a walking pace above the halt tolerance. -/
def stop_on_marked_pavement_creepTrace : Trace := mkTrace [.motorVehicle] creepSpeed [barricade] false

/-- `purpose_device_instruction_on` (violated): A car drives along a lane that barricades govern, fact declared false. -/
def purpose_device_instruction_onTrace : Trace := mkTrace [.motorVehicle] driveSpeed [barricade] false

/-- `purpose_device_instruction_off` (not_applicable): The same scenes without the barricades: the car drives along the lane no device governs. -/
def purpose_device_instruction_offTrace : Trace := mkTrace [.motorVehicle] driveSpeed [] false

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_22_100"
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
  , witness "blind" blindTrace (.unknown []) ["dev.governs"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .violated
  , witness "stop_on_marked_pavement_halt" stop_on_marked_pavement_haltTrace .compliant
  , witness "stop_on_marked_pavement_drive" stop_on_marked_pavement_driveTrace .violated
  , witness "stop_on_marked_pavement_creep" stop_on_marked_pavement_creepTrace .violated
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable ]

end TrafficSpecWitness.LVMC_11_22_100
