/-
  LVMC_11_43_010_C1 — LVMC-11-43-010-C1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    c1 (boilerplate): The following regulations pertain to the operation of
    c2 (subject): vehicles
    c3 (condition): within a roundabout
    c4 (subject): (C) The operator of a vehicle
    c5 (condition): who intends to exit
    c6 (condition): a roundabout
    c7 (obligation): (1) Shall use the left lane
    c8 (trigger): to turn left or complete a U-turn

  Elements (span → atoms, derived):
    c2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c3: atoms ['rel.occupies', 'st.roundabout'], derived []
    c4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c6: atoms ['rel.occupies', 'st.roundabout'], derived []
    c7: atoms ['st.lane', 'st.lane_adjacency', 'rel.occupies'], derived []
    c8: atoms ['rel.occupies', 'st.roundabout'], derived ['drv.motion.heading_change_since_entry', 'drv.position.leaves_region']

  How each span is written:
    c2, c4: the class of `s`, `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    c3, c6: a region `r` of kind `roundabout` (the quantifier's kind); the stretch "within" it is the
      observations at which `s`'s footprint overlaps `r` (`rel_occupies`), closed by the observation
      at which it leaves `r` (`drv_position_leaves_region`): `onRoundabout` below.
    c5: the declared intention `int.exit` of `s` at `r`, read at some observation of that stretch up
      to and including the judged one (`since`, past only).
    c8: the judged observation is the exit (`drv_position_leaves_region s r`), with the heading change
      since the latest entry into `r` (`drv_motion_heading_change_since_entry s r`, step the run's
      reviewed step parameter) at least `p.turn_heading_min` (left positive: a left turn, a U-turn
      included).
    c7: at no observation of the stretch at which `s` overlaps `r` does `s` overlap a lane `l` (kind
      `lane`, refinements included) that is not of ordinal 1, written as a lane having a lane `n`
      beside it on its left (`st_lane_adjacency l "left" n`): by st.lane_adjacency's contract the
      pair is false on the left of a lane of ordinal 1 and a recorded left neighbour decides it, so
      "ordinal 1" is "no left neighbour" (a numeric ordinal comparison would need the figure 1, which
      the node does not declare as a literal); where no lane is mapped under `s`, nothing is read.
    The obligation re-selects the same `r` with the applicability's whole selection (leaves, turn,
    intention) and requires the duty for every such `r`.

  The stretch from the latest entry to the exit is written as the run of observations at which `s`
  occupies `r` or leaves it, ending at the judged exit; it is the record's history (from the latest
  entry, never before it) except where `s` left `r` and re-entered it one observation later.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_43_010_C1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"
def vR : Arg := .var "r"
def vL : Arg := .var "l"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHeadingSinceStepCarlaSceneGraph : Term := .param "p.heading_since_step_carla_scene_graph"
def pTurnHeadingMin : Term := .param "p.turn_heading_min"

def zeroMetres : Term := .lit Q.zero .metre

def vN : Arg := .var "n"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- c3/c6: `s`'s footprint on `r`. -/
def occR : Formula := .atom "rel_occupies" [vS, vR] []

/-- c8: `s` leaves `r` here. -/
def leavesR : Formula := .derived "drv_position_leaves_region" [vS, vR] []

/-- The stretch on the roundabout, closed by the exit observation. -/
def onRoundabout : Formula := .or occR leavesR

/-- c8: the net heading change since the latest entry into `r` is a left turn (U-turn included). -/
def turnsLeft : Formula :=
  .cmp (.quantity "drv_motion_heading_change_since_entry" [vS, vR] [pHeadingSinceStepCarlaSceneGraph])
    .ge pTurnHeadingMin

/-- c5: the source declared, at some observation of the stretch, that `s` intends to exit `r`. -/
def intendsExit : Formula :=
  .since onRoundabout (.and onRoundabout (.intent "int.exit" vS vR))

/-- The selection of `r`: the roundabout `s` exits here after a left turn, intending to exit it. -/
def selection : Formula := .and leavesR (.and turnsLeft intendsExit)

/-- Applicability: c3 (condition): within a roundabout; c5 (condition): who intends to exit; c6 (condition): a roundabout; c8 (trigger): to turn left or complete a U-turn -/
def applicability : Formula := .existsRegion (.lit "roundabout") "r" selection

/-- c7: at this observation `s` is on `r` and overlaps a lane that is not the leftmost: a lane `l`
    with a lane `n` of the same direction beside it on its left (st.lane_adjacency: none on the left
    of a lane of ordinal 1, so a lane has ordinal 1 exactly where it has no left neighbour). -/
def offLeftLane : Formula :=
  .and occR
    (.existsRegion (.lit "lane") "l"
      (.and (.atom "rel_occupies" [vS, vL] [])
        (.existsRegion (.lit "lane") "n" (.atom "st_lane_adjacency" [vL, .lit "left", vN] []))))

/-- Obligation: c7 (obligation): (1) Shall use the left lane -/
def obligation : Formula :=
  .forallRegion (.lit "roundabout") "r"
    (.implies selection (.not (.since onRoundabout offLeftLane)))

def rule : Rule :=
  { id := "LVMC_11_43_010_C1"
    laws := ["LVMC-11-43-010-C1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := ["int.exit"]
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_43_010_C1
