/-
  LVMC_11_52_030_A — LVMC-11-52-030-A

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    g1 (boilerplate): The parking of
    g2 (subject): vehicles
    g3 (condition): is prohibited or restricted in certain zones as set forth in this Section
    g4 (condition): The location of such zones shall be established by posting appropriate signage or other durable markings, by painting curbs or the edges of road surfaces in accordance with the colors listed below, or by a combination thereof
    g5 (condition): (A) Red
    g6 (obligation): indicates no stopping, standing or parking
    g7 (condition): whether or not the vehicle is attended and whether or not the engine or motor is running
    g8 (boilerplate): subject to the following
    g9 (condition): (1) Except as provided in this Subsection, a curb or road surface edge which is painted red indicates no parking, whether or not accompanied by signage to that effect
    g10 (exception): (2) When the location is accompanied by signage which indicates that parking is limited to tour buses, shuttle buses and limos
    g11 (exception): those vehicles
    g12 (exception): may park for a period up to thirty minutes
    g13 (exception): for the loading or unloading of passengers
    g14 (exception): (3) When the location is accompanied by signage which indicates that parking is limited to RTC buses
    g15 (exception): those vehicles
    g16 (exception): may park for a period up to thirty minutes
    g17 (exception): for the loading or unloading of passengers
    g18 (exception): (4) Armored cars and emergency vehicles
    g19 (exception): may park at such locations
    g20 (exception): for the period necessary to conduct their business
    g21 (condition): whether or not there is accompanying signage so indicating
    g22 (exception): (5) At locations where a drop box for U.S. mail is adjacent to a curb or road surface painted red
    g23 (exception): a person may stop
    g24 (standard): for the period of time necessary to expeditiously deposit mail in such a drop box

  Elements (span → atoms, derived):
    g2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    g4: atoms ['st.curb_zone'], derived []
    g5: atoms ['st.curb_zone', 'rel.occupies'], derived []
    g6: atoms ['prim.closest_approach_within', 'prim.closest_approach_distance', 'dev.human_direction', 'dev.traffic_signal', 'dev.stop_sign', 'dev.governs', 'st.travel_region', 'rel.occupies'], derived ['drv.motion.at_rest', 'drv.motion.standing']
    g10: atoms ['st.curb_zone'], derived []
    g11: atoms ['ru.aggregate=DEF-LVMC-11-02-150::tour_bus', 'ru.aggregate=DEF-LVMC-11-02-150::shuttle_bus', 'ru.aggregate=DEF-LVMC-11-02-090::limo'], derived []
    g12: atoms [], derived ['drv.motion.at_rest']
    g13: atoms ['sig.door_open'], derived ['drv.motion.at_rest']
    g14: atoms ['st.curb_zone'], derived []
    g15: atoms ['ru.aggregate=DEF-LVMC-11-02-120::rtc_bus'], derived []
    g16: atoms [], derived ['drv.motion.at_rest']
    g17: atoms ['sig.door_open'], derived ['drv.motion.at_rest']
    g18: atoms ['ru.official_vehicle', 'ru.emergency_vehicle'], derived []
    g19: atoms ['rel.occupies', 'st.curb_zone'], derived ['drv.motion.at_rest']
    g22: atoms ['st.obstruction', 'st.region_geometry'], derived []
    g23: atoms [], derived ['drv.motion.at_rest']

  Literals the text states (each written through its Units constructor):
    g12: 30 min — thirty minutes
    g16: 30 min — thirty minutes

  How each span is written:
    g2: class of s, ru_aggregate(s, DEF-NRS-484A-320::vehicle).
    g4/g5: applicability, some curb_zone z (st_curb_zone) of colour red that s occupies (rel_occupies);
      the obligation quantifies over every curb_zone again with the same selection (rule 3c).
    g6: ¬drv_motion_at_rest(s) or one of the exceptions below; the excepted stopping (i) is
      at_rest ∧ ¬drv_motion_standing ∧ (conflict ∨ directed halt), conflict being some other road user t
      (¬same s t) with prim_closest_approach_within(s,t,horizon) and the closest-approach distance below
      p.conflict_clearance; directed halt some travel_region r s occupies governed (dev_governs) by a
      human_direction device of role police_officer indicating stop, a traffic_signal showing
      circular_red or flashing_red, or a stop_sign (st.travel_region is read as the quantifier's kind).
    g10–g13 (ii): ru_aggregate tour_bus ∨ shuttle_bus ∨ limo, st_curb_zone_kind z tour_bus_loading,
      at_rest, sinceRise(at_rest) ≤ 30 min, and `since at_rest (at_rest ∧ sig_door_open(s))` (a door,
      either side, open at some observation of the current halt).
    g14–g17 (iii): the same with ru_aggregate rtc_bus and kind bus_stop.
    g18–g20 (iv): (ru_official_vehicle ∧ kind armored_car) ∨ ru_emergency_vehicle, at rest on z
      (rel_occupies, st_curb_zone), and fact.business_call_at_region [s, z].
    g22–g24 (v): some obstruction o of kind mail_drop_box with st_region_geometry_distance(s, o) ≤
      p.mail_drop_box_reach, s at rest and sinceRise(at_rest) ≤ p.mail_deposit_stop_time.
  No choice beyond the record's reading was needed: no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_52_030_A

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pMailDepositStopTime : Term := .param "p.mail_deposit_stop_time"
def pMailDropBoxReach : Term := .param "p.mail_drop_box_reach"

def zeroMetres : Term := .lit Q.zero .metre

/-- g12/g16: the law's thirty minutes. -/
def thirtyMinutes : Term := .lit (Units.minutes 30) .second

def vZ : Arg := .var "z"
def vR : Arg := .var "r"
def vD : Arg := .var "d"
def vT : Arg := .var "t"
def vO : Arg := .var "o"

/-- drv.motion.at_rest(s). -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- drv.motion.standing(s). -/
def standing : Formula := .derived "drv_motion_standing" [vS] [pHaltSpeedTolerance]

/-- The time since drv.motion.at_rest(s) last became true. -/
def restTime : Term := .sinceRise atRest

/-- g5: z is a curb zone of colour red that s's footprint overlaps. -/
def onRedZone : Formula :=
  .and (.atom "st_curb_zone" [vZ] [])
    (.and (.atom "st_curb_zone_colour" [vZ, .lit "red"] [])
      (.atom "rel_occupies" [vS, vZ] []))

/-- g13/g17: a door of s open (either side) at some observation since it came to rest. -/
def doorOpenedSinceRest : Formula :=
  .since atRest (.and atRest (.atom "sig_door_open" [vS] []))

/-- g6 (i), conflict: some other road user t comes closest within the horizon below the clearance. -/
def conflict : Formula :=
  .existsUser "t"
    (.and (.not (.same vS vT))
      (.and (.derived "prim_closest_approach_within" [vS, vT] [pConflictHorizon])
        (.cmp (.quantity "prim_closest_approach_distance" [vS, vT] [pConflictHorizon]) .lt pConflictClearance)))

/-- g6 (i), directions: a police officer directing stop, a red or flashing red signal head, or a stop
    sign, governing a travel region s's footprint overlaps. -/
def directedHalt : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (.atom "rel_occupies" [vS, vR] [])
      (.or
        (.existsDevice (.lit "human_direction") "d"
          (.and (.atom "dev_governs" [vD, vR] [])
            (.and (.atom "dev_human_direction_role" [vD, .lit "police_officer"] [])
              (.atom "dev_human_direction_indication" [vD, .lit "stop"] []))))
        (.or
          (.existsDevice (.lit "traffic_signal") "d"
            (.and (.atom "dev_governs" [vD, vR] [])
              (.or (.atom "dev_traffic_signal_shows" [vD, .lit "circular_red"] [])
                (.atom "dev_traffic_signal_shows" [vD, .lit "flashing_red"] []))))
          (.existsDevice (.lit "stop_sign") "d"
            (.atom "dev_governs" [vD, vR] [])))))

