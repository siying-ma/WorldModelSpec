/-
  NRS_484B_413_2 — NRS-484B-413-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    t1 (obligation): 2. A signal of intention to turn right or left, or otherwise turn a vehicle from a direct course, shall be given continuously
    t2 (condition): during not less than the last 100 feet traveled
    t3 (condition): in a business or residential district
    t4 (condition): and not less than the last 300 feet traveled
    t5 (condition): in any other area
    t6 (trigger): prior to changing the course
    t7 (subject): of a vehicle.
    t8 (condition): This rule shall be observed, regardless of the weather.

  Elements (span → atoms, derived):
    t1: atoms ['sig.turn_indicator', 'sig.hand_signal'], derived []
    t2: atoms ['kin.path_length'], derived []
    t4: atoms ['kin.path_length'], derived []
    t6: atoms ['rel.occupies', 'st.intersection', 'st.lane'], derived ['drv.motion.heading_change_since_entry', 'drv.position.enters_region', 'drv.lane.enters_neighbour_lane']
    t7: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []

  Literals the text states (each written through its Units constructor):
    t2: 100 ft — 100 feet
    t4: 300 ft — 300 feet

  No magnitude below is this file's own: parameters name the reading, literals are the text's.

  How each span is written:
    t7: the binder class `ru_aggregate(s, DEF-NRS-484A-320::vehicle)`.
    t6: the applicability. (a) some intersection x that s occupies and at which its heading change
        since entry (drv_motion_heading_change_since_entry, step = the acquisition profile's step)
        rises at this observation to ≥ p.turn_heading_min (left) or ≤ −p.turn_heading_min (right);
        (b) some lanes origin, target with drv_lane_enters_neighbour_lane(s, origin, target, side)
        for side left or right (alignment tolerance p.following_heading_tolerance).
    t1: the side's signal = sig_turn_indicator(s, side) or sig_hand_signal(s, side).
    t2–t5: W(side) = holdsFor(.path, 300 ft, s, signal) or
        (asm.in_business_or_residence_district and holdsFor(.path, 100 ft, s, signal)).
    obligation: the selection of t6 is restated in it (rule 3c): for every intersection x selected
        as a left (right) turn, since(rel_occupies(s, x), drv_position_enters_region(s, x) and
        W(left/right)); for every lane pair selected as a lane change to a side, W(side) here.
    t8: residue, nothing read.
  No choice beyond the record's own reading was made; no narrowing is declared.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_413_2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHeadingSinceStepCarlaSceneGraph : Term := .param "p.heading_since_step_carla_scene_graph"
def pTurnHeadingMin : Term := .param "p.turn_heading_min"

def zeroMetres : Term := .lit Q.zero .metre

/-- Quantifier variables: the intersection of a turn, the lanes of a lane change. -/
def vX : Arg := .var "x"
def vOrigin : Arg := .var "origin"
def vTarget : Arg := .var "target"

/-- t2, t4: the law's distances travelled (literals). -/
def last100Feet : Term := .lit (Units.feet 100) .metre
def last300Feet : Term := .lit (Units.feet 300) .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- t1: the signal of the side ("left" / "right"): the indicator's state of that side, or the hand
    signal of that meaning. -/
def signalOf (side : String) : Formula :=
  .or (.atom "sig_turn_indicator" [vS, .lit side] [])
      (.atom "sig_hand_signal" [vS, .lit side] [])

/-- t1–t5: the signal given continuously over the last 300 feet travelled, or over the last 100
    feet where the scene lies in a business or residence district. -/
def signalledOver (side : String) : Formula :=
  .or (.holdsFor .path last300Feet "s" (signalOf side))
      (.and (.asm "asm.in_business_or_residence_district")
            (.holdsFor .path last100Feet "s" (signalOf side)))

/-- t6: heading change of `s` since its latest entry into the intersection `x`. -/
def headingSinceEntry : Term :=
  .quantity "drv_motion_heading_change_since_entry" [vS, vX] [pHeadingSinceStepCarlaSceneGraph]

/-- t6 (a): a turn at the intersection `x`: `s` occupies `x` and its heading change since entry
    rises at this observation to the turn threshold, to the left (≥) or to the right (≤ −). -/
def turnLeftAt : Formula :=
  .and (.atom "rel_occupies" [vS, vX] [])
       (.rises (.cmp headingSinceEntry .ge pTurnHeadingMin))
def turnRightAt : Formula :=
  .and (.atom "rel_occupies" [vS, vX] [])
       (.rises (.cmp headingSinceEntry .le (.neg pTurnHeadingMin)))

/-- t6 (b): a move from lane `origin` into its neighbour `target` on the side. -/
def laneChange (side : String) : Formula :=
  .derived "drv_lane_enters_neighbour_lane" [vS, vOrigin, vTarget, .lit side] [pFollowingHeadingTolerance]

/-- t6 (a): the window read at the entry into `x`, `s` having occupied `x` since. -/
def signalledBeforeEntry (side : String) : Formula :=
  .since (.atom "rel_occupies" [vS, vX] [])
         (.and (.derived "drv_position_enters_region" [vS, vX] []) (signalledOver side))

/-- Applicability: t6 (trigger) — the change of course at this observation: a turn at an
    intersection or a lane change, to either side. -/
def applicability : Formula :=
  .or (.existsRegion (.lit "intersection") "x" (.or turnLeftAt turnRightAt))
      (.existsRegion (.lit "lane") "origin"
        (.existsRegion (.lit "lane") "target" (.or (laneChange "left") (laneChange "right"))))

/-- Obligation: t1 with t2–t5 — the side's signal over the window before the change begins: for a
    turn, behind the entry into the intersection; for a lane change, behind this observation. -/
def obligation : Formula :=
  .and
    (.forallRegion (.lit "intersection") "x"
      (.and (.implies turnLeftAt (signalledBeforeEntry "left"))
            (.implies turnRightAt (signalledBeforeEntry "right"))))
    (.forallRegion (.lit "lane") "origin"
      (.forallRegion (.lit "lane") "target"
        (.and (.implies (laneChange "left") (signalledOver "left"))
              (.implies (laneChange "right") (signalledOver "right")))))

def rule : Rule :=
  { id := "NRS_484B_413_2"
    laws := ["NRS-484B-413-2"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := ["asm.in_business_or_residence_district", "asm.in_business_or_residence_district"]
    intentions := []
    facts := []
    operationalizations := []
    residues := ["The words affirm that the duty holds whatever the weather; no element of the rule reads the weather, so the duty is the same whether it is fair or foul."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_413_2
