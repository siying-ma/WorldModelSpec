/-
  LVMC_11_22_100 — LVMC-11-22-100

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): No person
    s2 (obligation): shall ride or drive
    s3 (subject): any vehicle
    s4 (condition): over or across any pavement newly laid or repaired
    s5 (condition): across or around which there has been placed a barrier
    s6 (condition): or at or near which there is a person or a sign warning persons against riding or driving over such pavement
    s7 (condition): or a sign stating that the highway is closed
    s8 (exception): The provisions of this Section shall not apply to the employees actually engaged in the paving or repair of such pavement

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms [], derived ['drv.motion.at_rest']
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['st.travel_region', 'rel.occupies'], derived []
    s5: atoms ['dev.temporary_traffic_control', 'dev.governs'], derived []
    s6: atoms ['dev.human_direction', 'dev.temporary_traffic_control', 'dev.regulatory_sign', 'dev.governs'], derived []
    s7: atoms ['dev.regulatory_sign', 'dev.governs'], derived []

  How each is written:
    s1  `ru_subject s` in the applicability: s is the judged road user.
    s3  binder class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    s4  `existsRegion travel_region r (rel_occupies s r ∧ …)`: the pavement is a travel region the
        vehicle's footprint overlaps.
    s5  a `temporary_traffic_control` device d with `dev_governs d r`.
    s6  a `human_direction` device d with `dev_governs d r` and indication `stop`; the warning sign
        is the temporary-traffic-control limb (s5's) or the closed_to_traffic regulatory-sign limb
        (s7's): one disjunct each, no device read by its distance.
    s7  a `regulatory_sign` device d with `dev_governs d r` and code `closed_to_traffic`.
    s8  lifts_duty: `¬ fact.paving_or_repair_work_on_region (s, r)` inside the region selection,
        for the same r (the exception speaks of the region's pavement work).
    s2  obligation: `drv_motion_at_rest s` with p.halt_speed_tolerance. The obligation names no
        region, so no region selection is repeated there.
  Case `on_marked_pavement` (requires halt): shown = the obligation; `when` = tt (the situation is
  the applicability itself). Purpose: deviceInstruction.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_22_100

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"
def vR : Arg := .var "r"
def vD : Arg := .var "d"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s5 / s6: a barrier or temporary sign governing region r. -/
def barrierGoverns : Formula :=
  .existsDevice (.lit "temporary_traffic_control") "d" (.atom "dev_governs" [vD, vR] [])

/-- s6: a person warning against riding or driving over r (human direction showing stop). -/
def flaggerGoverns : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_governs" [vD, vR] [])
          (.atom "dev_human_direction_indication" [vD, .lit "stop"] []))

/-- s6 / s7: a sign stating that the highway is closed, governing r. -/
def closureSignGoverns : Formula :=
  .existsDevice (.lit "regulatory_sign") "d"
    (.and (.atom "dev_governs" [vD, vR] [])
          (.atom "dev_regulatory_sign_code" [vD, .lit "closed_to_traffic"] []))

/-- s8 (lifts_duty): the subject is used in paving or repair work on r. -/
def pavingWork : Formula := .fact "fact.paving_or_repair_work_on_region" [vS, vR]

/-- Applicability: s4 (condition): over or across any pavement newly laid or repaired; s5 (condition): across or around which there has been placed a barrier; s6 (condition): or at or near which there is a person or a sign warning persons against riding or driving over such pavement; s7 (condition): or a sign stating that the highway is closed; s8 (exception, lifts_duty: negated): The provisions of this Section shall not apply to the employees actually engaged in the paving or repair of such pavement -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.existsRegion (.lit "travel_region") "r"
      (.and (.atom "rel_occupies" [vS, vR] [])
        (.and (.or barrierGoverns (.or flaggerGoverns closureSignGoverns))
              (.not pavingWork))))

/-- Obligation: s2 (obligation): shall ride or drive -/
def obligation : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

def rule : Rule :=
  { id := "LVMC_11_22_100"
    laws := ["LVMC-11-22-100"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases :=
      [ { name := "on_marked_pavement"
          kind := .requires .halt
          shown := obligation
          when := .tt } ]
    purposes := [.deviceInstruction]
    assumptions := []
    intentions := []
    facts := ["fact.paving_or_repair_work_on_region"]
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_22_100
