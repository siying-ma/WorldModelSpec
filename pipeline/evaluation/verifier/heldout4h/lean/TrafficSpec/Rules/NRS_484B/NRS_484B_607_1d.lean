/-
  NRS_484B_607_1d — NRS-484B-607-1d

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (trigger): 1. Upon approaching any traffic incident
    s2 (subject): the driver of the approaching vehicle shall
    s3 (exception): in the absence of other direction given by a law enforcement officer
    s4 (standard): (d) If possible,
    s5 (obligation): drive in a lane that is not adjacent to the lane or lanes where the traffic incident is located
    s14 (standard): unless roadway, traffic, weather or other conditions make doing so unsafe or impossible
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
    s5: atoms ['rel.occupies', 'st.lane', 'st.lane_adjacency', 'st.lane_direction', 'st.on_way', 'st.highway', 'st.median_or_divider', 'st.centre_turn_lane'], derived []
    s7: atoms ['ru.aggregate=DEF-NRS-484A-020::authorized_emergency_vehicle'], derived ['drv.motion.at_rest']
    s8: atoms ['sig.warning_lamp'], derived [], borrowing ['s9']
    s10: atoms ['ru.aggregate=DEF-NRS-484A-280::tow_car', 'sig.warning_lamp'], derived ['drv.motion.at_rest']
    s11: atoms ['ru.official_vehicle', 'kin.speed', 'rel.same_direction', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic', 'sig.warning_lamp'], derived ['drv.motion.at_rest']
    s12: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'kin.speed', 'rel.same_direction', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic', 'sig.warning_lamp'], derived ['drv.motion.at_rest']
    s13: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'ru.disabled'], derived []

  Borrowed words (span → source: the words; no rule is composed, the elements naming the span carry them):
    s9: DEF-NRS-484A-480-3: at least one flashing red warning lamp visible from the front

  How each part is written:
    s2: class of s, ru_aggregate s vehicle.
    s1: `approach` — not the same road user, drv_interaction_ahead_within_travel_time s e
        (p.incident_approach_time), a travel_region of s and one of e (rel_occupies) on one
        highway (st_on_way).
    s7/s8/s9: e of the authorized-emergency-vehicle aggregate, drv_motion_at_rest
        (p.halt_speed_tolerance), sig_warning_lamp e red flashing front.
    s10: e of the tow-car aggregate, at rest, lamp amber flashing or blue steady.
    s11/s12: (utility ∨ (¬utility ∧ vehicle)) ∧ (at rest ∨ slower) ∧ amber flashing lamp, utility
        being ru_official_vehicle e with kind utility. A utility vehicle is an official vehicle,
        hence a vehicle, so (e) ∨ (h) is the vehicles with that motion and lamp; (h) is written
        for the vehicles that are not utility vehicles so that the words of (e) are read where
        they apply (two-valued, the same set). "Slower than the normal flow": some road user o
        of traffic other than e with rel_same_direction (p.following_heading_tolerance) and
        rel_surface_gap at most p.traffic_flow_reach, and kin_speed e below the median kin_speed
        of all of them less p.traffic_flow_speed_shortfall.
    s13: e of the vehicle aggregate with ru_disabled.
    s3 (lifts_duty): negated in the applicability: a human_direction device of role
        police_officer governing (dev_governs) a travel_region s occupies.
    obligation: for every e such that e occupies a lane now and approach ∧ incident held at every
        observation of the p.pull_over_time window behind (holdsFor .time), one of
        (A) keepsClear: s occupies a lane and every lane L it occupies is clear of e's lanes
            (not M, not M's left/right neighbour, not across the centre of an undivided way);
        (B) impossible (s4/s14 roadway): no aligned lane (dot ≥ p.following_heading_tolerance)
            on a highway L lies on is clear; where s occupies no lane, no lane on a highway a
            travel region s occupies lies on is clear;
        (C) unsafeTraffic / unsafeWeather (s14), as the operationalization states. The stopping
            sight distance comparison vis < v·t + v²/(2d) is written multiplied through by 2d
            (d a positive deceleration parameter) as 2d·(vis − v·t) < v², 2d being d + d selected
            once by the surface, so no divisor and no literal 2 is needed.
    Across the centre: "each has st.lane_adjacency ordinal 1" is written as "has no left
        neighbour of its direction" (st_lane_adjacency with side left, false for every lane),
        which st.lane_adjacency's contract makes the leftmost lane, ordinal 1: the comparison of
        the ordinal with the figure 1 would need a literal the node does not declare.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_607_1d

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pIncidentApproachTime : Term := .param "p.incident_approach_time"
def pLaneChangeCriticalGap : Term := .param "p.lane_change_critical_gap"
def pOncomingHeadingTolerance : Term := .param "p.oncoming_heading_tolerance"
def pPerceptionReactionTime : Term := .param "p.perception_reaction_time"
def pPullOverTime : Term := .param "p.pull_over_time"
def pStoppingDecelerationDry : Term := .param "p.stopping_deceleration_dry"
def pStoppingDecelerationIce : Term := .param "p.stopping_deceleration_ice"
def pStoppingDecelerationWet : Term := .param "p.stopping_deceleration_wet"
def pTrafficFlowReach : Term := .param "p.traffic_flow_reach"
def pTrafficFlowSpeedShortfall : Term := .param "p.traffic_flow_speed_shortfall"

def zeroMetres : Term := .lit Q.zero .metre

/-- Variables the formulas bind: the incident `e`, another road user `o`. -/
def vE : Arg := .var "e"
def vO : Arg := .var "o"

def aggVehicle : String := "DEF-NRS-484A-320::vehicle"
def aggEmergency : String := "DEF-NRS-484A-020::authorized_emergency_vehicle"
def aggTowCar : String := "DEF-NRS-484A-280::tow_car"
def aggTraffic : String := "DEF-NRS-484A-285::traffic"

/-- `x` is of the aggregate `id`. -/
def member (x id : String) : Formula := .atom "ru_aggregate" [.var x, .lit id] []
/-- Road user `x`'s footprint overlaps region `r` (rel.occupies). -/
def occ (x r : String) : Formula := .atom "rel_occupies" [.var x, .var r] []
/-- Region `r` lies on highway `h` (st.on_way). -/
def onWay (r h : String) : Formula := .atom "st_on_way" [.var r, .var h] []
/-- Lane `r'` is lane `r`'s neighbour of the same direction on `side` (st.lane_adjacency). -/
def adj (r side r' : String) : Formula := .atom "st_lane_adjacency" [.var r, .lit side, .var r'] []
/-- A lit warning lamp of `e` of a colour and a mode (sig.warning_lamp). -/
def lampOf (c m : String) : Formula := .atom "sig_warning_lamp" [vE, .lit c, .lit m] []

/-- The dot product of the designated directions of lanes `a` and `b` (st.lane_direction, unit vectors). -/
def dirDot (a b : String) : Term :=
  .add (.mul (.measure "st_lane_direction" [.var a, .lit "x"]) (.measure "st_lane_direction" [.var b, .lit "x"]))
       (.mul (.measure "st_lane_direction" [.var a, .lit "y"]) (.measure "st_lane_direction" [.var b, .lit "y"]))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := member "s" aggVehicle

/-- s1: s approaches e: e lies ahead of s within the distance s covers in p.incident_approach_time,
    and a travel region s occupies and one e occupies lie on one highway. -/
def approach : Formula :=
  .and (.not (.same vS vE))
    (.and (.derived "drv_interaction_ahead_within_travel_time" [vS, vE] [pIncidentApproachTime])
      (.existsRegion (.lit "travel_region") "rs" (.and (occ "s" "rs")
        (.existsRegion (.lit "travel_region") "re" (.and (occ "e" "re")
          (.existsRegion (.lit "highway") "h" (.and (onWay "rs" "h") (onWay "re" "h"))))))))

/-- s7, s10, s11, s12: e at rest (drv.motion.at_rest). -/
def atRest : Formula := .derived "drv_motion_at_rest" [vE] [pHaltSpeedTolerance]

/-- s11, s12: a road user `o` of the traffic flow e is compared with: other than e, of traffic,
    travelling e's way, its body within p.traffic_flow_reach of e's. -/
def flowMember : Formula :=
  .and (.not (.same vO vE))
    (.and (member "o" aggTraffic)
      (.and (.atom "rel_same_direction" [vE, vO] [pFollowingHeadingTolerance])
        (.cmp (.measure "rel_surface_gap" [vE, vO]) .le pTrafficFlowReach)))

/-- s11, s12: "moving at a speed slower than the normal flow of traffic": e's speed below the
    median speed of the flow less p.traffic_flow_speed_shortfall; false where there is no flow. -/
def slower : Formula :=
  .and (.existsUser "o" flowMember)
    (.cmp (.measure "kin_speed" [vE]) .lt
      (.sub (.aggregate .median "o" flowMember (.measure "kin_speed" [vO])) pTrafficFlowSpeedShortfall))

/-- s11: "a public utility vehicle": ru.official_vehicle of kind utility. -/
def utility : Formula :=
  .and (.atom "ru_official_vehicle" [vE] []) (.atom "ru_official_vehicle_kind" [vE, .lit "utility"] [])

/-- s7–s13: e is a traffic incident. (e) and (h) share their motion and lamp; (h) is written for
    the vehicles that are not public utility vehicles, which (e) already covers (the same set). -/
def incident : Formula :=
  .or (.and (member "e" aggEmergency)
        (.and atRest (.atom "sig_warning_lamp" [vE, .lit "red", .lit "flashing", .lit "front"] [])))
  (.or (.and (member "e" aggTowCar)
        (.and atRest (.or (lampOf "amber" "flashing") (lampOf "blue" "steady"))))
  (.or (.and (.or utility (.and (.not utility) (member "e" aggVehicle)))
        (.and (.or atRest slower) (lampOf "amber" "flashing")))
       (.and (member "e" aggVehicle) (.atom "ru_disabled" [vE] []))))

/-- s3: a police officer's direction governs a travel region s occupies. -/
def officerDirects : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [.var "d", .lit "police_officer"] [])
      (.existsRegion (.lit "travel_region") "g" (.and (occ "s" "g") (.atom "dev_governs" [.var "d", .var "g"] []))))

