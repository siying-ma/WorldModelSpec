/-
  LVMC_11_40_070 — LVMC-11-40-070

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    d1 (subject): Any person operating a bicycle
    d2 (subject): electric bicycle
    d3 (subject): or electric scooter
    d4 (obligation): shall obey the instructions of official traffic-control signals, signs and other control devices
    d6 (condition): applicable to vehicles
    d5 (exception): unless otherwise directed by a Police Officer

  Elements (span → atoms, derived):
    d1: atoms ['ru.aggregate=DEF-NRS-484A-025::bicycle'], derived []
    d2: atoms ['ru.aggregate=DEF-LVMC-11-02-082::electric_bicycle'], derived []
    d3: atoms ['ru.aggregate=DEF-LVMC-11-02-083::electric_scooter'], derived []
    d4: atoms ['dev.traffic_signal', 'dev.stop_sign', 'dev.yield_sign', 'dev.regulatory_sign', 'dev.lane_control_signal', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    d5: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []

  How each span is written:
    d1–d3: the class of `s` is the disjunction of the three admitted aggregates (`ru_aggregate`
      with the aggregate id as its literal).
    d5 (lifts_duty): negated in the applicability — some human direction whose role is
      `police_officer` governs (`dev_governs`) a travel region `s`'s footprint overlaps
      (`rel_occupies`). The indication is not read: the record reads only that an officer gives one.
    d4: the devices whose instructions bind `s` are those of the five claimed kinds (traffic
      signal, stop sign, yield sign, regulatory sign, lane-control signal) that govern a travel
      region `s` occupies. Where one does, `s` must comply (d6); where none does, there is no
      instruction to obey and the obligation holds.
    d6: `lawful (asClassPurpose "DEF-NRS-484A-320::vehicle" deviceInstruction) s` — every rule
      stating a device's instruction to a vehicle, read as binding `s` whatever its class.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_40_070

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-025::bicycle, ru.aggregate=DEF-LVMC-11-02-082::electric_bicycle, ru.aggregate=DEF-LVMC-11-02-083::electric_scooter -/
def clsS : Formula :=
  .or (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-025::bicycle"] [])
    (.or (.atom "ru_aggregate" [vS, .lit "DEF-LVMC-11-02-082::electric_bicycle"] [])
         (.atom "ru_aggregate" [vS, .lit "DEF-LVMC-11-02-083::electric_scooter"] []))

/-- d5: a police officer directs the traffic of a travel region the subject's footprint overlaps. -/
def policeDirects : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (.atom "rel_occupies" [vS, .var "r"] [])
      (.existsDevice (.lit "human_direction") "h"
        (.and (.atom "dev_governs" [.var "h", .var "r"] [])
              (.atom "dev_human_direction_role" [.var "h", .lit "police_officer"] []))))

/-- A device of kind `k` governs region `r`. -/
def governedBy (k : String) : Formula :=
  .existsDevice (.lit k) "d" (.atom "dev_governs" [.var "d", .var "r"] [])

/-- d4: an official traffic-control signal, sign or other control device governs a travel region
    the subject's footprint overlaps. -/
def deviceInstructs : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (.atom "rel_occupies" [vS, .var "r"] [])
      (.or (governedBy "traffic_signal")
        (.or (governedBy "lane_control_signal")
          (.or (governedBy "stop_sign")
            (.or (governedBy "yield_sign")
                 (governedBy "regulatory_sign"))))))

/-- Applicability: d6 (condition): applicable to vehicles; d5 (exception, lifts_duty: negated): unless otherwise directed by a Police Officer -/
def applicability : Formula := .not policeDirects

/-- Obligation: d4 (obligation): shall obey the instructions of official traffic-control signals, signs and other control devices -/
def obligation : Formula :=
  .implies deviceInstructs
    (.lawful (.asClassPurpose "DEF-NRS-484A-320::vehicle" .deviceInstruction) "s")

def rule : Rule :=
  { id := "LVMC_11_40_070"
    laws := ["LVMC-11-40-070"]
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
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_40_070
