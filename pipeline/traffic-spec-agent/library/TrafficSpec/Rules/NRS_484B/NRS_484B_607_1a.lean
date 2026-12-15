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
    s12: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'kin.speed', 'rel.same_direction', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic', 'sig.warning_lamp'], derived ['drv.motion.at_rest']
    s13: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'ru.disabled'], derived []

  Compositions (span → node, as, map):
    s5: NRS_484B_600_1a as compliance map {'s': 's'}

  Borrowed words (span → source: the words; no rule is composed, the elements naming the span carry them):
    s9: DEF-NRS-484A-480-3: at least one flashing red warning lamp visible from the front

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_607_1a

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pDecelerationResolution : Term := .param "p.deceleration_resolution"
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pIncidentApproachTime : Term := .param "p.incident_approach_time"
def pPerceptionReactionTime : Term := .param "p.perception_reaction_time"
def pTrafficFlowReach : Term := .param "p.traffic_flow_reach"
def pTrafficFlowSpeedShortfall : Term := .param "p.traffic_flow_speed_shortfall"

def zeroMetres : Term := .lit Q.zero .metre

/-- Membership of road user `x` in the admitted aggregate `agg`. -/
def agg (x : String) (a : String) : Formula := .atom "ru_aggregate" [.var x, .lit a] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := agg "s" "DEF-NRS-484A-320::vehicle"

/-- s1: `s` is coming up to `e` (drv.interaction.ahead_within_travel_time, horizon
    p.incident_approach_time), on one way: some travel region `s` occupies and some travel region
    `e` occupies lie on one highway region. -/
def approaching (e : String) : Formula :=
  .and (.derived "drv_interaction_ahead_within_travel_time" [vS, .var e] [pIncidentApproachTime])
    (.existsRegion (.lit "highway") "hw"
      (.and
        (.existsRegion (.lit "travel_region") "rs"
          (.and (.atom "rel_occupies" [vS, .var "rs"] []) (.atom "st_on_way" [.var "rs", .var "hw"] [])))
        (.existsRegion (.lit "travel_region") "re"
          (.and (.atom "rel_occupies" [.var e, .var "re"] []) (.atom "st_on_way" [.var "re", .var "hw"] [])))))

/-- s7–s13: `e` at rest (drv.motion.at_rest, p.halt_speed_tolerance). -/
def atRest (e : String) : Formula := .derived "drv_motion_at_rest" [.var e] [pHaltSpeedTolerance]

/-- A lit warning lamp of `e` showing the values named. -/
def lamp (e : String) (vals : List String) : Formula :=
  .atom "sig_warning_lamp" (.var e :: vals.map Arg.lit) []

/-- s12: road user `o`, other than `e`, of the traffic aggregate, travels `e`'s way beside or near
    it: headings aligned (rel.same_direction, p.following_heading_tolerance) and body gap at most
    p.traffic_flow_reach. -/
def flowMember (e o : String) : Formula :=
  .and (.not (.same (.var o) (.var e)))
    (.and (agg o "DEF-NRS-484A-285::traffic")
      (.and (.atom "rel_same_direction" [.var e, .var o] [pFollowingHeadingTolerance])
        (.cmp (.measure "rel_surface_gap" [.var e, .var o]) .le pTrafficFlowReach)))

/-- s12: `e` moves slower than the normal flow of traffic: some flow member exists, and `e`'s speed
    is below the median speed of the flow members by more than p.traffic_flow_speed_shortfall. -/
def slowerThanFlow (e : String) : Formula :=
  .and (.existsUser "o" (flowMember e "o"))
    (.cmp (.add (.measure "kin_speed" [.var e]) pTrafficFlowSpeedShortfall) .lt
      (.aggregate .median "m" (flowMember e "m") (.measure "kin_speed" [.var "m"])))

