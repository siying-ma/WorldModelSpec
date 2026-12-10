/-
  Witnesses for NRS_484B_769.

  Geometry (the witness's own figures, nowhere in the rule): a roadway `10` spanning x ∈ [0, 100],
  y ∈ [0, 10], and a sidewalk `11` beside it, y ∈ [10, 14]. The subject (track 1) is a small device
  of half-length 0.8 m, half-width 0.3 m, riding east at 4 m/s; at y = 5 it lies wholly on the
  roadway, at y = 12 wholly on the sidewalk (its footprint y ∈ [11.7, 12.3], clear of the roadway's
  edge by 1.7 m). Three observations, 1 s apart; the rule reads nothing in the past.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_769
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_769

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def structures : List Structure :=
  [ Build.rect 10 .roadway (m 0) (m 0) (m 100) (m 10)
  , Build.rect 11 .sidewalk (m 0) (m 10) (m 100) (m 14) ]

/-- The subject: a device of `classes` at y, riding east, showing indicator `ti` and hand signal
    `hs` (`none`: not observed). -/
def rider (classes : List RoadUserClass) (k : Nat) (y : Q) (ti : TurnIndicatorState)
    (hs : Option HandSignal) : RoadUser :=
  Build.withSignals
    (Build.user 1 classes (m (20 + 4 * (k : Int)), y) Build.east (Units.metresPerSecond 4)
      (cm 80, cm 30, cm 60))
    fun sg => { sg with turnIndicator := some ti, handSignal := hs }

def sceneTrace (classes : List RoadUserClass) (y : Q) (ti : TurnIndicatorState)
    (hs : Option HandSignal) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [ rider classes k y ti hs ] structures [ ]

/-- `forbid` (violated): An electric scooter on a roadway shows its left turn indicator while its rider gives no arm signal. -/
def forbidTrace : Trace := sceneTrace [.electricScooter] (m 5) .left (some .noSignal)

/-- `permit` (compliant): The same scooter shows its left indicator and its rider gives a left arm signal. -/
def permitTrace : Trace := sceneTrace [.electricScooter] (m 5) .left (some .left)

/-- `idle` (not_applicable): The scooter shows its left indicator on a sidewalk, off any roadway. -/
def idleTrace : Trace := sceneTrace [.electricScooter] (m 12) .left (some .noSignal)

/-- `blind` (unknown): As in forbid, but the rider's arm signal is not observed. -/
def blindTrace : Trace := sceneTrace [.electricScooter] (m 5) .left (some .noSignal)

/-- `branch_1` (compliant): An electric bicycle on a roadway shows its right indicator and its rider gives a right arm signal with the right arm. -/
def branch_1Trace : Trace := sceneTrace [.electricBicycle] (m 5) .right (some .right)

/-- `branch_2` (compliant): A bicycle with no indicator rides on a roadway and its rider gives no signal. -/
def branch_2Trace : Trace := sceneTrace [.bicycle] (m 5) .off (some .noSignal)

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_769"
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
  , witness "blind" (Build.masked (Build.manifest ["sig.hand_signal"]) blindTrace) (.unknown []) ["sig.hand_signal"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant ]

end TrafficSpecWitness.NRS_484B_769
