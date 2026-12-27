/-
  LVMC_11_60_080 — LVMC-11-60-080

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    u1 (exception): Except for authorized emergency vehicles
    u2 (obligation): it is unlawful to stop, stand or park
    u3 (subject): a vehicle of any description
    u4 (condition): for any purpose or period of time
    u5 (condition): at any area designated as a taxistand
    u6 (reference): in accordance with the provisions of Section 11.60.050 et seq. [DEF-LVMC-11-60-050]
    u7 (exception): provided, however, that any such other vehicle may temporarily stop thereat
    u8 (condition): subject to the provisions of this Code
    u9 (exception): only for the purpose of and while actually and
    u10 (standard): expeditiously
    u11 (exception): engaged in unloading passengers
    u12 (standard): when such stopping does not interfere
    u13 (condition): with any cab lawfully entitled to occupy such stand
    u14 (condition): waiting to enter or about to enter upon such stand

  Elements (span → atoms, derived):
    u1: atoms ['ru.aggregate=DEF-NRS-484A-020::authorized_emergency_vehicle'], derived []
    u2: atoms ['rel.surface_gap', 'dev.governs', 'dev.human_direction', 'dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate', 'st.travel_region', 'rel.occupies'], derived ['drv.motion.at_rest', 'drv.interaction.in_path_ahead']
    u3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    u5: atoms ['rel.occupies', 'st.curb_zone'], derived [], borrowing ['u6']
    u7: atoms [], derived ['drv.motion.at_rest']
    u9: atoms ['sig.door_open'], derived []
    u11: atoms ['sig.door_open'], derived []
    u13: atoms ['ru.taxicab', 'rel.occupies', 'st.curb_zone'], derived []
    u14: atoms ['rel.occupies', 'st.curb_zone'], derived ['drv.interaction.in_path_ahead']

  Borrowed words (span → source: the words; no rule is composed, the elements naming the span carry them):
    u6: DEF-LVMC-11-60-050: at stands designated therefor, as herein provided, and marked by appropriate signs and curb painting by the Traffic Engineer

  How each is written:
    u3: class of s = ru_aggregate s "DEF-NRS-484A-320::vehicle".
    u1 (lifts_duty): ¬ ru_aggregate s "DEF-NRS-484A-020::authorized_emergency_vehicle" in the applicability.
    u13 (subject side): ¬ ru_taxicab s in the applicability (a cab entitled to the stand is no "such other vehicle").
    u5/u6: ∃ curb_zone r with st_curb_zone_kind r taxicab_stand ∧ rel_occupies s r (applicability);
      the obligation re-selects every such r with the same two leaves (∀ curb_zone r, selection → duty).
    u2: duty at r = ¬ drv_motion_at_rest(s, p.halt_speed_tolerance), or one of the definition's exceptions:
      (a) ∃ u ≠ s, drv_interaction_in_path_ahead(s, u) ∧ rel_surface_gap(s, u) ≤ p.queue_standstill_gap;
      (b) ∃ travel_region q occupied by s, governed (dev_governs) by a human_direction device with role
          police_officer and indication stop, or a traffic_signal showing circular_red, flashing_red or
          red_arrow(any of the four directions), or a stop_sign, or a railway_signal_or_gate with lights
          flashing or gate down.
    u7, u9, u11 (meets_duty) with u10, u12–u14: (c) sig_door_open s (any side) ∧ sinceRise(at rest ∧
      rel_occupies s r) ≤ p.door_open_passenger_time (kin.time through the elapsed time) ∧ ¬∃ c:
      ru_taxicab c ∧ ¬ rel_occupies c r ∧ drv_interaction_in_path_ahead(c, s) ∧ rel_surface_gap(c, s)
      ≤ p.taxistand_approach_reach.
    u4, u8: residues (no condition).
  No narrowing of my own: every choice above is the record's obligation as stated.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_60_080

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pDoorOpenPassengerTime : Term := .param "p.door_open_passenger_time"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pTaxistandApproachReach : Term := .param "p.taxistand_approach_reach"

def zeroMetres : Term := .lit Q.zero .metre

def vR : Arg := .var "r"
def vU : Arg := .var "u"
def vQ : Arg := .var "q"
def vD : Arg := .var "d"
def vC : Arg := .var "c"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- u1: an authorized emergency vehicle (DEF-NRS-484A-020). -/
def authorizedEmergency : Formula :=
  .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-020::authorized_emergency_vehicle"] []

/-- u13: a cab entitled to the stand is no "such other vehicle". -/
def isTaxicab : Formula := .atom "ru_taxicab" [vS] []

/-- u5/u6: the curb zone `r` is a taxistand (kind taxicab_stand) that `s`'s footprint overlaps. -/
def onStand : Formula :=
  .and (.atom "st_curb_zone_kind" [vR, .lit "taxicab_stand"] [])
       (.atom "rel_occupies" [vS, vR] [])

/-- u2: any halting (stop, stand or park) of `s`. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- Applicability: u1 (exception, lifts_duty: negated): Except for authorized emergency vehicles; u4 (condition): for any purpose or period of time; u5 (condition): at any area designated as a taxistand; u8 (condition): subject to the provisions of this Code; u13 (condition): with any cab lawfully entitled to occupy such stand; u14 (condition): waiting to enter or about to enter upon such stand -/
def applicability : Formula :=
  .and (.not authorizedEmergency)
    (.and (.not isTaxicab)
      (.existsRegion (.lit "curb_zone") "r" onStand))