/-- Applicability: s1 (trigger): 1. Upon approaching any traffic incident; s3 (exception, lifts_duty: negated): in the absence of other direction given by a law enforcement officer; s7 (condition): (a) An authorized emergency vehicle which is stopped; s8 (condition): and is making use of flashing lights meeting the requirements of; s10 (condition): (b) A tow car which is stopped and is making use of flashing amber warning lights or lamps that emit nonflashing blue light, or both; s11 (condition): (e) A public utility vehicle which is stopped or moving at a speed slower than the normal flow of traffic and is making use of flashing amber warning lights; s12 (condition): (h) Any vehicle which is stopped or moving at a speed slower than the normal flow of traffic and is making use of flashing amber warning lights; s13 (condition): (j) A stalled vehicle -/
def applicability : Formula :=
  .and (.existsUser "e" (.and approach incident)) (.not officerDirects)

/-- Lane `r` has no left neighbour of its direction: it is the leftmost lane (ordinal 1). -/
def leftmost (r : String) : Formula :=
  .forallRegion (.lit "lane") "K" (.not (adj r "left" "K"))

/-- s5: lanes `l` and `m` lie side by side across the centre of an undivided way. -/
def acrossCentre (l m : String) : Formula :=
  .and (.cmp (dirDot l m) .lt (.neg pOncomingHeadingTolerance))
    (.and (leftmost l)
      (.and (leftmost m)
        (.existsRegion (.lit "highway") "hc"
          (.and (onWay l "hc")
            (.and (onWay m "hc")
              (.and (.not (.existsRegion (.lit "median_or_divider") "D" (onWay "D" "hc")))
                (.not (.existsRegion (.lit "centre_turn_lane") "T" (onWay "T" "hc")))))))))

