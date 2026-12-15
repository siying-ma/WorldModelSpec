/-
  NRS_484B_607_1c — NRS-484B-607-1c

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (trigger): 1. Upon approaching any traffic incident
    s2 (subject): the driver of the approaching vehicle shall
    s3 (exception): in the absence of other direction given by a law enforcement officer
    s4 (standard): (c) Be prepared
    s5 (obligation): to stop; and
    s6 (boilerplate): 3. As used in this section, “traffic incident” means:
    s7 (condition): (a) An authorized emergency vehicle which is stopped
    s8 (condition): and is making use of flashing lights meeting the requirements of
    s9 (reference): subsection 3 of NRS 484A.480 [DEF-NRS-484A-480-3]
    s10 (condition): (b) A tow car which is stopped and is making use of flashing amber warning lights or lamps that emit nonflashing blue light, or both
    s11 (condition): (e) A public utility vehicle which is stopped or moving at a speed slower than the normal flow of traffic and is making use of flashing amber warning lights
    s12 (condition): (h) Any vehicle which is stopped or moving at a speed slower than the normal flow of traffic and is making use of flashing amber warning lights
    s13 (condition): (j) A stalled vehicle

  Elements (span → atoms, derived):
    s1: atoms ['rel.occupies', 'st.on_way', 'st.highway', 'st.travel_region'], derived ['drv.interaction.ahead_within_travel_time']
    s2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s3: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    s5: atoms [], derived ['drv.motion.at_rest']
    s7: atoms ['ru.aggregate=DEF-NRS-484A-020::authorized_emergency_vehicle'], derived ['drv.motion.at_rest']
    s8: atoms ['sig.warning_lamp'], derived [], borrowing ['s9']
    s10: atoms ['ru.aggregate=DEF-NRS-484A-280::tow_car', 'sig.warning_lamp'], derived ['drv.motion.at_rest']
    s12: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'kin.speed', 'rel.same_direction', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic', 'sig.warning_lamp'], derived ['drv.motion.at_rest']
    s13: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'ru.disabled'], derived []

  Borrowed words (span → source: the words; no rule is composed, the elements naming the span carry them):
    s9: DEF-NRS-484A-480-3: at least one flashing red warning lamp visible from the front

  How each is written:
    s2: the binder class, ru_aggregate s "DEF-NRS-484A-320::vehicle".
    s1: some road user e other than s with drv_interaction_ahead_within_travel_time(s, e;
        p.incident_approach_time), and a travel_region s occupies and a travel_region e occupies
        both st_on_way one highway region (quantifiers over the kinds travel_region and highway).
    s3 (lifts_duty): negated in the applicability: some human_direction device of role
        police_officer that dev_governs a travel_region s occupies.
    s7–s9 (a): e of DEF-NRS-484A-020::authorized_emergency_vehicle, drv_motion_at_rest
        (p.halt_speed_tolerance), sig_warning_lamp red flashing front.
    s10 (b): e of DEF-NRS-484A-280::tow_car, at rest, sig_warning_lamp amber flashing or blue steady.
    s12 (h), carrying s11: e of the vehicle aggregate, at rest or slower than the flow, and
        sig_warning_lamp amber flashing. Slower than the flow: some flow member exists, and e's
        kin_speed < median kin_speed of the flow members − p.traffic_flow_speed_shortfall; a flow
        member is a road user other than e of DEF-NRS-484A-285::traffic with rel_same_direction to
        e (p.following_heading_tolerance) and rel_surface_gap(e, ·) ≤ p.traffic_flow_reach.
    s13 (j): e of the vehicle aggregate with ru_disabled.
    s4/s5 (obligation, surrogate): s at rest, or for every road user o other than s with
        drv_interaction_in_path_ahead(s, o): v·p.perception_reaction_time + v·v / (d + d) ≤
        rel_surface_gap(s, o), v = kin_speed s, d = Term.cond env_ice_or_snow ice
        (Term.cond env_wet_road wet dry). "Twice d" is written d + d: no literal 2 is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_607_1c

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pIncidentApproachTime : Term := .param "p.incident_approach_time"
def pPerceptionReactionTime : Term := .param "p.perception_reaction_time"
def pStoppingDecelerationDry : Term := .param "p.stopping_deceleration_dry"
def pStoppingDecelerationIce : Term := .param "p.stopping_deceleration_ice"
def pStoppingDecelerationWet : Term := .param "p.stopping_deceleration_wet"
def pTrafficFlowReach : Term := .param "p.traffic_flow_reach"
def pTrafficFlowSpeedShortfall : Term := .param "p.traffic_flow_speed_shortfall"

