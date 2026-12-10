/-
  NRS_484B_440_1_o2 — NRS-484B-440-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    a1 (boilerplate): 1.
    a2 (condition): Upon any highway
    a3 (condition): outside of a business or residence district
    a4 (subject): no person
    a5 (sibling): shall stop, park or leave standing
    a6 (subject): any vehicle
    a7 (sibling): whether attended or unattended
    a8 (condition): upon the paved or main-traveled part of the highway
    a9 (sibling): when it is practicable to stop, park or so leave such vehicle off such part of the highway
    a10 (boilerplate): but in every event
    a11 (obligation): an unobstructed width of the highway opposite a standing vehicle shall be left
    a12 (standard): for the free passage of other vehicles
    a13 (sibling): and a clear view of such stopped vehicles shall be available from a distance of 200 feet in each direction
    a14 (sibling): upon such highway
    a15 (boilerplate): 2.
    a16 (exception): This section shall not apply to the driver of any vehicle which is disabled while on the paved or main-traveled portion of a highway
    a17 (exception): in such manner and to such extent that it is impossible to avoid stopping and temporarily leaving such disabled vehicle in such position

  Elements (span → atoms, derived):
    a2: atoms ['rel.occupies', 'st.highway'], derived []
    a4: atoms ['ru.subject'], derived []
    a6: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    a8: atoms ['rel.occupies', 'st.roadway', 'st.on_way'], derived []
    a11: atoms ['prim.region_lateral_offset', 'st.road_edge', 'st.on_way', 'kin.extent', 'rel.longitudinal_overlap', 'rel.bearing', 'rel.surface_gap'], derived ['drv.motion.standing']
    a16: atoms ['ru.disabled', 'rel.occupies', 'st.roadway', 'st.on_way', 'st.highway'], derived []
    a17: atoms ['ru.disabled'], derived []

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_440_1_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFreePassageWidth : Term := .param "p.free_passage_width"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How the spans are written.
    a6  (subject): `ru_aggregate s "DEF-NRS-484A-320::vehicle"` is the class of `s`.
    a4  (subject, observable reading of the plan): `ru_subject s` in the applicability.
    a11 'a standing vehicle': `drv_motion_standing s [p.halt_speed_tolerance]` in the applicability.
    a2  'upon any highway': a region `h` of kind `highway` that `s` occupies (`rel_occupies`).
    a8  'upon the paved or main-traveled part': a region `r` of kind `roadway` lying on `h`
        (`st_on_way r h`) that `s` occupies.
    a3  'outside of a business or residence district': the assumption read false
        (`.not (.asm …)`).
    a16/a17 (lifts_duty): negated in the applicability: `ru_disabled s` and `s` occupying a
        roadway lying on a highway (its own quantifiers `h2`, `r2`); an exception of the road user,
        so it stays in the applicability alone.
    a11/a12 (obligation, standard): the obligation repeats the applicability's whole selection of
        `h` and `r` (rule 3c) and requires the clear width on the left or on the right.
        Left: every road edge `e` lying on `h` whose lateral offset from `s`
        (`prim_region_lateral_offset`) is positive has offset − width/2 ≥ p.free_passage_width,
        written without a bare literal as 2·offset − width ≥ 2·p.free_passage_width (the same
        comparison doubled); and every other road user `o` abreast of `s`
        (`rel_longitudinal_overlap s o > 0`) on its left (`rel_bearing s o "left"`, the lateral
        component positive) has a lateral surface gap (`rel_surface_gap s o "lateral"`) of at least
        p.free_passage_width. Right: likewise with a negative offset (its magnitude compared,
        `abs`) and `rel_bearing s o "right"`.
  No choice beyond these was left open: no narrowing is declared.
-/

def vH : Arg := .var "h"
def vR : Arg := .var "r"
def vE : Arg := .var "e"
def vO : Arg := .var "o"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- a16/a17: `s` recorded disabled while its footprint overlaps a roadway lying on a highway. -/
def disabledOnRoadway : Formula :=
  .and (.atom "ru_disabled" [vS] [])
    (.existsRegion (.lit "highway") "h2"
      (.existsRegion (.lit "roadway") "r2"
        (.and (.atom "st_on_way" [.var "r2", .var "h2"] [])
              (.atom "rel_occupies" [vS, .var "r2"] []))))

