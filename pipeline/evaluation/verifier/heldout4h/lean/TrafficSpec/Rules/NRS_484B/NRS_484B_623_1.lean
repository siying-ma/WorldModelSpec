/-
  NRS_484B_623_1 — NRS-484B-623-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    f1 (subject): 1. A person
    f2 (obligation): shall not drive
    f3 (subject): a motor vehicle
    f4 (standard): at such a slow speed as to impede the normal and reasonable movement
    f5 (condition): of traffic
    f6 (exception): except when reduced speed is necessary for safe operation
    f7 (exception): or in compliance with law.

  Elements (span → atoms, derived):
    f1: atoms ['ru.subject'], derived []
    f2: atoms ['kin.speed'], derived ['drv.motion.at_rest']
    f3: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle'], derived []
    f5: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic'], derived []

  How each is written.
    f3: the class of `s` is `ru_aggregate s DEF-NRS-484A-130::motor_vehicle`.
    f1, f2: the applicability is `s` the judged road user and moving: not `drv_motion_at_rest s`
        with p.halt_speed_tolerance (the record's observable reading of "drive").
    f4 (standard), f5: `s` impedes where its speed is below the threshold speed of its way and a
        member of traffic (`ru_aggregate t DEF-NRS-484A-285::traffic`) follows it
        (`drv_interaction_follows t s`, p.following_heading_tolerance) at a surface gap below that
        follower's speed times p.following_time_headway_dry. The threshold speed:
          - where some speed limit sign of kind maximum governs a travel region `s` occupies and its
            limit is in effect, the sign's value less p.impeding_speed_margin;
          - where no such sign does, the median speed of the other members of traffic travelling
            `s`'s way (`rel_same_direction s u`, p.following_heading_tolerance) whose surface gap to
            `s` is at most p.traffic_flow_reach, less p.traffic_flow_speed_shortfall.
        The f5 condition ("of traffic") is carried in the obligation, as the record's obligation
        places it: it qualifies the road users held back, and a motor vehicle with no traffic
        behind it is engaged and compliant (branch_2).
        Choice (narrowing on f4): a sign's limit is read in effect unless a speed limit beacon that
        governs the same travel region is not flashing; with no beacon on the region the limit is
        in effect.
    f6 (exception, meets_duty): beside the duty. At the threshold speed V of the case that holds,
        reduced speed is necessary where
          - the stopping distance V·p.perception_reaction_time + V²/(2·dec) exceeds env.visibility,
            or st.sight_distance of a travel region `s` occupies; dec is
            p.stopping_deceleration_ice on ice or snow, else p.stopping_deceleration_wet on a wet
            road, else p.stopping_deceleration_dry, written as three surface cases. The comparison is
            multiplied through by 2·dec (dec + dec), so no division is needed and no figure enters
            the rule;
          - V² · st.curvature exceeds p.curve_lateral_acceleration (st.curvature is a magnitude);
          - another road user lies in `s`'s path ahead (`drv_interaction_in_path_ahead s u`) at a
            surface gap below V · p.following_time_headway_dry.
    f7 (exception, meets_duty): beside the duty, `requiredBy .halt "s"`.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_623_1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- Quantifier variables. -/
def vT : Arg := .var "t"   -- the follower held back
def vU : Arg := .var "u"   -- a member of the traffic flow / a road user ahead
def vD : Arg := .var "d"   -- a speed limit sign
def vR : Arg := .var "r"   -- a travel region the sign governs and s occupies
def vB : Arg := .var "b"   -- a speed limit beacon
def vQ : Arg := .var "q"   -- a travel region s occupies, for its sight distance

/-- The reading's parameters; no value of any of them lives in this file. -/
def pCurveLateralAcceleration : Term := .param "p.curve_lateral_acceleration"
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pFollowingTimeHeadwayDry : Term := .param "p.following_time_headway_dry"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pImpedingSpeedMargin : Term := .param "p.impeding_speed_margin"
def pPerceptionReactionTime : Term := .param "p.perception_reaction_time"
def pStoppingDecelerationDry : Term := .param "p.stopping_deceleration_dry"
def pStoppingDecelerationIce : Term := .param "p.stopping_deceleration_ice"
def pStoppingDecelerationWet : Term := .param "p.stopping_deceleration_wet"
def pTrafficFlowReach : Term := .param "p.traffic_flow_reach"
def pTrafficFlowSpeedShortfall : Term := .param "p.traffic_flow_speed_shortfall"

def zeroMetres : Term := .lit Q.zero .metre

def motorVehicle : String := "DEF-NRS-484A-130::motor_vehicle"
def traffic : String := "DEF-NRS-484A-285::traffic"

def speedOf (x : Arg) : Term := .measure "kin_speed" [x]
def gap (a b : Arg) : Term := .measure "rel_surface_gap" [a, b]

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-130::motor_vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit motorVehicle] []