/-- g6 (i): a halt that is an excepted stopping and no standing. -/
def exceptedStop : Formula :=
  .and atRest (.and (.not standing) (.or conflict directedHalt))

/-- g10–g13 (ii): tour bus, shuttle bus or limo at a tour_bus_loading zone, at rest at most thirty
    minutes, a door opened since it came to rest. -/
def tourBusLoading : Formula :=
  .and
    (.or (.atom "ru_aggregate" [vS, .lit "DEF-LVMC-11-02-150::tour_bus"] [])
      (.or (.atom "ru_aggregate" [vS, .lit "DEF-LVMC-11-02-150::shuttle_bus"] [])
        (.atom "ru_aggregate" [vS, .lit "DEF-LVMC-11-02-090::limo"] [])))
    (.and (.atom "st_curb_zone_kind" [vZ, .lit "tour_bus_loading"] [])
      (.and atRest
        (.and (.cmp restTime .le thirtyMinutes) doorOpenedSinceRest)))

/-- g14–g17 (iii): RTC bus at a bus_stop zone, at rest at most thirty minutes, a door opened since. -/
def rtcBusLoading : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-LVMC-11-02-120::rtc_bus"] [])
    (.and (.atom "st_curb_zone_kind" [vZ, .lit "bus_stop"] [])
      (.and atRest
        (.and (.cmp restTime .le thirtyMinutes) doorOpenedSinceRest)))

