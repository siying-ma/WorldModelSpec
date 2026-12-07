/-
  Witnesses for NRS_484B_307_7a_o3.

  Geometry (every figure is the witness's own and appears nowhere in the rule):
  - intersection x (region 10): the square (0,0)–(20,20);
  - carrier c (region 1): a northbound lane, x ∈ [10,14], y ∈ [-50,0], entering x;
  - carrier c2 (region 2): a southbound lane, x ∈ [8,12], y ∈ [20,70], entering x;
  - head h (device 100) governs c; head h2 (device 101) governs c2.
  - the subject s (track 1), a motor vehicle 5 m × 2 m, at x = 12 heading north;
    the other car o (track 2), the same size, at x = 11 heading south: under constant velocities
    their centres pass 1 m apart (below p.conflict_clearance 2.5 m) within p.conflict_horizon (3 s).
  Instants every 1 s. Speeds and positions per witness below. The lawful-ness of o is read over
  one small member rule of purpose device_instruction: a road user that occupies an intersection
  having entered it from a carrier whose head shows circular_red is in breach.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_7a_o3
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_7a_o3

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (cm 250, cm 100, cm 75)

def structures : List Structure :=
  [ Build.rect 10 .intersection (m 0) (m 0) (m 20) (m 20)
  , Build.lane 1 [(m 10, m (-50)), (m 14, m (-50)), (m 14, m 0), (m 10, m 0)] Build.north
      (enters := some 10)
  , Build.lane 2 [(m 8, m 20), (m 12, m 20), (m 12, m 70), (m 8, m 70)] Build.south
      (enters := some 10) ]

/-- The subject at (12, y), northbound, at a speed and a longitudinal acceleration. -/
def subj (y : Int) (speed : Q) (accel : Q) : RoadUser :=
  Build.withKin (Build.user 1 [.motorVehicle] (m 12, m y) Build.north speed carExtent)
    fun k => { k with accelLongitudinal := some accel }

/-- The other car at (11, y), southbound at 6 m/s, constant speed. -/
def other (y : Int) : RoadUser :=
  Build.withKin (Build.user 2 [.motorVehicle] (m 11, m y) Build.south (Units.metresPerSecond 6) carExtent)
    fun k => { k with accelLongitudinal := some Q.zero }

def fyaHead : Device := Build.signal 100 [1] [.flashingYellowArrow .left]
def greenHead : Device := Build.signal 101 [2] [.circularGreen]
def redHeadOther : Device := Build.signal 101 [2] [.circularRed]

/-- The member rule `lawful` ranges over: entering an intersection from a carrier whose head shows
    circular_red is a breach. -/
def redMember : Rule :=
  { id := "member_circular_red"
    laws := []
    binders := [ { name := "v", cls := .tt } ]
    applicability :=
      .existsDevice (.lit "traffic_signal") "g"
        (.existsRegion (.lit "intersection") "y"
          (.existsRegion (.lit "travel_region") "r"
            (.and (.atom "dev_governs" [.var "g", .var "r"] [])
              (.and (.atom "st_lane_enters" [.var "r", .var "y"] [])
                (.and (.atom "dev_traffic_signal_shows" [.var "g", .lit "circular_red"] [])
                  (.and (.atom "rel_occupies" [.var "v", .var "y"] [])
                    (.since (.atom "rel_occupies" [.var "v", .var "y"] [])
                            (.atom "rel_occupies" [.var "v", .var "r"] []))))))))
    obligation := .ff
    purposes := [.deviceInstruction] }

/-- The conflict trace: s from c into x at the given speeds/accelerations; o from c2 into x. -/
def conflictTrace (sy : Nat → Int) (sv : Nat → Q) (sa : Q) (devices : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subj (sy k) (sv k) sa, other (24 - 6 * (Int.ofNat k)) ]
      structures
      devices

/-- `forbid` (violated): s at 6 m/s keeps its speed, y = -3, 3, 9 (in c, then in x having entered
    from c); o, which entered from c2 on circular_green, y = 24, 18, 12: at 1 s and 2 s it is within x
    and the centres close to 1 m in 1.25 s and 0.25 s. -/
def forbidTrace : Trace :=
  conflictTrace (fun k => -3 + 6 * (Int.ofNat k)) (fun _ => Units.metresPerSecond 6) Q.zero
    [fyaHead, greenHead]

/-- `permit` (compliant): the same turn under flashing_yellow_arrow(left), no other road user. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subj (-3 + 6 * (Int.ofNat k)) (Units.metresPerSecond 6) Q.zero ]
      structures
      [fyaHead]

/-- `idle` (not_applicable): the head governing c shows circular_red only; s waits on c. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ subj (-3) Q.zero Q.zero ]
      structures
      [Build.signal 100 [1] [.circularRed]]

/-- `purpose_device_instruction_on` (violated): s on c at 2 m/s, y = -6, -4 (on c throughout); o
    within x, y = 14, 8: the centres close to 1 m in 2.5 s and 1.5 s. -/
def onOffTrace (devices : List Device) : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subj (-6 + 2 * (Int.ofNat k)) (Units.metresPerSecond 2) Q.zero, other (14 - 6 * (Int.ofNat k)) ]
      structures
      devices

def purpose_device_instruction_onTrace : Trace := onOffTrace [fyaHead, greenHead]

/-- `blind` (unknown): the scenes of `purpose_device_instruction_on` (s moving on c towards x, o
    within x on a conflicting closest approach), with which regions the heads govern unobserved.
    s stays on c, so the intersection itself (whose entry topology is unrecorded) is never a
    carrier s occupies, and only `dev.governs` decides. -/
def blindTrace : Trace := onOffTrace [fyaHead, greenHead]

/-- `purpose_device_instruction_off` (not_applicable): the same scenes with no device at all (the
    purpose control requires the second witness to hold none): no head governs c. -/
def purpose_device_instruction_offTrace : Trace := onOffTrace []

/-- `branch_1` (compliant): the forbid conflict, but s decelerates at 2 m/s² (more than
    p.conflict_response_deceleration): speeds 6, 4, 2 m/s, y = -3, 3, 7. -/
def branch_1Trace : Trace :=
  conflictTrace (fun k => if k == 0 then -3 else if k == 1 then 3 else 7)
    (fun k => Units.metresPerSecond (6 - 2 * (Int.ofNat k))) (Units.metresPerSecondSq (-2))
    [fyaHead, greenHead]

/-- `branch_2` (compliant): s at rest on c under flashing_yellow_arrow(left) while o, within x,
    approaches on a conflicting closest approach (y = 14, 8, 2; closest approach 1 m in 2.83 s,
    1.83 s, 0.83 s). -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subj (-3) Q.zero Q.zero, other (14 - 6 * (Int.ofNat k)) ]
      structures
      [fyaHead, greenHead]

/-- `branch_3` (compliant): the forbid scenes, but o entered x from c2 on circular_red: it is not
    lawfully within the intersection, and the subject owes it nothing under this rule. -/
def branch_3Trace : Trace :=
  conflictTrace (fun k => -3 + 6 * (Int.ofNat k)) (fun _ => Units.metresPerSecond 6) Q.zero
    [fyaHead, redHeadOther]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_307_7a_o3"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, 2000)
    boundary := boundary
    setMembers := [redMember] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.governs"]
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant ]

end TrafficSpecWitness.NRS_484B_307_7a_o3