/-- Applicability: f1, f2 — the judged road user, moving (not at rest). -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]))

-- f4: the posted maximum limit of a travel region s occupies, in effect.

/-- The limit of sign `d` is in effect on region `r`: every speed limit beacon governing `r`
    is flashing. -/
def inEffect : Formula :=
  .forallDevice (.lit "speed_limit_beacon") "b"
    (.implies (.atom "dev_governs" [vB, vR] [])
      (.atom "dev_speed_limit_beacon_flashing" [vB] []))

/-- Sign `d` is a maximum speed limit sign governing travel region `r` that `s` occupies, in effect. -/
def signCase : Formula :=
  .and (.atom "dev_speed_limit_sign_kind" [vD, .lit "maximum"] [])
    (.and (.atom "dev_governs" [vD, vR] [])
      (.and (.atom "rel_occupies" [vS, vR] []) inEffect))

/-- Some maximum sign in effect governs a travel region `s` occupies, and `φ` holds of it. -/
def underSign (φ : Formula) : Formula :=
  .existsDevice (.lit "speed_limit_sign") "d"
    (.existsRegion (.lit "travel_region") "r" (.and signCase φ))

/-- The threshold speed where a sign governs: its value less the impeding margin. -/
def signThreshold : Term := .sub (.measure "dev_speed_limit_sign_value" [vD]) pImpedingSpeedMargin

/-- A member of the traffic flow `s`'s speed is compared with. -/
def flowMember : Formula :=
  .and (.atom "ru_aggregate" [vU, .lit traffic] [])
    (.and (.not (.same vU vS))
      (.and (.atom "rel_same_direction" [vS, vU] [pFollowingHeadingTolerance])
        (.cmp (gap vS vU) .le pTrafficFlowReach)))

/-- The threshold speed where no sign governs: the median flow speed less the shortfall. -/
def flowThreshold : Term :=
  .sub (.aggregate .median "u" flowMember (speedOf vU)) pTrafficFlowSpeedShortfall

/-- `s` is slower than threshold `v`. -/
def slowerThan (v : Term) : Formula := .cmp (speedOf vS) .lt v

/-- f4, f5: a member of traffic follows `s` closely, held behind it. -/
def heldBehind : Formula :=
  .existsUser "t"
    (.and (.not (.same vT vS))
      (.and (.atom "ru_aggregate" [vT, .lit traffic] [])
        (.and (.derived "drv_interaction_follows" [vT, vS] [pFollowingHeadingTolerance])
          (.cmp (gap vT vS) .lt (.mul (speedOf vT) pFollowingTimeHeadwayDry)))))

/-- f4: `s` travels at an impeding speed. -/
def impeding : Formula :=
  .and
    (.or (underSign (slowerThan signThreshold))
      (.and (.not (underSign .tt)) (slowerThan flowThreshold)))
    heldBehind

-- f6: reduced speed necessary for safe operation, at threshold speed `v`.

/-- The stopping distance at `v` with braking deceleration `dec` exceeds the distance `dist`,
    multiplied through by 2·dec: v² + 2·dec·v·t_pr > 2·dec·dist. -/
def stoppingExceedsAt (dec v dist : Term) : Formula :=
  .cmp (.add (.mul v v) (.mul (.add dec dec) (.mul v pPerceptionReactionTime))) .gt
    (.mul (.add dec dec) dist)

def iceOrSnow : Formula := .atom "env_ice_or_snow" [] []
def wetRoad : Formula := .atom "env_wet_road" [] []