/-- Applicability: a2 (condition): Upon any highway; a3 (condition): outside of a business or residence district; a8 (condition): upon the paved or main-traveled part of the highway; a16 (exception, lifts_duty: negated): This section shall not apply to the driver of any vehicle which is disabled while on the paved or main-traveled portion of a highway; a17 (exception, lifts_duty: negated): in such manner and to such extent that it is impossible to avoid stopping and temporarily leaving such disabled vehicle in such position -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.and (.derived "drv_motion_standing" [vS] [pHaltSpeedTolerance])
      (.and (.not (.asm "asm.in_business_or_residence_district"))
        (.and
          (.existsRegion (.lit "highway") "h"
            (.and (.atom "rel_occupies" [vS, vH] [])
              (.existsRegion (.lit "roadway") "r"
                (.and (.atom "st_on_way" [vR, vH] [])
                      (.atom "rel_occupies" [vS, vR] [])))))
          (.not disabledOnRoadway))))

/-- The lateral offset of road edge `e` from `s` (m, left positive). -/
def edgeOffset : Term := .quantity "prim_region_lateral_offset" [vS, vE] []

/-- The full width of `s`. -/
def widthS : Term := .measure "kin_extent" [vS, .lit "width"]

/-- Twice the clear width between `s`'s body side and an edge at offset magnitude `d`, compared
    with twice the free passage width: d − width/2 ≥ W, doubled. -/
def edgeClear (d : Term) : Formula :=
  .cmp (.sub (.add d d) widthS) .ge (.add pFreePassageWidth pFreePassageWidth)

/-- Every road edge lying on `h` on the given side of `s` leaves the free passage width. -/
def edgesClear (left : Bool) : Formula :=
  .forallRegion (.lit "road_edge") "e"
    (.implies
      (.and (.atom "st_on_way" [vE, vH] [])
            (.cmp edgeOffset (if left then .gt else .lt) zeroMetres))
      (edgeClear (if left then edgeOffset else .abs edgeOffset)))

/-- Every other road user abreast of `s` on the given side leaves the free passage width. -/
def usersClear (left : Bool) : Formula :=
  .forallUser "o"
    (.implies
      (.and (.not (.same vO vS))
        (.and (.cmp (.measure "rel_longitudinal_overlap" [vS, vO]) .gt zeroMetres)
              (.atom "rel_bearing" [vS, vO, .lit (if left then "left" else "right")] [])))
      (.cmp (.measure "rel_surface_gap" [vS, vO, .lit "lateral"]) .ge pFreePassageWidth))

def sideClear (left : Bool) : Formula := .and (edgesClear left) (usersClear left)

/-- Obligation: a11 (obligation): an unobstructed width of the highway opposite a standing vehicle shall be left; a12 (standard): for the free passage of other vehicles -/
def obligation : Formula :=
  .existsRegion (.lit "highway") "h"
    (.and (.atom "rel_occupies" [vS, vH] [])
      (.existsRegion (.lit "roadway") "r"
        (.and (.atom "st_on_way" [vR, vH] [])
          (.and (.atom "rel_occupies" [vS, vR] [])
                (.or (sideClear true) (sideClear false))))))

def rule : Rule :=
  { id := "NRS_484B_440_1_o2"
    laws := ["NRS-484B-440-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := ["asm.in_business_or_residence_district"]
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "for the free passage of other vehicles"
          concepts := ["kin.extent", "prim.region_lateral_offset", "rel.bearing", "rel.longitudinal_overlap", "rel.surface_gap", "st.road_edge"]
          params := ["p.free_passage_width"]
          convention := "The width left is enough for free passage where the clear width on one side of the standing vehicle, measured as the obligation states, is at least p.free_passage_width: the clear width beside a standing vehicle that a passing vehicle needs to pass it freely, a design passenger vehicle's width plus lateral clearances (a narrow lane width). The measured width enters the comparison itself, so the verdict moves with it."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_440_1_o2
