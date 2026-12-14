/-
  LVMC_11_52_130_A7 — LVMC-11-52-130-A7

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): (A) No person
    s2 (obligation): shall stop, stand or park
    s3 (subject): a vehicle
    s4 (exception): except when necessary to avoid conflict with other traffic
    s5 (exception): in compliance with law
    s6 (exception): or the directions of a police officer
    s7 (exception): or a traffic control device
    s8 (boilerplate): in any of the following places:
    s9 (condition): (7) In front of or within five feet of a public or private driveway
    s10 (exception): provided, however, that this provision does not apply to the parking of a vehicle
    s11 (exception): in or near a private driveway
    s12 (exception): by a person who owns or is in control of that driveway, or who is a family member or invitee of the person so owning or controlling the driveway
    s13 (exception): (B) The provisions of Paragraphs (1) and (7) of Subsection (A) of this Section do not apply to a United States Postal Service vehicle
    s14 (exception): while it is being operated on official business

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms [], derived ['drv.motion.at_rest']
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'rel.surface_gap', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.interaction.in_path_ahead']
    s6: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    s7: atoms ['dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate', 'dev.governs', 'rel.occupies', 'st.lane', 'st.travel_region', 'st.stop_line', 'st.crosswalk', 'st.entrance_of', 'st.lane_enters', 'st.intersection', 'st.railway_crossing', 'st.region_geometry'], derived []
    s9: atoms ['st.driveway_or_alley_entrance', 'st.region_geometry', 'prim.region_gap_along', 'rel.occupies', 'st.lane', 'st.travel_region'], derived []
    s10: atoms [], derived ['drv.motion.standing']
    s11: atoms ['st.driveway_or_alley_entrance'], derived []
    s13: atoms ['ru.official_vehicle'], derived []

  Literals the text states (each written through its Units constructor):
    s9: 5 ft — five feet

  No magnitude below is this file's own: parameters name the reading, literals are the text's.

  How each span is written:
    s1: `ru_subject s` in the applicability.
    s3: the class of s, `ru_aggregate s DEF-NRS-484A-320::vehicle`.
    s9: some driveway entrance d (quantifier kind driveway_or_alley_entrance) of kind driveway,
        private_road or property, at ground distance (st_region_geometry_distance) at most
        p.curbside_feature_reach from s's body, and with a gap along a carrier c
        (prim_region_gap_along s d c) at most five feet, c a travel region s occupies that is a
        lane (`st_lane c`), or any travel region where s occupies no lane (every lane l: not
        rel_occupies s l). Some such carrier suffices; one without a direction reads unknown.
    s10–s12: negated in the applicability on the same d: s standing (drv.motion.standing,
        p.halt_speed_tolerance), d recorded private, and fact.owner_or_invitee_of_region (s, d).
    s13–s14: negated in the applicability: s of class official_vehicle, of kind postal, with
        fact.on_official_business (s).
    s2: the duty is `not (drv.motion.at_rest s)` (p.halt_speed_tolerance); s4–s7 are disjoined
        beside it (meets_duty).
    s4: some road user t of the traffic aggregate, other than s, in s's path ahead
        (drv.interaction.in_path_ahead s t), with the body gap (rel_surface_gap, distance) at most
        p.queue_standstill_gap, or closing within p.conflict_horizon
        (prim_closest_approach_within) to a closest-approach distance below p.conflict_clearance.
    s5: `requiredBy halt s`.
    s6: some human direction h (role police_officer, indication stop) governing a travel region s
        occupies.
    s7: some travel region c s occupies, a lane, or where s occupies no lane one that is no
        intersection, with (a) a stop sign, or a signal head showing circular_red,
        circular_yellow, flashing_red, red_arrow(any) or yellow_arrow(any), governing c, and s's
        body within p.stop_point_tolerance of a stop line or crosswalk recorded as marking c's
        entrance, or, where every stop line and crosswalk is observed not to mark it, of the
        intersection c enters; or (b) a railway signal or gate (lights flashing, or gate lowering
        or down) governing c, and s's body within p.crossing_queue_reach of a railway crossing it
        does not overlap. The kind atoms (dev_stop_sign, st_stop_line, …) are repeated inside
        their quantifiers of the same kind.
  No choice beyond the record's own reading was made; no narrowing is declared.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_52_130_A7

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pCrossingQueueReach : Term := .param "p.crossing_queue_reach"
def pCurbsideFeatureReach : Term := .param "p.curbside_feature_reach"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- The literal of s9: "five feet". -/
def fiveFeet : Term := .lit (Units.feet 5) .metre

