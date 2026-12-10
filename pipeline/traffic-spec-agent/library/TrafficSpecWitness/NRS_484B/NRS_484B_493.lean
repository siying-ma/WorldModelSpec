/-
  Witnesses for NRS_484B_493.

  Geometry (the witness's own figures, nowhere in the rule): highway h (region 10) spans
  x ∈ [-50, 50], y ∈ [-5, 15]; one-way roadway w (11) on h spans y ∈ [0, 10], its designated
  direction east, so its left-hand side is north. Road edge eL (12) on h is the strip y ∈ [10, 10.2]
  with reference point (0, 10) (left of w's direction); road edge eR (13) on h is the strip
  y ∈ [-0.2, 0] with reference point (0, 0) (right). s (track 1), a motor vehicle heading east,
  half-length 2.5 m, half-width 1 m: on the left-hand side its centre is at y = 8.7 (body 0.3 m from
  eL, 7.7 m from eR); on the right-hand side at y = 1.3 (0.3 m from eR, 7.7 m from eL). A no_parking
  regulatory sign (device 20), conditions read and empty, governs w. A no_parking curb zone (14) on
  h, y ∈ [9.5, 10], x ∈ [-10, 10], is used only by branch_3. Three instants, 1 s apart; the rule
  looks back at nothing.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_493
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_493

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def hwy : Structure := Build.rect 10 .highway (m (-50)) (m (-5)) (m 50) (m 15)

def roadway : Structure :=
  { Build.rect 11 .oneWayRoadway (m (-50)) (m 0) (m 50) (m 10) with
      lane := some { direction := some Build.east }
      ways := some [10] }

def edgeLeft : Structure :=
  { Build.rect 12 .roadEdge (m (-50)) (m 10) (m 50) (cm 1020) with
      position := some (m 0, m 10)
      ways := some [10] }

def edgeRight : Structure :=
  { Build.rect 13 .roadEdge (m (-50)) (cm (-20)) (m 50) (m 0) with
      position := some (m 0, m 0)
      ways := some [10] }

def curbZone : Structure :=
  { Build.rect 14 .curbZone (m (-10)) (cm 950) (m 10) (m 10) with
      curbKind := some .noParking
      ways := some [10] }

def noParkingSign : Device :=
  { Build.sign 20 .regulatorySign [11] with
      code := some .noParking
      conditions := some {} }

/-- s at (x, y), heading east at `speed`, with the doors `doors` open. -/
def subjectAt (x y speed : Q) (doors : List DoorSide) : RoadUser :=
  Build.withSignals
    (Build.user 1 [.motorVehicle] (x, y) Build.east speed (cm 250, m 1, cm 75))
    (fun sg => { sg with doorsOpen := some doors })

/-- The scene family: s's centre at y = `y`, moving at `speed` (x advancing with it), the doors,
    whether the sign and the curb zone are present, and the declared assumption. -/
def mkTrace (y speed : Q) (doors : List DoorSide) (sign curb city : Bool) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subjectAt (Q.mul speed (Q.ofInt (Int.ofNat k))) y speed doors ]
      ([hwy, roadway, edgeLeft, edgeRight] ++ (if curb then [curbZone] else []))
      (if sign then [noParkingSign] else [])
      (assumptions := [("asm.within_city_limits", city)])

def yLeft : Q := cm 870
def yRight : Q := cm 130

/-- `forbid` (violated): s, a vehicle, is at rest with its doors closed, its footprint overlapping one-way roadway w lying on highway h, 0.3 m from the road edge on the left of w's direction and 8 m from the edge on its right; a no_parking sign with empty conditions governs the region s overlaps; asm.within_city_limits declared true; no other road user is in the scene. -/
def forbidTrace : Trace := mkTrace yLeft Q.zero [] true false true

/-- `permit` (compliant): As forbid, but s is at rest with its curb door open, receiving a passenger. -/
def permitTrace : Trace := mkTrace yLeft Q.zero [.curb] true false true

/-- `idle` (not_applicable): As forbid, but s is 0.3 m from the right edge and 8 m from the left one: it is on the right-hand side. -/
def idleTrace : Trace := mkTrace yRight Q.zero [] true false true

/-- `blind` (unknown): As forbid, but the designated direction of w is not observed, so which side is left cannot be decided. -/
def blindTrace : Trace := mkTrace yLeft Q.zero [] true false true

/-- `purpose_standing_or_parking_halt` (violated): s, a vehicle, is at rest with its doors closed on one-way roadway w of highway h, 0.3 m from the left edge and 8 m from the right edge of w's direction; a no_parking sign with empty conditions governs the region; asm.within_city_limits declared true; no other road user is in the scene. -/
def purpose_standing_or_parking_haltTrace : Trace := mkTrace yLeft Q.zero [] true false true

/-- `purpose_standing_or_parking_move` (compliant): As purpose_standing_or_parking_halt, but s drives along w at 5 m/s. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  mkTrace yLeft (Units.metresPerSecond 5) [] true false true

/-- `purpose_device_instruction_on` (violated): As purpose_standing_or_parking_halt: the no_parking sign giving notice is erected and governs the region s overlaps. -/
def purpose_device_instruction_onTrace : Trace := mkTrace yLeft Q.zero [] true false true

/-- `purpose_device_instruction_off` (not_applicable): As purpose_standing_or_parking_halt, but no sign or curb zone gives notice of a prohibition at the region s overlaps. -/
def purpose_device_instruction_offTrace : Trace := mkTrace yLeft Q.zero [] false false true

/-- `branch_1` (not_applicable): As forbid, but no sign or curb zone prohibits standing or parking at the region s overlaps. -/
def branch_1Trace : Trace := mkTrace yLeft Q.zero [] false false true

/-- `branch_2` (not_applicable): As forbid, but the trace declares asm.within_city_limits false: the way is no street. -/
def branch_2Trace : Trace := mkTrace yLeft Q.zero [] true false false

/-- `branch_3` (violated): As forbid, but no sign: a no_parking curb zone on h, which s's body
    overlaps along the left curb, gives the notice. -/
def branch_3Trace : Trace := mkTrace yLeft Q.zero [] false true true

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_493"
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
  , witness "blind" blindTrace (.unknown []) ["st.lane_direction"]
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .violated ]

end TrafficSpecWitness.NRS_484B_493
