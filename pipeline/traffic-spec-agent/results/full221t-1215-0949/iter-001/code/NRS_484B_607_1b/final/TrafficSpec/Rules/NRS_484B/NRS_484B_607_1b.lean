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
    s11: atoms ['ru.official_vehicle', 'kin.speed', 'rel.same_direction', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic', 'sig.warning_lamp'], derived ['drv.motion.at_rest']
    s12: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'kin.speed', 'rel.same_direction', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic', 'sig.warning_lamp'], derived ['drv.motion.at_rest']
    s13: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'ru.disabled'], derived []

  Borrowed words (span → source: the words; no rule is composed, the elements naming the span carry them):
    s9: DEF-NRS-484A-480-3: at least one flashing red warning lamp visible from the front

  How each is written:
    s2: the class of s, ru_aggregate s "DEF-NRS-484A-320::vehicle".
    s1: some road user e other than s with drv_interaction_ahead_within_travel_time s e
        (p.incident_approach_time), and some highway w with a travel region s occupies and a
        travel region e occupies both on w (rel_occupies, st_on_way).
    s7, s8 (s9): e of the authorized-emergency-vehicle aggregate, at rest (p.halt_speed_tolerance),
        sig_warning_lamp e red flashing front.
    s10: e of the tow-car aggregate, at rest, sig_warning_lamp amber flashing or blue steady.
    s11: ru_official_vehicle e with kind utility; s12: e of the vehicle aggregate; either at rest
        or slower than the flow, and sig_warning_lamp amber flashing. Slower than the flow: some
        road user o ≠ e of the traffic aggregate with rel_same_direction e o
        (p.following_heading_tolerance) and rel_surface_gap e o ≤ p.traffic_flow_reach, and
        kin_speed e < median kin_speed of all such o − p.traffic_flow_speed_shortfall.
    s13: e of the vehicle aggregate and ru_disabled.
    s3 (lifts_duty): negated in the applicability: a human_direction device of role
        police_officer governing a travel region s occupies.
    s4, s5 (surrogate): s at rest, or kin_accel_longitudinal s ≤ −p.conflict_response_deceleration,
        or for every road user o other than s, not (prim_closest_approach_within s o
        p.conflict_horizon and prim_closest_approach_distance s o p.conflict_horizon <
        p.conflict_clearance).
  No choice beyond the record's was made; no narrowing is declared.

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

/-- The admitted aggregates the node claims. -/
def aggVehicle : String := "DEF-NRS-484A-320::vehicle"
def aggEmergency : String := "DEF-NRS-484A-020::authorized_emergency_vehicle"
def aggTowCar : String := "DEF-NRS-484A-280::tow_car"
def aggTraffic : String := "DEF-NRS-484A-285::traffic"

/-- `x` is a member of the aggregate `id` (ru.aggregate). -/
def member (x : String) (id : String) : Formula := .atom "ru_aggregate" [.var x, .lit id] []

/-- drv.motion.at_rest of `x`, tolerance p.halt_speed_tolerance. -/
def atRest (x : String) : Formula := .derived "drv_motion_at_rest" [.var x] [pHaltSpeedTolerance]

/-- A lit sig.warning_lamp of `x` of the colour and mode named. -/
def lamp (x colour mode : String) : Formula := .atom "sig_warning_lamp" [.var x, .lit colour, .lit mode] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := member "s" aggVehicle

/-- s1: the travel regions `x` and `y` occupy lie on one highway `w`. -/
def onOneHighway (x y : String) : Formula :=
  .existsRegion (.lit "highway") "w"
    (.and
      (.existsRegion (.lit "travel_region") "rx"
        (.and (.atom "rel_occupies" [.var x, .var "rx"] []) (.atom "st_on_way" [.var "rx", .var "w"] [])))
      (.existsRegion (.lit "travel_region") "ry"
        (.and (.atom "rel_occupies" [.var y, .var "ry"] []) (.atom "st_on_way" [.var "ry", .var "w"] []))))

/-- s11, s12: `e` moves slower than the normal flow of traffic: some road user `o` other than `e`
    of the traffic aggregate travels `e`'s way (rel.same_direction) within p.traffic_flow_reach of
    it (rel.surface_gap), and `e`'s speed is below the median speed of every such road user less
    p.traffic_flow_speed_shortfall; false where there is none. -/
