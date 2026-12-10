/-
  NRS_484B_307_4a_o1 — NRS-484B-307-4a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    t1 (trigger): 4. Where the signal is a green turn arrow alone:
    s1 (subject): (a) Vehicular traffic
    c1 (condition): facing the signal
    o1 (obligation): may proceed only in the direction indicated by the arrow signal
    c2 (condition): so long as the arrow is illuminated,
    x1 (sibling): but the traffic must yield the right-of-way to pedestrians lawfully within the adjacent crosswalk and to other traffic lawfully using the intersection.

  Elements (span → atoms, derived):
    t1: atoms ['dev.traffic_signal'], derived []
    s1: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c1: atoms ['dev.governs', 'rel.occupies', 'st.intersection', 'st.lane_enters', 'st.travel_region'], derived ['drv.position.enters_region']
    o1: atoms ['rel.occupies', 'st.intersection'], derived ['drv.motion.heading_change_since_entry', 'drv.position.leaves_region']
    c2: atoms ['dev.traffic_signal', 'dev.governs'], derived ['drv.position.enters_region']

  How each span is written:
    s1: `s` is of both admitted aggregates, `ru_aggregate` with each aggregate id.
    t1: a head `h` (quantifier over the `traffic_signal` devices) that shows `green_arrow(d)` for d
        among left, right, u_turn, and no other state of the indication enumeration: the other
        states are tested as disjuncts of one negated disjunction of `dev_traffic_signal_shows`.
    c1: the judged observation is one at which `s` leaves an intersection `x`
        (`drv_position_leaves_region`); its latest entry into `x` is the onset of a `since` whose
        hold is "no entry into x" (`drv_position_enters_region`). At that entry, or at the
        observation before it, `s`'s footprint overlaps (`rel_occupies`) a travel region `c`
        (quantifier kind `travel_region`) that is no intersection (no region of kind
        `intersection` is `c`), that enters `x` (`st_lane_enters`) and that `h` governs
        (`dev_governs`). "At the entry or the observation before it" is written exactly as
        `A ∨ rises (¬A)` at the entry observation: A there, or A false there and true at the
        observation before.
    c2: the arrow condition is part of the same A, read at that entry (fixed to the entry event
        through the `since`).
    o1: the obligation re-selects x, c, h and d with the whole selection of the applicability
        (one implication per direction d) and compares the heading change since the entry into x
        (`drv_motion_heading_change_since_entry`, step the reviewed acquisition step) with the
        direction's bound: ≥ p.turn_heading_min for left, ≤ −p.turn_heading_min for right,
        ≥ p.u_turn_heading_min for u_turn. Every selected (x, c, h, d) carries the duty.
    x1: sibling, not carried by this node.

  No narrowing of my own: every choice above is the record's reading.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_4a_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHeadingSinceStepCarlaSceneGraph : Term := .param "p.heading_since_step_carla_scene_graph"
def pTurnHeadingMin : Term := .param "p.turn_heading_min"
def pUTurnHeadingMin : Term := .param "p.u_turn_heading_min"

def zeroMetres : Term := .lit Q.zero .metre

/-- Quantifier variables. -/
def vX : Arg := .var "x"
def vC : Arg := .var "c"
def vH : Arg := .var "h"

/-- A disjunction of a list of formulas (false for none). -/
def anyOf : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (anyOf rest)

/-- A conjunction of a list of formulas (true for none). -/
def allOf : List Formula → Formula
  | [] => .tt
  | [φ] => φ
  | φ :: rest => .and φ (allOf rest)

/-- Every state of the traffic-signal indication enumeration, as spelled. -/
def arrowDirs : List String := ["left", "right", "straight", "u_turn"]
def allStates : List String :=
  ["circular_green", "circular_yellow", "circular_red", "flashing_red", "flashing_yellow", "dark", "unknown"]
  ++ (["green_arrow", "yellow_arrow", "red_arrow", "flashing_yellow_arrow"].flatMap fun k =>
        arrowDirs.map fun d => s!"{k}({d})")

/-- The head `h` shows the given state. -/
def shows (state : String) : Formula := .atom "dev_traffic_signal_shows" [vH, .lit state] []

/-- t1: `h` shows a green arrow of direction `d` and no other state. -/
def arrowAlone (d : String) : Formula :=
  let arrow := s!"green_arrow({d})"
  .and (shows arrow) (.not (anyOf ((allStates.filter (· != arrow)).map shows)))

/-- `s` enters / leaves intersection `x`. -/
def entersX : Formula := .derived "drv_position_enters_region" [vS, vX] []
def leavesX : Formula := .derived "drv_position_leaves_region" [vS, vX] []

/-- c1/c2 at one observation: `s`'s footprint overlaps `c`, a travel region that is no
    intersection, enters `x` and is governed by `h`, which shows the arrow (`arrowCond`). -/
def facing (arrowCond : Formula) : Formula :=
  allOf
    [ .atom "rel_occupies" [vS, vC] []
    , .not (.existsRegion (.lit "intersection") "y" (.same (.var "y") vC))
    , .atom "st_lane_enters" [vC, vX] []
    , .atom "dev_governs" [vH, vC] []
    , arrowCond ]

/-- The selection at the latest entry into `x` (or the observation before it), judged at the
    observation at which `s` leaves `x`. -/
def selection (arrowCond : Formula) : Formula :=
  let a := facing arrowCond
  .and leavesX (.since (.not entersX) (.and entersX (.or a (.rises (.not a)))))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-285::traffic, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-285::traffic"] [])
       (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- The quantifiers over the selected intersection, carrier and head. -/
def overSelection (exists_ : Bool) (φ : Formula) : Formula :=
  if exists_ then
    .existsRegion (.lit "intersection") "x"
      (.existsRegion (.lit "travel_region") "c" (.existsDevice (.lit "traffic_signal") "h" φ))
  else
    .forallRegion (.lit "intersection") "x"
      (.forallRegion (.lit "travel_region") "c" (.forallDevice (.lit "traffic_signal") "h" φ))

/-- Applicability: t1 (trigger): 4. Where the signal is a green turn arrow alone:; c1 (condition): facing the signal; c2 (condition): so long as the arrow is illuminated, -/
def applicability : Formula :=
  overSelection true
    (selection (anyOf [arrowAlone "left", arrowAlone "right", arrowAlone "u_turn"]))

/-- The heading change of `s` since its latest entry into `x`. -/
def headingSinceEntry : Term :=
  .quantity "drv_motion_heading_change_since_entry" [vS, vX] [pHeadingSinceStepCarlaSceneGraph]

/-- Obligation: o1 (obligation): may proceed only in the direction indicated by the arrow signal -/
def obligation : Formula :=
  overSelection false
    (allOf
      [ .implies (selection (arrowAlone "left")) (.cmp headingSinceEntry .ge pTurnHeadingMin)
      , .implies (selection (arrowAlone "right")) (.cmp headingSinceEntry .le (.neg pTurnHeadingMin))
      , .implies (selection (arrowAlone "u_turn")) (.cmp headingSinceEntry .ge pUTurnHeadingMin) ])

def rule : Rule :=
  { id := "NRS_484B_307_4a_o1"
    laws := ["NRS-484B-307-4a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_307_4a_o1
