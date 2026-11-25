/-
  NRS_484B_223_1b — NRS-484B-223-1b

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (condition): If a highway has two or more clearly marked lanes for traffic traveling in one direction,
    s2 (subject): vehicles
    s3 (obligation): must: Not be moved from that lane until the driver has given the appropriate turn signal
    s4 (standard): and ascertained that such movement can be made with safety.

  Elements (span → atoms, derived):
    s1: atoms ['st.highway', 'st.on_way', 'st.lane', 'rel.occupies', 'st.lane_adjacency', 'st.lane_marking'], derived []
    s2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s3: atoms ['st.lane', 'rel.occupies', 'st.lane_adjacency', 'sig.turn_indicator', 'sig.hand_signal'], derived ['drv.lane.enters_adjacent_lane']

  Literals the text states (each written through its Units constructor):
    s1: 2 count — two

  No magnitude below is this file's own: parameters name the reading, literals are the text's.

  How each span is written:
    s2: `ru_aggregate ego "DEF-NRS-484A-320::vehicle"` (binder class).
    s1 + s3 (selection): for each side `sd` ∈ {left, right}, lanes `from`, `to` with
      drv_lane_enters_adjacent_lane(ego, from, to, sd) (the event: footprint first overlaps `to`, the
      same-direction neighbour on `sd` of `from`, occupied at the observation before); `from` on a
      highway (∃ highway `way`, st_on_way from way); st_lane_adjacency count of `from` ≥ 2 (the text's
      "two"); the marking of `from` on side `sd` one of broken, solid, double_solid, solid_broken,
      dotted. The applicability is "some such pair, on either side"; the obligation re-states the
      whole selection and requires the duty at every selected pair.
    s3 (signal): sig_turn_indicator ego sd ∨ sig_hand_signal ego sd, at the judged observation and at
      the one before it, written `φ ∧ ¬ rises φ` (φ here, not false at the previous observation);
      at the first observation of a recording `rises` is unknown (the past is unobserved).
    s4 (operationalization): every other road user occupying `to` has rel_surface_gap (distance,
      ego to it) ≥ p.lane_change_min_gap and, where prim_closest_approach_within(ego, it,
      p.lane_change_horizon), prim_closest_approach_distance ≥ p.lane_change_clearance. The
      approach clause is read, as the parameters' conventions state, of the road users in the lane
      moved into.
  No choice beyond the record's own narrowings was made.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_223_1b

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pLaneChangeClearance : Term := .param "p.lane_change_clearance"
def pLaneChangeHorizon : Term := .param "p.lane_change_horizon"
def pLaneChangeMinGap : Term := .param "p.lane_change_min_gap"

def zeroMetres : Term := .lit Q.zero .metre

/-- The lane moved from, the lane moved into, the highway the lane moved from lies on, and the
    other road users judged for the standard of s4. -/
def vFrom : Arg := .var "from"
def vTo : Arg := .var "to"
def vWay : Arg := .var "way"
def vOther : Arg := .var "other"

/-- The text's literal "two" (s1), a count. -/
def twoLanes : Term := .lit (Q.ofInt 2) .count

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsEgo : Formula := .atom "ru_aggregate" [vEgo, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s3: "be moved from that lane": the footprint comes to overlap `to`, the same-direction
    neighbour on side `sd` of the lane `from` it occupied at the observation before. -/
def enters (sd : String) : Formula :=
  .derived "drv_lane_enters_adjacent_lane" [vEgo, vFrom, vTo, .lit sd] []

/-- s1: the lane moved from lies on a highway. -/
def onHighway : Formula :=
  .existsRegion (.lit "highway") "way" (.atom "st_on_way" [vFrom, vWay] [])

/-- s1: "two or more … lanes for traffic traveling in one direction": the same-direction lane count
    of the lane moved from. -/
def twoOrMore : Formula :=
  .cmp (.measure "st_lane_adjacency" [vFrom, .lit "count"]) .ge twoLanes

/-- s1: "clearly marked": a painted line on the side the lane moved from shares with the lane moved
    into (one atom, its painted types as alternatives). -/
def markedSide (sd : String) : Formula :=
  let m (t : String) : Formula := .atom "st_lane_marking" [vFrom, .lit sd, .lit t] []
  .or (m "broken") (.or (m "solid") (.or (m "double_solid") (.or (m "solid_broken") (m "dotted"))))

/-- The record's whole selection of the pair of lanes, for the side `sd`. -/
def selection (sd : String) : Formula :=
  .and (enters sd) (.and onHighway (.and twoOrMore (markedSide sd)))

/-- s3: "the appropriate turn signal": the turn indicator showing `sd`, or a hand signal of that
    meaning. -/
def signalled (sd : String) : Formula :=
  .or (.atom "sig_turn_indicator" [vEgo, .lit sd] []) (.atom "sig_hand_signal" [vEgo, .lit sd] [])

/-- s3: "has given … until": the signal shown here and at the observation before (shown here and
    not newly risen here). -/
def signalledBefore (sd : String) : Formula :=
  .and (signalled sd) (.not (.rises (signalled sd)))

/-- s4, the operationalization: every other road user overlapping the lane moved into keeps a
    surface gap of at least the minimum gap, and, where its centre approaches the subject's within
    the horizon, a centre distance at closest approach of at least the clearance. -/
def safe : Formula :=
  .forallUser "other"
    (.implies (.and (.not (.same vOther vEgo)) (.atom "rel_occupies" [vOther, vTo] []))
      (.and (.cmp (.measure "rel_surface_gap" [vEgo, vOther]) .ge pLaneChangeMinGap)
        (.implies (.derived "prim_closest_approach_within" [vEgo, vOther] [pLaneChangeHorizon])
          (.cmp (.quantity "prim_closest_approach_distance" [vEgo, vOther] [pLaneChangeHorizon]) .ge
            pLaneChangeClearance))))

/-- Applicability: s1 (condition): If a highway has two or more clearly marked lanes for traffic traveling in one direction, -/
def applicability : Formula :=
  .or (.existsRegion (.lit "lane") "from" (.existsRegion (.lit "lane") "to" (selection "left")))
      (.existsRegion (.lit "lane") "from" (.existsRegion (.lit "lane") "to" (selection "right")))

/-- The duty at every selected pair of lanes on side `sd`. -/
def dutyOn (sd : String) : Formula :=
  .forallRegion (.lit "lane") "from" (.forallRegion (.lit "lane") "to"
    (.implies (selection sd) (.and (signalledBefore sd) safe)))

/-- Obligation: s3 (obligation): must: Not be moved from that lane until the driver has given the appropriate turn signal; s4 (standard): and ascertained that such movement can be made with safety. -/
def obligation : Formula := .and (dutyOn "left") (dutyOn "right")

def rule : Rule :=
  { id := "NRS_484B_223_1b"
    laws := ["NRS-484B-223-1b"]
    binders :=
      [ { name := "ego", cls := clsEgo } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "ascertained that such movement can be made with safety"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within", "rel.occupies", "rel.surface_gap"]
          params := ["p.lane_change_min_gap", "p.lane_change_horizon", "p.lane_change_clearance"]
          convention := "Lane-change gap-acceptance and time-to-collision convention: at the event, every other road user whose footprint overlaps the lane moved into keeps a surface gap from the subject (rel.surface_gap) of at least p.lane_change_min_gap, and none whose centres approach the subject's within p.lane_change_horizon (prim.closest_approach_within) does so to a centre distance (prim.closest_approach_distance) below p.lane_change_clearance."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_223_1b
