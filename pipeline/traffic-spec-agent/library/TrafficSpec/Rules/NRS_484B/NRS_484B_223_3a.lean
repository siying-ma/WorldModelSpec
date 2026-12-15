/-
  NRS_484B_223_3a — NRS-484B-223-3a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    e1 (condition): 3. If a highway has been designed to provide a single center lane to be used only for turning by traffic moving in both directions
    e2 (boilerplate): the following rules apply:
    e3 (subject): (a) A vehicle
    e4 (trigger): may be driven in the center turn lane
    e5 (obligation): only for the purpose of making a left-hand turn onto or from the highway.

  Elements (span → atoms, derived):
    e1: atoms ['st.centre_turn_lane', 'rel.occupies'], derived []
    e3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    e4: atoms ['rel.occupies', 'st.centre_turn_lane'], derived []
    e5: atoms [], derived ['drv.motion.heading_change_since_entry_into_kind']

  How each span is written:
    e3: the binder's class, `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    e1 + e4: `rises (not (existsRegion centre_turn_lane r (rel_occupies s r)))`: the stay in the
        centre turn lanes judged at the observation it ends. The lane's design is presumed from its
        presence on the map (the record's observable reading).
    e5: `within .time p.left_turn_completion_time s (heading_change_since_entry_into_kind(s,
        centre_turn_lane; step p.heading_since_step_carla_scene_graph) >= p.turn_heading_min)`; the
        window ahead includes the observation of leaving, so a turn completed in the lane counts.
  No choice beyond the record's own narrowings was needed; no narrowing is added.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_223_3a

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHeadingSinceStepCarlaSceneGraph : Term := .param "p.heading_since_step_carla_scene_graph"
def pLeftTurnCompletionTime : Term := .param "p.left_turn_completion_time"
def pTurnHeadingMin : Term := .param "p.turn_heading_min"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- e1/e4: the subject's footprint overlaps some centre turn lane (rel.occupies of a region of kind
    st.centre_turn_lane; the lane's presence on the map stands for its design). -/
def onCentreTurnLane : Formula :=
  .existsRegion (.lit "centre_turn_lane") "r" (.atom "rel_occupies" [vS, .var "r"] [])

/-- Applicability: e1 (condition): 3. If a highway has been designed to provide a single center lane to be used only for turning by traffic moving in both directions; e4 (trigger): may be driven in the center turn lane

    The stay in the centre turn lanes is judged when it ends: the subject overlaps no centre turn
    lane here and overlapped one at the previous observation (a rise of non-occupancy over all
    centre-turn-lane regions, so passing between two adjoining segments ends no stay). -/
def applicability : Formula := .rises (.not onCentreTurnLane)

/-- e5: the heading change since the subject last came onto the centre turn lanes reaches the turn
    threshold to the left (left positive). -/
def leftTurnMade : Formula :=
  .cmp (.quantity "drv_motion_heading_change_since_entry_into_kind" [vS, .lit "centre_turn_lane"]
          [pHeadingSinceStepCarlaSceneGraph])
       .ge pTurnHeadingMin

/-- Obligation: e5 (obligation): only for the purpose of making a left-hand turn onto or from the highway.

    The left turn is reached at the observation of leaving (a turn onto the highway made in the
    lane) or at some observation within the left-turn completion time ahead (a turn from the
    highway completed beyond the lane). -/
def obligation : Formula := .within .time pLeftTurnCompletionTime "s" leftTurnMade

def rule : Rule :=
  { id := "NRS_484B_223_3a"
    laws := ["NRS-484B-223-3a"]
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

end TrafficSpec.Rules.NRS_484B_223_3a
