/-
  NRS_484B_510 — NRS-484B-510

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    t1 (subject): A person
    t2 (obligation): shall not stop, stand or park a vehicle for any purpose or length of time
    t3 (condition): in any restricted parking zone
    t4 (exception): other than for the purpose to which parking in such zone is restricted
    t5 (exception): except that a driver of a passenger vehicle
    t6 (exception): may stop
    t7 (standard): temporarily
    t8 (exception): in such zone
    t9 (exception): for the purpose of and while actually engaged in loading or unloading of passengers
    t10 (standard): when such stopping does not interfere with
    t11 (exception): any vehicle
    t12 (exception): which is waiting to enter or about to enter the zone
    t13 (exception): for the purpose of parking in accordance with the purpose to which parking is restricted

  Elements (span → atoms, derived):
    t1: atoms ['ru.subject'], derived []
    t2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'ru.aggregate=DEF-NRS-484A-285::traffic', 'rel.surface_gap', 'prim.closest_approach_within', 'prim.closest_approach_distance', 'dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region', 'st.intersection', 'dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate'], derived ['drv.motion.at_rest', 'drv.interaction.in_path_ahead', 'drv.position.halted_short_of_entrance_mark']
    t3: atoms ['rel.occupies', 'st.curb_zone'], derived []
    t4: atoms ['dev.zone_sign', 'dev.regulatory_sign', 'dev.governs', 'prim.conditions_hold', 'rel.occupies', 'st.travel_region'], derived []
    t5: atoms ['ru.aggregate=DEF-NRS-484A-160::passenger_vehicle'], derived []
    t6: atoms [], derived ['drv.motion.at_rest']
    t8: atoms ['rel.occupies', 'st.curb_zone'], derived []
    t9: atoms ['sig.door_open'], derived []
    t11: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    t12: atoms ['rel.surface_gap', 'rel.occupies', 'st.curb_zone'], derived ['drv.interaction.in_path_ahead']
    t13: atoms ['prim.conditions_hold', 'dev.zone_sign', 'dev.regulatory_sign', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []

  How each is written:
    t1: `ru_subject s` in the applicability; the class of s is `ru_aggregate s DEF-NRS-484A-320::vehicle`.
    t3: some curb zone z of kind restricted_parking that s's footprint overlaps (applicability).
    t4 (lifts_duty): negated in the applicability — some travel region s occupies is governed by a
        parking_restricted zone sign or a parking_permitted regulatory sign whose conditions hold
        for s (prim_conditions_hold).
    t2: the obligation is `¬ at_rest s ∨ exception of stop ∨ passenger exception`. The exception of
        stop (DEF-NRS-484A-260) is carried whole: (a) a road user u of traffic, u ≠ s, in s's path
        ahead within p.queue_standstill_gap, or approaching s within p.conflict_horizon to a closest
        centre distance below p.conflict_clearance; (b) a police officer indicating stop governing
        a travel region s occupies; s halted at the stopping place of an approach carrier c into an
        intersection x governed by a stop sign or a signal head showing circular_red, red_arrow of
        each direction or flashing_red; a railway signal or gate governing a region s occupies with
        lights flashing or gate lowering or down.
    t5–t13 (meets_duty, beside the duty): s of passenger_vehicle (ru_aggregate, unknown for an
        unresolved class), at rest, on the restricted_parking curb zone (t8: the applicability's
        zone; not re-bound in the obligation, where it would be an implied, vacuous conjunct), a door open
        (`sig_door_open s`, either side), time since at_rest last rose (Term.sinceRise) at most
        p.passenger_loading_stop_time (t7), and no vehicle v ≠ s with s in v's path ahead at a body
        gap at most p.loading_zone_approach_reach (t10–t12) for which the posting's conditions hold
        (t13, same posting as t4).
  No choice was left open beyond the record: no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_510

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pLoadingZoneApproachReach : Term := .param "p.loading_zone_approach_reach"
def pPassengerLoadingStopTime : Term := .param "p.passenger_loading_stop_time"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- drv.motion.at_rest of a road user, at the halt speed tolerance (t2, t6). -/
def atRest (x : Arg) : Formula := .derived "drv_motion_at_rest" [x] [pHaltSpeedTolerance]

/-- t3 / t8: s's footprint overlaps a curb zone of kind restricted_parking (variable `zv`). -/
def onRestrictedZone (zv : String) : Formula :=
  .existsRegion (.lit "curb_zone") zv
    (.and (.atom "rel_occupies" [vS, .var zv] [])
          (.atom "st_curb_zone_kind" [.var zv, .lit "restricted_parking"] []))

/-- t4 / t13: the posting of the zone (a parking_restricted zone sign or a parking_permitted
    regulatory sign) governing a travel region s's footprint overlaps has conditions that hold for
    road user `who`. `rv`, `zd`, `rd` name the region and the two device variables. -/
def postingHoldsFor (who : Arg) (rv zd rd : String) : Formula :=
  .existsRegion (.lit "travel_region") rv
    (.and (.atom "rel_occupies" [vS, .var rv] [])
      (.or
        (.existsDevice (.lit "zone_sign") zd
          (.and (.atom "dev_zone_sign_kind" [.var zd, .lit "parking_restricted"] [])
            (.and (.atom "dev_governs" [.var zd, .var rv] [])
                  (.derived "prim_conditions_hold" [.var zd, who] []))))
        (.existsDevice (.lit "regulatory_sign") rd
          (.and (.atom "dev_regulatory_sign_code" [.var rd, .lit "parking_permitted"] [])
            (.and (.atom "dev_governs" [.var rd, .var rv] [])
                  (.derived "prim_conditions_hold" [.var rd, who] []))))))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: t1 (s the judged road user); t3 (condition): in any restricted parking zone;
    t4 (exception, lifts_duty: negated): other than for the purpose to which parking in such zone
    is restricted — the posting's conditions hold for s. -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.and (onRestrictedZone "z")
          (.not (postingHoldsFor vS "r" "dz" "dr")))

