/-
  NRS_484B_223_3b — NRS-484B-223-3b

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    f1 (condition): 3. If a highway has been designed to provide a single center lane to be used only for turning by traffic moving in both directions
    f2 (boilerplate): the following rules apply:
    f3 (subject): (b) A vehicle
    f4 (obligation): must not travel more than 200 feet in a center turn lane
    f5 (trigger): before making a left-hand turn from the highway.

  Elements (span → atoms, derived):
    f1: atoms ['st.centre_turn_lane', 'rel.occupies'], derived []
    f3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    f4: atoms ['kin.path_length', 'rel.occupies', 'st.centre_turn_lane'], derived []
    f5: atoms ['rel.occupies', 'st.lane', 'st.centre_turn_lane'], derived ['drv.motion.heading_change_since_entry_into_kind', 'drv.motion.moves_along_carrier']

  Literals the text states (each written through its Units constructor):
    f4: 200 ft — 200 feet

  No magnitude below is this file's own: parameters name the reading, literals are the text's.

  How each span is written:
    f3: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    f1: the centre turn lane is the kind of the region quantifier (`existsRegion "centre_turn_lane"`)
        tied to the subject by `rel_occupies`; "being on the centre turn lanes" is that formula.
    f5: (i) `rises (headingChangeSinceEntry(s, centre_turn_lane; step) ≥ p.turn_heading_min)`;
        (ii) `onceWithin .time p.left_turn_completion_time s (on a centre turn lane)`;
        (iii) `since (¬ rise) (rise ∧ ∃ lane l. occupies(s,l) ∧ l is no centre turn lane ∧
        moves_along_carrier(s,l))`, with rise = `rises (on a centre turn lane)`. "No centre turn
        lane" is written as: no centre turn lane is `same` as l (a lane
        quantifier also ranges over centre turn lanes, which refine lane).
    f4: `atLast .time p.left_turn_completion_time s (on a centre turn lane)
        (distanceWhile s (on a centre turn lane) ≤ 200 ft)`, the literal through `Units.feet 200`.
  No choice beyond the record's own narrowing on f4 was made.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_223_3b

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pHeadingSinceStepCarlaSceneGraph : Term := .param "p.heading_since_step_carla_scene_graph"
def pLeftTurnCompletionTime : Term := .param "p.left_turn_completion_time"
def pTurnHeadingMin : Term := .param "p.turn_heading_min"

def zeroMetres : Term := .lit Q.zero .metre

/-- f4's literal: 200 feet, in metres. -/
def twoHundredFeet : Term := .lit (Units.feet 200) .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- f1/f4: the subject's footprint overlaps some centre turn lane (st.centre_turn_lane as the
    quantifier's kind, rel.occupies anchoring it to the subject). -/
def onCentreTurnLane : Formula :=
  .existsRegion (.lit "centre_turn_lane") "c" (.atom "rel_occupies" [vS, .var "c"] [])

/-- f5: the heading change since the subject last came onto the centre turn lanes. -/
def headingSinceEntry : Term :=
  .quantity "drv_motion_heading_change_since_entry_into_kind" [vS, .lit "centre_turn_lane"]
    [pHeadingSinceStepCarlaSceneGraph]

/-- f5 (i): the heading change since entry rises here to at least the turn threshold. -/
def turnRecognized : Formula := .rises (.cmp headingSinceEntry .ge pTurnHeadingMin)

/-- f5 (ii): on a centre turn lane at some observation within the left-turn completion time. -/
def recentlyOnCentreTurnLane : Formula :=
  .onceWithin .time pLeftTurnCompletionTime "s" onCentreTurnLane

/-- f5 (iii): the rise of the subject's occupancy of the centre turn lanes. -/
def entryOntoCentreTurnLane : Formula := .rises onCentreTurnLane

/-- f5 (iii): the subject occupies a lane that is no centre turn lane and moves along it. -/
def onThroughLaneMovingAlong : Formula :=
  .existsRegion (.lit "lane") "l"
    (.and (.atom "rel_occupies" [vS, .var "l"] [])
      (.and
        (.not (.existsRegion (.lit "centre_turn_lane") "c2" (.same (.var "c2") (.var "l"))))
        (.derived "drv_motion_moves_along_carrier" [vS, .var "l"]
          [pHaltSpeedTolerance, pFollowingHeadingTolerance])))

/-- f5 (iii): at the latest entry onto the centre turn lanes, the subject came from a lane of the
    highway along which it was moving: since(not that rise, that rise and the condition). -/
def enteredFromThroughLane : Formula :=
  .since (.not entryOntoCentreTurnLane) (.and entryOntoCentreTurnLane onThroughLaneMovingAlong)

/-- Applicability: f1 (condition): 3. If a highway has been designed to provide a single center lane to be used only for turning by traffic moving in both directions; f5 (trigger): before making a left-hand turn from the highway. -/
def applicability : Formula :=
  .and turnRecognized (.and recentlyOnCentreTurnLane enteredFromThroughLane)

/-- Obligation: f4 (obligation): must not travel more than 200 feet in a center turn lane.
    At the last observation within the completion-time window behind at which the subject was on a
    centre turn lane, the path travelled over its continuous stay there is at most 200 feet. -/
def obligation : Formula :=
  .atLast .time pLeftTurnCompletionTime "s" onCentreTurnLane
    (.cmp (.distanceWhile "s" onCentreTurnLane) .le twoHundredFeet)

def rule : Rule :=
  { id := "NRS_484B_223_3b"
    laws := ["NRS-484B-223-3b"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_223_3b