/-- s6–s13: `e` is a traffic incident, by limb (a), (b), (h) (which carries (e)) or (j). -/
def trafficIncident (e : String) : Formula :=
  .or
    -- (a) s7, s8 (borrowing s9): an authorized emergency vehicle, stopped, a red flashing front lamp
    (.and (agg e "DEF-NRS-484A-020::authorized_emergency_vehicle")
      (.and (atRest e) (lamp e ["red", "flashing", "front"])))
  (.or
    -- (b) s10: a tow car, stopped, flashing amber or steady blue lamps, or both
    (.and (agg e "DEF-NRS-484A-280::tow_car")
      (.and (atRest e) (.or (lamp e ["amber", "flashing"]) (lamp e ["blue", "steady"]))))
  (.or
    -- (h) s12 (and (e) s11): any vehicle, stopped or slower than the flow, flashing amber lamps
    (.and (agg e "DEF-NRS-484A-320::vehicle")
      (.and (.or (atRest e) (slowerThanFlow e)) (lamp e ["amber", "flashing"])))
    -- (j) s13: a stalled vehicle
    (.and (agg e "DEF-NRS-484A-320::vehicle") (.atom "ru_disabled" [.var e] []))))

/-- s1 with s6–s13: `e`, another road user, is a traffic incident `s` is approaching. -/
def approachingIncident (e : String) : Formula :=
  .and (.not (.same vS (.var e))) (.and (approaching e) (trafficIncident e))

/-- s3: a law enforcement officer directs traffic on a travel region `s` occupies. -/
def officerDirects : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [.var "d", .lit "police_officer"] [])
      (.existsRegion (.lit "travel_region") "rd"
        (.and (.atom "rel_occupies" [vS, .var "rd"] []) (.atom "dev_governs" [.var "d", .var "rd"] []))))

/-- Applicability: s1 (trigger): 1. Upon approaching any traffic incident; s3 (exception, lifts_duty: negated): in the absence of other direction given by a law enforcement officer; s7 (condition): (a) An authorized emergency vehicle which is stopped; s8 (condition): and is making use of flashing lights meeting the requirements of; s10 (condition): (b) A tow car which is stopped and is making use of flashing amber warning lights or lamps that emit nonflashing blue light, or both; s11 (condition): (e) A public utility vehicle which is stopped or moving at a speed slower than the normal flow of traffic and is making use of flashing amber warning lights; s12 (condition): (h) Any vehicle which is stopped or moving at a speed slower than the normal flow of traffic and is making use of flashing amber warning lights; s13 (condition): (j) A stalled vehicle -/
def applicability : Formula :=
  .and (.existsUser "e" (approachingIncident "e")) (.not officerDirects)

/-- s4: `s` decelerates beyond p.deceleration_resolution. -/
def decelerating : Formula :=
  .cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pDecelerationResolution)

/-- Obligation: s4 (obligation): (a) Decrease the speed of the vehicle to a speed that is reasonable and proper -/
def obligation : Formula :=
  .forallUser "e"
    (.implies (.holdsFor .time pPerceptionReactionTime "s" (approachingIncident "e"))
      (.and (.rule "NRS_484B_600_1a" [("s", "s")])
        (.since (approachingIncident "e") (.and (approachingIncident "e") decelerating))))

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
    residues := ["Limb (e), “A public utility vehicle which is stopped or moving at a speed slower than the normal flow of traffic and is making use of flashing amber warning lights”, adds no situation to the definition of “traffic incident”: a public utility vehicle is a vehicle under DEF-NRS-484A-320 (the run's reading counts ru.official_vehicle as an included class of that aggregate), and limb (h), s12, “Any vehicle which is stopped or moving at a speed slower than the normal flow of traffic and is making use of flashing amber warning lights”, states exactly the same remaining conditions. Every road user (e) selects is selected by (h), so the duty is the same whether or not s11's words hold; s11 is carried by s12 and reads no atom of its own."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := ["equipment_specification_of_observed_use"] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_607_1a
