/-
  NRS_484B_227_1_o3 — NRS-484B-227-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 1.
    s2 (subject): Every vehicle
    s3 (trigger): driven upon a divided highway
    s4 (sibling): must be driven only upon the right-hand roadway
    s5 (sibling): and must not be driven over, across or within any dividing space, barrier or section
    s6 (obligation): or make any left turn, semicircular turn or U-turn,
    s7 (exception): except through an opening in the barrier or dividing section or space or at a crossover or intersection established by a public authority.

  Elements (span → atoms, derived):
    s2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s3: atoms ['rel.occupies', 'st.roadway', 'st.lane', 'st.highway', 'st.on_way', 'st.median_or_divider'], derived []
    s6: atoms [], derived ['drv.motion.course_reversal', 'drv.motion.turned_left_off_carrier']
    s7: atoms ['st.median_or_divider', 'st.intersection', 'rel.occupies'], derived []

  How each span is written:
    s2: the binder's class is `ru_aggregate x "DEF-NRS-484A-320::vehicle"`.
    Under way (the occasion's element), U: drv.motion.turning (p.yaw_rate_resolution) while x
        does not follow the way, or x's heading lies across the carrier it occupies: some lane c it
        overlaps (rel_occupies) with drv.motion.heading_departs_carrier(x, c) true with
        p.turn_heading_cos and false with `.neg p.turn_heading_cos`; where x overlaps no lane, the
        same of some roadway it overlaps. x follows the way (`followsWay`) where its footprint
        overlaps no intersection (rel_occupies, st_intersection) and, for some lane it overlaps
        (or, where it overlaps no lane, some roadway), drv.motion.heading_departs_carrier with
        p.turn_heading_cos does not hold: a yaw there is the carrier's bend, outside the turn.
    some_moment(φ), the record's "at some moment of the current manoeuvre":
        `.since U (U ∧ φ)` (behind, x under way at every observation from that one to here), or
        `.untilWithin .time p.course_reversal_window x U (U ∧ φ)` (ahead, within the window, x
        under way at every observation before it).
    s3 (some_moment): some_moment(φ3), φ3 = some highway h with a median_or_divider region on it
        (st_on_way md h), and x occupying a lane on h or a roadway on h (rel_occupies, st_on_way).
    s7 (lifts_duty, some_moment): negated in the applicability, `.not (some_moment(φ7))`,
        φ7 = x occupies a median_or_divider region carrying the opening attribute, or an
        intersection. The record does not place the opening, crossover or intersection on h, so
        none is required of it.
    s6: `.not (rises course_reversal ∨ rises turned_left_off_carrier)` with the record's
        parameters; the recognition point is the rise, so the later observations at which a
        concept still holds are not the act again.
  The applicability is evaluated at every observation, not only at the rise: at an observation
  where no act rises the obligation holds, so such an observation is compliant or not applicable
  and never changes where a violation falls; it lets a turn that follows the carrier on a divided
  highway (no act) be compliant.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_227_1_o3

/-- The binders, as arguments (order and names are the node's). -/
def vX : Arg := .var "x"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pCourseReversalMinAngle : Term := .param "p.course_reversal_min_angle"
def pCourseReversalWindow : Term := .param "p.course_reversal_window"
def pLeftTurnMinAngle : Term := .param "p.left_turn_min_angle"
def pTurnHeadingCos : Term := .param "p.turn_heading_cos"
def pYawRateResolution : Term := .param "p.yaw_rate_resolution"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `x`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsX : Formula := .atom "ru_aggregate" [vX, .lit "DEF-NRS-484A-320::vehicle"] []

/-- x's heading lies across carrier `c`: more than the turn bound off its designated direction
    (drv.motion.heading_departs_carrier with p.turn_heading_cos) and not within that bound of its
    reverse (not with the negative of p.turn_heading_cos). -/
def acrossCarrier (c : String) : Formula :=
  .and (.derived "drv_motion_heading_departs_carrier" [vX, .var c] [pTurnHeadingCos])
       (.not (.derived "drv_motion_heading_departs_carrier" [vX, .var c] [.neg pTurnHeadingCos]))

/-- x's heading lies across the carrier it occupies: some lane its footprint overlaps, or, where it
    overlaps no lane, some roadway it overlaps. -/
def acrossItsCarrier : Formula :=
  .or
    (.existsRegion (.lit "lane") "c"
      (.and (.atom "rel_occupies" [vX, .var "c"] []) (acrossCarrier "c")))
    (.and
      (.not (.existsRegion (.lit "lane") "l" (.atom "rel_occupies" [vX, .var "l"] [])))
      (.existsRegion (.lit "roadway") "r"
        (.and (.atom "rel_occupies" [vX, .var "r"] []) (acrossCarrier "r"))))

/-- x's heading lies along carrier `c`: within the turn bound of its designated direction
    (drv.motion.heading_departs_carrier with p.turn_heading_cos does not hold). -/
def alongCarrier (c : String) : Formula :=
  .not (.derived "drv_motion_heading_departs_carrier" [vX, .var c] [pTurnHeadingCos])

/-- x's heading lies along a carrier it occupies: some lane its footprint overlaps, or, where it
    overlaps no lane, some roadway it overlaps. -/
def alongItsCarrier : Formula :=
  .or
    (.existsRegion (.lit "lane") "ca"
      (.and (.atom "rel_occupies" [vX, .var "ca"] []) (alongCarrier "ca")))
    (.and
      (.not (.existsRegion (.lit "lane") "la" (.atom "rel_occupies" [vX, .var "la"] [])))
      (.existsRegion (.lit "roadway") "ra"
        (.and (.atom "rel_occupies" [vX, .var "ra"] []) (alongCarrier "ra"))))

/-- x follows the way: its footprint overlaps no intersection and its heading lies along a carrier
    it occupies (a yaw there is the bend of that carrier). -/
def followsWay : Formula :=
  .and
    (.not (.existsRegion (.lit "intersection") "ji" (.atom "rel_occupies" [vX, .var "ji"] [])))
    alongItsCarrier

/-- The occasion's under-way element: x is turning (drv.motion.turning, p.yaw_rate_resolution) and
    does not follow the way, or its heading lies across the carrier it occupies. -/
def underWay : Formula :=
  .or (.and (.derived "drv_motion_turning" [vX] [pYawRateResolution]) (.not followsWay))
    acrossItsCarrier

/-- `φ` at some moment of the current manoeuvre: at an observation of the continuous stretch during
    which x is under way that reaches this one, behind it (SINCE) or ahead of it within
    p.course_reversal_window (UNTIL_WITHIN). -/
def someMoment (φ : Formula) : Formula :=
  .or (.since underWay (.and underWay φ))
      (.untilWithin .time pCourseReversalWindow "x" underWay (.and underWay φ))

/-- s3 at one observation: x's footprint overlaps a lane or a roadway lying on a highway `h` on
    which a median or divider region lies. -/
def onDividedHighway : Formula :=
  .existsRegion (.lit "highway") "h"
    (.and
      (.existsRegion (.lit "median_or_divider") "md" (.atom "st_on_way" [.var "md", .var "h"] []))
      (.or
        (.existsRegion (.lit "lane") "c"
          (.and (.atom "rel_occupies" [vX, .var "c"] []) (.atom "st_on_way" [.var "c", .var "h"] [])))
        (.existsRegion (.lit "roadway") "rw"
          (.and (.atom "rel_occupies" [vX, .var "rw"] []) (.atom "st_on_way" [.var "rw", .var "h"] [])))))

/-- s7 at one observation: x's footprint overlaps a median or divider region carrying the opening
    attribute (an opening, a crossover), or an intersection. -/
def atOpeningOrIntersection : Formula :=
  .or
    (.existsRegion (.lit "median_or_divider") "o"
      (.and (.atom "rel_occupies" [vX, .var "o"] []) (.atom "st_median_or_divider_opening" [.var "o"] [])))
    (.existsRegion (.lit "intersection") "i" (.atom "rel_occupies" [vX, .var "i"] []))

/-- Applicability: s3 (trigger, some_moment): at some moment of the current manoeuvre x is on a
    divided highway; s7 (exception, lifts_duty, some_moment: negated): and at no moment of the same
    manoeuvre does it overlap an opening, a crossover or an intersection. -/
def applicability : Formula :=
  .and (someMoment onDividedHighway) (.not (someMoment atOpeningOrIntersection))

/-- The U-turn or semicircular turn (drv.motion.course_reversal). -/
def courseReversal : Formula :=
  .derived "drv_motion_course_reversal" [vX]
    [pCourseReversalWindow, pCourseReversalMinAngle, pTurnHeadingCos]

/-- The left turn (drv.motion.turned_left_off_carrier). -/
def turnedLeft : Formula :=
  .derived "drv_motion_turned_left_off_carrier" [vX]
    [pCourseReversalWindow, pLeftTurnMinAngle, pTurnHeadingCos]

/-- Obligation: s6 (obligation): or make any left turn, semicircular turn or U-turn: violated at the
    observation at which either act is recognized (rises); the later observations at which the
    concept still holds are not the act again. -/
def obligation : Formula := .not (.or (.rises courseReversal) (.rises turnedLeft))

def rule : Rule :=
  { id := "NRS_484B_227_1_o3"
    laws := ["NRS-484B-227-1"]
    binders :=
      [ { name := "x", cls := clsX } ]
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

end TrafficSpec.Rules.NRS_484B_227_1_o3
