/-
  NRS_484B_297_6_o2 — NRS-484B-297-6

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
    p10 (sibling): (a) Must walk or otherwise travel as far to the side of the highway near the sidewalk as possible
    p12 (condition): (b) May walk or otherwise travel on the highway in the direction he or she was walking or traveling on the sidewalk, regardless of the direction of traffic
    p13 (condition): (c) May walk or otherwise travel in a lane provided for bicycles, electric bicycles or electric scooters if the area between the lane and the sidewalk is impassable
    p14 (boilerplate): and
    p15 (obligation): (d) Must return to the sidewalk
    p16 (standard): as soon as practicable

  Elements (span → atoms, derived):
    p2: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    p3: atoms ['rel.occupies', 'st.sidewalk'], derived []
    p4: atoms ['st.impassable_section', 'st.region_geometry'], derived []
    p5: atoms ['rel.occupies', 'st.travel_region'], derived []
    p7: atoms ['st.highway', 'st.on_way'], derived []
    p8: atoms [], derived ['drv.position.leaves_region']
    p9: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    p15: atoms ['rel.occupies', 'st.sidewalk'], derived []

  How each span is written:
    p2, p9: ru_aggregate s "DEF-NRS-484A-165::pedestrian" (the class).
    p3, p5, p7, p8, p4 (applicability): s overlaps no sidewalk; for some highway h, s overlaps a
      travel region lying on h (st_on_way), and `since` (no sidewalk overlapped) the observation at
      which drv_position_leaves_region s w held for a sidewalk w lying on h while the
      st_region_geometry_distance from s to an impassable section lying on h was ≤ p.obstruction_reach.
    p15, p16 (obligation): for every highway h with that whole selection, not holdsFor .time
      p.sidewalk_return_time of: s overlaps no sidewalk, some sidewalk lying on h within
      p.sidewalk_reach of s's body, no impassable section lying on h within p.obstruction_reach.
    No choice beyond the record's own reading was made; no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_297_6_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pObstructionReach : Term := .param "p.obstruction_reach"
def pSidewalkReach : Term := .param "p.sidewalk_reach"
def pSidewalkReturnTime : Term := .param "p.sidewalk_return_time"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s` (p2, p9): ru.aggregate=DEF-NRS-484A-165::pedestrian -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-165::pedestrian"] []

/-- p3/p15: `s`'s footprint overlaps no sidewalk (rel.occupies over every st.sidewalk);
    `v` is the quantifier variable's name. -/
def offSidewalk (v : String) : Formula :=
  .not (.existsRegion (.lit "sidewalk") v (.atom "rel_occupies" [vS, .var v] []))

/-- p4: the body of `s` within `p.obstruction_reach` of an impassable section lying on way `h`
    (st.impassable_section, st.on_way, st.region_geometry). -/
def nearSection (h i : String) : Formula :=
  .existsRegion (.lit "impassable_section") i
    (.and (.atom "st_on_way" [.var i, .var h] [])
      (.cmp (.measure "st_region_geometry_distance" [vS, .var i]) .le pObstructionReach))

/-- p3, p4, p8: the observation at which `s` left a sidewalk lying on `h`
    (drv.position.leaves_region) while it encountered an impassable section lying on `h`. -/
def leftAtSection (h w i : String) : Formula :=
  .existsRegion (.lit "sidewalk") w
    (.and (.atom "st_on_way" [.var w, .var h] [])
      (.and (.derived "drv_position_leaves_region" [vS, .var w] [])
        (nearSection h i)))

/-- The whole selection of highway `h` (p5, p7, p8): `s` overlaps a travel region lying on `h`,
    and since the latest observation at which it left a sidewalk of `h` at an impassable section of
    `h` it has overlapped no sidewalk. -/
def selection (h r w i v : String) : Formula :=
  .and
    (.existsRegion (.lit "travel_region") r
      (.and (.atom "rel_occupies" [vS, .var r] [])
        (.atom "st_on_way" [.var r, .var h] [])))
    (.since (offSidewalk v) (leftAtSection h w i))

/-- Applicability: p3 (trigger): walking or otherwise traveling on a sidewalk; p4 (trigger): who encounters an obstruction to his or her mobility on the sidewalk, including, without limitation, a short section of the sidewalk that is missing or impassable; p5 (trigger): may proceed; p6 (condition): with due care; p7 (trigger): on the immediately adjacent highway; p8 (trigger): to move around such an obstruction; p12 (condition): (b) May walk or otherwise travel on the highway in the direction he or she was walking or traveling on the sidewalk, regardless of the direction of traffic; p13 (condition): (c) May walk or otherwise travel in a lane provided for bicycles, electric bicycles or electric scooters if the area between the lane and the sidewalk is impassable -/
def applicability : Formula :=
  .and (offSidewalk "w_here")
    (.existsRegion (.lit "highway") "h" (selection "h" "r" "w" "i" "w_off"))

/-- p16: at the observation, `s` is off every sidewalk, a sidewalk lying on `h` is within
    `p.sidewalk_reach` of its body, and no impassable section lying on `h` is within
    `p.obstruction_reach` of it: returning is practicable and it has not returned. -/
def practicableNotReturned (h : String) : Formula :=
  .and (offSidewalk "w_ob")
    (.and
      (.existsRegion (.lit "sidewalk") "w_near"
        (.and (.atom "st_on_way" [.var "w_near", .var h] [])
          (.cmp (.measure "st_region_geometry_distance" [vS, .var "w_near"]) .le pSidewalkReach)))
      (.not (nearSection h "i_ob")))

/-- Obligation: p15 (obligation): (d) Must return to the sidewalk; p16 (standard): as soon as practicable -/
def obligation : Formula :=
  .forallRegion (.lit "highway") "h2"
    (.implies (selection "h2" "r2" "w2" "i2" "w_off2")
      (.not (.holdsFor .time pSidewalkReturnTime "s" (practicableNotReturned "h2"))))

def rule : Rule :=
  { id := "NRS_484B_297_6_o2"
    laws := ["NRS-484B-297-6"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "as soon as practicable"
          concepts := ["st.impassable_section", "st.on_way", "st.region_geometry", "st.sidewalk"]
          params := ["p.sidewalk_return_time", "p.sidewalk_reach", "p.obstruction_reach"]
          convention := "pedestrian walking behaviour: once a detouring pedestrian is no longer alongside the impassable section (beyond p.obstruction_reach of it) and a sidewalk of the same way is at hand (within p.sidewalk_reach), stepping back onto it takes a few steps; remaining off the sidewalk under those conditions for longer than p.sidewalk_return_time is not returning as soon as practicable"
          surrogate := false } ]
    residues := ["'with due care' qualifies only the permission to proceed on the highway; the duty of (d) binds a pedestrian that has proceeded on the highway around the obstruction whether or not it did so with due care.", "(b) permits travel in either direction regardless of the direction of traffic; the duty to return to the sidewalk is the same whichever direction the pedestrian travels.", "(c) permits travel in a bicycle lane where the area between it and the sidewalk is impassable; the duty to return to the sidewalk once that is practicable is the same whether the pedestrian is in a bicycle lane or elsewhere on the highway."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_297_6_o2