/-- Exception of 'stop' (DEF-NRS-484A-260), (a): to avoid conflict with other traffic. -/
def conflictException : Formula :=
  .existsUser "u"
    (.and (.atom "ru_aggregate" [.var "u", .lit "DEF-NRS-484A-285::traffic"] [])
      (.and (.not (.same (.var "u") vS))
        (.or
          (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "u"] [])
                (.cmp (.measure "rel_surface_gap" [vS, .var "u"]) .le pQueueStandstillGap))
          (.and (.derived "prim_closest_approach_within" [vS, .var "u"] [pConflictHorizon])
                (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "u"] [pConflictHorizon])
                      .lt pConflictClearance)))))

/-- Exception of 'stop', (b): directions of a police officer governing a region s occupies. -/
def officerException : Formula :=
  .existsDevice (.lit "human_direction") "h"
    (.and (.atom "dev_human_direction_role" [.var "h", .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [.var "h", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "rh"
          (.and (.atom "rel_occupies" [vS, .var "rh"] [])
                (.atom "dev_governs" [.var "h", .var "rh"] [])))))

/-- A signal head displaying a red indication: circular red, a red arrow of any direction, or
    flashing red. -/
def showsRed (d : Arg) : Formula :=
  .or (.atom "dev_traffic_signal_shows" [d, .lit "circular_red"] [])
    (.or (.atom "dev_traffic_signal_shows" [d, .lit "red_arrow(left)"] [])
      (.or (.atom "dev_traffic_signal_shows" [d, .lit "red_arrow(right)"] [])
        (.or (.atom "dev_traffic_signal_shows" [d, .lit "red_arrow(straight)"] [])
          (.or (.atom "dev_traffic_signal_shows" [d, .lit "red_arrow(u_turn)"] [])
               (.atom "dev_traffic_signal_shows" [d, .lit "flashing_red"] [])))))

/-- Exception of 'stop', (b): s at rest at the stopping place of an approach carrier c into an
    intersection x governed by a stop sign or a red signal head. -/
def entranceException : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.existsRegion (.lit "intersection") "x"
      (.and (.derived "drv_position_halted_short_of_entrance_mark" [vS, .var "c", .var "x"]
                [pHaltSpeedTolerance, pStopPointTolerance])
        (.or
          (.existsDevice (.lit "stop_sign") "ds" (.atom "dev_governs" [.var "ds", .var "c"] []))
          (.existsDevice (.lit "traffic_signal") "dt"
            (.and (.atom "dev_governs" [.var "dt", .var "c"] []) (showsRed (.var "dt")))))))

