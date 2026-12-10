/-
  NRS_484B_450_1n — NRS-484B-450-1n

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 1.
    s2 (subject): A person
    s3 (obligation): shall not stop, stand or park
    s4 (subject): a vehicle
    s5 (exception): except when necessary to avoid conflict with other traffic
    s6 (exception): or in compliance with law
    s7 (exception): or the directions of a police officer
    s8 (exception): or official traffic-control device
    s9 (boilerplate): in any of the following places:
    s10 (boilerplate): (n)
    s11 (exception): Except as otherwise provided in subsection 2
    s12 (condition): within 5 feet of a public or private driveway
    s13 (boilerplate): and
    s14 (boilerplate): 2.
    s15 (exception): The provisions of paragraph (n) of subsection 1 do not apply to a person operating a vehicle of the United States Postal Service
    s16 (exception): if the vehicle is being operated for the official business of the United States Postal Service

  Elements (span → atoms, derived):
    s2: atoms ['ru.subject'], derived []
    s3: atoms [], derived ['drv.motion.at_rest']
    s4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s5: atoms ['prim.closest_approach_distance', 'prim.closest_approach_within', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived ['drv.interaction.in_path_ahead']
    s7: atoms ['dev.governs', 'dev.human_direction', 'rel.occupies', 'st.travel_region'], derived []
    s8: atoms ['dev.governs', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'st.lane_enters', 'st.region_geometry', 'st.stop_line', 'st.travel_region'], derived []
    s12: atoms ['st.driveway_or_alley_entrance', 'st.region_geometry'], derived []
    s15: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'ru.official_vehicle'], derived []

  How each is written:
    s2/s4: the binder s, class `ru_subject s ∧ ru_aggregate s DEF-NRS-484A-320::vehicle`: the
      judged road user, a member of the vehicle aggregate.
    s12 (applicability): some region d of kind driveway_or_alley_entrance whose kind attribute is
      driveway, private_road or property (alley left out, private attribute not read), with the
      ground distance from s's body to d (st_region_geometry_distance) at most the literal 5 ft.
    s11: residue only (pointing words).
    s15/s16 (lifts_duty, negated in the applicability): s carries ru.official_vehicle of kind
      postal and the source declares fact.on_official_business true for s.
    s3 (obligation): not drv.motion.at_rest s (p.halt_speed_tolerance).
    s5 (meets_duty): some road user u, not s, of the traffic aggregate, either in s's path ahead
      (drv.interaction.in_path_ahead s u) with rel.surface_gap (distance) at most
      p.queue_standstill_gap, or approaching s within p.conflict_horizon to a closest-approach
      centre distance below p.conflict_clearance.
    s6 (meets_duty): requiredBy halt s.
    s7 (meets_duty): a human_direction device of role police_officer and indication stop governs a
      travel region s occupies.
    s8 (meets_duty): a travel region c s occupies enters an intersection x (st_lane_enters c x), s
      does not occupy x, a stop sign or a traffic signal showing circular_red, red_arrow(any
      direction) or flashing_red governs c, and s's body is within p.stop_point_tolerance of a stop
      line or crosswalk recorded as marking c's entrance (st_entrance_of), or of x itself.
      `red_arrow` takes a direction in Core's spelling; the four directions are written as one
      disjunction of the same atom, which is the record's "a red_arrow".

  Literals the text states (each written through its Units constructor):
    s12: 5 ft — 5 feet

  No choice beyond the record's own reading was needed: no narrowing is declared.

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

/-- s12's literal: 5 feet. -/
def fiveFeet : Term := .lit (Units.feet 5) .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_subject" [vS] []) (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- The ground distance from s's body to region `r`. -/
def distTo (r : String) : Term := .measure "st_region_geometry_distance" [vS, .var r]

/-- s12: an entrance of kind driveway, private_road or property (an alley is no driveway). -/
def drivewayKind (d : String) : Formula :=
  .or (.atom "st_driveway_or_alley_entrance_kind" [.var d, .lit "driveway"] [])
    (.or (.atom "st_driveway_or_alley_entrance_kind" [.var d, .lit "private_road"] [])
      (.atom "st_driveway_or_alley_entrance_kind" [.var d, .lit "property"] []))

/-- s12: within 5 feet of a public or private driveway. -/
def nearDriveway : Formula :=
  .existsRegion (.lit "driveway_or_alley_entrance") "d"
    (.and (drivewayKind "d") (.cmp (distTo "d") .le fiveFeet))

/-- s15/s16: a Postal Service vehicle operated on its official business. -/
def postalOnBusiness : Formula :=
  .and (.atom "ru_official_vehicle" [vS] [])
    (.and (.atom "ru_official_vehicle_kind" [vS, .lit "postal"] [])
      (.fact "fact.on_official_business" [vS]))

