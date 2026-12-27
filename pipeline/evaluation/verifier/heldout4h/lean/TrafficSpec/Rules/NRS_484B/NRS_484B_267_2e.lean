/-
  NRS_484B_267_2e — NRS-484B-267-2e

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    d1 (trigger): 2. Upon approaching
    d2 (trigger): an authorized emergency vehicle or an official vehicle of a regulatory agency
    d3 (trigger): which is moving or preparing to move in any direction
    d4 (trigger): including, without limitation, arriving at or leaving the scene of a crash or other incident
    d5 (trigger): and making use of flashing lights meeting the requirements of
    d6 (reference): subsection 3 of NRS 484A.480 [DEF-NRS-484A-480-3]
    d7 (subject): the driver of any other vehicle shall
    d8 (exception): except when otherwise directed by a law enforcement officer
    e9 (standard): (e) If possible
    e10 (obligation): drive in a lane that is not adjacent to the lane in which the authorized emergency vehicle or official vehicle of a regulatory agency is moving
    e11 (standard): unless roadway, traffic, weather or other conditions make doing so unsafe or impossible
    e12 (boilerplate): and
    d11 (definitional): 4. As used in this section, “preparing to move” means any indication that is visible to an approaching driver that an authorized emergency vehicle or an official vehicle of a regulatory agency is about to move, including, without limitation
    d12 (definitional): (a) A movement of the vehicle
    d13 (definitional): or (b) The use of hand signals by the driver of the vehicle

  Elements (span → atoms, derived):
    d1: atoms ['prim.closest_approach_within', 'prim.closest_approach_distance'], derived []
    d2: atoms ['ru.aggregate=DEF-NRS-484A-020::authorized_emergency_vehicle', 'ru.official_vehicle'], derived []
    d3: atoms [], derived ['drv.motion.at_rest']
    d5: atoms ['sig.warning_lamp'], derived [], borrowing ['d6']
    d7: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    d8: atoms ['dev.governs', 'dev.human_direction', 'rel.occupies', 'st.travel_region'], derived []
    e10: atoms ['rel.occupies', 'st.lane', 'st.lane_adjacency', 'st.lane_direction', 'st.on_way', 'st.highway', 'st.median_or_divider', 'st.centre_turn_lane'], derived []
    d11: atoms ['rel.visible', 'ru.aggregate=DEF-NRS-484A-020::authorized_emergency_vehicle', 'ru.official_vehicle', 'sig.turn_indicator'], derived []
    d12: atoms [], derived ['drv.motion.at_rest']
    d13: atoms ['sig.hand_signal'], derived []

  Borrowed words (span → source: the words; no rule is composed, the elements naming the span carry them):
    d6: DEF-NRS-484A-480-3: Every authorized emergency vehicle must be equipped with at least one flashing red warning lamp visible from the front

  How each span is written:
    d7  class of s: `ru_aggregate s DEF-NRS-484A-320::vehicle`; "any other": `¬ same s e`.
    d2  e of the authorized-emergency-vehicle aggregate, or `ru_official_vehicle e` of kind
        `regulatory_agency` (`ru_official_vehicle_kind`).
    d5/d6 one lit lamp of e that is red, flashing and front facing (`sig_warning_lamp e red flashing front`).
    d3/d11/d12/d13 moving: `¬ drv_motion_at_rest e` (p.halt_speed_tolerance); preparing to move:
        e visible from s (`rel_visible s e`) and showing a lit turn indicator (left, right or both)
        or a hand signal other than `no_signal`. "In any direction": e's direction is not read.
    d1  `onceWithin time p.siren_warning_horizon`: some observation at which the centres approach
        within p.siren_warning_horizon (`prim_closest_approach_within`) to a closest-approach
        distance below p.siren_warning_clearance (`prim_closest_approach_distance`).
    e10 e occupies a lane (applicability). The lane in which e moves is a lane e's footprint
        overlaps; the lane s drives in is a lane s's footprint overlaps. Adjacent: same direction,
        `st_lane_adjacency a left|right b`; opposite directions: some highway both lie on
        (`st_on_way`) with no median or divider and no centre turn lane on it, designated
        directions with dot product at most −p.oncoming_heading_tolerance (`st_lane_direction`
        components x, y), and each lane the leftmost of its direction.
    d8  (lifts_duty, negated in the applicability) no human direction device of role
        `police_officer` governs (`dev_governs`) a travel region s occupies; any indication.
    e9  a lane l3 neighbouring (`st_lane_adjacency` left or right) a lane s occupies that is
        neither a lane e occupies nor adjacent (as e10 reads it) to one; the failure is judged
        only where it held at every observation of the window p.pull_over_time behind (`holdsFor`).
    e11 the move into l3 is safe where no road user other than s occupies l3 with a surface gap
        to s below D, the visibility is at least D and, in darkness, p.headlamp_sight_distance is
        at least D. D is the larger (`Term.cond` on the comparison) of kin.speed(s) ×
        p.lane_change_critical_gap and the stopping distance kin.speed(s) ×
        p.perception_reaction_time + kin.speed(s)² / (a + a), a selected by env.ice_or_snow,
        else env.wet_road, else dry. "Other than e" is not written in the gap test: l3 is by
        construction a lane e does not occupy, so e never occupies it.

  Choices the text did not dictate:
    - "such an e" in the obligation: the existential over e stands outside the window, so one
      road user e is the one beside whose lane s stays throughout; e's qualification (class,
      other than s, lamp, moving or preparing, in a lane, the approach) is restated in the
      obligation at the judged observation, as the applicability states it.
    - e10, "each is the leftmost lane of its direction (ordinal 1)": written as no lane being the
      lane's left neighbour of the same direction (`st_lane_adjacency a left x` false for every
      lane x), which by the contract of st.lane_adjacency is false on the left of a lane of
      ordinal 1 and true for a recorded left neighbour. The node declares no literal 1, so the
      ordinal is not compared with a number. Declared as a narrowing below.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_267_2e

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pHeadlampSightDistance : Term := .param "p.headlamp_sight_distance"
def pLaneChangeCriticalGap : Term := .param "p.lane_change_critical_gap"
def pOncomingHeadingTolerance : Term := .param "p.oncoming_heading_tolerance"
def pPerceptionReactionTime : Term := .param "p.perception_reaction_time"
def pPullOverTime : Term := .param "p.pull_over_time"
def pSirenWarningClearance : Term := .param "p.siren_warning_clearance"
def pSirenWarningHorizon : Term := .param "p.siren_warning_horizon"
def pStoppingDecelerationDry : Term := .param "p.stopping_deceleration_dry"
def pStoppingDecelerationIce : Term := .param "p.stopping_deceleration_ice"
def pStoppingDecelerationWet : Term := .param "p.stopping_deceleration_wet"