def zeroMetres : Term := .lit Q.zero .metre

/-- Quantified road users: `e` the traffic incident, `o` a road user of the flow (s12) or in the
    path ahead (s4). -/
def vE : Arg := .var "e"
def vO : Arg := .var "o"
def vF : Arg := .var "f"

def agg (x : Arg) (id : String) : Formula := .atom "ru_aggregate" [x, .lit id] []

/-- drv.motion.at_rest of a road user, tolerance p.halt_speed_tolerance. -/
def atRest (x : Arg) : Formula := .derived "drv_motion_at_rest" [x] [pHaltSpeedTolerance]

/-- Class of `s` (s2): ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := agg vS "DEF-NRS-484A-320::vehicle"

/-- s1: e lies ahead of s within the distance s covers in p.incident_approach_time, and a travel
    region s occupies and one e occupies lie on one highway. -/
def approaching : Formula :=
  .and (.derived "drv_interaction_ahead_within_travel_time" [vS, vE] [pIncidentApproachTime])
    (.existsRegion (.lit "travel_region") "rs"
      (.and (.atom "rel_occupies" [vS, .var "rs"] [])
        (.existsRegion (.lit "travel_region") "re"
          (.and (.atom "rel_occupies" [vE, .var "re"] [])
            (.existsRegion (.lit "highway") "h"
              (.and (.atom "st_on_way" [.var "rs", .var "h"] [])
                    (.atom "st_on_way" [.var "re", .var "h"] [])))))))

/-- s7–s9 (a): an authorized emergency vehicle at rest showing a lit red flashing lamp facing front. -/
def incidentA : Formula :=
  .and (agg vE "DEF-NRS-484A-020::authorized_emergency_vehicle")
    (.and (atRest vE) (.atom "sig_warning_lamp" [vE, .lit "red", .lit "flashing", .lit "front"] []))

/-- s10 (b): a tow car at rest showing a lit amber flashing lamp, or a blue steady one, or both. -/
def incidentB : Formula :=
  .and (agg vE "DEF-NRS-484A-280::tow_car")
    (.and (atRest vE)
      (.or (.atom "sig_warning_lamp" [vE, .lit "amber", .lit "flashing"] [])
           (.atom "sig_warning_lamp" [vE, .lit "blue", .lit "steady"] [])))

/-- s12: a road user `x` of the traffic flow e's speed is compared with: traffic other than e,
    travelling e's way, its body within p.traffic_flow_reach of e's. -/
def flowMember (x : Arg) : Formula :=
  .and (.not (.same x vE))
    (.and (agg x "DEF-NRS-484A-285::traffic")
      (.and (.atom "rel_same_direction" [vE, x] [pFollowingHeadingTolerance])
            (.cmp (.measure "rel_surface_gap" [vE, x]) .le pTrafficFlowReach)))

/-- s12: e slower than the normal flow of traffic: some flow member exists, and e's speed is below
    the median speed of the flow members less p.traffic_flow_speed_shortfall. -/
def slowerThanFlow : Formula :=
  .and (.existsUser "o" (flowMember vO))
    (.cmp (.measure "kin_speed" [vE]) .lt
      (.sub (.aggregate .median "f" (flowMember vF) (.measure "kin_speed" [vF]))
            pTrafficFlowSpeedShortfall))

/-- s12 (h), carrying s11 (e): a vehicle at rest or slower than the flow, showing a lit amber
    flashing lamp. -/
def incidentH : Formula :=
  .and (agg vE "DEF-NRS-484A-320::vehicle")
    (.and (.or (atRest vE) slowerThanFlow)
          (.atom "sig_warning_lamp" [vE, .lit "amber", .lit "flashing"] []))

