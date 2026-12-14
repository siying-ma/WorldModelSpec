/-
  Witnesses for LVMC_11_40_180_B.

  Geometry: a straight east-running strip 100 m long and 3 m wide (x 0…100, y 0…3), built as a
  sidewalk (region 1), a lane (region 2) or a roadway (region 3) as each witness needs. Track 1,
  the subject, rides east along the strip's centre line (y = 1.5 m) from x = 10 m, half-extent
  0.6 m × 0.25 m, at 5 m/s (riding), 1 m/s (walking pace) or 0 (standing); three observations
  one second apart. A regulatory sign (device 10) stands at (50, 4), beside the strip, with a
  riding-prohibition code; its legend is read with no restriction (`conditions := some {}`) except
  in `branch_5`, where it states 07:00–09:00 on weekdays and the civil time is 12:00 on a Monday.
  Every scene but `branch_6` declares asm.within_city_limits true. Every figure here is the
  witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_40_180_B
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_40_180_B

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def ride : Q := Units.metresPerSecond 5
def walk : Q := Units.metresPerSecond 1
def still : Q := Q.zero

def noon : Env :=
  { civilTime := some { year := 2026, month := 12, day := 7, weekday := 0, minuteOfDay := 720 } }

def sidewalk : Structure := Build.rect 1 .sidewalk (m 0) (m 0) (m 100) (m 3)
def lane : Structure :=
  Build.lane 2 [(m 0, m 0), (m 100, m 0), (m 100, m 3), (m 0, m 3)] Build.east
def roadway : Structure := Build.rect 3 .roadway (m 0) (m 0) (m 100) (m 3)

/-- A riding-prohibition sign governing sidewalk 1 (as recorded), legend unconditional. -/
def sidewalkSign (code : SignCode) : Device :=
  { Build.sign 10 .regulatorySign [] with
      position := some (m 50, m 4)
      code := some code
      governsSidewalk := some [1]
      conditions := some {} }

/-- A riding-prohibition sign governing travel region `r`, legend unconditional. -/
def travelSign (code : SignCode) (r : RegionId) : Device :=
  { Build.sign 10 .regulatorySign [r] with
      position := some (m 50, m 4)
      code := some code
      governsSidewalk := some []
      conditions := some {} }

def mkTrace (cls : List RoadUserClass) (speed : Q) (structs : List Structure) (devs : List Device)
    (city : Bool := true) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 cls (Q.add (m 10) (Q.mul speed (Q.ofInt (k : Int))), cm 150) Build.east speed
          (cm 60, cm 25, cm 60) ]
      structs devs (env := noon) (assumptions := [("asm.within_city_limits", city)])

/-- `forbid` (violated): Within the city, an electric scooter moves along a sidewalk governed by a bicycle_ebike_escooter_prohibited sign whose conditions hold. -/
def forbidTrace : Trace :=
  mkTrace [.electricScooter] ride [sidewalk] [sidewalkSign .bicycleEbikeEscooterProhibited]

/-- `permit` (compliant): The scooter stands at rest on that sidewalk. -/
def permitTrace : Trace :=
  mkTrace [.electricScooter] still [sidewalk] [sidewalkSign .bicycleEbikeEscooterProhibited]

/-- `idle` (not_applicable): An electric scooter moves along a sidewalk no riding-prohibition sign governs. -/
def idleTrace : Trace :=
  mkTrace [.electricScooter] ride [sidewalk] []

/-- `blind` (unknown): An electric scooter moves along a sidewalk beside a bicycle_ebike_escooter_prohibited sign, but which sidewalks the sign governs is not recorded. -/
def blindTrace : Trace :=
  mkTrace [.electricScooter] ride [sidewalk]
    [{ sidewalkSign .bicycleEbikeEscooterProhibited with governsSidewalk := none }]

