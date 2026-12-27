/-
  NRS_484B_297_6_o1 — NRS-484B-297-6

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    p1 (boilerplate): 6.
    p2 (subject): A pedestrian
    p3 (trigger): walking or otherwise traveling on a sidewalk
    p4 (trigger): who encounters an obstruction to his or her mobility on the sidewalk, including, without limitation, a short section of the sidewalk that is missing or impassable
    p5 (trigger): may proceed
    p6 (condition): with due care
    p7 (trigger): on the immediately adjacent highway
    p8 (trigger): to move around such an obstruction
    p9 (subject): Such a pedestrian:
    p10 (obligation): (a) Must walk or otherwise travel as far to the side of the highway near the sidewalk
    p11 (standard): as possible
    p12 (condition): (b) May walk or otherwise travel on the highway in the direction he or she was walking or traveling on the sidewalk, regardless of the direction of traffic
    p13 (exception): (c) May walk or otherwise travel in a lane provided for bicycles, electric bicycles or electric scooters if the area between the lane and the sidewalk is impassable
    p14 (boilerplate): and
    p15 (sibling): (d) Must return to the sidewalk as soon as practicable

  Elements (span → atoms, derived):
    p2: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    p3: atoms ['rel.occupies', 'st.sidewalk'], derived []
    p4: atoms ['st.impassable_section', 'st.region_geometry'], derived []
    p5: atoms ['rel.occupies', 'st.travel_region'], derived []
    p7: atoms ['st.highway', 'st.on_way'], derived []
    p8: atoms [], derived ['drv.position.leaves_region']
    p9: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    p10: atoms ['st.region_geometry', 'st.sidewalk', 'st.impassable_section', 'st.on_way'], derived []
    p13: atoms ['rel.occupies', 'st.bicycle_lane_or_path', 'st.impassable_section', 'st.sidewalk', 'st.on_way', 'prim.region_lateral_offset'], derived []

  How each is written:
    p2/p9: `ru_aggregate s "DEF-NRS-484A-165::pedestrian"` as the class of s.
    p3/p8: `offSidewalks`: s overlaps no sidewalk (rel_occupies over sidewalk regions), at the
      judged observation and, inside `since`, at every observation after the leaving one.
    p3/p4/p7/p8: `leftAtObstruction h`: some sidewalk w on h with drv_position_leaves_region s w,
      and some impassable section x on h with st_region_geometry_distance s x ≤ p.obstruction_reach.
    p5/p7: some travel region r on h that s occupies. `selected h` joins it with the `since`.
    Applicability: s off every sidewalk, and some highway h selected.
    p10/p11: `keepsToSide h`: distance from s to some sidewalk on h, or to some impassable section
      on h, ≤ p.detour_side_offset.
    p13 (meets_duty): `bicycleLaneException h`: s occupies a bicycle lane or path on h, and some
      impassable section xb on h and sidewalk wb on h have lateral offsets a, b of one sign
      (written |a + b| > |b − a|, which is a·b > 0 without a product of lengths, which the unit
      check refuses) with |a| ≤ |b|.
    Obligation: for every highway h, selected h → keepsToSide h ∨ bicycleLaneException h (the
      selection re-bound whole, rule 3c).
    Case travel_in_bicycle_lane (permits): when = some highway h selected with the exception
      holding; shown = s occupies a bicycle lane or path.
  No choice beyond the record's; no narrowing declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_297_6_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pDetourSideOffset : Term := .param "p.detour_side_offset"
def pObstructionReach : Term := .param "p.obstruction_reach"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-165::pedestrian -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-165::pedestrian"] []

/-- `r` lies on the way `h` (st.on_way). -/
def onWay (r h : String) : Formula := .atom "st_on_way" [.var r, .var h] []

/-- The ground distance from `s`'s body outline to region `r` (st.region_geometry). -/
def distTo (r : String) : Term := .measure "st_region_geometry_distance" [vS, .var r]

/-- p3/p8: `s` overlaps no sidewalk here (rel.occupies, st.sidewalk). -/
def offSidewalks (w : String) : Formula :=
  .not (.existsRegion (.lit "sidewalk") w (.atom "rel_occupies" [vS, .var w] []))

/-- p3, p4, p7, p8: here `s` left a sidewalk lying on `h` (drv.position.leaves_region) while its
    body was within p.obstruction_reach of an impassable section lying on `h`. -/
def leftAtObstruction (h : String) : Formula :=
  .existsRegion (.lit "sidewalk") "w"
    (.and (onWay "w" h)
      (.and (.derived "drv_position_leaves_region" [vS, .var "w"] [])
        (.existsRegion (.lit "impassable_section") "x"
          (.and (onWay "x" h) (.cmp (distTo "x") .le pObstructionReach)))))

