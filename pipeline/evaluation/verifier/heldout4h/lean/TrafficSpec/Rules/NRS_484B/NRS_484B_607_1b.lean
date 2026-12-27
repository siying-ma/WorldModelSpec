/-
  NRS_484B_607_1b — NRS-484B-607-1b

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (trigger): 1. Upon approaching any traffic incident
    s2 (subject): the driver of the approaching vehicle shall
    s3 (exception): in the absence of other direction given by a law enforcement officer
    s4 (obligation): (b) Proceed
    s5 (standard): with caution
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
    s4: atoms [], derived ['drv.motion.at_rest']
    s7: atoms ['ru.aggregate=DEF-NRS-484A-020::authorized_emergency_vehicle'], derived ['drv.motion.at_rest']
    s8: atoms ['sig.warning_lamp'], derived [], borrowing ['s9']
    s10: atoms ['ru.aggregate=DEF-NRS-484A-280::tow_car', 'sig.warning_lamp'], derived ['drv.motion.at_rest']
    s12: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'kin.speed', 'rel.same_direction', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic', 'sig.warning_lamp'], derived ['drv.motion.at_rest']
    s13: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'ru.disabled'], derived []

  Borrowed words (span → source: the words; no rule is composed, the elements naming the span carry them):
    s9: DEF-NRS-484A-480-3: at least one flashing red warning lamp visible from the front

  How each span is written:
    s2: the class of s, ru_aggregate s DEF-NRS-484A-320::vehicle.
    s1: some road user e other than s (existsUser "e", `.same` excludes s) with
        drv_interaction_ahead_within_travel_time s e (p.incident_approach_time), and a travel region r1
        s occupies and a travel region r2 e occupies both on one highway h (st_on_way r1 h, r2 h).
    s7–s9 (a): e of the authorized-emergency-vehicle aggregate, drv_motion_at_rest e, and
        sig_warning_lamp e red flashing front (the borrowed words of NRS 484A.480(3)).
    s10 (b): e of the tow-car aggregate, at rest, sig_warning_lamp e amber flashing or blue steady.
    s12 (h): e of the vehicle aggregate, at rest or slower than the flow, sig_warning_lamp e amber
        flashing. Slower than the flow: some o other than e of the traffic aggregate with
        rel_same_direction e o (p.following_heading_tolerance) and rel_surface_gap e o (the distance)
        at most p.traffic_flow_reach exists, and e's kin_speed is below the median kin_speed of all
        such o less p.traffic_flow_speed_shortfall; the existence conjunct makes it false where
        there is none.
    s11 (e): the node's residue of no scope; covered by (h).
    s13 (j): e of the vehicle aggregate with ru_disabled.
    The four incident limbs are joined by `or` inside the quantifier over e.
    s3 (lifts_duty): negated in the applicability: a device of kind human_direction with role
        police_officer governing (dev_governs) a travel region s occupies.
    s4/s5 (surrogate caution): s at rest, or kin_accel_longitudinal s ≤ −p.conflict_response_deceleration,
        or for every road user o other than s, not (prim_closest_approach_within s o
        p.conflict_horizon and prim_closest_approach_distance s o p.conflict_horizon <
        p.conflict_clearance).
  No reading beyond the record's was chosen: `narrowings` is empty.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_607_1b

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pConflictResponseDeceleration : Term := .param "p.conflict_response_deceleration"
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pIncidentApproachTime : Term := .param "p.incident_approach_time"
def pTrafficFlowReach : Term := .param "p.traffic_flow_reach"
def pTrafficFlowSpeedShortfall : Term := .param "p.traffic_flow_speed_shortfall"

def zeroMetres : Term := .lit Q.zero .metre

/-- The quantifier variables: `e` the incident road user, `o` another road user, `r1`/`r2`/`r3`
    travel regions, `h` a highway, `d` a person directing traffic. -/
def vE : Arg := .var "e"
def vO : Arg := .var "o"

def aggVehicle : Arg := .lit "DEF-NRS-484A-320::vehicle"
def aggEmergency : Arg := .lit "DEF-NRS-484A-020::authorized_emergency_vehicle"
def aggTowCar : Arg := .lit "DEF-NRS-484A-280::tow_car"
def aggTraffic : Arg := .lit "DEF-NRS-484A-285::traffic"

/-- `x` at rest (drv.motion.at_rest, p.halt_speed_tolerance). -/
def atRest (x : Arg) : Formula := .derived "drv_motion_at_rest" [x] [pHaltSpeedTolerance]

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, aggVehicle] []

/-- s1: e lies ahead of s within the distance s covers at its speed in p.incident_approach_time,
    and a travel region s occupies and one e occupies lie on one highway. -/
def approaching : Formula :=
  .and (.derived "drv_interaction_ahead_within_travel_time" [vS, vE] [pIncidentApproachTime])
    (.existsRegion (.lit "travel_region") "r1"
      (.and (.atom "rel_occupies" [vS, .var "r1"] [])
        (.existsRegion (.lit "travel_region") "r2"
          (.and (.atom "rel_occupies" [vE, .var "r2"] [])
            (.existsRegion (.lit "highway") "h"
              (.and (.atom "st_on_way" [.var "r1", .var "h"] [])
                    (.atom "st_on_way" [.var "r2", .var "h"] [])))))))

/-- s7–s9 (a): an authorized emergency vehicle at rest with a lit red flashing lamp facing front. -/
def incidentA : Formula :=
  .and (.atom "ru_aggregate" [vE, aggEmergency] [])
    (.and (atRest vE) (.atom "sig_warning_lamp" [vE, .lit "red", .lit "flashing", .lit "front"] []))