/-- s13 (j): a stalled vehicle. -/
def incidentJ : Formula :=
  .and (agg vE "DEF-NRS-484A-320::vehicle") (.atom "ru_disabled" [vE] [])

def trafficIncident : Formula :=
  .or incidentA (.or incidentB (.or incidentH incidentJ))

/-- s3 (lifts_duty): a police officer's direction governs a travel region s occupies. -/
def officerDirects : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [.var "d", .lit "police_officer"] [])
      (.existsRegion (.lit "travel_region") "rd"
        (.and (.atom "rel_occupies" [vS, .var "rd"] [])
              (.atom "dev_governs" [.var "d", .var "rd"] []))))

/-- Applicability: s1 (trigger): 1. Upon approaching any traffic incident; s3 (exception, lifts_duty: negated): in the absence of other direction given by a law enforcement officer; s7 (condition): (a) An authorized emergency vehicle which is stopped; s8 (condition): and is making use of flashing lights meeting the requirements of; s10 (condition): (b) A tow car which is stopped and is making use of flashing amber warning lights or lamps that emit nonflashing blue light, or both; s11 (condition): (e) A public utility vehicle which is stopped or moving at a speed slower than the normal flow of traffic and is making use of flashing amber warning lights; s12 (condition): (h) Any vehicle which is stopped or moving at a speed slower than the normal flow of traffic and is making use of flashing amber warning lights; s13 (condition): (j) A stalled vehicle -/
def applicability : Formula :=
  .and (.not officerDirects)
    (.existsUser "e" (.and (.not (.same vS vE)) (.and approaching trafficIncident)))

/-- s4: the deceleration the surface allows (ice, else wet, else dry). -/
def deceleration : Term :=
  .cond (.atom "env_ice_or_snow" [] []) pStoppingDecelerationIce
    (.cond (.atom "env_wet_road" [] []) pStoppingDecelerationWet pStoppingDecelerationDry)

/-- s4: s's stopping distance, v·p.perception_reaction_time + v·v / (2·d). -/
def stoppingDistance : Term :=
  let v : Term := .measure "kin_speed" [vS]
  .add (.mul v pPerceptionReactionTime) (.div (.mul v v) (.add deceleration deceleration))

/-- Obligation: s4 (standard): (c) Be prepared; s5 (obligation): to stop; and -/
def obligation : Formula :=
  .or (atRest vS)
    (.forallUser "o"
      (.implies (.and (.not (.same vS vO)) (.derived "drv_interaction_in_path_ahead" [vS, vO] []))
        (.cmp stoppingDistance .le (.measure "rel_surface_gap" [vS, vO]))))

def rule : Rule :=
  { id := "NRS_484B_607_1c"
    laws := ["NRS-484B-607-1c"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "prepared to stop"
          concepts := ["drv.interaction.in_path_ahead", "env.ice_or_snow", "env.wet_road", "kin.speed", "rel.surface_gap"]
          params := ["p.perception_reaction_time", "p.stopping_deceleration_dry", "p.stopping_deceleration_wet", "p.stopping_deceleration_ice"]
          convention := "stopping-sight-distance model: a vehicle is prepared to stop where its stopping distance, its speed times p.perception_reaction_time plus its speed squared over twice the deceleration the surface allows (p.stopping_deceleration_ice where env.ice_or_snow, else p.stopping_deceleration_wet where env.wet_road, else p.stopping_deceleration_dry), is at most the gap (rel.surface_gap) to every road user lying in its path ahead (drv.interaction.in_path_ahead)"
          surrogate := true } ]
    residues := ["(e) “A public utility vehicle which is stopped or moving at a speed slower than the normal flow of traffic and is making use of flashing amber warning lights” states exactly the conditions of (h) on s12 for a narrower class: a public utility vehicle is a motor vehicle and so a vehicle under DEF-NRS-484A-320 (the run's reading counts ru.official_vehicle as an included class of ru.aggregate=DEF-NRS-484A-320::vehicle), so every road user that (e) makes a traffic incident is already one under (h). The duty is the same whether or not the words of s11 hold; they add no restriction and are carried by s12's reading."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := true
    abstractions := ["equipment_specification_of_observed_use"] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_607_1c