/-- `branch_1` (not_applicable): An electric scooter moves along a sidewalk governed only by a bicycles_prohibited sign, which concerns bicycles alone. -/
def branch_1Trace : Trace :=
  mkTrace [.electricScooter] ride [sidewalk] [sidewalkSign .bicyclesProhibited]

/-- `branch_2` (violated): A bicycle moves along a roadway lane governed by a bicycles_prohibited sign whose conditions hold. -/
def branch_2Trace : Trace :=
  mkTrace [.bicycle] ride [lane] [travelSign .bicyclesProhibited 2]

/-- `branch_3` (violated): A bicycle moves along a roadway governed by a bicycles_prohibited sign whose conditions hold. -/
def branch_3Trace : Trace :=
  mkTrace [.bicycle] ride [roadway] [travelSign .bicyclesProhibited 3]

/-- `branch_4` (violated): An electric bicycle moves along a sidewalk governed by a bicycle_ebike_escooter_prohibited sign whose conditions hold. -/
def branch_4Trace : Trace :=
  mkTrace [.electricBicycle] ride [sidewalk] [sidewalkSign .bicycleEbikeEscooterProhibited]

/-- `branch_5` (not_applicable): An electric scooter moves along a governed sidewalk at noon on a Monday; the sign's legend restricts riding 07:00–09:00 on weekdays only, so its conditions do not hold. -/
def branch_5Trace : Trace :=
  mkTrace [.electricScooter] ride [sidewalk]
    [{ sidewalkSign .bicycleEbikeEscooterProhibited with
        conditions := some { windows := [{ weekdays := [0, 1, 2, 3, 4], startMinute := 420, endMinute := 540 }] } }]

/-- `branch_6` (not_applicable): The forbid scene outside the city limits. -/
def branch_6Trace : Trace :=
  mkTrace [.electricScooter] ride [sidewalk] [sidewalkSign .bicycleEbikeEscooterProhibited] (city := false)

/-- `stop_on_signed_region_halt` (compliant): Within the city, an electric scooter stands at rest on a sidewalk governed by a bicycle_ebike_escooter_prohibited sign whose conditions hold. -/
def stop_on_signed_region_haltTrace : Trace :=
  mkTrace [.electricScooter] still [sidewalk] [sidewalkSign .bicycleEbikeEscooterProhibited]

/-- `stop_on_signed_region_drive` (violated): In the same situation, the scooter rides along that sidewalk at an ordinary riding speed. -/
def stop_on_signed_region_driveTrace : Trace :=
  mkTrace [.electricScooter] ride [sidewalk] [sidewalkSign .bicycleEbikeEscooterProhibited]

/-- `stop_on_signed_region_creep` (violated): In the same situation, the scooter rolls along that sidewalk at a walking pace, above the standstill tolerance. -/
def stop_on_signed_region_creepTrace : Trace :=
  mkTrace [.electricScooter] walk [sidewalk] [sidewalkSign .bicycleEbikeEscooterProhibited]

/-- `purpose_device_instruction_on` (violated): Within the city, an electric scooter rides along a sidewalk governed by a bicycle_ebike_escooter_prohibited sign whose conditions hold. -/
def purpose_device_instruction_onTrace : Trace :=
  mkTrace [.electricScooter] ride [sidewalk] [sidewalkSign .bicycleEbikeEscooterProhibited]

/-- `purpose_device_instruction_off` (not_applicable): The same scenes with the sign removed: the scooter rides along the same sidewalk, which no sign governs. -/
def purpose_device_instruction_offTrace : Trace :=
  mkTrace [.electricScooter] ride [sidewalk] []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_40_180_B"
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
  , witness "blind" blindTrace (.unknown []) ["dev.governs_sidewalk"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .notApplicable
  , witness "stop_on_signed_region_halt" stop_on_signed_region_haltTrace .compliant
  , witness "stop_on_signed_region_drive" stop_on_signed_region_driveTrace .violated
  , witness "stop_on_signed_region_creep" stop_on_signed_region_creepTrace .violated
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable ]

end TrafficSpecWitness.LVMC_11_40_180_B
