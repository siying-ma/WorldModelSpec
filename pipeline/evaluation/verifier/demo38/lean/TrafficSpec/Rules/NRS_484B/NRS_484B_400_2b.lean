/-
  NRS_484B_400_2b — NRS-484B-400-2b

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): If the driver of a vehicle
    s2 (trigger): intends to turn
    s3 (trigger): at an intersection
    s4 (boilerplate): and:
    s5 (condition): Both intersecting highways are two-directional:
    s6 (trigger): After entering the intersection,
    s7 (condition): the left turn
    s8 (obligation): must be made so as to leave the intersection to the right of the centerline of the highway being entered.

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s3: atoms ['st.intersection', 'rel.occupies'], derived []
    s5: atoms ['st.highway', 'st.intersection', 'st.median_or_divider', 'st.on_way', 'st.one_way_roadway'], derived []
    s6: atoms ['rel.occupies', 'st.intersection'], derived ['drv.position.enters_region']
    s7: atoms [], derived ['drv.motion.left_turn']
    s8: atoms ['rel.occupies', 'st.intersection', 'st.highway', 'st.on_way', 'st.roadway', 'st.centre_line', 'st.region_geometry', 'prim.region_lateral_offset'], derived []

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_400_2b

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pCentreLineReach : Term := .param "p.centre_line_reach"
def pLeftTurnMinAngle : Term := .param "p.left_turn_min_angle"
def pTurnWindow : Term := .param "p.turn_window"
def pYawRateResolution : Term := .param "p.yaw_rate_resolution"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written.
    s1: `ru_aggregate ego "DEF-NRS-484A-320::vehicle"` (the class of ego).
    s3: the intersection `i` is a region of kind `intersection` that ego occupies (rel_occupies):
        the one it leaves at the judged observation (`exitI`: `rises (¬ occupies ego i)`, i.e. not
        occupied here and occupied at the observation before).
    s6: the latest entry into `i` (drv_position_enters_region ego i), with ego occupying `i` at
        every observation since it (`stayed`: occupied and not entering again, or the exit itself
        at the judged observation), read through `since` (past, non-strict: the entry may be any
        earlier observation, the chain stopping at the latest entry).
    s2: `intent int.left_turn ego i`, read at that entry observation (inside the `since`, a past
        observation; never ahead).
    s7: the left turn recognized (`rises drv_motion_left_turn ego` with p.turn_window,
        p.left_turn_min_angle, p.yaw_rate_resolution) at some observation from the entry through the
        judged exit: an outer `since` over the same `stayed` chain whose start is the recognition,
        at which the inner entry-with-intention `since` holds.
    s5: every highway h on which i lies (st_on_way i h) has no median_or_divider and no
        one_way_roadway lying on it (st_on_way).
    s8 (obligation): `i` is re-bound by the record's "same exit selection" (exit, latest entry
        with the declared intention, left turn recognized since); the s5 condition on i's
        highways stays in the applicability (a copy of it in the obligation is decided by the
        applicability on every trace: the gate found it vacuous). Then for every
        highway he on which i lies and on which lies a roadway r ego occupies, and every centre_line
        c lying on he with st_region_geometry_distance ego c ≤ p.centre_line_reach: that distance
        > 0 and prim_region_lateral_offset ego c > 0.
  No choice beyond the record's: no narrowing of my own is declared.
-/

/-- ego's footprint overlaps region `r`. -/
def occ (r : String) : Formula := .atom "rel_occupies" [vEgo, .var r] []

/-- Region `a` lies on the way `h`. -/
def onWay (a h : String) : Formula := .atom "st_on_way" [.var a, .var h] []

/-- s6: ego enters `i` here. -/
def entersI (i : String) : Formula := .derived "drv_position_enters_region" [vEgo, .var i] []

/-- s3/s8: ego leaves `i` here: not occupying it now, occupying it at the observation before. -/
def exitI (i : String) : Formula := .rises (.not (occ i))

/-- The chain from the latest entry to the judged exit: ego in `i` without a fresh entry, or the
    exit itself (only the judged observation can be an exit on the chain). -/
def stayed (i : String) : Formula := .or (.and (occ i) (.not (entersI i))) (exitI i)

/-- s2 + s6: the latest entry into `i`, at which the left-turn intention at `i` is declared true. -/
def sinceEntry (i : String) : Formula :=
  .since (stayed i) (.and (entersI i) (.intent "int.left_turn" vEgo (.var i)))

/-- s7: the left turn, recognized where the concept becomes true. -/
def leftTurnRecognized : Formula :=
  .rises (.derived "drv_motion_left_turn" [vEgo] [pTurnWindow, pLeftTurnMinAngle, pYawRateResolution])

/-- s7: the left turn recognized at some observation from that entry through here. -/
def turnSinceEntry (i : String) : Formula :=
  .since (stayed i) (.and leftTurnRecognized (sinceEntry i))

/-- s5: every highway on which `i` lies is two-directional. -/
def twoDirectional (i : String) : Formula :=
  .forallRegion (.lit "highway") "h"
    (.implies (onWay i "h")
      (.and (.not (.existsRegion (.lit "median_or_divider") "d" (onWay "d" "h")))
            (.not (.existsRegion (.lit "one_way_roadway") "w" (onWay "w" "h")))))

/-- The record's exit selection of the intersection `i`: the exit, the latest entry with the
    declared intention, the left turn recognized since. The obligation re-binds `i` by it. -/
def exitSelection (i : String) : Formula :=
  .and (exitI i) (turnSinceEntry i)

/-- The applicability's selection: the exit selection at an intersection whose highways are both
    two-directional. -/
def selection (i : String) : Formula :=
  .and (exitSelection i) (twoDirectional i)

def distC : Term := .measure "st_region_geometry_distance" [vEgo, .var "c"]
def offsetC : Term := .quantity "prim_region_lateral_offset" [vEgo, .var "c"] []

/-- s8: leaving `i` to the right of the centre line of the highway being entered. -/
def rightOfCentreLine (i : String) : Formula :=
  .forallRegion (.lit "highway") "he"
    (.implies
      (.and (onWay i "he") (.existsRegion (.lit "roadway") "r" (.and (occ "r") (onWay "r" "he"))))
      (.forallRegion (.lit "centre_line") "c"
        (.implies (.and (onWay "c" "he") (.cmp distC .le pCentreLineReach))
          (.and (.cmp distC .gt zeroMetres) (.cmp offsetC .gt zeroMetres)))))

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsEgo : Formula := .atom "ru_aggregate" [vEgo, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: s2 (trigger): intends to turn; s3 (trigger): at an intersection; s5 (condition): Both intersecting highways are two-directional:; s6 (trigger): After entering the intersection,; s7 (condition): the left turn -/
def applicability : Formula := .existsRegion (.lit "intersection") "i" (selection "i")

/-- Obligation: s8 (obligation): must be made so as to leave the intersection to the right of the centerline of the highway being entered. -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "i" (.implies (exitSelection "i") (rightOfCentreLine "i"))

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
