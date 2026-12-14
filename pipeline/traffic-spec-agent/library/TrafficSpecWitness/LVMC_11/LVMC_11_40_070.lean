/-
  Witnesses for LVMC_11_40_070.

  Geometry (the witness's own figures, nowhere in the rule): an eastbound lane 10 (x ∈ [-30, 0],
  y ∈ [0, 4]) entering intersection 20 (x ∈ [0, 15], y ∈ [-10, 14]). The subject, track 1, rides
  along y = 2 with half-extent 1 m × 0.3 m. Seven instants 1 s apart: in the moving scenes it is
  at x = -16, -12, -8, -4, 0 (straddling the lane and the intersection), 4, 8 at 4 m/s; in the
  permit scene it halts at x = -4 (instants 2–3) before entering.

  Devices: stop sign 100, traffic signal 101 (circular red), yield sign 102, regulatory sign 103
  (do_not_enter), lane-control signal 104 (red X), each governing lane 10 where present; a police
  officer 200 (human direction, proceed) governing lane 10 and intersection 20 in `branch_1`.

  The rule reads `lawful (asClassPurpose vehicle deviceInstruction)`: every witness ranges it over
  `members`, five small vehicle rules declaring the purpose device_instruction, one per device kind
  (halt within the last 3 s before entering past a stop sign; no entry on a red signal; at most
  3 m/s entering past a yield sign; no travel on a lane a do_not_enter sign governs; none on a lane
  under a red X).
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_40_070
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_40_070

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-! ### The set members: vehicle rules stating a device's instruction -/

def vV : Arg := .var "v"

def memberCls : Formula := .atom "ru_aggregate" [vV, .lit "DEF-NRS-484A-320::vehicle"] []

/-- `v` occupies a lane that a device of kind `k` satisfying `extra` governs. -/
def onGovernedLane (k : String) (extra : Formula) : Formula :=
  .existsRegion (.lit "lane") "r"
    (.and (.atom "rel_occupies" [vV, .var "r"] [])
      (.existsDevice (.lit k) "d" (.and (.atom "dev_governs" [.var "d", .var "r"] []) extra)))

def inIntersection : Formula :=
  .existsRegion (.lit "intersection") "i" (.atom "rel_occupies" [vV, .var "i"] [])

def member (id : String) (obl : Formula) : Rule :=
  { id := id
    laws := [id]
    binders := [ { name := "v", cls := memberCls } ]
    applicability := .tt
    obligation := obl
    purposes := [.deviceInstruction] }

def stopMember : Rule :=
  member "W_STOP_SIGN"
    (.not (.and (onGovernedLane "stop_sign" .tt)
      (.and inIntersection
        (.not (.onceWithin .time (.lit (Units.seconds 3) .second) "v"
          (.cmp (.measure "kin_speed" [vV]) .eq (.lit Q.zero .metrePerSecond)))))))

def redMember : Rule :=
  member "W_RED_SIGNAL"
    (.not (.and (onGovernedLane "traffic_signal"
                  (.atom "dev_traffic_signal_shows" [.var "d", .lit "circular_red"] []))
                inIntersection))

def yieldMember : Rule :=
  member "W_YIELD_SIGN"
    (.not (.and (onGovernedLane "yield_sign" .tt)
      (.and inIntersection
        (.cmp (.measure "kin_speed" [vV]) .gt (.lit (Units.metresPerSecond 3) .metrePerSecond)))))

def doNotEnterMember : Rule :=
  member "W_DO_NOT_ENTER"
    (.not (onGovernedLane "regulatory_sign"
      (.atom "dev_regulatory_sign_code" [.var "d", .lit "do_not_enter"] [])))

def redXMember : Rule :=
  member "W_RED_X"
    (.not (onGovernedLane "lane_control_signal"
      (.atom "dev_lane_control_signal_state" [.var "d", .lit "red_x"] [])))

def members : List Rule := [stopMember, redMember, yieldMember, doNotEnterMember, redXMember]

/-! ### The scene -/

def laneL : Structure :=
  Build.lane 10 [(m (-30), m 0), (m 0, m 0), (m 0, m 4), (m (-30), m 4)] Build.east
    (enters := some 20)

