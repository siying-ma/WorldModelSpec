/-
  Witnesses for NRS_484B_257_2_o1.

  Map (every figure the witness's own, none in the rule; +x east, +y north):
    c  = 10  eastbound lane, x ∈ [-80, 0] m, y ∈ [0, 3.5] m, direction east, enters i; on highway 40.
    m  = 11  pavement-marked stop line, x ∈ [-1.5, -1.0] m across c; marks c (list observed).
    cy = 20  northbound lane, x ∈ [7, 10.5] m, y ∈ [-130, -7] m, direction north, enters i; on highway 41.
    i  = 30  intersection, x ∈ [0, 14] m, y ∈ [-7, 7] m; on highways 40 and 41.
    40, 41   the two highways (x's east-west way, the crossing north-south way).
  Devices: stop sign 50 on c, stop sign 51 on cy (the all-way stop scenes), yield sign 52 on c,
    police officer 60, traffic signal head 61.
  x = track 1, a motor vehicle, half extents 2.25 × 0.9 × 0.75 m, centred on y = 1.75 m, heading east.
  y = track 2 (no_effect_1_broken), a motor vehicle northbound on cy at 12 m/s.
  Observations every 1 s from t = 0. Profiles give x's centre (cm), speed (m/s), acceleration (m/s²):
    run   : -40, -30, … , 10 m at 10 m/s; entry at k = 4 (front 2.25 m into i), no rest.
    stop  : slows from 10 m/s, rests at k = 5, 6 with its front 0.2 m short of the line, enters at k = 7.
    yield : decelerates (-3 m/s²) from k = 2 to k = 5, at k = 5 with its front 0.2 m short of the
            line, never rests, enters at k = 6.
    jump  : 6 m/s; on c (not in i) at k = 4, wholly in i (off c) at k = 5: entry with c occupied only
            at the observation before.
    hist  : the recording starts with x's front 0.2 m short of the line at 4 m/s; entry at k = 1.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_257_2_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_257_2_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: x ↦ 1

/-- The map: lane c with its stop line, intersection i, crossing lane cy, the two highways. -/
def structures : List Structure :=
  [ { Build.lane 10 [(m (-80), m 0), (m 0, m 0), (m 0, cm 350), (m (-80), cm 350)] Build.east
        (enters := some 30) with ways := some [40] }
  , { Build.rect 11 .stopLine (cm (-150)) (m 0) (cm (-100)) (cm 350) with
        markedBy := some .pavement, entranceOf := [10], entranceObserved := true }
  , { Build.lane 20 [(m 7, m (-130)), (cm 1050, m (-130)), (cm 1050, m (-7)), (m 7, m (-7))] Build.north
        (enters := some 30) with ways := some [41] }
  , { Build.rect 30 .intersection (m 0) (m (-7)) (m 14) (m 7) with ways := some [40, 41] }
  , Build.rect 40 .highway (m (-80)) (m (-7)) (m 100) (m 7)
  , Build.rect 41 .highway (m 0) (m (-130)) (m 14) (m 60) ]

def stopC : Device := Build.sign 50 .stopSign [10]
def stopCy : Device := Build.sign 51 .stopSign [20]
def yieldC : Device := Build.sign 52 .yieldSign [10]
def police (gov : List RegionId) : Device :=
  { Build.device 60 .humanDirection gov with humanRole := some .policeOfficer }
def operatingSignal (gov : List RegionId) : Device :=
  { Build.signal 61 gov [.circularRed] with inoperative := some false, uncovered := some true }
def darkSignal (gov : List RegionId) : Device :=
  { Build.signal 61 gov [.dark] with inoperative := some true, uncovered := some true }

/-- A profile entry: x's centre (cm along x), speed (m/s), longitudinal acceleration (m/s²). -/
abbrev Step := Int × Int × Int

def runProfile : List Step :=
  [(-4000, 10, 0), (-3000, 10, 0), (-2000, 10, 0), (-1000, 10, 0), (0, 10, 0), (1000, 10, 0)]
def stopProfile : List Step :=
  [(-4000, 10, 0), (-3000, 10, -2), (-2100, 8, -3), (-1300, 6, -3), (-700, 3, -3),
   (-395, 0, 0), (-395, 0, 0), (-200, 2, 2), (400, 6, 2)]
def yieldProfile : List Step :=
  [(-4000, 10, 0), (-3000, 10, -2), (-2100, 8, -3), (-1300, 6, -3), (-700, 4, -3),
   (-395, 3, -3), (0, 3, 0), (400, 4, 1)]
def jumpProfile : List Step :=
  [(-2650, 6, 0), (-2050, 6, 0), (-1450, 6, 0), (-850, 6, 0), (-250, 6, 0), (350, 6, 0)]
def histProfile : List Step :=
  [(-395, 4, 0), (5, 4, 0), (405, 4, 0)]

/-- x at observation k of a profile. -/
def xAt (prof : List Step) (k : Nat) : RoadUser :=
  let (p, v, a) := prof.getD k (0, 0, 0)
  let (p0, _, _) := prof.getD 0 (0, 0, 0)
  Build.withKin
    (Build.user 1 [.motorVehicle] (cm p, cm 175) Build.east (Units.metresPerSecond v)
      (cm 225, cm 90, cm 75) (some (cm (p - p0))))
    (fun kn => { kn with accelLongitudinal := some (Units.metresPerSecondSq a) })

/-- y northbound on cy, its front 10.75 m short of i at k = 7. -/
def yAt (k : Nat) : RoadUser :=
  Build.withKin
    (Build.user 2 [.motorVehicle] (cm 875, cm (-2000 + 1200 * ((Int.ofNat k) - 7))) Build.north
      (Units.metresPerSecond 12) (cm 225, cm 90, cm 75))
    (fun kn => { kn with accelLongitudinal := some (Units.metresPerSecondSq 0) })

/-- A trace of x on a profile, with the devices and the other users given. -/
def traceOf (prof : List Step) (devices : List Device) (others : Nat → List RoadUser := fun _ => []) : Trace :=
  Build.trace prof.length 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) (xAt prof k :: others k) structures devices

/-- `forbid` (violated): All-way stop: a stop sign governs every approach of i; a pavement-marked stop line marks x's lane c; x passes the line without a rest and enters i (NRS_484B_257_1_o1 violated). -/
def forbidTrace : Trace := traceOf runProfile [stopC, stopCy]

/-- `permit` (compliant): Same; x rests within p.stop_point_tolerance of the line, short of it, then enters. -/
def permitTrace : Trace := traceOf stopProfile [stopC, stopCy]

/-- `idle` (not_applicable): No stop or yield sign governs any approach of i; x enters without stopping. -/
def idleTrace : Trace := traceOf runProfile []

/-- `blind` (unknown): As in forbid, but dev.governs is not observed for the stop sign and the signal head: whether a sign governs c is unknown. -/
def blindTrace : Trace := traceOf runProfile [stopC, stopCy]

/-- `branch_1` (not_applicable): A police officer (dev.human_direction role police_officer) governs c at the entry; x passes the stop sign without stopping. -/
def branch_1Trace : Trace := traceOf runProfile [stopC, stopCy, police [10]]

/-- `branch_2` (compliant): Yield sign on c; x decelerates on the approach, short of the line, and enters without a rest. -/
def branch_2Trace : Trace := traceOf yieldProfile [yieldC]

/-- `branch_3` (not_applicable): an operating traffic signal head (circular red, not inoperative)
    governs c; x passes the stop sign without stopping: the signal exception lifts the duty. -/
def branch_3Trace : Trace := traceOf runProfile [stopC, stopCy, operatingSignal [10]]

/-- `branch_4` (not_applicable): an operating signal head governs the intersection i itself (not c);
    x passes the stop sign without stopping. -/
def branch_4Trace : Trace := traceOf runProfile [stopC, stopCy, operatingSignal [30]]

/-- `branch_5` (not_applicable): a police officer governs the intersection i itself (not c); x passes
    the stop sign without stopping. -/
def branch_5Trace : Trace := traceOf runProfile [stopC, stopCy, police [30]]

/-- `branch_6` (violated): the signal head governing c is dark and inoperative: no exception; x passes
    the stop sign without stopping. -/
def branch_6Trace : Trace := traceOf runProfile [stopC, stopCy, darkSignal [10]]

/-- `branch_7` (violated): x occupies c only at the observation before its entry (wholly inside i at
    the entry); stop sign on c, no rest. -/
def branch_7Trace : Trace := traceOf jumpProfile [stopC, stopCy]

/-- `history_boundary` (violated): The recording begins with x already inside the stop zone of the line, moving; no rest recorded; x enters i: the composed search, over what the recording holds, finds no act. -/
def history_boundaryTrace : Trace := traceOf histProfile [stopC, stopCy]

/-- `purpose_device_instruction_on` (violated): The forbid scene, stop sign governing c, x enters without a rest. -/
def purpose_device_instruction_onTrace : Trace := traceOf runProfile [stopC, stopCy]

/-- `purpose_device_instruction_off` (not_applicable): The same scenes with the stop signs removed. -/
def purpose_device_instruction_offTrace : Trace := traceOf runProfile []

/-- `no_effect_1_complied` (compliant): x rests at its line and enters with the crossing clear: NRS_484B_257_1_o2 applies and is complied with; this node is compliant. -/
def no_effect_1_compliedTrace : Trace := traceOf stopProfile [stopC]

/-- `no_effect_1_broken` (compliant): x rests at its line, then enters in front of a vehicle on an unsigned crossing highway within the hazard gap: NRS_484B_257_1_o2 is violated; this node, which judges only the stop at the entrance, is compliant. -/
def no_effect_1_brokenTrace : Trace := traceOf stopProfile [stopC] (fun k => [yAt k])

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_257_2_o1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("x", 1)]
    expected := expected
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.governs"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .violated
  , witness "history_boundary" history_boundaryTrace .violated (boundary := "the approach start upstream of the stop line and any rest made there lie before the recording begins")
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable
  , witness "no_effect_1_complied" no_effect_1_compliedTrace .compliant
  , witness "no_effect_1_broken" no_effect_1_brokenTrace .compliant ]

end TrafficSpecWitness.NRS_484B_257_2_o1
