/-
  NRS_484B_607_1a — NRS-484B-607-1a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (trigger): 1. Upon approaching any traffic incident
    s2 (subject): the driver of the approaching vehicle shall
    s3 (exception): in the absence of other direction given by a law enforcement officer
    s4 (obligation): (a) Decrease the speed of the vehicle to a speed that is reasonable and proper
    s5 (reference): pursuant to the criteria set forth in subsection 1 of NRS 484B.600 [NRS-484B-600-1a]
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
    s4: atoms ['kin.accel_longitudinal'], derived []
    s7: atoms ['ru.aggregate=DEF-NRS-484A-020::authorized_emergency_vehicle'], derived ['drv.motion.at_rest']
    s8: atoms ['sig.warning_lamp'], derived [], borrowing ['s9']
    s10: atoms ['ru.aggregate=DEF-NRS-484A-280::tow_car', 'sig.warning_lamp'], derived ['drv.motion.at_rest']
    s11: atoms ['ru.official_vehicle', 'kin.speed', 'rel.same_direction', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic', 'sig.warning_lamp'], derived ['drv.motion.at_rest']
    s12: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'kin.speed', 'rel.same_direction', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic', 'sig.warning_lamp'], derived ['drv.motion.at_rest']
    s13: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'ru.disabled'], derived []

  Compositions (span → node, as, map):
    s5: NRS_484B_600_1a as compliance map {'s': 's'}

  Borrowed words (span → source: the words; no rule is composed, the elements naming the span carry them):
    s9: DEF-NRS-484A-480-3: at least one flashing red warning lamp visible from the front

  How each span is written.
    s2: the class of `s` is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    s1: `approaching e` — `drv_interaction_ahead_within_travel_time s e` (horizon
        p.incident_approach_time), and some travel region `rs` s occupies lies on some highway `h`
        on which some travel region `re` e occupies also lies (rel_occupies, st_on_way; the highway
        kind is the quantifier's).
    s7+s8(s9): `ru_aggregate e authorized_emergency_vehicle`, `drv_motion_at_rest e`
        (p.halt_speed_tolerance), `sig_warning_lamp e red flashing front`.
    s10: `ru_aggregate e tow_car`, at rest, `sig_warning_lamp e amber flashing` or
        `sig_warning_lamp e blue steady` (either or both).
    s11+s12: the two classes share their remaining words, so they are written once:
        (`ru_official_vehicle e` with `ru_official_vehicle_kind e utility`, or
        `ru_aggregate e vehicle`) and (at rest or slower than the normal flow) and
        `sig_warning_lamp e amber flashing`. Slower than the normal flow: some road user `o` other
        than e of the traffic aggregate with `rel_same_direction e o` (p.following_heading_tolerance)
        and `rel_surface_gap e o` at most p.traffic_flow_reach, and `kin_speed e` below the median
        `kin_speed` of all such road users less p.traffic_flow_speed_shortfall.
    s13: `ru_aggregate e vehicle` and `ru_disabled e`.
    s3 (lifts_duty): negated in the applicability: some human_direction device `d` of role
        police_officer governs (`dev_governs`) a travel region `rd` s occupies. It speaks of the
        subject's place, not of the incident, so it stays in the applicability alone.
    s4+s5: obligation, for every e selected again with the whole selection (other than s, (i) and
        (ii)): where that selection held at every observation of the last
        p.perception_reaction_time (holdsFor), s complies with NRS_484B_600_1a ({s ↦ s}) and
        `since (sel e) (sel e ∧ kin_accel_longitudinal s ≤ −p.deceleration_resolution)`.
  No choice beyond the record's was made; `narrowings` is empty.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_607_1a

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The road user that is the traffic incident (quantified), and the flow members. -/
def vE : Arg := .var "e"
def vO : Arg := .var "o"
def vF : Arg := .var "f"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pDecelerationResolution : Term := .param "p.deceleration_resolution"
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pIncidentApproachTime : Term := .param "p.incident_approach_time"
def pPerceptionReactionTime : Term := .param "p.perception_reaction_time"
def pTrafficFlowReach : Term := .param "p.traffic_flow_reach"
def pTrafficFlowSpeedShortfall : Term := .param "p.traffic_flow_speed_shortfall"

def zeroMetres : Term := .lit Q.zero .metre

/-- Membership of an admitted aggregate. -/
def aggregateOf (x : Arg) (id : String) : Formula := .atom "ru_aggregate" [x, .lit id] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := aggregateOf vS "DEF-NRS-484A-320::vehicle"

/-- s1: s is coming up to e, and both lie on one highway through travel regions they occupy. -/
def approaching : Formula :=
  .and (.derived "drv_interaction_ahead_within_travel_time" [vS, vE] [pIncidentApproachTime])
    (.existsRegion (.lit "travel_region") "rs"
      (.and (.atom "rel_occupies" [vS, .var "rs"] [])
        (.existsRegion (.lit "highway") "h"
          (.and (.atom "st_on_way" [.var "rs", .var "h"] [])
            (.existsRegion (.lit "travel_region") "re"
              (.and (.atom "rel_occupies" [vE, .var "re"] [])
                (.atom "st_on_way" [.var "re", .var "h"] [])))))))

/-- e is stopped (s7, s10, s11, s12). -/
def eAtRest : Formula := .derived "drv_motion_at_rest" [vE] [pHaltSpeedTolerance]

/-- A lit warning lamp of e showing the values named. -/
def lamp (vals : List String) : Formula := .atom "sig_warning_lamp" (vE :: vals.map Arg.lit) []

/-- s11/s12: road user `x` belongs to the traffic flow e is compared with. -/
def flowMember (x : Arg) : Formula :=
  .and (.not (.same x vE))
    (.and (aggregateOf x "DEF-NRS-484A-285::traffic")
      (.and (.atom "rel_same_direction" [vE, x] [pFollowingHeadingTolerance])
        (.cmp (.measure "rel_surface_gap" [vE, x]) .le pTrafficFlowReach)))

/-- s11/s12: e moves slower than the normal flow of traffic (false where there is no flow). -/
def slowerThanFlow : Formula :=
  .and (.existsUser "o" (flowMember vO))
    (.cmp (.measure "kin_speed" [vE]) .lt
      (.sub (.aggregate .median "f" (flowMember vF) (.measure "kin_speed" [vF]))
        pTrafficFlowSpeedShortfall))

/-- s7 + s8 (s9): an authorized emergency vehicle, stopped, a flashing red lamp visible from the front. -/
def incidentEmergency : Formula :=
  .and (aggregateOf vE "DEF-NRS-484A-020::authorized_emergency_vehicle")
    (.and eAtRest (lamp ["red", "flashing", "front"]))

/-- s10: a tow car, stopped, flashing amber or nonflashing blue lamps, or both. -/
def incidentTowCar : Formula :=
  .and (aggregateOf vE "DEF-NRS-484A-280::tow_car")
    (.and eAtRest (.or (lamp ["amber", "flashing"]) (lamp ["blue", "steady"])))

/-- s11 + s12: a public utility vehicle or any vehicle, stopped or slower than the normal flow,
    with flashing amber lamps. -/
def incidentSlowOrStopped : Formula :=
  .and
    (.or (.and (.atom "ru_official_vehicle" [vE] []) (.atom "ru_official_vehicle_kind" [vE, .lit "utility"] []))
      (aggregateOf vE "DEF-NRS-484A-320::vehicle"))
    (.and (.or eAtRest slowerThanFlow) (lamp ["amber", "flashing"]))

/-- s13: a stalled vehicle. -/
def incidentStalled : Formula :=
  .and (aggregateOf vE "DEF-NRS-484A-320::vehicle") (.atom "ru_disabled" [vE] [])

/-- s6–s13: e is a traffic incident. -/
def trafficIncident : Formula :=
  .or incidentEmergency (.or incidentTowCar (.or incidentSlowOrStopped incidentStalled))

/-- The whole selection of e: another road user, approached (i), a traffic incident (ii). -/
def selection : Formula :=
  .and (.not (.same vE vS)) (.and approaching trafficIncident)

/-- s3: a police officer's direction governs a travel region s occupies. -/
def officerDirection : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [.var "d", .lit "police_officer"] [])
      (.existsRegion (.lit "travel_region") "rd"
        (.and (.atom "rel_occupies" [vS, .var "rd"] [])
          (.atom "dev_governs" [.var "d", .var "rd"] []))))

