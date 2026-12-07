/-
  NRS_484B_450_1n — NRS-484B-450-1n

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): 1. A person
    s2 (obligation): shall not stop, stand or park
    s3 (subject): a vehicle
    s4 (exception): except when necessary to avoid conflict with other traffic
    s5 (exception): or in compliance with law
    s6 (exception): or the directions of a police officer
    s7 (exception): or official traffic-control device
    s8 (boilerplate): in any of the following places:
    s9 (exception): (n) Except as otherwise provided in subsection 2,
    s10 (condition): within 5 feet of a public or private driveway;
    s11 (boilerplate): and
    s12 (exception): 2. The provisions of paragraph (n) of subsection 1 do not apply to a person operating a vehicle of the United States Postal Service
    s13 (exception): if the vehicle is being operated for the official business of the United States Postal Service.

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms [], derived ['drv.motion.at_rest', 'drv.motion.standing']
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['prim.closest_approach_distance', 'prim.closest_approach_within', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived ['drv.interaction.in_path_ahead']
    s6: atoms ['dev.governs', 'dev.human_direction', 'rel.occupies', 'st.travel_region'], derived []
    s7: atoms ['dev.governs', 'dev.railway_signal_or_gate', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.intersection', 'st.travel_region'], derived ['drv.position.halted_short_of_entrance_mark']
    s10: atoms ['st.driveway_or_alley_entrance', 'st.region_geometry'], derived []
    s12: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'ru.official_vehicle'], derived []

  How each span is written:
    s1, s3: the binder s is the subject (ru_subject) and of the aggregate DEF-NRS-484A-320::vehicle
      (its class; the s12 'vehicle' is the same aggregate, carried by the class).
    s2: the halt forbidden is s at rest or standing (drv_motion_at_rest, drv_motion_standing with
      p.halt_speed_tolerance); standing is a halt, so the disjunction reads as at rest.
    s4 (meets_duty): some road user o, not s, of DEF-NRS-484A-285::traffic, whose centre approaches
      s's within p.conflict_horizon to a closest-approach distance below p.conflict_clearance, or which
      lies in s's path ahead (drv_interaction_in_path_ahead) with the surface gap at most
      p.queue_standstill_gap.
    s5 (meets_duty): requiredBy halt s.
    s6 (meets_duty): a human_direction device of role police_officer, indication stop, governing a
      travel region s occupies.
    s7 (meets_duty): for some travel region c and intersection x, s is halted short of the entrance
      mark of c into x, and c is governed by a stop sign or by a traffic signal head displaying
      circular_red, red_arrow(any direction), flashing_red or circular_yellow; or a railway signal or
      gate showing lights flashing or gate lowering/down governs a travel region s occupies.
    s10 (condition): some driveway_or_alley_entrance region e of kind driveway, private_road or
      property, whose ground distance from s's body (st_region_geometry_distance) is at most 5 ft.
    s12, s13 (lifts_duty, negated in the applicability): s is an official vehicle (class atom
      ru_official_vehicle) of kind postal and the source declares fact.on_official_business for s.
      The class atom guards the kind attribute, which is unobserved on a road user of no official
      class.

  Literals the text states (each written through its Units constructor):
    s10: 5 ft — 5 feet

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_450_1n

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- s10: the literal 5 feet. -/
def fiveFeet : Term := .lit (Units.feet 5) .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s10: within 5 feet of a driveway (kind driveway, private_road or property; public or private). -/
def nearDriveway : Formula :=
  .existsRegion (.lit "driveway_or_alley_entrance") "e"
    (.and
      (.or (.atom "st_driveway_or_alley_entrance_kind" [.var "e", .lit "driveway"] [])
        (.or (.atom "st_driveway_or_alley_entrance_kind" [.var "e", .lit "private_road"] [])
             (.atom "st_driveway_or_alley_entrance_kind" [.var "e", .lit "property"] [])))
      (.cmp (.measure "st_region_geometry_distance" [vS, .var "e"]) .le fiveFeet))

/-- s12, s13: a vehicle of the Postal Service operated on its official business. -/
def postalOnBusiness : Formula :=
  .and (.atom "ru_official_vehicle" [vS] [])
    (.and (.atom "ru_official_vehicle_kind" [vS, .lit "postal"] [])
          (.fact "fact.on_official_business" [vS]))

/-- Applicability: s9 (exception, lifts_duty: negated): (n) Except as otherwise provided in subsection 2,; s10 (condition): within 5 feet of a public or private driveway;; s12 (exception, lifts_duty: negated): 2. The provisions of paragraph (n) of subsection 1 do not apply to a person operating a vehicle of the United States Postal Service; s13 (exception, lifts_duty: negated): if the vehicle is being operated for the official business of the United States Postal Service. -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.and nearDriveway (.not postalOnBusiness))