def zeroMetres : Term := .lit Q.zero .metre

def vE : Arg := .var "e"

/-- A road user's footprint overlaps a region. -/
def occ (x r : String) : Formula := .atom "rel_occupies" [.var x, .var r] []

/-- `b` is lane `a`'s neighbour of the same direction on the side named. -/
def nb (a side b : String) : Formula := .atom "st_lane_adjacency" [.var a, .lit side, .var b] []

/-- Same-direction adjacency: `b` is `a`'s left or right neighbour. -/
def adjSame (a b : String) : Formula := .or (nb a "left" b) (nb a "right" b)

/-- Lane `a` is the leftmost lane of its direction: no lane is its left neighbour. -/
def leftmost (a tag : String) : Formula :=
  .not (.existsRegion (.lit "lane") ("x_" ++ tag) (nb a "left" ("x_" ++ tag)))

/-- The dot product of the designated directions of lanes `a` and `b`. -/
def dirDot (a b : String) : Term :=
  .add (.mul (.measure "st_lane_direction" [.var a, .lit "x"]) (.measure "st_lane_direction" [.var b, .lit "x"]))
       (.mul (.measure "st_lane_direction" [.var a, .lit "y"]) (.measure "st_lane_direction" [.var b, .lit "y"]))

/-- Opposite-direction adjacency across the centre (e10): both lanes on one highway with no median
    or divider and no centre turn lane on it, directions opposed, each the leftmost of its direction. -/
