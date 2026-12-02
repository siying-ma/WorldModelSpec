/-
  NRS_484B_400_2b — NRS-484B-400-2b

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): If the driver of a vehicle
    s2 (trigger): intends to turn
    s3 (trigger): at an intersection
    s4 (boilerplate): and:
    s5 (boilerplate): 2.
    s6 (condition): Both intersecting highways are two-directional
    s7 (boilerplate): (b)
    s8 (obligation): After entering the intersection, the left turn must be made so as to leave the intersection to the right of the centerline of the highway being entered
    s9 (boilerplate): and

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s3: atoms ['rel.occupies', 'st.intersection'], derived []
    s6: atoms ['st.highway', 'st.on_way', 'st.median_or_divider', 'st.lane_enters', 'st.travel_region'], derived ['drv.road.opposed_directions']
    s8: atoms ['rel.occupies', 'st.intersection', 'st.travel_region', 'st.on_way', 'st.highway', 'st.centre_line', 'prim.region_lateral_offset'], derived ['drv.motion.left_turn']

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_400_2b

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pLeftTurnMaxAngle : Term := .param "p.left_turn_max_angle"
def pLeftTurnMinAngle : Term := .param "p.left_turn_min_angle"
def pOpposedDirectionTolerance : Term := .param "p.opposed_direction_tolerance"
def pTurnWindow : Term := .param "p.turn_window"
def pTurnYawRateTolerance : Term := .param "p.turn_yaw_rate_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-
  HOW EACH SPAN IS WRITTEN

  s1: `ru_aggregate ego "DEF-NRS-484A-320::vehicle"` as ego's class. "the driver" is the record's
      observable reading (agency): nothing more is written for it.

  The intersection I (variable `i`, kind `intersection`) is selected by one formula, `selection`,
  written once and used in both the applicability (existentially) and the obligation (universally,
  as the antecedent of the duty), so the obligation speaks of the very region the applicability
  selected, with every relation and the declared intention that fixed it (rule 3c):
    - the judged observation is the exit from I: `rises (not rel_occupies ego i)`;
    - a left turn holds there: `drv_motion_left_turn ego` (p.turn_window, p.left_turn_min_angle,
      p.left_turn_max_angle);
    - s2 + s3 (occasion, both `some_moment`, read together at one common observation, rule 6b):
      `not (holdsFor time p.turn_window ego (not (U and intent int.left_turn ego i and
      rel_occupies ego i)))`, U = |kin_yaw_rate ego| > p.turn_yaw_rate_tolerance (under_way);
    - s6 (`at_recognition`, map structure): for every highway h with `st_on_way i h`: no
      median_or_divider m with `st_on_way m h`, and some travel regions a, b with `st_on_way a h`,
      `st_on_way b h`, `st_lane_enters a i` and `drv_road_opposed_directions a b`
      (p.opposed_direction_tolerance).

  s8 (obligation): for every highway h with `st_on_way i h` on which lies a travel region r, not I
      itself (`same r i` negated), that ego's footprint overlaps (the highway being entered):
      `definedWhen (some centre_line c with st_on_way c h)` of [every centre_line c with
      `st_on_way c h` is not overlapped by ego and has `prim_region_lateral_offset ego c > 0`].

  No choice beyond the record's mapping was needed; no narrowing of mine is declared.
-/

def vI : Arg := .var "i"
def vH : Arg := .var "h"
def vM : Arg := .var "m"
def vA : Arg := .var "a"
def vB : Arg := .var "b"
def vR : Arg := .var "r"
def vC : Arg := .var "c"

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsEgo : Formula := .atom "ru_aggregate" [vEgo, .lit "DEF-NRS-484A-320::vehicle"] []

/-- ego's footprint overlaps region `x`. -/
def occ (x : Arg) : Formula := .atom "rel_occupies" [vEgo, x] []

/-- The judged observation: ego leaves I here (its footprint overlapped I at the observation
    before and does not here). -/
def exitFromI : Formula := .rises (.not (occ vI))

/-- s8 "the left turn": recognized at the exit. -/
def leftTurn : Formula :=
  .derived "drv_motion_left_turn" [vEgo] [pTurnWindow, pLeftTurnMinAngle, pLeftTurnMaxAngle]

/-- The occasion's under_way element: ego's heading is changing. -/
def underWay : Formula :=
  .cmp (.abs (.measure "kin_yaw_rate" [vEgo])) .gt pTurnYawRateTolerance

/-- s2 + s3, both read `some_moment` while the turn is under way, at one common observation. -/
def intendsAtIntersection : Formula :=
  .not (.holdsFor .time pTurnWindow "ego"
    (.not (.and underWay (.and (.intent "int.left_turn" vEgo vI) (occ vI)))))

/-- s6: highway h is two-directional (undivided; two travel regions on it, one an approach
    entering I, with opposite designated directions). -/
def twoDirectional : Formula :=
  .and
    (.not (.existsRegion (.lit "median_or_divider") "m" (.atom "st_on_way" [vM, vH] [])))
    (.existsRegion (.lit "travel_region") "a"
      (.existsRegion (.lit "travel_region") "b"
        (.and (.atom "st_on_way" [vA, vH] [])
          (.and (.atom "st_on_way" [vB, vH] [])
            (.and (.atom "st_lane_enters" [vA, vI] [])
              (.derived "drv_road_opposed_directions" [vA, vB] [pOpposedDirectionTolerance]))))))

/-- s6: both (every) intersecting highways are two-directional. -/
def bothTwoDirectional : Formula :=
  .forallRegion (.lit "highway") "h" (.implies (.atom "st_on_way" [vI, vH] []) twoDirectional)

/-- The record's whole selection of I, judged at ego's exit from it. -/
def selection : Formula :=
  .and exitFromI (.and leftTurn (.and intendsAtIntersection bothTwoDirectional))

/-- Applicability: s2 (trigger): intends to turn; s3 (trigger): at an intersection; s6 (condition): Both intersecting highways are two-directional -/
def applicability : Formula := .existsRegion (.lit "intersection") "i" selection

/-- h is the highway being entered: a travel region on it, other than I, is overlapped here. -/
def highwayEntered : Formula :=
  .and (.atom "st_on_way" [vI, vH] [])
    (.existsRegion (.lit "travel_region") "r"
      (.and (.not (.same vR vI)) (.and (.atom "st_on_way" [vR, vH] []) (occ vR))))

/-- ego leaves I to the right of h's centre line. -/
def rightOfCentreLine : Formula :=
  .definedWhen
    (.existsRegion (.lit "centre_line") "c" (.atom "st_on_way" [vC, vH] []))
    (.forallRegion (.lit "centre_line") "c"
      (.implies (.atom "st_on_way" [vC, vH] [])
        (.and (.not (occ vC))
          (.cmp (.quantity "prim_region_lateral_offset" [vEgo, vC] []) .gt zeroMetres))))

/-- Obligation: s8 (obligation): After entering the intersection, the left turn must be made so as to leave the intersection to the right of the centerline of the highway being entered -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "i"
    (.implies selection
      (.forallRegion (.lit "highway") "h" (.implies highwayEntered rightOfCentreLine)))

def rule : Rule :=
  { id := "NRS_484B_400_2b"
    laws := ["NRS-484B-400-2b"]
    binders :=
      [ { name := "ego", cls := clsEgo } ]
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