/-- Applicability: s1 (trigger): 1. Upon approaching any traffic incident; s3 (exception, lifts_duty: negated): in the absence of other direction given by a law enforcement officer; s7 (condition): (a) An authorized emergency vehicle which is stopped; s8 (condition): and is making use of flashing lights meeting the requirements of; s10 (condition): (b) A tow car which is stopped and is making use of flashing amber warning lights or lamps that emit nonflashing blue light, or both; s11 (condition): (e) A public utility vehicle which is stopped or moving at a speed slower than the normal flow of traffic and is making use of flashing amber warning lights; s12 (condition): (h) Any vehicle which is stopped or moving at a speed slower than the normal flow of traffic and is making use of flashing amber warning lights; s13 (condition): (j) A stalled vehicle -/
def applicability : Formula :=
  .and (.existsUser "e" selection) (.not officerDirection)

/-- s4: s decelerates beyond the resolution. -/
def decelerating : Formula :=
  .cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pDecelerationResolution)

/-- Obligation: s4 (obligation): (a) Decrease the speed of the vehicle to a speed that is reasonable and proper -/
def obligation : Formula :=
  .forallUser "e"
    (.implies (.holdsFor .time pPerceptionReactionTime "s" selection)
      (.and (.rule "NRS_484B_600_1a" [("s", "s")])
        (.since selection (.and selection decelerating))))

def rule : Rule :=
  { id := "NRS_484B_607_1a"
    laws := ["NRS-484B-607-1a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := ["equipment_specification_of_observed_use"] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_607_1a
