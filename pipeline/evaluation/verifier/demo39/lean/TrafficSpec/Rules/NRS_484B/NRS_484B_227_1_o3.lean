/-
  NRS_484B_227_1_o3 — NRS-484B-227-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    t0 (boilerplate): 1.
    t1 (subject): Every vehicle
    t2 (trigger): driven upon a divided highway
    t3 (sibling): must be driven only upon the right-hand roadway
    t4 (sibling): and must not be driven over, across or within any dividing space, barrier or section
    t5 (obligation): or make any left turn, semicircular turn or U-turn
    t6 (exception): except through an opening in the barrier or dividing section or space or at a crossover or intersection established by a public authority

  Elements (span → atoms, derived):
    t1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    t2: atoms ['st.roadway', 'st.highway', 'st.on_way', 'st.median_or_divider', 'rel.occupies'], derived []
    t5: atoms [], derived ['drv.motion.left_turn', 'drv.motion.u_turn']
    t6: atoms ['st.median_or_divider', 'st.intersection', 'rel.occupies'], derived []

  How each span is written:
    t1: `ru_aggregate ego "DEF-NRS-484A-320::vehicle"`.
    t5: the act is `drv_motion_left_turn ego (p.turn_window, p.left_turn_min_angle,
        p.left_turn_max_angle)` or `drv_motion_u_turn ego (p.turn_window, p.u_turn_min_angle,
        p.u_turn_max_angle)`; the occasion's boundary is `window`, so the act is judged once, at
        the observation at which either concept rises (`actRises`).
    under way (occasion): |kin_yaw_rate ego| > p.turn_yaw_rate_tolerance (`underWay`).
    t2: `onDividedHighway`: some highway region h on which some median or divider lies
        (st_on_way d h), and ego occupies a roadway or a median or divider lying on h. Read
        `some_moment` over the occasion's window at the act's rise:
        `.not (.holdsFor .time p.turn_window ego (.not (.and underWay onDividedHighway)))`; at
        every other observation it is read here, as the record's applicability states (the duty
        applies there and is complied with).
    t6 (meets_duty): `.or (.not actRises) exception`, with `exception` read `some_moment` over the
        same window (both acts share p.turn_window): at some under-way observation ego occupies a
        median or divider recorded with an opening (st_median_or_divider_opening) lying on a
        highway h that is the applicability's selection (a highway on which a median or divider
        lies), or ego occupies an intersection. The applicability's remaining selection (ego on a
        roadway or median of h) is implied by ego occupying the opening median of h, so it is
        not repeated. The record ties the intersection to no way; it is written as recorded.
        "established by a public authority" is the record's status reading (presence on the map).

  No choice outside the record's words was made: `narrowings` is empty.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_227_1_o3

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pLeftTurnMaxAngle : Term := .param "p.left_turn_max_angle"
def pLeftTurnMinAngle : Term := .param "p.left_turn_min_angle"
def pTurnWindow : Term := .param "p.turn_window"
def pTurnYawRateTolerance : Term := .param "p.turn_yaw_rate_tolerance"
def pUTurnMaxAngle : Term := .param "p.u_turn_max_angle"
def pUTurnMinAngle : Term := .param "p.u_turn_min_angle"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsEgo : Formula := .atom "ru_aggregate" [vEgo, .lit "DEF-NRS-484A-320::vehicle"] []

/-- t5: a left turn (drv.motion.left_turn). -/
def leftTurn : Formula :=
  .derived "drv_motion_left_turn" [vEgo] [pTurnWindow, pLeftTurnMinAngle, pLeftTurnMaxAngle]

/-- t5: a U-turn or semicircular turn (drv.motion.u_turn). -/
def uTurn : Formula :=
  .derived "drv_motion_u_turn" [vEgo] [pTurnWindow, pUTurnMinAngle, pUTurnMaxAngle]

/-- The act's recognition: either concept rises here. -/
def actRises : Formula := .or (.rises leftTurn) (.rises uTurn)

/-- The occasion's under-way element: the heading is changing beyond the resolution. -/
def underWay : Formula :=
  .cmp (.abs (.measure "kin_yaw_rate" [vEgo])) .gt pTurnYawRateTolerance

/-- At some observation of the act's window (behind the judged one) at which the act is under way. -/
def someMoment (φ : Formula) : Formula :=
  .not (.holdsFor .time pTurnWindow "ego" (.not (.and underWay φ)))

/-- t2: ego occupies a roadway or a median or divider lying on a highway on which a median or
    divider lies. -/
def onDividedHighway : Formula :=
  .existsRegion (.lit "highway") "h"
    (.and
      (.existsRegion (.lit "median_or_divider") "d" (.atom "st_on_way" [.var "d", .var "h"] []))
      (.or
        (.existsRegion (.lit "roadway") "r"
          (.and (.atom "st_on_way" [.var "r", .var "h"] [])
                (.atom "rel_occupies" [vEgo, .var "r"] [])))
        (.existsRegion (.lit "median_or_divider") "m"
          (.and (.atom "st_on_way" [.var "m", .var "h"] [])
                (.atom "rel_occupies" [vEgo, .var "m"] [])))))

/-- Applicability: t2 (trigger): driven upon a divided highway — at the act's rise, at some
    under-way observation of its window; at every other observation, here. -/
def applicability : Formula :=
  .or (.and actRises (someMoment onDividedHighway))
      (.and (.not actRises) onDividedHighway)

/-- t6: ego occupies a median or divider recorded with an opening, lying on a highway on which a
    median or divider lies, or ego occupies an intersection. -/
def atOpeningOrIntersection : Formula :=
  .or
    (.existsRegion (.lit "highway") "h"
      (.and
        (.existsRegion (.lit "median_or_divider") "d" (.atom "st_on_way" [.var "d", .var "h"] []))
        (.existsRegion (.lit "median_or_divider") "o"
          (.and (.atom "st_on_way" [.var "o", .var "h"] [])
            (.and (.atom "st_median_or_divider_opening" [.var "o"] [])
                  (.atom "rel_occupies" [vEgo, .var "o"] []))))))
    (.existsRegion (.lit "intersection") "i" (.atom "rel_occupies" [vEgo, .var "i"] []))

/-- Obligation: t5 (obligation): or make any left turn, semicircular turn or U-turn; t6 (exception, meets_duty: beside the duty): except through an opening in the barrier or dividing section or space or at a crossover or intersection established by a public authority -/
def obligation : Formula :=
  .or (.not actRises) (someMoment atOpeningOrIntersection)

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
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_227_1_o3
