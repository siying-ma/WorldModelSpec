/-
  LVMC_11_46_030_o1 — LVMC-11-46-030

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    d1 (subject): It shall be unlawful for any person driving or operating, propelling or causing to be propelled
    d2 (subject): any vehicle
    d3 (obligation): to fail to stop
    d4 (condition): not less than fifty feet from the nearest side of
    d5 (condition): a school pedestrian lane
    d6 (condition): where any signal device, flagman or other person is stationed
    d7 (condition): giving warning that children are about to cross or are crossing the street
    d8 (sibling): and it is further declared unlawful to proceed
    d9 (sibling): until such signal has stopped, raised, or been removed, or the flagman or person stationed at such pedestrian lane has given a signal to go, or has left the locality

  Elements (span → atoms, derived):
    d1: atoms ['ru.subject'], derived []
    d2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    d3: atoms [], derived ['drv.motion.at_rest']
    d4: atoms ['prim.region_gap_along', 'prim.region_offset_along'], derived []
    d5: atoms ['st.crosswalk', 'st.highway', 'st.on_way', 'st.travel_region', 'rel.occupies', 'dev.zone_sign', 'dev.governs'], derived []
    d6: atoms ['dev.crossing_warning_signal', 'dev.human_direction', 'dev.governs'], derived []
    d7: atoms ['dev.crossing_warning_signal', 'dev.human_direction'], derived []

  Literals the text states (each written through its Units constructor):
    d4: 50 ft — fifty feet

  No magnitude below is this file's own: parameters name the reading, literals are the text's.

  How each span is written:
    d1, d2: the class of s — `ru_subject s` and `ru_aggregate s DEF-NRS-484A-320::vehicle`.
    d5: s occupies a travel region k (`rel_occupies`); a crosswalk c and k lie on one highway h
        (`st_on_way` twice, h quantified over kind `highway`); a zone sign governing k
        (`dev_governs`) of kind school_crossing that is not an end sign.
    d6, d7: the warning W(k) — a crossing warning signal governing k that is active, or a person
        directing traffic governing k whose indication is stop.
    d4: inZone(s, c, k) = prim_region_offset_along(s, c, k) ≥ 0 ∧ prim_region_gap_along(s, c, k)
        < 50 ft; the applicability requires the offset ≥ 0 (c not behind s along k).
    d3: the obligation, for every (k, c) selected as in the applicability (the whole selection
        written again, W(k) included): not (rises inZone ∧ ¬halted), halted = W(k) `since`
        (W(k) ∧ drv_motion_at_rest(s, p.halt_speed_tolerance) ∧ offset > 0 ∧ ¬inZone).
    Purpose: device_instruction, as the record declares. No reading of my own was chosen: no
    narrowing is added.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_46_030_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- d4: the text's fifty feet, through its Units constructor. -/
def fiftyFeet : Term := .lit (Units.feet 50) .metre

def vK : Arg := .var "k"
def vC : Arg := .var "c"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle (d2), and the judged road user (d1). -/
def clsS : Formula :=
  .and (.atom "ru_subject" [vS] [])
       (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- d4: signed distance from s's reference point to crosswalk c along carrier k. -/
def offsetAlong : Term := .quantity "prim_region_offset_along" [vS, vC, vK] []

/-- d4: gap between s's body and the crosswalk's near side along carrier k. -/
def gapAlong : Term := .quantity "prim_region_gap_along" [vS, vC, vK] []

/-- d4: inZone(s, c, k): not past the crossing and nearer than fifty feet to its near side. -/
def inZone : Formula :=
  .and (.cmp offsetAlong .ge zeroMetres) (.cmp gapAlong .lt fiftyFeet)

/-- d5: a school_crossing zone sign, not one that ends a zone, governs carrier k. -/
def schoolCrossing : Formula :=
  .existsDevice (.lit "zone_sign") "z"
    (.and (.atom "dev_governs" [.var "z", vK] [])
      (.and (.atom "dev_zone_sign_kind" [.var "z", .lit "school_crossing"] [])
            (.not (.atom "dev_zone_sign_end" [.var "z"] []))))

/-- d6/d7: the warning W(k): an active crossing warning signal governing k, or a person directing
    traffic governing k whose indication is stop. -/
def warning : Formula :=
  .or
    (.existsDevice (.lit "crossing_warning_signal") "w"
      (.and (.atom "dev_governs" [.var "w", vK] [])
            (.atom "dev_crossing_warning_signal_active" [.var "w"] [])))
    (.existsDevice (.lit "human_direction") "p"
      (.and (.atom "dev_governs" [.var "p", vK] [])
            (.atom "dev_human_direction_indication" [.var "p", .lit "stop"] [])))

/-- d5: crosswalk c and carrier k lie on one highway h. -/
def sameWay : Formula :=
  .existsRegion (.lit "highway") "h"
    (.and (.atom "st_on_way" [vC, .var "h"] [])
          (.atom "st_on_way" [vK, .var "h"] []))

/-- d4/d5: crosswalk c on k's highway, not behind s along k. -/
def crossingAhead : Formula :=
  .and sameWay (.cmp offsetAlong .ge zeroMetres)

/-- The selection of (k, c) under a warning: s occupies travel region k, a school-crossing sign
    governs k, crosswalk c lies ahead on k's highway, and W(k) holds. -/
def selected : Formula :=
  .and (.atom "rel_occupies" [vS, vK] [])
    (.and schoolCrossing (.and crossingAhead warning))

/-- Applicability: d4 (condition): not less than fifty feet from the nearest side of; d5 (condition): a school pedestrian lane; d6 (condition): where any signal device, flagman or other person is stationed; d7 (condition): giving warning that children are about to cross or are crossing the street -/
def applicability : Formula :=
  .existsRegion (.lit "travel_region") "k"
    (.existsRegion (.lit "crosswalk") "c" selected)

/-- d3: the halt owed outside the zone during the current warning: since W(k) has held
    continuously, an observation with W(k), s at rest, s short of the crossing and not in the zone. -/
def haltedOutside : Formula :=
  .since warning
    (.and warning
      (.and (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
        (.and (.cmp offsetAlong .gt zeroMetres) (.not inZone))))

/-- Obligation: d3 (obligation): to fail to stop -/
def obligation : Formula :=
  .forallRegion (.lit "travel_region") "k"
    (.forallRegion (.lit "crosswalk") "c"
      (.implies selected
        (.not (.and (.rises inZone) (.not haltedOutside)))))

def rule : Rule :=
  { id := "LVMC_11_46_030_o1"
    laws := ["LVMC-11-46-030"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.deviceInstruction]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_46_030_o1
