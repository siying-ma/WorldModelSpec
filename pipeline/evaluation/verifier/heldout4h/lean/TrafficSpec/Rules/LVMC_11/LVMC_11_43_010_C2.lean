/-
  LVMC_11_43_010_C2 — LVMC-11-43-010-C2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    c1 (boilerplate): The following regulations pertain to the operation of
    c2 (subject): vehicles
    c3 (condition): within a roundabout
    c4 (subject): (C) The operator of a vehicle
    c5 (condition): who intends to exit
    c6 (condition): a roundabout
    c7 (obligation): (2) Shall use the right lane
    c8 (trigger): to turn right
    c9 (boilerplate): and

  Elements (span → atoms, derived):
    c2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c3: atoms ['rel.occupies', 'st.roundabout'], derived []
    c4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c6: atoms ['rel.occupies', 'st.roundabout'], derived []
    c7: atoms ['st.lane', 'st.lane_adjacency', 'rel.occupies'], derived []
    c8: atoms ['rel.occupies', 'st.roundabout'], derived ['drv.motion.heading_change_since_entry', 'drv.position.leaves_region']

  How each span is written:
    c2, c4: the binder class, `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    c3, c6: a region `r` of kind `roundabout` (quantifier kind), the subject's footprint on it read by
      `rel_occupies s r`; the same selection of `r` is written in the applicability and again in the
      obligation (rule 3c).
    c8: the exit is `drv_position_leaves_region s r` at the judged observation; the right turn is
      `drv_motion_heading_change_since_entry s r (step)` ≤ −p.turn_heading_min.
    c5: the declared intention `intent int.exit s r`, read in the past only: at some observation of
      the stretch from the latest entry up to the exit, written as
      `since (occ ∨ leaves) (intent ∧ (occ ∨ leaves))` — the subject's footprint has stayed on r
      (or it is the exit observation itself) from the observation of the declaration up to now, so
      the declaration lies within the latest visit.
    c7: at every observation of that same stretch at which s occupies r, every region of kind `lane`
      s occupies has `st_lane_adjacency_ordinal = st_lane_adjacency_count` (rightmost lane). Written
      as the absence of a counterexample in the stretch:
      `¬ since (occ ∨ leaves) (occ ∧ ∃ lane l, occupies s l ∧ ordinal l ≠ count l)`
      (in its universal form, with `forallRegion` under the negation). The stretch's start is the
      continuous occupancy of r going back from the exit, i.e. the latest entry, as the record bounds
      the history; no window of the recording's start is used.
    The obligation quantifies every roundabout region meeting the whole selection (exit, right turn,
    intention), so the duty holds for each one selected.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_43_010_C2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"
def vR : Arg := .var "r"
def vL : Arg := .var "l"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHeadingSinceStepCarlaSceneGraph : Term := .param "p.heading_since_step_carla_scene_graph"
def pTurnHeadingMin : Term := .param "p.turn_heading_min"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s's footprint overlaps r (c3, c6). -/
def onR : Formula := .atom "rel_occupies" [vS, vR] []

/-- s leaves r at this observation (c8). -/
def leavesR : Formula := .derived "drv_position_leaves_region" [vS, vR] []

/-- On r, or leaving it here: the stretch of the latest visit up to the exit. -/
def inVisit : Formula := .or onR leavesR

/-- A net right turn since the latest entry into r (c8). -/
def rightTurn : Formula :=
  .cmp (.quantity "drv_motion_heading_change_since_entry" [vS, vR] [pHeadingSinceStepCarlaSceneGraph])
    .le (.neg pTurnHeadingMin)

/-- The intention to exit r declared at some observation from the latest entry up to now (c5). -/
def intendsExit : Formula :=
  .since inVisit (.and (.intent "int.exit" vS vR) inVisit)

/-- The whole selection of r: s exits r here, after a net right turn, having declared int.exit at r. -/
def selected : Formula := .and leavesR (.and rightTurn intendsExit)

/-- Applicability: c3 (condition): within a roundabout; c5 (condition): who intends to exit; c6 (condition): a roundabout; c8 (trigger): to turn right -/
def applicability : Formula :=
  .existsRegion (.lit "roundabout") "r" selected

/-- Every lane s's footprint overlaps is the rightmost (c7). -/
def rightLaneOnly : Formula :=
  .forallRegion (.lit "lane") "l"
    (.implies (.atom "rel_occupies" [vS, vL] [])
      (.cmp (.measure "st_lane_adjacency_ordinal" [vL]) .eq (.measure "st_lane_adjacency_count" [vL])))

/-- Obligation: c7 (obligation): (2) Shall use the right lane -/
def obligation : Formula :=
  .forallRegion (.lit "roundabout") "r"
    (.implies selected
      (.not (.since inVisit (.and onR (.not rightLaneOnly)))))

def rule : Rule :=
  { id := "LVMC_11_43_010_C2"
    laws := ["LVMC-11-43-010-C2"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := ["int.exit"]
    facts := []
    operationalizations := []
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_43_010_C2