def flowMember (e o : String) : Formula :=
  .and (.not (.same (.var o) (.var e)))
    (.and (member o aggTraffic)
      (.and (.atom "rel_same_direction" [.var e, .var o] [pFollowingHeadingTolerance])
        (.cmp (.measure "rel_surface_gap" [.var e, .var o]) .le pTrafficFlowReach)))

def slowerThanFlow (e : String) : Formula :=
  .and (.existsUser "o" (flowMember e "o"))
    (.cmp (.measure "kin_speed" [.var e]) .lt
      (.sub (.aggregate .median "f" (flowMember e "f") (.measure "kin_speed" [.var "f"]))
        pTrafficFlowSpeedShortfall))

/-- s6–s13: `e` is a traffic incident. -/
def trafficIncident (e : String) : Formula :=
  -- (a) s7, s8 (borrowing s9): an authorized emergency vehicle, stopped, a flashing red lamp visible from the front
  .or (.and (member e aggEmergency)
        (.and (atRest e) (.atom "sig_warning_lamp" [.var e, .lit "red", .lit "flashing", .lit "front"] [])))
  -- (b) s10: a tow car, stopped, flashing amber or nonflashing blue lamps, or both
  (.or (.and (member e aggTowCar)
        (.and (atRest e) (.or (lamp e "amber" "flashing") (lamp e "blue" "steady"))))
  -- (e) s11: a public utility vehicle, stopped or slower than the normal flow, flashing amber lamps
  (.or (.and (.and (.atom "ru_official_vehicle" [.var e] []) (.atom "ru_official_vehicle_kind" [.var e, .lit "utility"] []))
        (.and (.or (atRest e) (slowerThanFlow e)) (lamp e "amber" "flashing")))
  -- (h) s12: any vehicle, stopped or slower than the normal flow, flashing amber lamps
  (.or (.and (member e aggVehicle)
        (.and (.or (atRest e) (slowerThanFlow e)) (lamp e "amber" "flashing")))
  -- (j) s13: a stalled vehicle
       (.and (member e aggVehicle) (.atom "ru_disabled" [.var e] [])))))

/-- s3: a police officer's direction governs a travel region s occupies. -/
def officerDirects : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [.var "d", .lit "police_officer"] [])
      (.existsRegion (.lit "travel_region") "rd"
        (.and (.atom "rel_occupies" [vS, .var "rd"] []) (.atom "dev_governs" [.var "d", .var "rd"] []))))

/-- Applicability: s1 (trigger): 1. Upon approaching any traffic incident; s3 (exception, lifts_duty: negated): in the absence of other direction given by a law enforcement officer; s7 (condition): (a) An authorized emergency vehicle which is stopped; s8 (condition): and is making use of flashing lights meeting the requirements of; s10 (condition): (b) A tow car which is stopped and is making use of flashing amber warning lights or lamps that emit nonflashing blue light, or both; s11 (condition): (e) A public utility vehicle which is stopped or moving at a speed slower than the normal flow of traffic and is making use of flashing amber warning lights; s12 (condition): (h) Any vehicle which is stopped or moving at a speed slower than the normal flow of traffic and is making use of flashing amber warning lights; s13 (condition): (j) A stalled vehicle -/
def applicability : Formula :=
  .and
    (.existsUser "e"
      (.and (.not (.same vS (.var "e")))
        (.and (.derived "drv_interaction_ahead_within_travel_time" [vS, .var "e"] [pIncidentApproachTime])
          (.and (onOneHighway "s" "e") (trafficIncident "e")))))
    (.not officerDirects)

/-- s5: s comes into a serious conflict with road user `o`: their centres approach within
    p.conflict_horizon to a closest-approach distance below p.conflict_clearance. -/
def seriousConflict (o : String) : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, .var o] [pConflictHorizon])
    (.cmp (.quantity "prim_closest_approach_distance" [vS, .var o] [pConflictHorizon]) .lt pConflictClearance)

/-- Obligation: s4 (obligation): (b) Proceed; s5 (standard): with caution -/
def obligation : Formula :=
  .or (atRest "s")
    (.or (.cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pConflictResponseDeceleration))
      (.forallUser "o" (.or (.same vS (.var "o")) (.not (seriousConflict "o")))))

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
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := true
    abstractions := ["equipment_specification_of_observed_use"] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_607_1b