/-- s5: lane `l` is not adjacent to any lane e occupies. -/
def clearOf (l : String) : Formula :=
  .forallRegion (.lit "lane") "M"
    (.implies (occ "e" "M")
      (.and (.not (.same (.var l) (.var "M")))
        (.and (.not (adj "M" "left" l))
          (.and (.not (adj "M" "right" l)) (.not (acrossCentre l "M"))))))

/-- s5 (A): s drives in a lane, and every lane it occupies is clear of e's lanes. -/
def keepsClear : Formula :=
  .and (.existsRegion (.lit "lane") "L" (occ "s" "L"))
    (.forallRegion (.lit "lane") "L" (.implies (occ "s" "L") (clearOf "L")))

/-- s4 / s14 (roadway): no lane of s's direction clear of e's lanes exists on its way. -/
def impossible : Formula :=
  .or (.existsRegion (.lit "lane") "L"
        (.and (occ "s" "L")
          (.not (.existsRegion (.lit "lane") "N"
            (.and (.existsRegion (.lit "highway") "h" (.and (onWay "L" "h") (onWay "N" "h")))
              (.and (.cmp (dirDot "N" "L") .ge pFollowingHeadingTolerance) (clearOf "N")))))))
      (.and (.not (.existsRegion (.lit "lane") "L" (occ "s" "L")))
        (.not (.existsRegion (.lit "lane") "N"
          (.and (.existsRegion (.lit "travel_region") "R"
                  (.and (occ "s" "R") (.existsRegion (.lit "highway") "h" (.and (onWay "R" "h") (onWay "N" "h")))))
            (clearOf "N")))))

