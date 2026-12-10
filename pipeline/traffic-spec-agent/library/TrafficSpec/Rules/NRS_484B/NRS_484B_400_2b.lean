/-
  NRS_484B_400_2b — NRS-484B-400-2b

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    b0 (boilerplate): If
    s1 (subject): the driver of a vehicle
    t1 (trigger): intends to turn
    t2 (trigger): at an intersection
    b1 (boilerplate): and:
    b2 (boilerplate): 2.
    c1 (condition): Both intersecting highways are two-directional:
    b3 (boilerplate): (b)
    t3 (trigger): After entering the intersection,
    o1 (obligation): the left turn must be made so as to leave the intersection to the right of the centerline of the highway being entered
    b4 (boilerplate): ; and

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    t2: atoms ['st.intersection', 'rel.occupies'], derived []
    c1: atoms ['st.highway', 'st.on_way', 'st.intersection', 'st.median_or_divider', 'st.one_way_roadway'], derived []
    t3: atoms ['rel.occupies', 'st.intersection'], derived ['drv.position.enters_region']
    o1: atoms ['rel.occupies', 'st.lane', 'st.lane_enters'], derived ['drv.motion.heading_change_since_entry', 'drv.position.leaves_region']

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_400_2b

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHeadingSinceStepCarlaSceneGraph : Term := .param "p.heading_since_step_carla_scene_graph"
def pTurnHeadingMin : Term := .param "p.turn_heading_min"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written:
    s1: the class `ru_aggregate(s, DEF-NRS-484A-320::vehicle)`.
    t2: the intersection x is a region of kind `intersection` (existsRegion), tied to s by
        `rel_occupies(s, x)` during its stay.
    t3: `since (occupies(s,x) ∨ leaves_region(s,x)) (enters_region(s,x))`: the latest entry of s
        into x, its footprint overlapping x at every observation since, up to the one it leaves.
    t1: `since (occupies(s,x) ∨ leaves_region(s,x)) (occupies(s,x) ∧ intent int.left_turn s x)`:
        within the current stay in x (read in the past only), the declaration current at some
        observation stated that s intends a left turn at x; judged at the observation s leaves x
        (`drv_position_leaves_region`).
    o1 (turn): `heading_change_since_entry(s, x)[p.heading_since_step_carla_scene_graph] ≥
        p.turn_heading_min` (left positive), as the record places it in the selection of x.
    c1: every highway h on which x lies (`st_on_way(x, h)`) has no median_or_divider and no
        one_way_roadway lying on it (`st_on_way(·, h)`).
    o1 (leave right of the centreline): at that observation, for every intersection x so selected
        (the whole selection repeated), s's footprint overlaps no lane l with `st_lane_enters(l, x)`.
  No choice beyond the record's own reading was made; no narrowing is declared.
-/

def vX : Arg := .var "x"
def vH : Arg := .var "h"
def vD : Arg := .var "d"
def vW : Arg := .var "w"
def vL : Arg := .var "l"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

def occX : Formula := .atom "rel_occupies" [vS, vX] []
def leavesX : Formula := .derived "drv_position_leaves_region" [vS, vX] []

/-- c1: every highway on which x lies is undivided and not one-way. -/
def twoDirectional : Formula :=
  .forallRegion (.lit "highway") "h"
    (.implies (.atom "st_on_way" [vX, vH] [])
      (.and
        (.not (.existsRegion (.lit "median_or_divider") "d" (.atom "st_on_way" [vD, vH] [])))
        (.not (.existsRegion (.lit "one_way_roadway") "w" (.atom "st_on_way" [vW, vH] [])))))

/-- t1/t3: the declared left-turn intention at some observation of the current stay in x. -/
def intendedLeftDuringStay : Formula :=
  .since (.or occX leavesX) (.and occX (.intent "int.left_turn" vS vX))

/-- t3: after entering x: since s's latest entry into x its footprint overlapped x at every
    observation up to this one (at which it leaves). -/
def stayedSinceEntry : Formula :=
  .since (.or occX leavesX) (.derived "drv_position_enters_region" [vS, vX] [])

/-- o1 (turn): a left turn, the heading change since the latest entry into x at least the bound. -/
def leftTurnMade : Formula :=
  .cmp (.quantity "drv_motion_heading_change_since_entry" [vS, vX] [pHeadingSinceStepCarlaSceneGraph])
    .ge pTurnHeadingMin

/-- The selection of x: s leaves x here, after a stay in which it declared a left turn at x, having
    turned left, x lying only on two-directional highways. -/
def selected : Formula :=
  .and leavesX (.and stayedSinceEntry (.and intendedLeftDuringStay (.and leftTurnMade twoDirectional)))

/-- Applicability: t1 (trigger): intends to turn; t2 (trigger): at an intersection; c1 (condition): Both intersecting highways are two-directional:; t3 (trigger): After entering the intersection, -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x" selected

/-- Obligation: o1 (obligation): the left turn must be made so as to leave the intersection to the right of the centerline of the highway being entered -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.implies selected
      (.not (.existsRegion (.lit "lane") "l"
        (.and (.atom "rel_occupies" [vS, vL] []) (.atom "st_lane_enters" [vL, vX] [])))))

def rule : Rule :=
  { id := "NRS_484B_400_2b"
    laws := ["NRS-484B-400-2b"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := ["int.left_turn"]
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_400_2b
