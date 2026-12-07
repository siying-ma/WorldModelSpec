/-
  LVMC_11_60_020 — LVMC-11-60-020

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): No person
    s2 (obligation): shall stop, stand or park
    s3 (subject): a vehicle
    s4 (exception): other than a bus
    s5 (condition): in a bus stop
    s6 (exception): or other than a taxicab
    s7 (condition): in a taxicab stand
    s8 (condition): when any such stop or stand has been officially designated and appropriately signed

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms ['rel.surface_gap', 'dev.human_direction', 'dev.traffic_signal', 'dev.stop_sign', 'dev.railway_signal_or_gate', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived ['drv.motion.at_rest', 'drv.motion.standing', 'drv.interaction.in_path_ahead']
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['ru.aggregate=DEF-NRS-484A-030::bus'], derived []
    s5: atoms ['rel.occupies', 'st.curb_zone'], derived []
    s6: atoms ['ru.aggregate=DEF-LVMC-11-02-140::taxicab'], derived []
    s7: atoms ['rel.occupies', 'st.curb_zone'], derived []
    s8: atoms ['st.curb_zone'], derived []

  How each span is written:
    s1, s3: the class of `s` is the judged road user (ru_subject) that is a vehicle
      (ru_aggregate DEF-NRS-484A-320::vehicle).
    s5 + s8 + s4 (lifts_duty): some curb zone of kind bus_stop that s's footprint overlaps, and s is
      not a bus (ru_aggregate DEF-NRS-484A-030::bus, negated); the recorded kind is the evidence of
      official designation and signing (s8).
    s7 + s8 + s6 (lifts_duty): some curb zone of kind taxicab_stand that s's footprint overlaps, and
      s is not a taxicab (ru_aggregate DEF-LVMC-11-02-140::taxicab, negated).
    s2: violated where s is standing (drv.motion.standing); where s is at rest (drv.motion.at_rest)
      and not standing, the halt must be excepted from stopping: some road user u other than s in
      s's path ahead (drv.interaction.in_path_ahead s u) with rel_surface_gap s u (distance) at most
      p.queue_standstill_gap; or some travel region s occupies governed by a police officer showing
      stop, a traffic signal showing circular_red, red_arrow(any dir) or flashing_red, a stop sign,
      or a railway signal or gate with lights flashing or gate lowering or down.

  No choice beyond the record's reading was needed: no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_60_020

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle (s1: the judged road user). -/
def clsS : Formula :=
  .and (.atom "ru_subject" [vS] [])
       (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- s5/s7 with s8: some curb zone of the given kind that s's footprint overlaps. -/
def inCurbZone (kind : String) : Formula :=
  .existsRegion (.lit "curb_zone") "z"
    (.and (.atom "rel_occupies" [vS, .var "z"] [])
          (.atom "st_curb_zone_kind" [.var "z", .lit kind] []))

/-- Applicability: s4 (exception, lifts_duty: negated): other than a bus; s5 (condition): in a bus stop; s6 (exception, lifts_duty: negated): or other than a taxicab; s7 (condition): in a taxicab stand; s8 (condition): when any such stop or stand has been officially designated and appropriately signed -/
def applicability : Formula :=
  .or
    (.and (inCurbZone "bus_stop")
          (.not (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-030::bus"] [])))
    (.and (inCurbZone "taxicab_stand")
          (.not (.atom "ru_aggregate" [vS, .lit "DEF-LVMC-11-02-140::taxicab"] [])))

/-- s2, conflict exception: some road user u other than s in s's path ahead, the gap between the
    bodies at most the queue standstill gap. -/
def heldByTraffic : Formula :=
  .existsUser "u"
    (.and (.not (.same vS (.var "u")))
      (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "u"] [])
            (.cmp (.measure "rel_surface_gap" [vS, .var "u"]) .le pQueueStandstillGap)))

/-- A device of the region r's governors that directs a halt. -/
def directsHalt (r : String) : Formula :=
  let gov (d : String) : Formula := .atom "dev_governs" [.var d, .var r] []
  .or
    (.existsDevice (.lit "human_direction") "dh"
      (.and (gov "dh")
        (.and (.atom "dev_human_direction_role" [.var "dh", .lit "police_officer"] [])
              (.atom "dev_human_direction_indication" [.var "dh", .lit "stop"] []))))
  (.or
    (.existsDevice (.lit "traffic_signal") "dt"
      (.and (gov "dt")
        (.or (.atom "dev_traffic_signal_shows" [.var "dt", .lit "circular_red"] [])
        (.or (.atom "dev_traffic_signal_shows" [.var "dt", .lit "red_arrow(left)"] [])
        (.or (.atom "dev_traffic_signal_shows" [.var "dt", .lit "red_arrow(right)"] [])
        (.or (.atom "dev_traffic_signal_shows" [.var "dt", .lit "red_arrow(straight)"] [])
        (.or (.atom "dev_traffic_signal_shows" [.var "dt", .lit "red_arrow(u_turn)"] [])
             (.atom "dev_traffic_signal_shows" [.var "dt", .lit "flashing_red"] []))))))))
  (.or
    (.existsDevice (.lit "stop_sign") "ds" (gov "ds"))
    (.existsDevice (.lit "railway_signal_or_gate") "dr"
      (.and (gov "dr")
        (.or (.atom "dev_railway_signal_or_gate_lights" [.var "dr", .lit "flashing"] [])
        (.or (.atom "dev_railway_signal_or_gate_gate" [.var "dr", .lit "lowering"] [])
             (.atom "dev_railway_signal_or_gate_gate" [.var "dr", .lit "down"] [])))))))

/-- s2, directions exception: a travel region s occupies is governed by a device directing a halt. -/
def directedToHalt : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (.atom "rel_occupies" [vS, .var "r"] []) (directsHalt "r"))

/-- Obligation: s2 (obligation): shall stop, stand or park -/
def obligation : Formula :=
  .and (.not (.derived "drv_motion_standing" [vS] [pHaltSpeedTolerance]))
       (.implies (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
                 (.or heldByTraffic directedToHalt))

def rule : Rule :=
  { id := "LVMC_11_60_020"
    laws := ["LVMC-11-60-020"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_60_020
