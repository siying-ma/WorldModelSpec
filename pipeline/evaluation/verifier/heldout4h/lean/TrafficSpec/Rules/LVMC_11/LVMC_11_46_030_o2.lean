/-
  LVMC_11_46_030_o2 — LVMC-11-46-030

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    v1 (subject): It shall be unlawful for any person driving or operating, propelling or causing to be propelled, any vehicle
    v2 (sibling): to fail to stop
    v3 (sibling): not less than fifty feet from the nearest side of
    v4 (condition): a school pedestrian lane
    v5 (condition): where any signal device, flagman or other person is stationed
    v6 (condition): giving warning that children are about to cross or are crossing
    v7 (condition): the street
    v8 (boilerplate): and
    v9 (obligation): it is further declared unlawful to proceed
    v10 (condition): until such signal has stopped, raised, or been removed
    v11 (condition): or the flagman or person stationed at such pedestrian lane has given a signal to go
    v12 (condition): or has left the locality

  Elements (span → atoms, derived):
    v1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    v4: atoms ['st.crosswalk', 'st.on_way', 'st.highway', 'prim.region_offset_along', 'rel.occupies', 'st.travel_region', 'st.lane'], derived []
    v5: atoms ['dev.crossing_warning_signal', 'dev.human_direction', 'dev.governs'], derived []
    v6: atoms ['dev.crossing_warning_signal', 'dev.human_direction'], derived []
    v9: atoms [], derived ['drv.motion.at_rest']
    v10: atoms ['dev.crossing_warning_signal'], derived []
    v11: atoms ['dev.human_direction'], derived []
    v12: atoms ['dev.human_direction', 'dev.governs'], derived []

  How each span is written:
    v1: `ru_aggregate s "DEF-NRS-484A-320::vehicle"` is the class of s.
    v4: a crosswalk k (quantifier kind `crosswalk`) lying on a highway h (kind `highway`,
        `st_on_way k h`) that the carrier c also lies on (`st_on_way c h`); c is a travel region
        (kind `travel_region`) s occupies (`rel_occupies s c`), lanes first: c is a lane
        (`st_lane c`), or s occupies no lane at all; k lies ahead of s along c's designated
        direction (`prim_region_offset_along s k c > 0`) and is the nearest such crosswalk on h
        (no crosswalk k2 on h lies ahead at a smaller offset).
    v5/v6: the warning is given for c where a crossing warning signal device governing c
        (`dev_governs d c`) is active (`dev_crossing_warning_signal_active d`), or a person
        directing traffic governing c whose role is police_officer, flagger or
        school_crossing_guard shows indication stop.
    v10/v11/v12: the duty lasts only while the warning is given: once the device is inactive or
        absent, the person shows another indication (proceed), or the person no longer governs
        the carrier s occupies, the warning formula is false and the `since` below ends.
    v9: "proceed" after the halt: the rule applies at an observation where s was at rest at it or
        at an earlier observation while the warning was given for k, and the warning has been
        given for k at every observation since (`Formula.since`); the obligation is
        `drv_motion_at_rest s p.halt_speed_tolerance`.
    v7: the assumption `asm.within_city_limits`.
  The crosswalk k is bound outside the `since`, so the warning is the one given for the same
  crosswalk throughout; carrier, way and device are read afresh at each observation (the record's
  narrowing: where a device and a person both warn, the duty lasts while either still warns).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_46_030_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

def vK : Arg := .var "k"
def vK2 : Arg := .var "k2"
def vC : Arg := .var "c"
def vH : Arg := .var "h"
def vL : Arg := .var "l"
def vD : Arg := .var "d"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- v9: s at rest (drv.motion.at_rest). -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- The signed offset of region `r` from s along carrier c's designated direction. -/
def offsetAlong (r : Arg) : Term := .quantity "prim_region_offset_along" [vS, r, vC] []

/-- v5/v6 (and v10–v12 by their negation): a warning is given for carrier c — an active crossing
    warning signal device, or a flagger, school crossing guard or police officer showing stop,
    governing c. -/
def warningFor : Formula :=
  .or
    (.existsDevice (.lit "crossing_warning_signal") "d"
      (.and (.atom "dev_governs" [vD, vC] [])
            (.atom "dev_crossing_warning_signal_active" [vD] [])))
    (.existsDevice (.lit "human_direction") "d"
      (.and (.atom "dev_governs" [vD, vC] [])
        (.and
          (.or (.atom "dev_human_direction_role" [vD, .lit "flagger"] [])
            (.or (.atom "dev_human_direction_role" [vD, .lit "school_crossing_guard"] [])
                 (.atom "dev_human_direction_role" [vD, .lit "police_officer"] [])))
          (.atom "dev_human_direction_indication" [vD, .lit "stop"] []))))

/-- v4: c is the carrier s travels in, lanes first: a lane s occupies, or a travel region s
    occupies where s occupies no lane. -/
def carrier : Formula :=
  .and (.atom "rel_occupies" [vS, vC] [])
    (.or (.atom "st_lane" [vC] [])
         (.forallRegion (.lit "lane") "l" (.not (.atom "rel_occupies" [vS, vL] []))))

/-- v4: k is the nearest crosswalk ahead of s along c's direction among those on way h. -/
def nearestAhead : Formula :=
  .and (.cmp (offsetAlong vK) .gt zeroMetres)
    (.forallRegion (.lit "crosswalk") "k2"
      (.implies
        (.and (.atom "st_on_way" [vK2, vH] []) (.cmp (offsetAlong vK2) .gt zeroMetres))
        (.cmp (offsetAlong vK) .le (offsetAlong vK2))))

/-- v4–v6, v10–v12: at this observation the warning is given for crosswalk k: k lies on a highway
    h that the carrier c s occupies lies on, k is the nearest crosswalk ahead of s along c, and a
    warning device or person governing c gives the warning. -/
def warningGivenForK : Formula :=
  .existsRegion (.lit "highway") "h"
    (.and (.atom "st_on_way" [vK, vH] [])
      (.existsRegion (.lit "travel_region") "c"
        (.and carrier
          (.and (.atom "st_on_way" [vC, vH] [])
            (.and nearestAhead warningFor)))))

/-- Applicability: v4 (condition): a school pedestrian lane; v5 (condition): where any signal device, flagman or other person is stationed; v6 (condition): giving warning that children are about to cross or are crossing; v7 (condition): the street; v10 (condition): until such signal has stopped, raised, or been removed; v11 (condition): or the flagman or person stationed at such pedestrian lane has given a signal to go; v12 (condition): or has left the locality -/
def applicability : Formula :=
  .and (.asm "asm.within_city_limits")
    (.existsRegion (.lit "crosswalk") "k"
      (.since warningGivenForK (.and warningGivenForK atRest)))

/-- Obligation: v9 (obligation): it is further declared unlawful to proceed -/
def obligation : Formula := atRest

def rule : Rule :=
  { id := "LVMC_11_46_030_o2"
    laws := ["LVMC-11-46-030"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases :=
      [ { name := "warning_still_given"
          kind := .requires .halt
          shown := atRest
          when := .tt } ]
    purposes := [.deviceInstruction]
    assumptions := ["asm.within_city_limits"]
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_46_030_o2
