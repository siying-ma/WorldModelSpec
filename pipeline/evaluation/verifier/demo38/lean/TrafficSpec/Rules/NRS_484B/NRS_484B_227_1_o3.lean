/-
  NRS_484B_227_1_o3 — NRS-484B-227-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): Every vehicle
    s2 (trigger): driven upon a divided highway
    s3 (sibling): must be driven only upon the right-hand roadway
    s4 (sibling): and must not be driven over, across or within any dividing space, barrier or section
    s5 (obligation): or make any left turn, semicircular turn or U-turn,
    s6 (exception): except through an opening in the barrier or dividing section or space or at a crossover or intersection established by a public authority.

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s2: atoms ['st.highway', 'st.roadway', 'st.median_or_divider', 'st.on_way', 'rel.occupies'], derived []
    s5: atoms [], derived ['drv.motion.left_turn', 'drv.motion.u_turn']
    s6: atoms ['st.median_or_divider', 'st.intersection', 'rel.occupies'], derived []

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_227_1_o3

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pLeftTurnMinAngle : Term := .param "p.left_turn_min_angle"
def pTurnWindow : Term := .param "p.turn_window"
def pUTurnReversalAngle : Term := .param "p.u_turn_reversal_angle"
def pYawRateResolution : Term := .param "p.yaw_rate_resolution"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each element is written.

  s1: `ru_aggregate ego "DEF-NRS-484A-320::vehicle"`.

  s5 (the acts, the occasion's `act`): `drv_motion_left_turn ego [p.turn_window,
    p.left_turn_min_angle, p.yaw_rate_resolution]` and `drv_motion_u_turn ego [p.turn_window,
    p.u_turn_reversal_angle, p.yaw_rate_resolution]`; each act is judged once, at its recognition,
    `.rises` of the concept. The two acts are alternatives: the rule is engaged at the recognition
    of either, and each recognition is judged with its own under-way reading.

  Occasion (`boundary: window`, `p.turn_window`): `under_way` is the yaw rate above its resolution
    in the turn's sense: for the left turn `kin_yaw_rate ego > p.yaw_rate_resolution` (left
    positive); for the U-turn, whose concept reads the magnitude of the heading change and of the
    yaw rate, `|kin_yaw_rate ego| > p.yaw_rate_resolution`. Both spans s2 and s6 are read
    `some_moment`: `.not (.holdsFor .time p.turn_window ego (.not (.and U φ)))`.

  s2: φ2 = some highway h, some roadway r on h that ego occupies, a second roadway r2 on h
    (`.not (.same r r2)`), and a median or divider d on h: a highway divided into two roadways by a
    dividing section, ego's footprint on one of them.

  s6 (meets_duty, beside the duty in the obligation): φ6 = ego occupies some median or divider
    carrying the opening attribute, or ego occupies some intersection.

  Obligation: `.or <duty> <exception>`, the duty being that no turn is recognized here
    (`.not (.or (.rises LT) (.rises UT))`), the exception the recognized act's s6 at some moment
    under way of its window.
-/

/-- The two acts of s5. -/
def leftTurn : Formula :=
  .derived "drv_motion_left_turn" [vEgo] [pTurnWindow, pLeftTurnMinAngle, pYawRateResolution]
def uTurn : Formula :=
  .derived "drv_motion_u_turn" [vEgo] [pTurnWindow, pUTurnReversalAngle, pYawRateResolution]

/-- Under way (occasion): the yaw rate above its resolution in the turn's sense. -/
def underWayLeft : Formula :=
  .cmp (.measure "kin_yaw_rate" [vEgo]) .gt pYawRateResolution
def underWayU : Formula :=
  .cmp (.abs (.measure "kin_yaw_rate" [vEgo])) .gt pYawRateResolution

/-- A span read `some_moment` of the turn window: at some observation of the window behind, under
    way and the span's content. -/
def someMoment (u φ : Formula) : Formula :=
  .not (.holdsFor .time pTurnWindow "ego" (.not (.and u φ)))

/-- s2: ego's footprint on a roadway of a highway on which a second roadway and a median or
    divider lie. -/
def onDividedHighway : Formula :=
  .existsRegion (.lit "highway") "h"
    (.existsRegion (.lit "roadway") "r"
      (.and (.atom "rel_occupies" [vEgo, .var "r"] [])
        (.and (.atom "st_on_way" [.var "r", .var "h"] [])
          (.and
            (.existsRegion (.lit "roadway") "r2"
              (.and (.atom "st_on_way" [.var "r2", .var "h"] []) (.not (.same (.var "r") (.var "r2")))))
            (.existsRegion (.lit "median_or_divider") "d"
              (.atom "st_on_way" [.var "d", .var "h"] []))))))

/-- s6: ego's footprint on a median or divider with an opening, or on an intersection. -/
def throughOpeningOrIntersection : Formula :=
  .or
    (.existsRegion (.lit "median_or_divider") "o"
      (.and (.atom "rel_occupies" [vEgo, .var "o"] []) (.atom "st_median_or_divider_opening" [.var "o"] [])))
    (.existsRegion (.lit "intersection") "i"
      (.atom "rel_occupies" [vEgo, .var "i"] []))

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsEgo : Formula := .atom "ru_aggregate" [vEgo, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: s2 (trigger): driven upon a divided highway -/
def applicability : Formula :=
  .or
    (.and (.rises leftTurn) (someMoment underWayLeft onDividedHighway))
    (.and (.rises uTurn) (someMoment underWayU onDividedHighway))

/-- Obligation: s5 (obligation): or make any left turn, semicircular turn or U-turn,; s6 (exception, meets_duty: beside the duty): except through an opening in the barrier or dividing section or space or at a crossover or intersection established by a public authority. -/
def obligation : Formula :=
  .or
    (.not (.or (.rises leftTurn) (.rises uTurn)))
    (.or
      (.and (.rises leftTurn) (someMoment underWayLeft throughOpeningOrIntersection))
      (.and (.rises uTurn) (someMoment underWayU throughOpeningOrIntersection)))

def rule : Rule :=
  { id := "NRS_484B_227_1_o3"
    laws := ["NRS-484B-227-1"]
    binders :=
      [ { name := "ego", cls := clsEgo } ]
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