/-- The stopping distance at `v` on the present surface (icy or snow-covered; else wet; else dry)
    exceeds the distance `dist`. -/
def stoppingExceeds (v dist : Term) : Formula :=
  .or (.and iceOrSnow (stoppingExceedsAt pStoppingDecelerationIce v dist))
    (.and (.not iceOrSnow)
      (.or (.and wetRoad (stoppingExceedsAt pStoppingDecelerationWet v dist))
        (.and (.not wetRoad) (stoppingExceedsAt pStoppingDecelerationDry v dist))))

def unsafeAt (v : Term) : Formula :=
  .or (stoppingExceeds v (.measure "env_visibility" []))
    (.or (.existsRegion (.lit "travel_region") "q"
            (.and (.atom "rel_occupies" [vS, vQ] [])
              (stoppingExceeds v (.measure "st_sight_distance" [vQ]))))
      (.or (.cmp (.mul (.mul v v) (.measure "st_curvature" [vS])) .gt pCurveLateralAcceleration)
        (.existsUser "u"
          (.and (.not (.same vU vS))
            (.and (.derived "drv_interaction_in_path_ahead" [vS, vU] [])
              (.cmp (gap vS vU) .lt (.mul v pFollowingTimeHeadwayDry)))))))

/-- f6: reduced speed is necessary at the threshold speed of the case that holds. -/
def necessary : Formula :=
  .or (underSign (unsafeAt signThreshold))
    (.and (.not (underSign .tt)) (unsafeAt flowThreshold))

/-- Obligation: f2, f4 — not impeding; f6 and f7 (meets_duty) beside the duty. -/
def obligation : Formula :=
  .or (.or (.not impeding) necessary) (.requiredBy .halt "s")

def rule : Rule :=
  { id := "NRS_484B_623_1"
    laws := ["NRS-484B-623-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "a speed so slow as to impede the normal and reasonable movement of traffic"
          concepts := ["dev.governs", "dev.speed_limit_beacon", "dev.speed_limit_sign", "drv.interaction.follows", "kin.speed", "rel.occupies", "rel.same_direction", "rel.surface_gap", "st.travel_region"]
          params := ["p.impeding_speed_margin", "p.traffic_flow_speed_shortfall", "p.traffic_flow_reach", "p.following_time_headway_dry", "p.following_heading_tolerance"]
          convention := "slow-vehicle impedance on two-lane and multilane highways: a vehicle holds traffic back where its speed falls below the normal speed of its way by more than the impeding margin (below the posted maximum limit by p.impeding_speed_margin where a maximum speed limit sign governs a travel region it occupies, read in effect per the speed limit beacon reading; elsewhere below the median speed of the traffic travelling its way within p.traffic_flow_reach by more than p.traffic_flow_speed_shortfall) and a member of traffic follows it at a gap below that follower's speed times the following headway, so that the follower is held behind it"
          surrogate := false }
      , { standard := "reduced speed necessary for safe operation"
          concepts := ["drv.interaction.in_path_ahead", "env.ice_or_snow", "env.visibility", "env.wet_road", "kin.speed", "rel.surface_gap", "st.curvature", "st.sight_distance"]
          params := ["p.perception_reaction_time", "p.stopping_deceleration_dry", "p.stopping_deceleration_wet", "p.stopping_deceleration_ice", "p.curve_lateral_acceleration", "p.following_time_headway_dry"]
          convention := "stopping-sight-distance and horizontal-curve design: reduced speed is necessary where, at the speed below which the vehicle impedes, its stopping distance on the present surface (perception-reaction distance plus braking distance at the dry, wet or icy deceleration) exceeds the smaller of env.visibility and st.sight_distance; or that speed squared times the magnitude of st.curvature exceeds p.curve_lateral_acceleration; or a road user in its path ahead lies closer than that speed times the following headway"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings :=
      [ { span := "f4"
          why := "'read in effect per the speed limit beacon reading': a maximum sign's limit is taken as in effect unless a speed limit beacon governing the same travel region is not flashing; with no beacon on that region the posted limit is in effect"
          kind := "reading" } ]
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_623_1