/-- s14 (traffic): another road user in a neighbouring lane of s's that is none of e's lanes, nearer
    than s covers in p.lane_change_critical_gap. -/
def unsafeTraffic : Formula :=
  .existsUser "o"
    (.and (.not (.same vO vS))
      (.and (.not (.same vO vE))
        (.and (.existsRegion (.lit "lane") "L"
                (.and (occ "s" "L")
                  (.existsRegion (.lit "lane") "N"
                    (.and (occ "o" "N")
                      (.and (.or (adj "L" "left" "N") (adj "L" "right" "N")) (.not (occ "e" "N")))))))
          (.cmp (.measure "rel_surface_gap" [vS, vO]) .lt
            (.mul (.measure "kin_speed" [vS]) pLaneChangeCriticalGap)))))

/-- Twice the deceleration the surface allows (2d): ice, else wet, else dry. -/
def twiceDecel : Term :=
  .cond (.atom "env_ice_or_snow" [] []) (.add pStoppingDecelerationIce pStoppingDecelerationIce)
    (.cond (.atom "env_wet_road" [] [])
      (.add pStoppingDecelerationWet pStoppingDecelerationWet)
      (.add pStoppingDecelerationDry pStoppingDecelerationDry))

/-- s14 (weather): visibility below the stopping sight distance v·t + v²/(2d), written multiplied
    through by 2d (d > 0): 2d·(visibility − v·t) < v². -/
def unsafeWeather : Formula :=
  let v : Term := .measure "kin_speed" [vS]
  .cmp (.mul twiceDecel (.sub (.measure "env_visibility" []) (.mul v pPerceptionReactionTime))) .lt
    (.mul v v)

/-- Obligation: s4 (standard): (d) If possible,; s5 (obligation): drive in a lane that is not adjacent to the lane or lanes where the traffic incident is located; s14 (standard): unless roadway, traffic, weather or other conditions make doing so unsafe or impossible -/
def obligation : Formula :=
  .forallUser "e"
    (.implies
      (.and (.existsRegion (.lit "lane") "M" (occ "e" "M"))
        (.holdsFor .time pPullOverTime "s" (.and approach incident)))
      (.or keepsClear (.or impossible (.or unsafeTraffic unsafeWeather))))

def rule : Rule :=
  { id := "NRS_484B_607_1d"
    laws := ["NRS-484B-607-1d"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "if possible"
          concepts := ["rel.occupies", "st.highway", "st.lane", "st.lane_adjacency", "st.lane_direction", "st.on_way"]
          params := ["p.following_heading_tolerance", "p.oncoming_heading_tolerance", "p.pull_over_time"]
          convention := "a move into a non-adjacent lane is possible where a lane exists on the way s travels whose direction is aligned with the lane s occupies (st.lane_direction dot product at least p.following_heading_tolerance) and that is clear of e's lanes in the sense of the obligation, and where s has had p.pull_over_time since its approach to e began, the time a driver needs to perceive the need and move over by one or two lane changes"
          surrogate := false }
      , { standard := "unsafe or impossible"
          concepts := ["env.ice_or_snow", "env.visibility", "env.wet_road", "kin.speed", "rel.occupies", "rel.surface_gap", "st.lane", "st.lane_adjacency"]
          params := ["p.lane_change_critical_gap", "p.perception_reaction_time", "p.stopping_deceleration_dry", "p.stopping_deceleration_wet", "p.stopping_deceleration_ice"]
          convention := "lane-change gap acceptance and stopping-sight-distance models: the move is unsafe where a road user other than s and e, of whatever class, occupies a lane that is a left or right neighbour (st.lane_adjacency) of a lane s occupies and is none of e's lanes, at a surface gap (rel.surface_gap) from s below s's speed times p.lane_change_critical_gap (traffic); or where env.visibility is below s's stopping sight distance, its speed times p.perception_reaction_time plus its speed squared over twice the deceleration the surface allows (p.stopping_deceleration_ice where env.ice_or_snow, else p.stopping_deceleration_wet where env.wet_road, else p.stopping_deceleration_dry) (weather); it is impossible where no lane of s's direction clear of e's lanes exists on its way (roadway)"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := ["equipment_specification_of_observed_use"] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_607_1d