def adjOpp (a b tag : String) : Formula :=
  let h := "h_" ++ tag
  let md := "md_" ++ tag
  let ct := "ct_" ++ tag
  .and
    (.existsRegion (.lit "highway") h
      (.and (.and (.atom "st_on_way" [.var a, .var h] []) (.atom "st_on_way" [.var b, .var h] []))
        (.and (.not (.existsRegion (.lit "median_or_divider") md (.atom "st_on_way" [.var md, .var h] [])))
              (.not (.existsRegion (.lit "centre_turn_lane") ct (.atom "st_on_way" [.var ct, .var h] []))))))
    (.and (.cmp (dirDot a b) .le (.neg pOncomingHeadingTolerance))
      (.and (leftmost a (tag ++ "a")) (leftmost b (tag ++ "b"))))

/-- Lanes `a` and `b` are adjacent, as e10 reads it. -/
def adj (a b tag : String) : Formula := .or (adjSame a b) (adjOpp a b tag)

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- d2: an authorized emergency vehicle, or an official vehicle of a regulatory agency. -/
def eClass : Formula :=
  .or (.atom "ru_aggregate" [vE, .lit "DEF-NRS-484A-020::authorized_emergency_vehicle"] [])
      (.and (.atom "ru_official_vehicle" [vE] []) (.atom "ru_official_vehicle_kind" [vE, .lit "regulatory_agency"] []))

/-- d5/d6: a lit flashing red warning lamp facing the front. -/
def eLamp : Formula := .atom "sig_warning_lamp" [vE, .lit "red", .lit "flashing", .lit "front"] []

/-- d3/d11–d13: moving, or showing s a visible indication that it is about to move. -/
def eMoving : Formula :=
  .or (.not (.derived "drv_motion_at_rest" [vE] [pHaltSpeedTolerance]))
    (.and (.atom "rel_visible" [vS, vE] [])
      (.or (.or (.atom "sig_turn_indicator" [vE, .lit "left"] [])
                (.or (.atom "sig_turn_indicator" [vE, .lit "right"] []) (.atom "sig_turn_indicator" [vE, .lit "both"] [])))
           (.not (.atom "sig_hand_signal" [vE, .lit "no_signal"] []))))

/-- d1: s and e approached within the horizon to a closest-approach distance below the clearance,
    at some observation of the horizon behind. -/
def approached : Formula :=
  .onceWithin .time pSirenWarningHorizon "s"
    (.and (.derived "prim_closest_approach_within" [vS, vE] [pSirenWarningHorizon])
      (.cmp (.quantity "prim_closest_approach_distance" [vS, vE] [pSirenWarningHorizon]) .lt pSirenWarningClearance))

/-- The road user e the section speaks of, other than s, at the judged observation. -/
def eQualifies : Formula :=
  .and (.not (.same vS vE))
    (.and eClass
      (.and eLamp
        (.and eMoving
          (.and (.existsRegion (.lit "lane") "le0" (occ "e" "le0")) approached))))

/-- d8 (lifts_duty): a police officer's direction governs a travel region s occupies. -/
def officerDirects : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [.var "d", .lit "police_officer"] [])
      (.existsRegion (.lit "travel_region") "r" (.and (occ "s" "r") (.atom "dev_governs" [.var "d", .var "r"] []))))

/-- Applicability: d1, d2, d3, d5, d7 (s in a lane), d8 negated. -/
def applicability : Formula :=
  .and (.existsRegion (.lit "lane") "ls0" (occ "s" "ls0"))
    (.and (.not officerDirects) (.existsUser "e" eQualifies))

/-- e11: s's speed. -/
def speedS : Term := .measure "kin_speed" [vS]

/-- e11: the stopping distance on a surface of deceleration `a`. -/
def stopDist (a : Term) : Term :=
  .add (.mul speedS pPerceptionReactionTime) (.div (.mul speedS speedS) (.add a a))

/-- e11: the distance covered in the critical gap. -/
def gapDist : Term := .mul speedS pLaneChangeCriticalGap

/-- e11: the stopping distance on the surface observed. -/
def stopping : Term :=
  .cond (.atom "env_ice_or_snow" [] []) (stopDist pStoppingDecelerationIce)
    (.cond (.atom "env_wet_road" [] []) (stopDist pStoppingDecelerationWet) (stopDist pStoppingDecelerationDry))