def occ (x r : String) : Formula := .atom "rel_occupies" [.var x, .var r] []
def dist (x r : String) : Term := .measure "st_region_geometry_distance" [.var x, .var r]
def noLaneOccupied (l : String) : Formula :=
  .forallRegion (.lit "lane") l (.not (occ "s" l))

/-- s1: the road user judged. -/
def subjectIsS : Formula := .atom "ru_subject" [vS] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s13, s14: a United States Postal Service vehicle operated on official business. -/
def postalOnBusiness : Formula :=
  .and (.atom "ru_official_vehicle" [vS] [])
    (.and (.atom "ru_official_vehicle_kind" [vS, .lit "postal"] [])
      (.fact "fact.on_official_business" [vS]))

/-- s9: driveway entrance `d` is a driveway (kind driveway, private_road or property). -/
def drivewayKind (d : String) : Formula :=
  .or (.atom "st_driveway_or_alley_entrance_kind" [.var d, .lit "driveway"] [])
    (.or (.atom "st_driveway_or_alley_entrance_kind" [.var d, .lit "private_road"] [])
      (.atom "st_driveway_or_alley_entrance_kind" [.var d, .lit "property"] []))

/-- s9: in front of or within five feet of `d`, measured along a carrier `c` s occupies (a lane;
    where s occupies no lane, another travel region). -/
def withinFiveFeetAlong (d : String) : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (occ "s" "c")
      (.and (.or (.atom "st_lane" [.var "c"] []) (noLaneOccupied "l"))
        (.cmp (.quantity "prim_region_gap_along" [vS, .var d, .var "c"] []) .le fiveFeet)))

/-- s10, s11, s12: s is parking, at the driveway `d` recorded private, by its owner, controller,
    a family member or an invitee. -/
def ownerParking (d : String) : Formula :=
  .and (.derived "drv_motion_standing" [vS] [pHaltSpeedTolerance])
    (.and (.atom "st_driveway_or_alley_entrance_private" [.var d] [])
      (.fact "fact.owner_or_invitee_of_region" [vS, .var d]))

/-- Applicability: s9 (condition): (7) In front of or within five feet of a public or private driveway; s10 (exception, lifts_duty: negated): provided, however, that this provision does not apply to the parking of a vehicle; s11 (exception, lifts_duty: negated): in or near a private driveway; s12 (exception, lifts_duty: negated): by a person who owns or is in control of that driveway, or who is a family member or invitee of the person so owning or controlling the driveway; s13 (exception, lifts_duty: negated): (B) The provisions of Paragraphs (1) and (7) of Subsection (A) of this Section do not apply to a United States Postal Service vehicle; s14 (exception, lifts_duty: negated): while it is being operated on official business -/
def applicability : Formula :=
  .and subjectIsS
    (.and (.not postalOnBusiness)
      (.existsRegion (.lit "driveway_or_alley_entrance") "d"
        (.and (drivewayKind "d")
          (.and (.cmp (dist "s" "d") .le pCurbsideFeatureReach)
            (.and (withinFiveFeetAlong "d")
              (.not (ownerParking "d")))))))

/-- s2: s halted. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- s4: to avoid conflict with other traffic. -/
def avoidConflict : Formula :=
  .existsUser "t"
    (.and (.atom "ru_aggregate" [.var "t", .lit "DEF-NRS-484A-285::traffic"] [])
      (.and (.not (.same (.var "t") vS))
        (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "t"] [])
          (.or (.cmp (.measure "rel_surface_gap" [vS, .var "t"]) .le pQueueStandstillGap)
            (.and (.derived "prim_closest_approach_within" [vS, .var "t"] [pConflictHorizon])
              (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "t"] [pConflictHorizon])
                .lt pConflictClearance))))))

/-- s5: in compliance with law — some rule requires s to halt here. -/
def requiredHalt : Formula := .requiredBy .halt "s"

/-- s6: the directions of a police officer. -/
def policeDirection : Formula :=
  .existsDevice (.lit "human_direction") "h"
    (.and (.atom "dev_human_direction" [.var "h"] [])
      (.and (.atom "dev_human_direction_role" [.var "h", .lit "police_officer"] [])
        (.and (.atom "dev_human_direction_indication" [.var "h", .lit "stop"] [])
          (.existsRegion (.lit "travel_region") "r"
            (.and (.atom "dev_governs" [.var "h", .var "r"] []) (occ "s" "r"))))))

def shows (g ind : String) : Formula := .atom "dev_traffic_signal_shows" [.var g, .lit ind] []

