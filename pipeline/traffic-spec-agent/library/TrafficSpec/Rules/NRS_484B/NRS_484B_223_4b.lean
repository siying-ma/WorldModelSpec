/-
  NRS_484B_223_4b — NRS-484B-223-4b

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    t (trigger): 4. If a highway has been designed to provide a single right lane to be used only for turning
    subj (subject): a vehicle
    ob (obligation): must: (b) While being driven in the right turn lane, not travel through an intersection

  Elements (span → atoms, derived):
    t: atoms ['st.turn_lane', 'st.lane_adjacency'], derived []
    subj: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    ob: atoms ['rel.occupies', 'st.turn_lane', 'st.lane_enters', 'st.intersection'], derived ['drv.position.enters_region', 'drv.position.leaves_region', 'drv.motion.heading_change_since_entry']

  No magnitude below is this file's own: parameters name the reading, literals are the text's.

  How each span is written:
    subj: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    t: a region `l` of kind `turn_lane` (st.turn_lane) with `st_turn_lane_side l right`; 'single' as
       no region `n` of kind `turn_lane` that is `l`'s left or right neighbour (st_lane_adjacency)
       and is itself a right turn lane. The designation is the map's record (the record's
       observable reading).
    ob: the judged observation is the one at which s leaves an intersection `x`
       (drv.position.leaves_region s x; `x` ranges over regions of kind `intersection`,
       st.intersection). 'While being driven in the right turn lane' is read at the observation at
       which s last entered `x`, through `since`: an entry (drv.position.enters_region s x) at which
       s occupied (rel.occupies) such an `l` with `st_lane_enters l x`, and no entry into `x` since.
       'not travel through' is |drv.motion.heading_change_since_entry s x| ≥ p.turn_heading_min,
       step p.heading_since_step_carla_scene_graph. The obligation re-selects `x` with the whole
       selection of the applicability and requires the bound for every intersection so selected.
    Any lane qualifying at the entry engages the duty (several occupied carriers entering the same
    intersection each raise it), per st.lane_enters' contract. No choice beyond the record's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_223_4b

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHeadingSinceStepCarlaSceneGraph : Term := .param "p.heading_since_step_carla_scene_graph"
def pTurnHeadingMin : Term := .param "p.turn_heading_min"

def zeroMetres : Term := .lit Q.zero .metre

/-- The intersection `x`, the lane `l` and a side neighbour `n` of `l` (quantifier variables). -/
def vX : Arg := .var "x"
def vL : Arg := .var "l"
def vN : Arg := .var "n"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- drv.position.enters_region: `s` enters `x` at the observation. -/
def entersX : Formula := .derived "drv_position_enters_region" [vS, vX] []

/-- drv.position.leaves_region: `s` leaves `x` at the observation. -/
def leavesX : Formula := .derived "drv_position_leaves_region" [vS, vX] []

/-- t ('single'): no side neighbour of the same direction of `l` (st.lane_adjacency, left or right)
    is itself a right turn lane (st.turn_lane, side right). -/
def single : Formula :=
  .not (.existsRegion (.lit "turn_lane") "n"
    (.and (.or (.atom "st_lane_adjacency" [vL, .lit "left", vN] [])
               (.atom "st_lane_adjacency" [vL, .lit "right", vN] []))
          (.atom "st_turn_lane_side" [vN, .lit "right"] [])))

/-- t + ob ('While being driven in the right turn lane'): at the observation, the footprint of `s`
    overlaps a lane `l` (rel.occupies) that is a right turn lane (st.turn_lane, side right), single,
    and enters `x` (st.lane_enters). -/
def inSingleRightTurnLane : Formula :=
  .existsRegion (.lit "turn_lane") "l"
    (.and (.atom "rel_occupies" [vS, vL] [])
      (.and (.atom "st_turn_lane_side" [vL, .lit "right"] [])
        (.and (.atom "st_lane_enters" [vL, vX] []) single)))

/-- The selection of `x`: `s` leaves `x` here, and at the observation at which it last entered `x`
    it was in the single right turn lane entering `x` (past operator: the entry with that occupancy,
    and no entry into `x` since). -/
def selection : Formula :=
  .and leavesX (.since (.not entersX) (.and entersX inSingleRightTurnLane))

/-- drv.motion.heading_change_since_entry: the heading change of `s` since it last entered `x`. -/
def headingChange : Term :=
  .quantity "drv_motion_heading_change_since_entry" [vS, vX] [pHeadingSinceStepCarlaSceneGraph]

/-- Applicability: t (trigger): 4. If a highway has been designed to provide a single right lane to be used only for turning -/
def applicability : Formula := .existsRegion (.lit "intersection") "x" selection

/-- Obligation: ob (obligation): must: (b) While being driven in the right turn lane, not travel through an intersection -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.implies selection (.cmp (.abs headingChange) .ge pTurnHeadingMin))

def rule : Rule :=
  { id := "NRS_484B_223_4b"
    laws := ["NRS-484B-223-4b"]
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

end TrafficSpec.Rules.NRS_484B_223_4b