/-- g18–g20 (iv): an armored car or an emergency vehicle at rest on the zone while the source declares
    its business call at the zone. -/
def businessCall : Formula :=
  .and
    (.or (.and (.atom "ru_official_vehicle" [vS] [])
            (.atom "ru_official_vehicle_kind" [vS, .lit "armored_car"] []))
      (.atom "ru_emergency_vehicle" [vS] []))
    (.and atRest
      (.and (.atom "rel_occupies" [vS, vZ] [])
        (.and (.atom "st_curb_zone" [vZ] [])
          (.fact "fact.business_call_at_region" [vS, vZ]))))

/-- g22–g24 (v): a mail drop box within reach of s's body, s at rest no longer than the deposit time. -/
def mailDeposit : Formula :=
  .and
    (.existsRegion (.lit "obstruction") "o"
      (.and (.atom "st_obstruction" [vO] [])
        (.and (.atom "st_obstruction_kind" [vO, .lit "mail_drop_box"] [])
          (.cmp (.measure "st_region_geometry_distance" [vS, vO]) .le pMailDropBoxReach))))
    (.and atRest (.cmp restTime .le pMailDepositStopTime))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: g3 (condition): is prohibited or restricted in certain zones as set forth in this Section; g4 (condition): The location of such zones shall be established by posting appropriate signage or other durable markings, by painting curbs or the edges of road surfaces in accordance with the colors listed below, or by a combination thereof; g5 (condition): (A) Red; g7 (condition): whether or not the vehicle is attended and whether or not the engine or motor is running; g9 (condition): (1) Except as provided in this Subsection, a curb or road surface edge which is painted red indicates no parking, whether or not accompanied by signage to that effect; g21 (condition): whether or not there is accompanying signage so indicating -/
def applicability : Formula := .existsRegion (.lit "curb_zone") "z" onRedZone

/-- Obligation: g6 (obligation): indicates no stopping, standing or parking; g10 (exception, meets_duty: beside the duty): (2) When the location is accompanied by signage which indicates that parking is limited to tour buses, shuttle buses and limos; g11 (exception, meets_duty: beside the duty): those vehicles; g12 (exception, meets_duty: beside the duty): may park for a period up to thirty minutes; g13 (exception, meets_duty: beside the duty): for the loading or unloading of passengers; g14 (exception, meets_duty: beside the duty): (3) When the location is accompanied by signage which indicates that parking is limited to RTC buses; g15 (exception, meets_duty: beside the duty): those vehicles; g16 (exception, meets_duty: beside the duty): may park for a period up to thirty minutes; g17 (exception, meets_duty: beside the duty): for the loading or unloading of passengers; g18 (exception, meets_duty: beside the duty): (4) Armored cars and emergency vehicles; g19 (exception, meets_duty: beside the duty): may park at such locations; g20 (exception, meets_duty: beside the duty): for the period necessary to conduct their business; g22 (exception, meets_duty: beside the duty): (5) At locations where a drop box for U.S. mail is adjacent to a curb or road surface painted red; g23 (exception, meets_duty: beside the duty): a person may stop; g24 (standard): for the period of time necessary to expeditiously deposit mail in such a drop box -/
def obligation : Formula :=
  .forallRegion (.lit "curb_zone") "z"
    (.implies onRedZone
      (.or (.not atRest)
        (.or exceptedStop
          (.or tourBusLoading
            (.or rtcBusLoading
              (.or businessCall mailDeposit))))))

def rule : Rule :=
  { id := "LVMC_11_52_030_A"
    laws := ["LVMC-11-52-030-A"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := ["fact.business_call_at_region"]
    operationalizations :=
      [ { standard := "the period of time necessary to expeditiously deposit mail in the drop box"
          concepts := ["drv.motion.at_rest"]
          params := ["p.mail_deposit_stop_time"]
          convention := "Kerbside service dwell: the time since the vehicle came to rest is at most the time a driver needs to deposit mail in a curbside drop box from the window or by stepping out and returning (p.mail_deposit_stop_time); a longer halt is no expeditious deposit."
          surrogate := false } ]
    residues := ["The opening sentence announces that the section sets forth zones; the duty is that of item (A) and is the same whether or not these words are read.", "The words say the prohibition holds whatever the vehicle's attendance or engine state: the duty is the same whether or not the vehicle is attended or its engine runs.", "Item (1) restates for a red curb or road surface edge alone, with or without signage, the parking prohibition the obligation already carries for the red zone; the zone is read from its red colour whether or not signage accompanies it, so the duty is the same whether or not these words are read.", "The words say the armored-car and emergency-vehicle permission holds with or without signage: the permission is the same whether or not signage is present."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_52_030_A