/-- s2: s stops, stands or parks. -/
def halted : Formula :=
  .or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
      (.derived "drv_motion_standing" [vS] [pHaltSpeedTolerance])

/-- s4: conflict with other traffic. -/
def conflict : Formula :=
  .existsUser "o"
    (.and (.not (.same (.var "o") vS))
      (.and (.atom "ru_aggregate" [.var "o", .lit "DEF-NRS-484A-285::traffic"] [])
        (.or
          (.and (.derived "prim_closest_approach_within" [vS, .var "o"] [pConflictHorizon])
                (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "o"] [pConflictHorizon])
                  .lt pConflictClearance))
          (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "o"] [])
                (.cmp (.measure "rel_surface_gap" [vS, .var "o"]) .le pQueueStandstillGap)))))

/-- s5: in compliance with law. -/
def law : Formula := .requiredBy .halt "s"

/-- s6: the directions of a police officer. -/
def police : Formula :=
  .existsDevice (.lit "human_direction") "h"
    (.and (.atom "dev_human_direction_role" [.var "h", .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [.var "h", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "rh"
          (.and (.atom "dev_governs" [.var "h", .var "rh"] [])
                (.atom "rel_occupies" [vS, .var "rh"] [])))))

/-- s7: a signal head displaying a halt indication. -/
def signalShowsHalt (d : Arg) : Formula :=
  .or (.atom "dev_traffic_signal_shows" [d, .lit "circular_red"] [])
    (.or (.atom "dev_traffic_signal_shows" [d, .lit "red_arrow(left)"] [])
      (.or (.atom "dev_traffic_signal_shows" [d, .lit "red_arrow(right)"] [])
        (.or (.atom "dev_traffic_signal_shows" [d, .lit "red_arrow(straight)"] [])
          (.or (.atom "dev_traffic_signal_shows" [d, .lit "red_arrow(u_turn)"] [])
            (.or (.atom "dev_traffic_signal_shows" [d, .lit "flashing_red"] [])
                 (.atom "dev_traffic_signal_shows" [d, .lit "circular_yellow"] []))))))

/-- s7: an official traffic-control device directing the halt. -/
def deviceDirects : Formula :=
  .or
    (.existsRegion (.lit "travel_region") "c"
      (.existsRegion (.lit "intersection") "x"
        (.and (.derived "drv_position_halted_short_of_entrance_mark" [vS, .var "c", .var "x"]
                [pHaltSpeedTolerance, pStopPointTolerance])
          (.or
            (.existsDevice (.lit "stop_sign") "ds" (.atom "dev_governs" [.var "ds", .var "c"] []))
            (.existsDevice (.lit "traffic_signal") "dt"
              (.and (.atom "dev_governs" [.var "dt", .var "c"] []) (signalShowsHalt (.var "dt"))))))))
    (.existsDevice (.lit "railway_signal_or_gate") "g"
      (.and
        (.or (.atom "dev_railway_signal_or_gate_lights" [.var "g", .lit "flashing"] [])
          (.or (.atom "dev_railway_signal_or_gate_gate" [.var "g", .lit "lowering"] [])
               (.atom "dev_railway_signal_or_gate_gate" [.var "g", .lit "down"] [])))
        (.existsRegion (.lit "travel_region") "rg"
          (.and (.atom "dev_governs" [.var "g", .var "rg"] [])
                (.atom "rel_occupies" [vS, .var "rg"] [])))))

/-- Obligation: s2 (obligation): shall not stop, stand or park; s4 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; s5 (exception, meets_duty: beside the duty): or in compliance with law; s6 (exception, meets_duty: beside the duty): or the directions of a police officer; s7 (exception, meets_duty: beside the duty): or official traffic-control device -/
def obligation : Formula :=
  .or (.not halted)
    (.or conflict (.or law (.or police deviceDirects)))

def rule : Rule :=
  { id := "NRS_484B_450_1n"
    laws := ["NRS-484B-450-1n"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := ["fact.on_official_business"]
    operationalizations := []
    residues := ["The words only point to subsection 2 of this same line, whose exception is carried here in full by s12 and s13; the pointer itself adds no condition, the duty being the same whether or not it is read."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_450_1n
