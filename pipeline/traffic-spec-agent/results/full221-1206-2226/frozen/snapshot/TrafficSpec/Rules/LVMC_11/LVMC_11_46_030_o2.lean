/-
  LVMC_11_46_030_o2 — LVMC-11-46-030

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    d1 (subject): It shall be unlawful for any person driving or operating, propelling or causing to be propelled
    d2 (subject): any vehicle
    d3 (sibling): to fail to stop
    d4 (condition): not less than fifty feet from the nearest side of
    d5 (condition): a school pedestrian lane
    d6 (condition): where any signal device, flagman or other person is stationed
    d7 (condition): giving warning that children are about to cross or are crossing the street
    d8 (obligation): and it is further declared unlawful to proceed
    d9 (exception): until such signal has stopped, raised, or been removed, or the flagman or person stationed at such pedestrian lane has given a signal to go, or has left the locality

  Elements (span → atoms, derived):
    d1: atoms ['ru.subject'], derived []
    d2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    d4: atoms ['prim.region_gap_along', 'prim.region_offset_along'], derived []
    d5: atoms ['st.crosswalk', 'st.highway', 'st.on_way', 'st.travel_region', 'rel.occupies', 'dev.zone_sign', 'dev.governs'], derived []
    d6: atoms ['dev.crossing_warning_signal', 'dev.human_direction', 'dev.governs'], derived []
    d7: atoms ['dev.crossing_warning_signal', 'dev.human_direction'], derived []
    d8: atoms [], derived ['drv.motion.at_rest']
    d9: atoms ['dev.crossing_warning_signal', 'dev.human_direction', 'dev.governs'], derived []

  Literals the text states (each written through its Units constructor):
    d4: 50 ft — fifty feet

  No magnitude below is this file's own: parameters name the reading, literals are the text's.

  How each span is written:
    d1: ru_subject(s), conjoined into the applicability.
    d2: the class of s, ru_aggregate(s, DEF-NRS-484A-320::vehicle).
    d5: some travel region k that s occupies (rel_occupies); a zone_sign z governing k
        (dev_governs) with kind school_crossing and not an end sign; some crosswalk c and some
        highway h with st_on_way(k, h) and st_on_way(c, h).
    d4: prim_region_offset_along(s, c, k) ≥ 0 (s not past c) and prim_region_gap_along(s, c, k)
        < fifty feet (Units.feet 50).
    d6/d7: some crossing_warning_signal governing k with its active attribute true, or some
        human_direction governing k with indication stop.
    d9 (lifts_duty): negated in the applicability: no human_direction governing k shows
        indication proceed; 'stopped, raised, removed' and 'left the locality' are the warning of
        d6/d7 failing.
    d8: obligation drv_motion_at_rest(s) with p.halt_speed_tolerance. It reads no region, so the
        selection of k and c is not restated there; it binds for every selected carrier and
        crosswalk alike.
    Case within_warned_crossing_zone: requires halt; shown is the obligation, when the whole
        applicability (the record's situation states the same selection).
    Purpose: device_instruction.
  No reading of my own beyond the record: narrowings is empty.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_46_030_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- d4: fifty feet, the text's literal, through its Units constructor. -/
def fiftyFeet : Term := .lit (Units.feet 50) .metre

def vK : Arg := .var "k"
def vC : Arg := .var "c"
def vH : Arg := .var "h"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- d5: crosswalk `c` lies on a highway `h` on which carrier `k` lies. -/
def sameHighway : Formula :=
  .existsRegion (.lit "highway") "h"
    (.and (.atom "st_on_way" [vK, vH] []) (.atom "st_on_way" [vC, vH] []))

/-- d5 ('school'): a school_crossing zone sign, not ending a zone, governs `k`. -/
def schoolCrossingSign : Formula :=
  .existsDevice (.lit "zone_sign") "z"
    (.and (.atom "dev_governs" [.var "z", vK] [])
      (.and (.atom "dev_zone_sign_kind" [.var "z", .lit "school_crossing"] [])
        (.not (.atom "dev_zone_sign_end" [.var "z"] []))))

/-- d4: not past the crossing (offset along `k` at least zero) and the body less than fifty feet
    from its near side along `k`. -/
def inZone : Formula :=
  .and (.cmp (.quantity "prim_region_offset_along" [vS, vC, vK] []) .ge zeroMetres)
    (.cmp (.quantity "prim_region_gap_along" [vS, vC, vK] []) .lt fiftyFeet)

/-- d6/d7: an active crossing warning signal, or a person directing stop, governs `k`. -/
def warning : Formula :=
  .or
    (.existsDevice (.lit "crossing_warning_signal") "w"
      (.and (.atom "dev_governs" [.var "w", vK] [])
        (.atom "dev_crossing_warning_signal_active" [.var "w"] [])))
    (.existsDevice (.lit "human_direction") "p"
      (.and (.atom "dev_governs" [.var "p", vK] [])
        (.atom "dev_human_direction_indication" [.var "p", .lit "stop"] [])))

/-- d9 (lifts_duty, negated): no person governing `k` has given the signal to go. -/
def noGo : Formula :=
  .not (.existsDevice (.lit "human_direction") "q"
    (.and (.atom "dev_governs" [.var "q", vK] [])
      (.atom "dev_human_direction_indication" [.var "q", .lit "proceed"] [])))

/-- Applicability: d4 (condition): not less than fifty feet from the nearest side of; d5 (condition): a school pedestrian lane; d6 (condition): where any signal device, flagman or other person is stationed; d7 (condition): giving warning that children are about to cross or are crossing the street; d9 (exception, lifts_duty: negated): until such signal has stopped, raised, or been removed, or the flagman or person stationed at such pedestrian lane has given a signal to go, or has left the locality -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.existsRegion (.lit "travel_region") "k"
      (.and (.atom "rel_occupies" [vS, vK] [])
        (.and schoolCrossingSign
          (.and warning
            (.and noGo
              (.existsRegion (.lit "crosswalk") "c"
                (.and sameHighway inZone)))))))

/-- Obligation: d8 (obligation): and it is further declared unlawful to proceed -/
def obligation : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

def rule : Rule :=
  { id := "LVMC_11_46_030_o2"
    laws := ["LVMC-11-46-030"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases :=
      [ { name := "within_warned_crossing_zone"
          kind := .requires .halt
          shown := obligation
          when := applicability } ]
    purposes := [.deviceInstruction]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_46_030_o2
