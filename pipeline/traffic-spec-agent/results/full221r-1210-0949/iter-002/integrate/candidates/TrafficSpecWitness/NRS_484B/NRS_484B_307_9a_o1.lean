/-
  Witnesses for NRS_484B_307_9a_o1.

  Geometry (the witness's own figures): an intersection X (region 10), the square
  x, y ∈ [−10 m, 10 m]; a northbound approach lane L (region 11), x ∈ [−4 m, 0 m],
  y ∈ [−40 m, −10 m], entering X. A signal head (device 20) governs L. The car s (track 1, a
  motor vehicle, half-length 2 m, half-width 1 m) starts on L at (−2 m, −20.25 m) heading north at
  10 m/s; scenes every 50 ms (72 scenes, 0 … 3550 ms), so the heading integration step is met.
  - straight: s keeps north at 0.5 m per scene; its footprint first overlaps X at k = 17 and
    leaves it at k = 65; yaw 0 throughout.
  - left: as straight to k = 30 (at (−2 m, −5.25 m)), then 20 scenes yawing at +90 °/s while its
    heading rotates from north to west and its position moves to (−8 m, 0.75 m), then west at
    0.5 m per scene; it leaves X at k = 59 with a heading change near +90°.
  - right: the mirror, yawing at −90 °/s to east, leaving X at k = 67 with a change near −90°.
  Positions are written; occupancy is derived from the footprints.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_9a_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_9a_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def intersectionX : Structure := Build.rect 10 .intersection (m (-10)) (m (-10)) (m 10) (m 10)
def laneL : Structure :=
  Build.lane 11 [(m (-4), m (-40)), (m 0, m (-40)), (m 0, m (-10)), (m (-4), m (-10))] Build.north
    (enters := some 10)

def head (shows : List SignalIndication) : Device := Build.signal 20 [11] shows

/-- A pose: position, heading, yaw rate. -/
abbrev Pose := Vec × Vec × Q

def straightPath (k : Nat) : Pose :=
  ((cm (-200), cm (-2025 + 50 * (k : Int))), Build.north, Units.degrees 0)

def leftPath (k : Nat) : Pose :=
  if k ≤ 30 then straightPath k
  else if k ≤ 50 then
    let i : Int := (k : Int) - 30
    ((cm (-200 - 30 * i), cm (-525 + 30 * i)), (Units.ratio (-i) 1, Units.ratio (20 - i) 1), Units.degrees 90)
  else
    let j : Int := (k : Int) - 50
    ((cm (-800 - 50 * j), cm 75), Build.west, Units.degrees 0)

def rightPath (k : Nat) : Pose :=
  if k ≤ 30 then straightPath k
  else if k ≤ 50 then
    let i : Int := (k : Int) - 30
    ((cm (-200 + 30 * i), cm (-525 + 30 * i)), (Units.ratio i 1, Units.ratio (20 - i) 1), Units.degrees (-90))
  else
    let j : Int := (k : Int) - 50
    ((cm (400 + 50 * j), cm 75), Build.east, Units.degrees 0)

def car (p : Pose) : RoadUser :=
  Build.withKin (Build.user 1 [.motorVehicle] p.1 p.2.1 (Units.metresPerSecond 10) (m 2, m 1, cm 75))
    (fun kn => { kn with yawRate := some p.2.2 })

def mkTraceOn (structures : List Structure) (devices : List Device) (path : Nat → Pose) : Trace :=
  Build.trace 72 0 (Units.milliseconds 50) fun k t =>
    Build.scene t (some 1) [car (path k)] structures devices

def mkTrace (devices : List Device) (path : Nat → Pose) : Trace :=
  mkTraceOn [intersectionX, laneL] devices path

/-- The roadway variant: a northbound roadway approach segment R (region 12), x ∈ [−8 m, 0 m],
    y ∈ [−40 m, −10 m], recorded as entering X; a northbound lane L2 (region 13), x ∈ [−8 m, −4 m],
    entering X, which s (x ∈ [−3 m, −1 m]) never occupies; a southbound lane L3 (region 14),
    x ∈ [−2.5 m, 3 m], recorded as entering no intersection, which s overlaps on the approach. -/
def roadwayR : Structure :=
  { Build.rect 12 .roadway (m (-8)) (m (-40)) (m 0) (m (-10)) with
    lane := some { direction := some Build.north, entersIntersection := some 10 } }
def laneL2 : Structure :=
  Build.lane 13 [(m (-8), m (-40)), (m (-4), m (-40)), (m (-4), m (-10)), (m (-8), m (-10))] Build.north
    (enters := some 10)
def laneL3 : Structure :=
  Build.lane 14 [(cm (-250), m (-40)), (m 3, m (-40)), (m 3, m (-10)), (cm (-250), m (-10))] Build.south
    (entersNone := true)

/-- `forbid` (violated): s, a car in a left-turn lane whose head displays circular_red and green_arrow(left), enters the intersection and drives straight through, leaving it with a heading change below the turn threshold. -/
def forbidTrace : Trace := mkTrace [head [.circularRed, .greenArrow .left]] straightPath

/-- `permit` (compliant): The same approach and head; s turns left by a right angle and leaves the intersection. -/
def permitTrace : Trace := mkTrace [head [.circularRed, .greenArrow .left]] leftPath

/-- `idle` (not_applicable): The head displays circular_green only; s drives straight through. -/
def idleTrace : Trace := mkTrace [head [.circularGreen]] straightPath

/-- `blind` (unknown): As in forbid, but the head's state at the entry is not observed. -/
def blindTrace : Trace := mkTrace [head [.circularRed, .greenArrow .left]] straightPath

/-- `purpose_device_instruction_on` (violated): A head displaying circular_red and green_arrow(left) governs s's left-turn lane; s enters and drives straight through, against the arrow's instruction. -/
def purpose_device_instruction_onTrace : Trace := mkTrace [head [.circularRed, .greenArrow .left]] straightPath

/-- `purpose_device_instruction_off` (not_applicable): The same conduct, but no signal head governs s's lane: there is no device instruction, and s drives straight through. -/
def purpose_device_instruction_offTrace : Trace := mkTrace [] straightPath

/-- `branch_1` (compliant): the head displays circular_red and green_arrow(right); s turns right. -/
def branch_1Trace : Trace := mkTrace [head [.circularRed, .greenArrow .right]] rightPath

/-- `branch_2` (violated): the head displays circular_red and green_arrow(u_turn); s drives straight. -/
def branch_2Trace : Trace := mkTrace [head [.circularRed, .greenArrow .uTurn]] straightPath

/-- `branch_3` (compliant): the head displays circular_red and green_arrow(straight); s drives straight. -/
def branch_3Trace : Trace := mkTrace [head [.circularRed, .greenArrow .straight]] straightPath

/-- `branch_4` (violated): the head displays circular_red and green_arrow(right); s turns left. -/
def branch_4Trace : Trace := mkTrace [head [.circularRed, .greenArrow .right]] leftPath

/-- `branch_5` (violated): s approaches on the roadway segment R, the only carrier it occupies that
    enters X (no lane it occupies does), governed by a head displaying circular_red and
    green_arrow(left); s drives straight through. -/
def branch_5Trace : Trace :=
  mkTraceOn [intersectionX, roadwayR, laneL2, laneL3]
    [Build.signal 20 [12] [.circularRed, .greenArrow .left]] straightPath

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_307_9a_o1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, 3550)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.traffic_signal"]
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .violated ]

end TrafficSpecWitness.NRS_484B_307_9a_o1