/-- Exception of 'stop', (b): a railway signal or gate governing a region s occupies shows its
    lights flashing or its gate lowering or down. -/
def railwayException : Formula :=
  .existsDevice (.lit "railway_signal_or_gate") "g"
    (.and
      (.existsRegion (.lit "travel_region") "rg"
        (.and (.atom "rel_occupies" [vS, .var "rg"] [])
              (.atom "dev_governs" [.var "g", .var "rg"] [])))
      (.or (.atom "dev_railway_signal_or_gate_lights" [.var "g", .lit "flashing"] [])
        (.or (.atom "dev_railway_signal_or_gate_gate" [.var "g", .lit "lowering"] [])
             (.atom "dev_railway_signal_or_gate_gate" [.var "g", .lit "down"] []))))

/-- The exception 'stop' carries (DEF-NRS-484A-260), whole. -/
def stopException : Formula :=
  .or conflictException (.or officerException (.or entranceException railwayException))

/-- t10–t13: a vehicle v other than s, waiting to enter or about to enter the zone (s in v's path
    ahead within the approach reach), for which the posting's conditions hold. -/
def interference : Formula :=
  .existsUser "v"
    (.and (.atom "ru_aggregate" [.var "v", .lit "DEF-NRS-484A-320::vehicle"] [])
      (.and (.not (.same (.var "v") vS))
        (.and (.derived "drv_interaction_in_path_ahead" [.var "v", vS] [])
          (.and (.cmp (.measure "rel_surface_gap" [.var "v", vS]) .le pLoadingZoneApproachReach)
                (postingHoldsFor (.var "v") "rv" "dzv" "drv")))))

/-- t5–t13: the passenger exception (meets the duty). "in such zone" (t8) is the zone the
    applicability selects (t3): the obligation is read only where s's footprint overlaps a
    restricted_parking curb zone, so restating that selection here would be a conjunct implied by
    the applicability, which no witness can move (the gate reported it VACUOUS). -/
def passengerException : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-160::passenger_vehicle"] [])
    (.and (atRest vS)
      (.and (.atom "sig_door_open" [vS] [])
        (.and (.cmp (.sinceRise (atRest vS)) .le pPassengerLoadingStopTime)
              (.not interference))))

/-- Obligation: t2 (obligation): s not at rest, or the exception of 'stop' holds; beside it the
    passenger exception t5–t13 (meets_duty). -/
def obligation : Formula :=
  .or (.not (atRest vS)) (.or stopException passengerException)

def rule : Rule :=
  { id := "NRS_484B_510"
    laws := ["NRS-484B-510"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "temporarily"
          concepts := ["drv.motion.at_rest", "kin.time"]
          params := ["p.passenger_loading_stop_time"]
          convention := "the halt is temporary while the time since s last came to rest (Term.sinceRise of drv.motion.at_rest, on kin.time) is at most p.passenger_loading_stop_time, the longest curbside halt for loading or unloading a few passengers"
          surrogate := false }
      , { standard := "does not interfere with"
          concepts := ["drv.interaction.in_path_ahead", "rel.surface_gap"]
          params := ["p.loading_zone_approach_reach"]
          convention := "the halt interferes with a vehicle waiting for the zone where s lies in that vehicle's path ahead with the gap between their bodies at most p.loading_zone_approach_reach, about two curbside vehicle spaces"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_510