def junction : Structure := Build.rect 20 .intersection (m 0) (m (-10)) (m 15) (m 14)

def structures : List Structure := [laneL, junction]

def stopSign : Device := Build.sign 100 .stopSign [10]
def redSignal : Device := Build.signal 101 [10] [.circularRed]
def yieldSign : Device := Build.sign 102 .yieldSign [10]
def doNotEnter : Device :=
  { Build.sign 103 .regulatorySign [10] with code := some .doNotEnter, conditions := some {} }
def redX : Device :=
  { Build.device 104 .laneControlSignal [10] with laneControl := some .redX }
def officer : Device :=
  { Build.device 200 .humanDirection [10, 20] with
      humanRole := some .policeOfficer, humanIndication := some .proceed }

def body : Q × Q × Q := (m 1, cm 30, cm 60)

/-- Moving at 4 m/s without halting: x = -16 + 4k. -/
def movingUser (cls : RoadUserClass) (k : Nat) : RoadUser :=
  Build.user 1 [cls] (m (-16 + 4 * (Int.ofNat k)), m 2) Build.east (Units.metresPerSecond 4) body

def movingTrace (cls : RoadUserClass) (devs : List Device) : Trace :=
  Build.trace 7 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [movingUser cls k] structures devs

/-- Halting at x = -4 (instants 2 and 3), then entering. -/
def haltingUser (k : Nat) : RoadUser :=
  let (x, v) : Int × Int :=
    match k with
    | 0 => (-12, 4) | 1 => (-7, 3) | 2 => (-4, 0) | 3 => (-4, 0)
    | 4 => (-2, 2) | 5 => (0, 2) | _ => (3, 3)
  Build.user 1 [.bicycle] (m x, m 2) Build.east (Units.metresPerSecond v) body

/-- `forbid` (violated): Electric scooter s approaches an intersection on a lane a stop sign governs and enters the intersection without coming to rest; the vehicle stop-sign rule, read as binding s, is violated. -/
def forbidTrace : Trace := movingTrace .electricScooter [stopSign]

/-- `permit` (compliant): Bicycle s halts at the stop line before entering the same intersection, then proceeds. -/
def permitTrace : Trace :=
  Build.trace 7 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [haltingUser k] structures [stopSign]

/-- `idle` (not_applicable): The subject is a passenger car (ru.motor_vehicle) at the same stop sign. -/
def idleTrace : Trace := movingTrace .motorVehicle [stopSign]

/-- `blind` (unknown): Bicycle s enters the intersection without halting; what the stop sign governs is unobserved. -/
def blindTrace : Trace := movingTrace .bicycle [stopSign]

/-- `branch_1` (not_applicable): A police officer (dev.human_direction role police_officer, indication proceed) governs the lane of bicycle s, which enters the intersection past the stop sign without halting. -/
def branch_1Trace : Trace := movingTrace .bicycle [stopSign, officer]

/-- `branch_2` (violated): bicycle s enters the intersection from a lane a traffic signal showing circular red governs. -/
def branch_2Trace : Trace := movingTrace .bicycle [redSignal]

/-- `branch_3` (violated): electric bicycle s enters the intersection at 4 m/s from a lane a yield sign governs. -/
def branch_3Trace : Trace := movingTrace .electricBicycle [yieldSign]

/-- `branch_4` (violated): bicycle s rides on a lane a do_not_enter regulatory sign governs. -/
def branch_4Trace : Trace := movingTrace .bicycle [doNotEnter]

/-- `branch_5` (violated): electric scooter s rides on a lane under a red X lane-control signal. -/
def branch_5Trace : Trace := movingTrace .electricScooter [redX]

/-- `purpose_device_instruction_on` (violated): The forbid scene with the stop sign governing the lane of s. -/
def purpose_device_instruction_onTrace : Trace := movingTrace .electricScooter [stopSign]

/-- `purpose_device_instruction_off` (compliant): The same scene with every traffic-control device removed. -/
def purpose_device_instruction_offTrace : Trace := movingTrace .electricScooter []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_40_070"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := members }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.governs"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .violated
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .compliant ]

end TrafficSpecWitness.LVMC_11_40_070