/-- s7: a signal head indication requiring a halt. -/
def haltIndication (g : String) : Formula :=
  .or (shows g "circular_red") (.or (shows g "circular_yellow") (.or (shows g "flashing_red")
    (.or (shows g "red_arrow(left)") (.or (shows g "red_arrow(right)")
    (.or (shows g "red_arrow(straight)") (.or (shows g "red_arrow(u_turn)")
    (.or (shows g "yellow_arrow(left)") (.or (shows g "yellow_arrow(right)")
    (.or (shows g "yellow_arrow(straight)") (shows g "yellow_arrow(u_turn)"))))))))))

/-- s7: a stop sign, or a signal head showing a halt indication, governs carrier `c`. -/
def haltDeviceGoverns (c : String) : Formula :=
  .or (.existsDevice (.lit "stop_sign") "g"
        (.and (.atom "dev_stop_sign" [.var "g"] []) (.atom "dev_governs" [.var "g", .var c] [])))
    (.existsDevice (.lit "traffic_signal") "g"
        (.and (.atom "dev_traffic_signal" [.var "g"] [])
          (.and (.atom "dev_governs" [.var "g", .var c] []) (haltIndication "g"))))

/-- s7: s's body lies at the place of the halt for carrier `c`: within the stop-point tolerance of a
    stop line or crosswalk marking c's entrance, or, where every stop line and crosswalk is observed
    not to mark it, of the intersection c enters. -/
def atHaltPlace (c : String) : Formula :=
  .or (.existsRegion (.lit "stop_line") "k"
        (.and (.atom "st_stop_line" [.var "k"] [])
          (.and (.atom "st_entrance_of" [.var "k", .var c] [])
            (.cmp (dist "s" "k") .le pStopPointTolerance))))
    (.or (.existsRegion (.lit "crosswalk") "w"
          (.and (.atom "st_crosswalk" [.var "w"] [])
            (.and (.atom "st_entrance_of" [.var "w", .var c] [])
              (.cmp (dist "s" "w") .le pStopPointTolerance))))
      (.and (.forallRegion (.lit "stop_line") "k" (.not (.atom "st_entrance_of" [.var "k", .var c] [])))
        (.and (.forallRegion (.lit "crosswalk") "w" (.not (.atom "st_entrance_of" [.var "w", .var c] [])))
          (.existsRegion (.lit "intersection") "i"
            (.and (.atom "st_intersection" [.var "i"] [])
              (.and (.atom "st_lane_enters" [.var c, .var "i"] [])
                (.cmp (dist "s" "i") .le pStopPointTolerance)))))))

/-- s7: a railway signal or gate showing a halt governs carrier `c`, and s's body lies within the
    queue reach of a railway crossing it does not overlap. -/
def railwayHalt (c : String) : Formula :=
  .and (.existsDevice (.lit "railway_signal_or_gate") "g"
        (.and (.atom "dev_railway_signal_or_gate" [.var "g"] [])
          (.and (.atom "dev_governs" [.var "g", .var c] [])
            (.or (.atom "dev_railway_signal_or_gate_lights" [.var "g", .lit "flashing"] [])
              (.or (.atom "dev_railway_signal_or_gate_gate" [.var "g", .lit "lowering"] [])
                (.atom "dev_railway_signal_or_gate_gate" [.var "g", .lit "down"] []))))))
    (.existsRegion (.lit "railway_crossing") "x"
      (.and (.atom "st_railway_crossing" [.var "x"] [])
        (.and (.cmp (dist "s" "x") .le pCrossingQueueReach) (.not (occ "s" "x")))))

/-- s7: a traffic control device directs s to halt: s's footprint overlaps a carrier `c` (a lane;
    where s overlaps no lane, another travel region that is no intersection) and (a) or (b) holds. -/
def deviceDirection : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (occ "s" "c")
      (.and (.or (.atom "st_lane" [.var "c"] [])
              (.and (noLaneOccupied "l") (.not (.atom "st_intersection" [.var "c"] []))))
        (.or (.and (haltDeviceGoverns "c") (atHaltPlace "c"))
          (railwayHalt "c"))))

/-- Obligation: s2 (obligation): shall stop, stand or park; s4 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; s5 (exception, meets_duty: beside the duty): in compliance with law; s6 (exception, meets_duty: beside the duty): or the directions of a police officer; s7 (exception, meets_duty: beside the duty): or a traffic control device -/
def obligation : Formula :=
  .or (.not atRest)
    (.or avoidConflict (.or requiredHalt (.or policeDirection deviceDirection)))

def rule : Rule :=
  { id := "LVMC_11_52_130_A7"
    laws := ["LVMC-11-52-130-A7"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    purposes := [.standingOrParking]
    facts := ["fact.owner_or_invitee_of_region", "fact.on_official_business"]
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_52_130_A7
