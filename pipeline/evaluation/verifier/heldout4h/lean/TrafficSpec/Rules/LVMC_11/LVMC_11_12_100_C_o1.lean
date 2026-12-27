/-
  LVMC_11_12_100_C_o1 — LVMC-11-12-100-C

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    c0 (boilerplate): (C)
    c1 (subject): A vehicle
    c2 (obligation): shall not be driven in
    c3 (condition): a designated two-way left-turn lane
    c4 (exception): except when preparing for
    c5 (exception): or making a left turn.
    c6 (sibling): A left turn shall not be made from any other lane
    c7 (sibling): where a two-way left-turn lane has been designated.

  Elements (span → atoms, derived):
    c1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c2: atoms [], derived ['drv.motion.at_rest']
    c3: atoms ['st.centre_turn_lane', 'rel.occupies'], derived []
    c5: atoms [], derived ['drv.motion.turns_left']

  How each is written:
    c1: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`, the class of `s`.
    c3: the centre turn lane is the kind of a region quantifier (`centre_turn_lane`; the atom
        `st.centre_turn_lane` is read through the quantifier's kind), the vehicle's footprint on it
        `rel_occupies s c`. The applicability is that some such lane is overlapped. The obligation
        re-selects every such lane by the same relation (`forallRegion … implies (rel_occupies s c)`):
        the record states the duty for each centre turn lane s overlaps.
    c2: being driven in the lane is the vehicle not at rest there: the duty is met where
        `drv_motion_at_rest s` (p.halt_speed_tolerance) holds.
    c4 (meets_duty): `intent "int.left_turn" s c`, the declaration current at the judged
        observation for s at that lane c, disjoined beside the duty.
    c5 (meets_duty): `within .time p.left_turn_completion_time s (drv_motion_turns_left s …)`,
        window p.left_turn_completion_time, turn_heading_min p.turn_heading_min,
        reversal_heading_min p.u_turn_heading_min, disjoined beside the duty. The forward window of
        `within` starts at the judged observation itself (Core `Time.forwardWindows`: the window
        is the observations i … jl), so this one leaf states "at the observation or at some
        observation within p.left_turn_completion_time ahead".
    Case `in_two_way_left_turn_lane` (requires halt): some centre turn lane c is overlapped by s,
        the declaration of int.left_turn for s at c is false, and the turn leaf above is false;
        `shown` is `drv_motion_at_rest s`.

  No choice beyond the record was made; no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_12_100_C_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pLeftTurnCompletionTime : Term := .param "p.left_turn_completion_time"
def pTurnHeadingMin : Term := .param "p.turn_heading_min"
def pUTurnHeadingMin : Term := .param "p.u_turn_heading_min"

def zeroMetres : Term := .lit Q.zero .metre

/-- The region variable: a centre turn lane. -/
def vC : Arg := .var "c"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- c3: s's footprint overlaps the centre turn lane c. -/
def occupiesC : Formula := .atom "rel_occupies" [vS, vC] []

/-- c2: s at rest at the observation. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- c5: s turns left at the observation or at some observation within
    p.left_turn_completion_time ahead (the forward window includes the judged observation). -/
def turnsLeftAhead : Formula :=
  .within .time pLeftTurnCompletionTime "s"
    (.derived "drv_motion_turns_left" [vS] [pLeftTurnCompletionTime, pTurnHeadingMin, pUTurnHeadingMin])

/-- c4: the source declares that s plans or prepares a left turn at c. -/
def intendsLeftTurn : Formula := .intent "int.left_turn" vS vC

/-- Applicability: c3 (condition): a designated two-way left-turn lane -/
def applicability : Formula :=
  .existsRegion (.lit "centre_turn_lane") "c" occupiesC

/-- Obligation: c2 (obligation): shall not be driven in; c4 (exception, meets_duty: beside the duty): except when preparing for; c5 (exception, meets_duty: beside the duty): or making a left turn. -/
def obligation : Formula :=
  .forallRegion (.lit "centre_turn_lane") "c"
    (.implies occupiesC (.or atRest (.or intendsLeftTurn turnsLeftAhead)))

/-- Case situation: in a centre turn lane, the left-turn intention declared false there, and no
    left turn at the observation or within p.left_turn_completion_time ahead. -/
def inLaneNoTurn : Formula :=
  .existsRegion (.lit "centre_turn_lane") "c"
    (.and occupiesC (.and (.not intendsLeftTurn) (.not turnsLeftAhead)))

def rule : Rule :=
  { id := "LVMC_11_12_100_C_o1"
    laws := ["LVMC-11-12-100-C"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases :=
      [ { name := "in_two_way_left_turn_lane"
          kind := .requires .halt
          shown := atRest
          when := inLaneNoTurn } ]
    assumptions := []
    intentions := ["int.left_turn"]
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_12_100_C_o1
