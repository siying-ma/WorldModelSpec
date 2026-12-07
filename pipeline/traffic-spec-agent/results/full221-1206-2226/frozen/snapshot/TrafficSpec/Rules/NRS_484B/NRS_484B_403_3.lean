/-
  NRS_484B_403_3 — NRS-484B-403-3

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): 3. The driver of a vehicle
    s2 (obligation): shall not make a U-turn
    s3 (condition): in a business district
    s4 (exception): except at an intersection
    s5 (exception): or on a divided highway
    s6 (exception): where an appropriate opening or crossing place exists

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s2: atoms ['rel.occupies', 'st.highway'], derived ['drv.motion.turns_to_opposite_direction']
    s4: atoms ['rel.occupies', 'st.intersection'], derived []
    s5: atoms ['rel.occupies', 'st.highway', 'st.median_or_divider', 'st.on_way'], derived []
    s6: atoms ['rel.occupies', 'st.median_or_divider'], derived []

  How each is written.
    s1: `ru_aggregate s "DEF-NRS-484A-320::vehicle"` (the admitted aggregate, never its classes);
        the driver is read through the vehicle's motion (the record's agency reading).
    s2: the act is `drv_motion_turns_to_opposite_direction s` with window p.u_turn_window and
        reversal_heading_min p.u_turn_heading_min; it is judged once, at its recognition
        (`rises`). The definition's "upon a highway" is read some_moment over the turn: s occupies
        a region of kind highway at some observation, within the window behind the recognition,
        at which the turn is under way.
    Occasion (boundary window): "under way" U is |kin.yaw_rate s| > p.yaw_rate_resolution;
        some_moment φ = onceWithin time W s (U ∧ φ), throughout φ = ¬ onceWithin time W s (U ∧ ¬φ),
        W = p.u_turn_window.
    s3: the declared assumption asm.in_business_district.
    s4 (lifts_duty, throughout): s occupies some intersection region at every observation while
        the turn is under way.
    s5 (lifts_duty, throughout) with s6 (some_moment): one highway h is selected for both, as
        the record says ("the same highway h of s5"): throughout the turn s occupies h and some
        median region lies on h (st_on_way m h); at some observation of the turn s occupies a
        median region lying on h whose opening attribute is set. h is bound outside the two
        temporal readings so that both speak of the same region.
    The exceptions are the turn's: "except at an intersection" says where the U-turn is made, so
        the exception holds where a turn to the opposite direction holds (the act concept) and its
        place holds over the turn. Without that, the throughout reading would hold vacuously
        wherever no turn is under way and the rule would never be engaged on straight travel.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_403_3

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pUTurnHeadingMin : Term := .param "p.u_turn_heading_min"
def pUTurnWindow : Term := .param "p.u_turn_window"
def pYawRateResolution : Term := .param "p.yaw_rate_resolution"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s2: the U-turn (DEF-NRS-484B-077), the act concept. -/
def uTurn : Formula :=
  .derived "drv_motion_turns_to_opposite_direction" [vS] [pUTurnWindow, pUTurnHeadingMin]

/-- The occasion's under-way element: s's heading is changing (|kin.yaw_rate| above the resolution). -/
def underWay : Formula :=
  .cmp (.abs (.measure "kin_yaw_rate" [vS])) .gt pYawRateResolution

/-- φ at some observation, within the window behind, at which the turn is under way. -/
def someMoment (φ : Formula) : Formula :=
  .onceWithin .time pUTurnWindow "s" (.and underWay φ)

/-- No observation, within the window behind, at which the turn is under way and φ fails. -/
def throughout (φ : Formula) : Formula :=
  .not (.onceWithin .time pUTurnWindow "s" (.and underWay (.not φ)))

/-- s's footprint overlaps a highway region (s2's "upon a highway"). -/
def onHighway : Formula :=
  .existsRegion (.lit "highway") "h" (.atom "rel_occupies" [vS, .var "h"] [])

/-- s4: s's footprint overlaps an intersection region. -/
def atIntersection : Formula :=
  .existsRegion (.lit "intersection") "i" (.atom "rel_occupies" [vS, .var "i"] [])

/-- s5: s's footprint overlaps highway h, on which a median region lies. -/
def onDividedHighway : Formula :=
  .and (.atom "rel_occupies" [vS, .var "h"] [])
    (.existsRegion (.lit "median_or_divider") "m" (.atom "st_on_way" [.var "m", .var "h"] []))

/-- s6: s's footprint overlaps a median region lying on h whose opening attribute is set. -/
def throughOpening : Formula :=
  .existsRegion (.lit "median_or_divider") "o"
    (.and (.atom "st_on_way" [.var "o", .var "h"] [])
      (.and (.atom "st_median_or_divider_opening" [.var "o"] [])
        (.atom "rel_occupies" [vS, .var "o"] [])))

/-- s4: the turn is made at an intersection (throughout the turn). -/
def exceptionS4 : Formula := throughout atIntersection

/-- s5 with s6: on one divided highway h throughout the turn, through an opening of a median on h
    at some moment of the turn. -/
def exceptionS5S6 : Formula :=
  .existsRegion (.lit "highway") "h"
    (.and (throughout onDividedHighway) (someMoment throughOpening))

/-- The turn is excepted: a turn to the opposite direction, made where s4 or s5–s6 places it. -/
def excepted : Formula := .and uTurn (.or exceptionS4 exceptionS5S6)

/-- Applicability: s3 (condition): in a business district; s4 (exception, lifts_duty: negated): except at an intersection; s5 (exception, lifts_duty: negated): or on a divided highway; s6 (exception, lifts_duty: negated): where an appropriate opening or crossing place exists -/
def applicability : Formula :=
  .and (.asm "asm.in_business_district") (.not excepted)

/-- Obligation: s2 (obligation): shall not make a U-turn — at the recognition of the turn, s did
    not occupy a highway at any observation while the turn was under way. -/
def obligation : Formula :=
  .implies (.rises uTurn) (.not (someMoment onHighway))

def rule : Rule :=
  { id := "NRS_484B_403_3"
    laws := ["NRS-484B-403-3"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := ["asm.in_business_district"]
    intentions := []
    facts := []
    operationalizations := []
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_403_3
