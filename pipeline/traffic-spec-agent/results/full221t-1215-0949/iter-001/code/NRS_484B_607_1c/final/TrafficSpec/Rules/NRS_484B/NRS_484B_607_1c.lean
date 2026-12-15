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
    s11: atoms ['ru.official_vehicle', 'kin.speed', 'rel.same_direction', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic', 'sig.warning_lamp'], derived ['drv.motion.at_rest']
    s12: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'kin.speed', 'rel.same_direction', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic', 'sig.warning_lamp'], derived ['drv.motion.at_rest']
    s13: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'ru.disabled'], derived []

  Borrowed words (span → source: the words; no rule is composed, the elements naming the span carry them):
    s9: DEF-NRS-484A-480-3: at least one flashing red warning lamp visible from the front

  How each is written:
    s1: some road user e ≠ s with drv_interaction_ahead_within_travel_time(s, e; p.incident_approach_time),
        and some highway h with a travel region s occupies and a travel region e occupies both on h.
    s2: the class of s, ru_aggregate(s, DEF-NRS-484A-320::vehicle).
    s3 (lifts_duty): negated in the applicability: some human_direction device of role police_officer
        governing a travel region s occupies.
    s7–s9 (a): e of the emergency-vehicle aggregate, at rest, sig_warning_lamp(e, red, flashing, front).
    s10 (b): e of the tow-car aggregate, at rest, lamp amber/flashing or blue/steady.
    s11/s12 (e)/(h): (official vehicle of kind utility, or of the vehicle aggregate), and (at rest or
        slower than the flow), and lamp amber/flashing; slower = some flow member exists and e's speed
        is below the median speed of the flow members less p.traffic_flow_speed_shortfall, a flow
        member being a road user ≠ e of the traffic aggregate with rel_same_direction(e, ·) and the
        surface gap (distance) from e at most p.traffic_flow_reach. The subject itself counts in the
        flow where it qualifies (the record excludes only e).
    s13 (j): e of the vehicle aggregate and ru_disabled.
    s4/s5: s at rest, or for every road user u ≠ s in s's path ahead, v·t_pr + v·v/(d + d) ≤ the
        surface gap (distance) from s to u, d selected by Term.cond (ice, else wet, else dry).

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

/-- The incident road user and the quantifier variables. -/
def vE : Arg := .var "e"

def aggVehicle : String := "DEF-NRS-484A-320::vehicle"
def aggEmergency : String := "DEF-NRS-484A-020::authorized_emergency_vehicle"
def aggTowCar : String := "DEF-NRS-484A-280::tow_car"
def aggTraffic : String := "DEF-NRS-484A-285::traffic"

def isAgg (x : Arg) (id : String) : Formula := .atom "ru_aggregate" [x, .lit id] []
def atRest (x : Arg) : Formula := .derived "drv_motion_at_rest" [x] [pHaltSpeedTolerance]
def speedOf (x : Arg) : Term := .measure "kin_speed" [x]

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := isAgg vS aggVehicle

/-- s1: e lies ahead of s within the distance s covers in p.incident_approach_time, and a travel
    region s occupies and one e occupies lie on one highway. -/
def approaches : Formula :=
  .and (.derived "drv_interaction_ahead_within_travel_time" [vS, vE] [pIncidentApproachTime])
    (.existsRegion (.lit "highway") "h"
      (.and
        (.existsRegion (.lit "travel_region") "rs"
          (.and (.atom "rel_occupies" [vS, .var "rs"] []) (.atom "st_on_way" [.var "rs", .var "h"] [])))
        (.existsRegion (.lit "travel_region") "re"
          (.and (.atom "rel_occupies" [vE, .var "re"] []) (.atom "st_on_way" [.var "re", .var "h"] [])))))

/-- s7–s9 (a): an authorized emergency vehicle, at rest, with a lit red flashing lamp facing front. -/
def incidentA : Formula :=
  .and (isAgg vE aggEmergency)
    (.and (atRest vE) (.atom "sig_warning_lamp" [vE, .lit "red", .lit "flashing", .lit "front"] []))

/-- s10 (b): a tow car, at rest, with a lit amber flashing lamp or a lit blue steady lamp, or both. -/
def incidentB : Formula :=
  .and (isAgg vE aggTowCar)
    (.and (atRest vE)
      (.or (.atom "sig_warning_lamp" [vE, .lit "amber", .lit "flashing"] [])
           (.atom "sig_warning_lamp" [vE, .lit "blue", .lit "steady"] [])))