/-- e11: the required distance D, the larger of the two. -/
def required : Term := .cond (.cmp gapDist .ge stopping) gapDist stopping

/-- e11: moving into lane `l` is safe (traffic and weather). -/
def safeInto (l : String) : Formula :=
  .and
    (.not (.existsUser "o"
      (.and (.not (.same (.var "o") vS))
        (.and (occ "o" l) (.cmp (.measure "rel_surface_gap" [vS, .var "o"]) .lt required)))))
    (.and (.cmp (.measure "env_visibility" []) .ge required)
      (.or (.not (.atom "env_darkness" [] [])) (.cmp pHeadlampSightDistance .ge required)))

/-- e10 with e9 and e11 at one observation: s is in a lane adjacent to a lane of e, and a safe
    non-adjacent lane neighbouring s's lane is there to move into. -/
def failure : Formula :=
  .and
    (.existsRegion (.lit "lane") "ls"
      (.and (occ "s" "ls") (.existsRegion (.lit "lane") "le" (.and (occ "e" "le") (adj "ls" "le" "p")))))
    (.existsRegion (.lit "lane") "l3"
      (.and (.existsRegion (.lit "lane") "ln" (.and (occ "s" "ln") (adjSame "ln" "l3")))
        (.and (.not (.existsRegion (.lit "lane") "lf"
                (.and (occ "e" "lf") (.or (.same (.var "l3") (.var "lf")) (adj "l3" "lf" "q")))))
          (safeInto "l3"))))

/-- Obligation: violated only where, for such an e, the failure held at every observation of the
    window p.pull_over_time behind. -/
def obligation : Formula :=
  .not (.existsUser "e" (.and eQualifies (.holdsFor .time pPullOverTime "s" failure)))

def rule : Rule :=
  { id := "NRS_484B_267_2e"
    laws := ["NRS-484B-267-2e"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "If possible"
          concepts := ["rel.occupies", "st.lane", "st.lane_adjacency"]
          params := ["p.pull_over_time"]
          convention := "a non-adjacent lane is possible where a lane neighbouring s's lane (st.lane_adjacency, left or right, so of s's direction) is neither e's lane nor adjacent to it; the driver is allowed the time to perceive the emergency vehicle and make the lane change (p.pull_over_time, a perception-reaction time plus a lane change) before staying in an adjacent lane is a failure to move"
          surrogate := false }
      , { standard := "unless roadway, traffic, weather or other conditions make doing so unsafe or impossible"
          concepts := ["env.darkness", "env.ice_or_snow", "env.visibility", "env.wet_road", "kin.speed", "rel.occupies", "rel.surface_gap", "st.lane", "st.lane_adjacency"]
          params := ["p.lane_change_critical_gap", "p.perception_reaction_time", "p.stopping_deceleration_dry", "p.stopping_deceleration_wet", "p.stopping_deceleration_ice", "p.headlamp_sight_distance"]
          convention := "lane-change gap acceptance bounded by the stopping-sight-distance model: the gap s needs in the target lane is the larger of its speed times p.lane_change_critical_gap and its stopping distance (speed times p.perception_reaction_time plus speed squared over twice the deceleration of the surface: p.stopping_deceleration_ice where env.ice_or_snow holds, else p.stopping_deceleration_wet where env.wet_road holds, else p.stopping_deceleration_dry); traffic makes the move unsafe where a road user other than s and e occupies the target lane with a surface gap to s below that distance; weather makes it unsafe where the visibility distance (env.visibility, and in darkness no more than p.headlamp_sight_distance) is below that distance; roadway conditions make it impossible where no target lane exists (e9)"
          surrogate := false } ]
    residues := ["the words give examples of a vehicle moving or preparing to move, which d3 already reads; the duty is the same whether or not the vehicle is arriving at or leaving a scene"]  -- the node's, verbatim; not yours to change
    narrowings :=
      [ { span := "e10"
          why := "each lane being the leftmost of its direction (ordinal 1) is written as no lane being its left neighbour of the same direction (st.lane_adjacency left false for every lane), which the contract makes false on the left of a lane of ordinal 1 and true for a recorded left neighbour; the node declares no literal for the ordinal"
          kind := "reading" } ]
    surrogate := false
    abstractions := ["equipment_specification_of_observed_use"] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_267_2e