/-- Applicability: s11 (exception, lifts_duty: negated): Except as otherwise provided in subsection 2; s12 (condition): within 5 feet of a public or private driveway; s15 (exception, lifts_duty: negated): The provisions of paragraph (n) of subsection 1 do not apply to a person operating a vehicle of the United States Postal Service; s16 (exception, lifts_duty: negated): if the vehicle is being operated for the official business of the United States Postal Service -/
def applicability : Formula := .and nearDriveway (.not postalOnBusiness)

/-- s3: the halt. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- s5: necessary to avoid conflict with other traffic. -/
def avoidConflict : Formula :=
  .existsUser "u"
    (.and (.not (.same (.var "u") vS))
      (.and (.atom "ru_aggregate" [.var "u", .lit "DEF-NRS-484A-285::traffic"] [])
        (.or
          (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "u"] [])
            (.cmp (.measure "rel_surface_gap" [vS, .var "u"]) .le pQueueStandstillGap))
          (.and (.derived "prim_closest_approach_within" [vS, .var "u"] [pConflictHorizon])
            (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "u"] [pConflictHorizon])
              .lt pConflictClearance)))))

/-- s6: in compliance with law. -/
def requiredByLaw : Formula := .requiredBy .halt "s"

/-- s7: the directions of a police officer. -/
def officerDirects : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (.atom "rel_occupies" [vS, .var "r"] [])
      (.existsDevice (.lit "human_direction") "h"
        (.and (.atom "dev_governs" [.var "h", .var "r"] [])
          (.and (.atom "dev_human_direction_role" [.var "h", .lit "police_officer"] [])
            (.atom "dev_human_direction_indication" [.var "h", .lit "stop"] [])))))

/-- s8: a signal head displaying a red indication. -/
def redShown (g : String) : Formula :=
  .or (.atom "dev_traffic_signal_shows" [.var g, .lit "circular_red"] [])
    (.or (.atom "dev_traffic_signal_shows" [.var g, .lit "red_arrow(left)"] [])
      (.or (.atom "dev_traffic_signal_shows" [.var g, .lit "red_arrow(right)"] [])
        (.or (.atom "dev_traffic_signal_shows" [.var g, .lit "red_arrow(straight)"] [])
          (.or (.atom "dev_traffic_signal_shows" [.var g, .lit "red_arrow(u_turn)"] [])
            (.atom "dev_traffic_signal_shows" [.var g, .lit "flashing_red"] [])))))

/-- s8: a stop sign, or a signal showing red, governs carrier c. -/
def deviceHalts (c : String) : Formula :=
  .or (.existsDevice (.lit "stop_sign") "g" (.atom "dev_governs" [.var "g", .var c] []))
    (.existsDevice (.lit "traffic_signal") "g"
      (.and (.atom "dev_governs" [.var "g", .var c] []) (redShown "g")))

/-- s8: s within the stop-point tolerance of a stop line or crosswalk marking c's entrance, or of x. -/
def atStopPoint (c x : String) : Formula :=
  .or (.existsRegion (.lit "stop_line") "l"
        (.and (.atom "st_entrance_of" [.var "l", .var c] []) (.cmp (distTo "l") .le pStopPointTolerance)))
    (.or (.existsRegion (.lit "crosswalk") "w"
          (.and (.atom "st_entrance_of" [.var "w", .var c] []) (.cmp (distTo "w") .le pStopPointTolerance)))
      (.cmp (distTo x) .le pStopPointTolerance))

/-- s8: an official traffic-control device requiring the halt there. -/
def deviceDirects : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (.atom "rel_occupies" [vS, .var "c"] [])
      (.existsRegion (.lit "intersection") "x"
        (.and (.atom "st_lane_enters" [.var "c", .var "x"] [])
          (.and (.not (.atom "rel_occupies" [vS, .var "x"] []))
            (.and (deviceHalts "c") (atStopPoint "c" "x"))))))

/-- Obligation: s3 (obligation): shall not stop, stand or park; s5 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; s6 (exception, meets_duty: beside the duty): or in compliance with law; s7 (exception, meets_duty: beside the duty): or the directions of a police officer; s8 (exception, meets_duty: beside the duty): or official traffic-control device -/
def obligation : Formula :=
  .or (.not atRest)
    (.or avoidConflict (.or requiredByLaw (.or officerDirects deviceDirects)))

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
    residues := ["The words only point to subsection 2, which this line supplies and this node carries on s15 and s16; the duty is the same whether or not these pointing words are read."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_450_1n