/-- The whole selection of the highway `h`: p5/p7 `s` overlaps a travel region lying on `h`, and
    p8 since the latest observation at which it left a sidewalk on `h` at an impassable section on
    `h`, it has overlapped no sidewalk. -/
def selected (h : String) : Formula :=
  .and
    (.existsRegion (.lit "travel_region") "r"
      (.and (.atom "rel_occupies" [vS, .var "r"] []) (onWay "r" h)))
    (.since (offSidewalks "w0") (leftAtObstruction h))

/-- Applicability: p3 (trigger): walking or otherwise traveling on a sidewalk; p4 (trigger): who encounters an obstruction to his or her mobility on the sidewalk, including, without limitation, a short section of the sidewalk that is missing or impassable; p5 (trigger): may proceed; p6 (condition): with due care; p7 (trigger): on the immediately adjacent highway; p8 (trigger): to move around such an obstruction; p12 (condition): (b) May walk or otherwise travel on the highway in the direction he or she was walking or traveling on the sidewalk, regardless of the direction of traffic -/
def applicability : Formula :=
  .and (offSidewalks "w1") (.existsRegion (.lit "highway") "h" (selected "h"))

/-- p10/p11: the body of `s` within p.detour_side_offset of some sidewalk or impassable section
    lying on `h`. -/
def keepsToSide (h : String) : Formula :=
  .or
    (.existsRegion (.lit "sidewalk") "ws"
      (.and (onWay "ws" h) (.cmp (distTo "ws") .le pDetourSideOffset)))
    (.existsRegion (.lit "impassable_section") "xs"
      (.and (onWay "xs" h) (.cmp (distTo "xs") .le pDetourSideOffset)))

/-- The signed lateral offset of region `r` from `s` (prim.region_lateral_offset). -/
def latOff (r : String) : Term := .quantity "prim_region_lateral_offset" [vS, .var r] []

/-- p13: `s` overlaps a bicycle lane or path lying on `h`, and an impassable section lying on `h`
    lies across its heading between it and a sidewalk lying on `h` (offsets of one sign, the
    section's of no greater magnitude). -/
def bicycleLaneException (h : String) : Formula :=
  .and
    (.existsRegion (.lit "bicycle_lane_or_path") "b"
      (.and (.atom "rel_occupies" [vS, .var "b"] []) (onWay "b" h)))
    (.existsRegion (.lit "impassable_section") "xb"
      (.and (onWay "xb" h)
        (.existsRegion (.lit "sidewalk") "wb"
          (.and (onWay "wb" h)
            -- one sign: |a + b| > |b − a| holds exactly when a·b > 0
            (.and (.cmp (.abs (.add (latOff "xb") (latOff "wb"))) .gt
                        (.abs (.sub (latOff "wb") (latOff "xb"))))
                  (.cmp (.abs (latOff "xb")) .le (.abs (latOff "wb"))))))))

/-- Obligation: p10 (obligation): (a) Must walk or otherwise travel as far to the side of the highway near the sidewalk; p11 (standard): as possible; p13 (exception, meets_duty: beside the duty): (c) May walk or otherwise travel in a lane provided for bicycles, electric bicycles or electric scooters if the area between the lane and the sidewalk is impassable -/
def obligation : Formula :=
  .forallRegion (.lit "highway") "h"
    (.implies (selected "h") (.or (keepsToSide "h") (bicycleLaneException "h")))

/-- Case travel_in_bicycle_lane (p13, permits): the exception's situation for a selected highway. -/
def caseWhen : Formula :=
  .existsRegion (.lit "highway") "h" (.and (selected "h") (bicycleLaneException "h"))

/-- The permitted act: `s` walks in a bicycle lane or path. -/
def caseShown : Formula :=
  .existsRegion (.lit "bicycle_lane_or_path") "bs" (.atom "rel_occupies" [vS, .var "bs"] [])

def rule : Rule :=
  { id := "NRS_484B_297_6_o1"
    laws := ["NRS-484B-297-6"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases := [ { name := "travel_in_bicycle_lane", kind := .permits, shown := caseShown, when := caseWhen } ]
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "as possible"
          concepts := ["st.region_geometry"]
          params := ["p.detour_side_offset"]
          convention := "pedestrian edge position: a pedestrian walking around a sidewalk obstruction keeps as far to the sidewalk side as possible where its body lies within a gutter pan width plus a shy distance of the sidewalk edge"
          surrogate := false } ]
    residues := ["'with due care' qualifies only the permission to proceed on the highway; the duty of (a) binds a pedestrian that has proceeded on the highway around the obstruction whether or not it did so with due care, so the duty is the same either way.", "(b) permits the pedestrian to travel in either direction regardless of the direction of traffic; the duty of (a) to keep to the sidewalk side is the same whichever direction the pedestrian travels."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_297_6_o1
