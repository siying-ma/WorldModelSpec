/-
  Witnesses for NRS_484B_307_8d.

  Geometry (metres, +x east, +y north):
    - intersection 1: the rectangle x ∈ [-6, 6], y ∈ [0, 12], on highways 20 (north–south) and 21
      (east–west);
    - lane 10 (c): northbound approach x ∈ [0, 6], y ∈ [-40, 0], direction north, enters 1, on 20;
    - lane 11: eastbound cross approach x ∈ [-40, -6], y ∈ [0, 6], direction east, enters 1, on 21;
    - stop line 12: x ∈ [0, 6], y ∈ [-2, -1.5], marking the entrance of lane 10;
    - head 1 governs lane 10 and shows circular_red alone throughout; head 2 governs lane 11 and
      shows circular_green at instants 1 and 3 (two onsets; at 1 and 9 in `branch_1`),
      circular_red otherwise.
    - track 1: half-length 1 m, half-width 0.4 m; at rest at (3, -4) (front 1.5 m short of the
      stop line) for instants 0–6, then (3, -2), (3, 0.5) (across lane 10 and the intersection:
      it enters), (3, 4), (3, 8) at 2, 3, 4, 4 m/s.
  One scene per second, instants 0 … 10.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_8d
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_8d

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def intersection : Structure :=
  { Build.rect 1 .intersection (m (-6)) (m 0) (m 6) (m 12) with ways := some [20, 21] }

def approach : Structure :=
  { Build.lane 10 [(m 0, m (-40)), (m 6, m (-40)), (m 6, m 0), (m 0, m 0)] Build.north
      (enters := some 1) with ways := some [20] }

def crossApproach : Structure :=
  { Build.lane 11 [(m (-40), m 0), (m (-6), m 0), (m (-6), m 6), (m (-40), m 6)] Build.east
      (enters := some 1) with ways := some [21] }

def stopLine : Structure :=
  { Build.rect 12 .stopLine (m 0) (cm (-200)) (m 6) (cm (-150)) with
      entranceOf := [10], entranceObserved := true, markedBy := some .pavement, ways := some [20] }

def highwayNS : Structure := Build.rect 20 .highway (m (-6)) (m (-60)) (m 6) (m 60)
def highwayEW : Structure := Build.rect 21 .highway (m (-60)) (m 0) (m 60) (m 12)

def structures : List Structure := [intersection, approach, crossApproach, stopLine, highwayNS, highwayEW]

def devices (greens : List Nat) (k : Nat) : List Device :=
  [ Build.signal 1 [10] [.circularRed]
  , Build.signal 2 [11] [if greens.contains k then .circularGreen else .circularRed] ]

def subjectY (k : Nat) : Q :=
  match k with
  | 7 => m (-2)
  | 8 => cm 50
  | 9 => m 4
  | 10 => m 8
  | _ => m (-4)

def subjectSpeed (k : Nat) : Q :=
  match k with
  | 7 => Units.metresPerSecond 2
  | 8 => Units.metresPerSecond 3
  | 9 => Units.metresPerSecond 4
  | 10 => Units.metresPerSecond 4
  | _ => Q.zero

def subject (classes : List RoadUserClass) (k : Nat) : RoadUser :=
  Build.user 1 classes (m 3, subjectY k) Build.north (subjectSpeed k) (m 1, cm 40, cm 70)

def approachTrace (classes : List RoadUserClass) (greens : List Nat := [1, 3]) : Trace :=
  Build.trace 11 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [subject classes k] structures (devices greens k)

/-- `permit` (compliant): A motorcycle halts at the stop line of c under circular_red alone; while it waits the head governing c keeps displaying circular_red alone and the cross street's heads begin circular_green twice; no turn prohibition sign governs c or x; with no other road user near, the motorcycle proceeds straight into and through x. -/
def permitTrace : Trace := approachTrace [.motorcycle]

/-- `idle` (not_applicable): A passenger car, of none of the named classes, waits at the stop line through the same two cross-street greens and proceeds. (Its class list is observed and names none of the subject's classes.) -/
def idleTrace : Trace := approachTrace []

/-- `blind` (unknown): The motorcycle waits at the stop line through two cross-street greens, but which travel regions the heads govern is not observed. -/
def blindTrace : Trace := approachTrace [.motorcycle]

/-- `branch_1` (compliant): the cross street's heads begin circular_green at instants 1 and 9; the
    motorcycle enters x at instant 8, and at instants 9–10 it is within x, off c, having entered x
    from c: the second onset since its halt falls there, so the rule is engaged only through
    "overlapping x having last entered it from such a carrier". -/
def branch1Trace : Trace := approachTrace [.motorcycle] [1, 9]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_307_8d"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, 10000)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.governs"]
  , witness "branch_1" branch1Trace .compliant ]

end TrafficSpecWitness.NRS_484B_307_8d