/-- s10 (b): a tow car at rest with a lit amber flashing lamp, or a blue steady lamp, or both. -/
def incidentB : Formula :=
  .and (.atom "ru_aggregate" [vE, aggTowCar] [])
    (.and (atRest vE)
      (.or (.atom "sig_warning_lamp" [vE, .lit "amber", .lit "flashing"] [])
           (.atom "sig_warning_lamp" [vE, .lit "blue", .lit "steady"] [])))

/-- s12: road user `o`, other than e, of the traffic aggregate, travelling e's way within
    p.traffic_flow_reach of e: a member of the flow e's speed is compared with. -/
def flowMember : Formula :=
  .and (.not (.same vO vE))
    (.and (.atom "ru_aggregate" [vO, aggTraffic] [])
      (.and (.atom "rel_same_direction" [vE, vO] [pFollowingHeadingTolerance])
            (.cmp (.measure "rel_surface_gap" [vE, vO]) .le pTrafficFlowReach)))

/-- s12: e slower than the normal flow of traffic: some flow member exists, and e's speed is below
    the median speed of the flow members less p.traffic_flow_speed_shortfall. -/
def slowerThanFlow : Formula :=
  .and (.existsUser "o" flowMember)
    (.cmp (.measure "kin_speed" [vE]) .lt
      (.sub (.aggregate .median "o" flowMember (.measure "kin_speed" [vO])) pTrafficFlowSpeedShortfall))

/-- s12 (h) (covering (e) of s11, a residue): a vehicle at rest or slower than the normal flow,
    with a lit amber flashing lamp. -/
def incidentH : Formula :=
  .and (.atom "ru_aggregate" [vE, aggVehicle] [])
    (.and (.or (atRest vE) slowerThanFlow)
          (.atom "sig_warning_lamp" [vE, .lit "amber", .lit "flashing"] []))

/-- s13 (j): a stalled vehicle. -/
def incidentJ : Formula :=
  .and (.atom "ru_aggregate" [vE, aggVehicle] []) (.atom "ru_disabled" [vE] [])

/-- s3 (lifts_duty): a police officer's direction governs a travel region s occupies. -/
def officerDirects : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [.var "d", .lit "police_officer"] [])
      (.existsRegion (.lit "travel_region") "r3"
        (.and (.atom "rel_occupies" [vS, .var "r3"] [])
              (.atom "dev_governs" [.var "d", .var "r3"] []))))

/-- Applicability: s1 (trigger): 1. Upon approaching any traffic incident; s3 (exception, lifts_duty: negated): in the absence of other direction given by a law enforcement officer; s7 (condition): (a) An authorized emergency vehicle which is stopped; s8 (condition): and is making use of flashing lights meeting the requirements of; s10 (condition): (b) A tow car which is stopped and is making use of flashing amber warning lights or lamps that emit nonflashing blue light, or both; s11 (condition): (e) A public utility vehicle which is stopped or moving at a speed slower than the normal flow of traffic and is making use of flashing amber warning lights; s12 (condition): (h) Any vehicle which is stopped or moving at a speed slower than the normal flow of traffic and is making use of flashing amber warning lights; s13 (condition): (j) A stalled vehicle -/
def applicability : Formula :=
  .and
    (.existsUser "e"
      (.and (.not (.same vS vE))
        (.and approaching
          (.or incidentA (.or incidentB (.or incidentH incidentJ))))))
    (.not officerDirects)

/-- s5: s comes into a serious conflict with road user `o`: their centres approach within
    p.conflict_horizon to a closest-approach distance below p.conflict_clearance. -/
def seriousConflict : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, vO] [pConflictHorizon])
       (.cmp (.quantity "prim_closest_approach_distance" [vS, vO] [pConflictHorizon]) .lt pConflictClearance)

/-- Obligation: s4 (obligation): (b) Proceed; s5 (standard): with caution -/
def obligation : Formula :=
  .or (atRest vS)
    (.or (.cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pConflictResponseDeceleration))
         (.forallUser "o" (.implies (.not (.same vS vO)) (.not seriousConflict))))

def rule : Rule :=
  { id := "NRS_484B_607_1b"
    laws := ["NRS-484B-607-1b"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "caution"
          concepts := ["drv.motion.at_rest", "kin.accel_longitudinal", "prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.conflict_horizon", "p.conflict_clearance", "p.conflict_response_deceleration", "p.halt_speed_tolerance"]
          convention := "traffic-conflict technique: s proceeds with caution where it comes into no serious conflict with any other road user (no closest approach of the two centres below p.conflict_clearance within p.conflict_horizon) unless it is at rest or decelerating at least p.conflict_response_deceleration, the deceleration that shows a response to the conflict"
          surrogate := true } ]
    residues := ["(e) “A public utility vehicle which is stopped or moving at a speed slower than the normal flow of traffic and is making use of flashing amber warning lights” adds no restriction and no extension: a public utility vehicle is a vehicle under DEF-NRS-484A-320 (“every device in, upon or by which any person or property is or may be transported or drawn upon a highway”; the run's reading admits the official-vehicle class as included in that aggregate), and (h) on s12 states the same conditions — stopped or slower than the normal flow, and flashing amber warning lights — for “Any vehicle”. Every road user (e) admits is admitted by (h), so the duty is the same whether or not the words of (e) hold; reading ru.official_vehicle kind utility could decide nothing on any consistent trace."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := true
    abstractions := ["equipment_specification_of_observed_use"] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_607_1b