/-- u2 (DEF-NRS-484A-260 exception): a halt necessary to avoid conflict with other traffic — some
    other road user in `s`'s path ahead, the gap between the bodies at most the standstill spacing. -/
def heldByTraffic : Formula :=
  .existsUser "u"
    (.and (.not (.same vU vS))
      (.and (.derived "drv_interaction_in_path_ahead" [vS, vU] [])
        (.cmp (.measure "rel_surface_gap" [vS, vU]) .le pQueueStandstillGap)))

/-- The red indications of a traffic signal head `d` directing a halt. -/
def signalShowsRed : Formula :=
  .or (.atom "dev_traffic_signal_shows" [vD, .lit "circular_red"] [])
    (.or (.atom "dev_traffic_signal_shows" [vD, .lit "flashing_red"] [])
      (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(left)"] [])
        (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(right)"] [])
          (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(straight)"] [])
            (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(u_turn)"] [])))))

def governsQ : Formula := .atom "dev_governs" [vD, vQ] []

/-- u2 (DEF-NRS-484A-260 exception): a halt in compliance with the directions of a police officer
    or of an official traffic-control device governing a travel region `s` occupies. -/
def directedToHalt : Formula :=
  .existsRegion (.lit "travel_region") "q"
    (.and (.atom "rel_occupies" [vS, vQ] [])
      (.or (.existsDevice (.lit "human_direction") "d"
              (.and governsQ
                (.and (.atom "dev_human_direction_role" [vD, .lit "police_officer"] [])
                      (.atom "dev_human_direction_indication" [vD, .lit "stop"] []))))
        (.or (.existsDevice (.lit "traffic_signal") "d" (.and governsQ signalShowsRed))
          (.or (.existsDevice (.lit "stop_sign") "d" governsQ)
            (.existsDevice (.lit "railway_signal_or_gate") "d"
              (.and governsQ
                (.or (.atom "dev_railway_signal_or_gate_lights" [vD, .lit "flashing"] [])
                     (.atom "dev_railway_signal_or_gate_gate" [vD, .lit "down"] []))))))))

/-- u12–u14: some taxicab whose footprint does not overlap the stand `r` has `s` in its path ahead,
    the gap between their bodies at most the approach reach (operationalization of u12). -/
def interferesWithCab : Formula :=
  .existsUser "c"
    (.and (.atom "ru_taxicab" [vC] [])
      (.and (.not (.atom "rel_occupies" [vC, vR] []))
        (.and (.derived "drv_interaction_in_path_ahead" [vC, vS] [])
          (.cmp (.measure "rel_surface_gap" [vC, vS]) .le pTaxistandApproachReach))))

/-- u7, u9–u11: the temporary stop to unload — a door open, the time since the halt on the stand `r`
    last began at most the passenger door time (operationalization of u10), no cab interfered with. -/
def unloading : Formula :=
  .and (.atom "sig_door_open" [vS] [])
    (.and (.cmp (.sinceRise (.and atRest (.atom "rel_occupies" [vS, vR] []))) .le pDoorOpenPassengerTime)
      (.not interferesWithCab))

/-- Obligation: u2 (obligation): it is unlawful to stop, stand or park; u7 (exception, meets_duty: beside the duty): provided, however, that any such other vehicle may temporarily stop thereat; u9 (exception, meets_duty: beside the duty): only for the purpose of and while actually and; u10 (standard): expeditiously; u11 (exception, meets_duty: beside the duty): engaged in unloading passengers; u12 (standard): when such stopping does not interfere -/
def obligation : Formula :=
  .forallRegion (.lit "curb_zone") "r"
    (.implies onStand
      (.or (.not atRest)
        (.or heldByTraffic
          (.or directedToHalt unloading))))

def rule : Rule :=
  { id := "LVMC_11_60_080"
    laws := ["LVMC-11-60-080"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "expeditiously (and temporarily) engaged in unloading"
          concepts := ["drv.motion.at_rest", "kin.time", "sig.door_open"]
          params := ["p.door_open_passenger_time"]
          convention := "The unloading is expeditious where the time (kin.time) since the vehicle's halt on the taxistand last began (drv.motion.at_rest with its footprint on the stand) is at most the time a passenger needs to alight through a door with belongings; a longer halt is no longer expeditious unloading."
          surrogate := false }
      , { standard := "does not interfere with a cab waiting or about to enter"
          concepts := ["drv.interaction.in_path_ahead", "rel.surface_gap", "ru.taxicab"]
          params := ["p.taxistand_approach_reach"]
          convention := "The halt interferes where some taxicab outside the stand has the halted vehicle in its path ahead and the gap between their bodies is at most the reach of a short queue of cabs at a curbside stand; no such cab, no interference."
          surrogate := false } ]
    residues := ["'for any purpose or period of time' widens the prohibition to every halt whatever its purpose or length; it imposes no condition, so the duty is the same whether or not the words hold.", "'subject to the provisions of this Code' leaves the other provisions in force over the permitted stop; whether the stop complies with them is judged by those provisions, and this provision's verdict on the stop is the same either way."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_60_080
