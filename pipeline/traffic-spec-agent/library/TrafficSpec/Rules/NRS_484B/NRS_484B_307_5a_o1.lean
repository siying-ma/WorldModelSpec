/-
  NRS_484B_307_5a_o1 — NRS-484B-307-5a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    a1 (trigger): 5. Where the signal is a green straight-through arrow alone:
    a2 (subject): (a) Vehicular traffic
    a3 (condition): facing the signal
    a4 (exception): may proceed straight through,
    a5 (obligation): but must not turn right or left.
    a6 (sibling): Such vehicular traffic must yield the right-of-way to other vehicles and to pedestrians lawfully within the intersection or an adjacent crosswalk at the time the signal is exhibited.

  Elements (span → atoms, derived):
    a1: atoms ['dev.traffic_signal'], derived []
    a2: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    a3: atoms ['dev.governs', 'rel.occupies', 'st.lane_enters', 'st.travel_region', 'st.intersection'], derived []
    a4: atoms ['rel.occupies', 'st.intersection'], derived ['drv.motion.heading_change_since_entry', 'drv.position.leaves_region']
    a5: atoms ['rel.occupies', 'st.intersection'], derived ['drv.position.enters_region', 'drv.position.leaves_region', 'drv.motion.heading_change_since_entry']

  How each span is written:
    a2: the subject's class is membership of both admitted aggregates (`ru_aggregate` with each id).
    a1, a3: at the latest entry of the subject into intersection x (`drv_position_enters_region`,
        found with `since`: the entry held at some observation and no entry since), the subject
        occupies a travel region c whose entrance end is x (`rel_occupies`, `st_lane_enters`), and
        some traffic signal head d governing c (`dev_governs`) shows green_arrow(straight) and none
        of the other indications of `dev.traffic_signal` ("alone": no other state displayed, as the
        record's justification reads it). Several carriers or heads: existential, as the record's
        applicability ("through each whose head so displayed") states. The carrier c is a travel
        region other than x itself (`.not (.same c x)`): x is a travel region too, and a region is
        never the approach carrier whose entrance end it is; Core reads `st_lane_enters` of an
        intersection as unknown (it carries no lane record), which without this would leave the
        selection open wherever a head's governance of x is unobserved or x is itself governed.
    a4/a5: the judged observation is the subject's leaving x (`drv_position_leaves_region`). The
        duty (a5) is that the heading change since the entry
        (`drv_motion_heading_change_since_entry`, step the run's reviewed step parameter) is neither
        at least p.turn_heading_min (a left turn) nor at most minus it (a right turn); the
        meets_duty exception (a4) is written beside it as `.or`: the change lies strictly between
        minus p.turn_heading_min and p.turn_heading_min (straight through).
    The obligation quantifies over the intersections again with the applicability's whole
    selection of x (leave, latest entry, carrier, head), so it speaks of the same region.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_5a_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- Quantifier variables: the intersection, the approach carrier, the signal head. -/
def vX : Arg := .var "x"
def vC : Arg := .var "c"
def vD : Arg := .var "d"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHeadingSinceStepCarlaSceneGraph : Term := .param "p.heading_since_step_carla_scene_graph"
def pTurnHeadingMin : Term := .param "p.turn_heading_min"

def zeroMetres : Term := .lit Q.zero .metre

/-- The disjunction of a list of formulas (no trailing constant leaf). -/
def anyOf : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (anyOf rest)

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-285::traffic, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-285::traffic"] [])
       (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- The indications of a signal head other than green_arrow(straight). -/
def otherIndications : List String :=
  [ "circular_green", "circular_yellow", "circular_red", "flashing_red", "flashing_yellow", "dark", "unknown"
  , "green_arrow(left)", "green_arrow(right)", "green_arrow(u_turn)"
  , "yellow_arrow(left)", "yellow_arrow(right)", "yellow_arrow(straight)", "yellow_arrow(u_turn)"
  , "red_arrow(left)", "red_arrow(right)", "red_arrow(straight)", "red_arrow(u_turn)"
  , "flashing_yellow_arrow(left)", "flashing_yellow_arrow(right)", "flashing_yellow_arrow(straight)"
  , "flashing_yellow_arrow(u_turn)" ]

/-- a1: head `d` displays a green straight-through arrow alone. -/
def greenStraightAlone : Formula :=
  .and (.atom "dev_traffic_signal_shows" [vD, .lit "green_arrow(straight)"] [])
       (.not (anyOf (otherIndications.map fun i => .atom "dev_traffic_signal_shows" [vD, .lit i] [])))

/-- a3 with a1: the subject occupies a travel region `c` whose entrance end is `x`, governed by a
    traffic signal head displaying green_arrow(straight) alone. -/
def facesArrowAlone : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (.atom "rel_occupies" [vS, vC] [])
      (.and (.and (.not (.same vC vX)) (.atom "st_lane_enters" [vC, vX] []))
        (.existsDevice (.lit "traffic_signal") "d"
          (.and (.atom "dev_governs" [vD, vC] []) greenStraightAlone))))

def entersX : Formula := .derived "drv_position_enters_region" [vS, vX] []
def leavesX : Formula := .derived "drv_position_leaves_region" [vS, vX] []

/-- The selection of intersection `x`: the subject leaves it here, and at its latest entry into it
    it faced the green straight-through arrow alone through an approach carrier. -/
def selectionX : Formula :=
  .and leavesX (.since (.not entersX) (.and entersX facesArrowAlone))

/-- Applicability: a1 (trigger): 5. Where the signal is a green straight-through arrow alone:; a3 (condition): facing the signal -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x" selectionX

/-- The signed heading change of the subject since its latest entry into `x`. -/
def headingSinceEntry : Term :=
  .quantity "drv_motion_heading_change_since_entry" [vS, vX] [pHeadingSinceStepCarlaSceneGraph]

/-- a5: no turn to the left nor to the right. -/
def noTurn : Formula :=
  .not (.or (.cmp headingSinceEntry .ge pTurnHeadingMin)
            (.cmp headingSinceEntry .le (.neg pTurnHeadingMin)))

/-- a4 (meets_duty): proceeded straight through. -/
def straightThrough : Formula :=
  .and (.cmp headingSinceEntry .gt (.neg pTurnHeadingMin))
       (.cmp headingSinceEntry .lt pTurnHeadingMin)

/-- Obligation: a4 (exception, meets_duty: beside the duty): may proceed straight through,; a5 (obligation): but must not turn right or left. -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.implies selectionX (.or noTurn straightThrough))

def rule : Rule :=
  { id := "NRS_484B_307_5a_o1"
    laws := ["NRS-484B-307-5a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.deviceInstruction]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_307_5a_o1
