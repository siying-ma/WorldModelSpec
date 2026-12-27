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

/-
  How each span is written.
    s1: `ru_subject s` conjoined into the applicability: the judged road user is the ego.
    s3: the class of `s` is `ru_aggregate s DEF-NRS-484A-320::vehicle`.
    s5 + s8 + s4: some curb zone `z` (st.curb_zone, the quantifier's kind) that `s` occupies
        (rel_occupies) and whose recorded kind is bus_stop (the signed / designated stop, s8),
        and `s` is not a bus (`not ru_aggregate s DEF-NRS-484A-030::bus`, lifts_duty).
    s7 + s8 + s6: the same with kind taxicab_stand and `not ru_aggregate s
        DEF-LVMC-11-02-140::taxicab` (lifts_duty). The two limbs are joined by `or`.
    s2: obligation `not standing ∧ (not at_rest ∨ excepted)`:
        standing = drv_motion_standing s (p.halt_speed_tolerance) — stand / park;
        at_rest  = drv_motion_at_rest s (p.halt_speed_tolerance) — stop;
        excepted = (some road user u, not s, with drv_interaction_in_path_ahead s u and
                    rel_surface_gap s u (distance, no component) ≤ p.queue_standstill_gap)
                 ∨ (some travel region r that s occupies, governed by a human_direction of role
                    police_officer showing stop, a traffic_signal showing circular_red,
                    red_arrow(left|right|straight|u_turn) or flashing_red, a stop_sign, or a
                    railway_signal_or_gate with lights flashing or gate lowering or down).
        "red_arrow of any direction" is written as the four arrow spellings of the enumeration.
  No choice beyond the record's own reading was needed; no narrowing is declared.
-/

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- `s` occupies a curb zone of the given kind (s5/s7 with s8). -/
def inCurbZone (kind : String) : Formula :=
  .existsRegion (.lit "curb_zone") "z"
    (.and (.atom "rel_occupies" [vS, .var "z"] [])
          (.atom "st_curb_zone_kind" [.var "z", .lit kind] []))

/-- Applicability: s4 (exception, lifts_duty: negated): other than a bus; s5 (condition): in a bus stop; s6 (exception, lifts_duty: negated): or other than a taxicab; s7 (condition): in a taxicab stand; s8 (condition): when any such stop or stand has been officially designated and appropriately signed -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.or
      (.and (inCurbZone "bus_stop")
            (.not (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-030::bus"] [])))
      (.and (inCurbZone "taxicab_stand")
            (.not (.atom "ru_aggregate" [vS, .lit "DEF-LVMC-11-02-140::taxicab"] []))))

/-- s2: the vehicle stands or parks. -/
def standing : Formula := .derived "drv_motion_standing" [vS] [pHaltSpeedTolerance]

/-- s2: the vehicle halts (stops). -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- s2: the halt is necessary to avoid conflict with other traffic: a road user other than `s`
    lies in its path ahead within the queue standstill gap. -/
def conflictAhead : Formula :=
  .existsUser "u"
    (.and (.not (.same (.var "u") vS))
      (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "u"] [])
            (.cmp (.measure "rel_surface_gap" [vS, .var "u"]) .le pQueueStandstillGap)))

/-- s2: a device instructing a stop governs travel region `r`. -/
def directsStop (r : Arg) : Formula :=
  .or (.existsDevice (.lit "human_direction") "d"
        (.and (.atom "dev_governs" [.var "d", r] [])
          (.and (.atom "dev_human_direction_role" [.var "d", .lit "police_officer"] [])
                (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] []))))
  (.or (.existsDevice (.lit "traffic_signal") "d"
        (.and (.atom "dev_governs" [.var "d", r] [])
          (.or (.atom "dev_traffic_signal_shows" [.var "d", .lit "circular_red"] [])
          (.or (.atom "dev_traffic_signal_shows" [.var "d", .lit "red_arrow(left)"] [])
          (.or (.atom "dev_traffic_signal_shows" [.var "d", .lit "red_arrow(right)"] [])
          (.or (.atom "dev_traffic_signal_shows" [.var "d", .lit "red_arrow(straight)"] [])
          (.or (.atom "dev_traffic_signal_shows" [.var "d", .lit "red_arrow(u_turn)"] [])
               (.atom "dev_traffic_signal_shows" [.var "d", .lit "flashing_red"] []))))))))
  (.or (.existsDevice (.lit "stop_sign") "d"
        (.atom "dev_governs" [.var "d", r] []))
       (.existsDevice (.lit "railway_signal_or_gate") "d"
        (.and (.atom "dev_governs" [.var "d", r] [])
          (.or (.atom "dev_railway_signal_or_gate_lights" [.var "d", .lit "flashing"] [])
          (.or (.atom "dev_railway_signal_or_gate_gate" [.var "d", .lit "lowering"] [])
               (.atom "dev_railway_signal_or_gate_gate" [.var "d", .lit "down"] [])))))))

/-- s2: the halt complies with the directions of a police officer or an official traffic-control
    device governing a travel region `s` occupies. -/
def directed : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (.atom "rel_occupies" [vS, .var "r"] []) (directsStop (.var "r")))

/-- Obligation: s2 (obligation): shall stop, stand or park -/
def obligation : Formula :=
  .and (.not standing)
       (.or (.not atRest) (.or conflictAhead directed))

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
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_60_020