/-- s11/s12: road user `o` (≠ e) belongs to the traffic flow e is compared with. -/
def flowMember (o : String) : Formula :=
  .and (.not (.same (.var o) vE))
    (.and (isAgg (.var o) aggTraffic)
      (.and (.atom "rel_same_direction" [vE, .var o] [pFollowingHeadingTolerance])
            (.cmp (.measure "rel_surface_gap" [vE, .var o]) .le pTrafficFlowReach)))

/-- s11/s12: e moves slower than the normal flow of traffic: below the median speed of the flow less
    the shortfall; false where there is no flow. -/
def slowerThanFlow : Formula :=
  .and (.existsUser "o" (flowMember "o"))
    (.cmp (speedOf vE) .lt
      (.sub (.aggregate .median "q" (flowMember "q") (speedOf (.var "q"))) pTrafficFlowSpeedShortfall))

/-- s11 (e) / s12 (h): a public utility vehicle or any vehicle, at rest or slower than the normal
    flow, with a lit amber flashing lamp. -/
def incidentEH : Formula :=
  .and
    (.or (.and (.atom "ru_official_vehicle" [vE] []) (.atom "ru_official_vehicle_kind" [vE, .lit "utility"] []))
         (isAgg vE aggVehicle))
    (.and (.or (atRest vE) slowerThanFlow)
          (.atom "sig_warning_lamp" [vE, .lit "amber", .lit "flashing"] []))

/-- s13 (j): a stalled vehicle. -/
def incidentJ : Formula := .and (isAgg vE aggVehicle) (.atom "ru_disabled" [vE] [])

def trafficIncident : Formula := .or incidentA (.or incidentB (.or incidentEH incidentJ))

/-- s3 (lifts_duty): a police officer's direction governs a travel region s occupies. -/
def officerDirects : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [.var "d", .lit "police_officer"] [])
      (.existsRegion (.lit "travel_region") "rd"
        (.and (.atom "rel_occupies" [vS, .var "rd"] []) (.atom "dev_governs" [.var "d", .var "rd"] []))))

/-- Applicability: s1 (trigger): 1. Upon approaching any traffic incident; s3 (exception, lifts_duty: negated): in the absence of other direction given by a law enforcement officer; s7 (condition): (a) An authorized emergency vehicle which is stopped; s8 (condition): and is making use of flashing lights meeting the requirements of; s10 (condition): (b) A tow car which is stopped and is making use of flashing amber warning lights or lamps that emit nonflashing blue light, or both; s11 (condition): (e) A public utility vehicle which is stopped or moving at a speed slower than the normal flow of traffic and is making use of flashing amber warning lights; s12 (condition): (h) Any vehicle which is stopped or moving at a speed slower than the normal flow of traffic and is making use of flashing amber warning lights; s13 (condition): (j) A stalled vehicle -/
def applicability : Formula :=
  .and (.existsUser "e" (.and (.not (.same vS vE)) (.and approaches trafficIncident)))
       (.not officerDirects)

/-- s4: the deceleration the surface allows (ice, else wet, else dry). -/
def deceleration : Term :=
  .cond (.atom "env_ice_or_snow" [] []) pStoppingDecelerationIce
    (.cond (.atom "env_wet_road" [] []) pStoppingDecelerationWet pStoppingDecelerationDry)

/-- s4: the stopping distance of s: v·t_pr + v·v / (2·d). -/
def stoppingDistance : Term :=
  .add (.mul (speedOf vS) pPerceptionReactionTime)
       (.div (.mul (speedOf vS) (speedOf vS)) (.add deceleration deceleration))

/-- Obligation: s4 (standard): (c) Be prepared; s5 (obligation): to stop; and -/
def obligation : Formula :=
  .or (atRest vS)
    (.forallUser "u"
      (.implies
        (.and (.not (.same (.var "u") vS)) (.derived "drv_interaction_in_path_ahead" [vS, .var "u"] []))
        (.cmp stoppingDistance .le (.measure "rel_surface_gap" [vS, .var "u"]))))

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
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := true
    abstractions := ["equipment_specification_of_observed_use"] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_607_1c
