/-
  NRS_484D_215_1_o1 — NRS-484D-215-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    e1 (boilerplate): Whenever
    e2 (subject): a motor vehicle
    e3 (trigger): is being operated
    e4 (condition): on the traveled portion of the highway, or shoulder adjacent thereto
    e5 (condition): during the times specified in
    e6 (reference): NRS 484D.100 [NRS-484D-100-1]
    e7 (subject): the driver
    e8 (obligation): shall use a distribution of light, or composite beam,
    e9 (standard): directed high enough and of sufficient intensity to reveal persons and vehicles at a safe distance in advance of the vehicle
    e10 (reference): subject to the following requirements and limitations:
    e11 (sibling): 1. Whenever a driver of a vehicle approaches an oncoming vehicle within 500 feet, the driver shall use a distribution of light, or composite beam, so aimed that the glaring rays are not projected into the eyes of the oncoming driver.
    e12 (sibling): The lowermost distribution of light, or composite beam, specified in subsection 2 of NRS 484D.210 [DEF-NRS-484D-210-1-2] shall be deemed to avoid glare at all times, regardless of road contour and loading.

  Elements (span → atoms, derived):
    e2: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle'], derived []
    e3: atoms [], derived ['drv.motion.at_rest']
    e4: atoms ['rel.occupies', 'st.roadway', 'st.shoulder', 'st.highway', 'st.on_way'], derived []
    e5: atoms ['env.darkness', 'env.visibility', 'dev.regulatory_sign', 'dev.governs', 'prim.conditions_hold', 'rel.occupies', 'st.travel_region'], derived [], borrowing ['e6']
    e7: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle'], derived []
    e8: atoms ['sig.headlamp'], derived []

  Compositions (span → node, as, map):
    e10: NRS_484D_215_1_o2 as exception map {'s': 's'}

  Borrowed words (span → source: the words; no rule is composed, the elements naming the span carry them):
    e6: NRS-484D-100-1: (a) At any time from one-half hour after sunset to one-half hour before sunrise; (b) At any other time when, because of insufficient light or unfavorable atmospheric conditions, persons and vehicles on the highway are not clearly discernible at a distance of 1,000 feet ahead; and (c) When directed by an official traffic control device.

  How each is written:
    e2/e7: the class of s, ru_aggregate with the aggregate id DEF-NRS-484A-130::motor_vehicle.
    e3: not drv_motion_at_rest(s; p.halt_speed_tolerance).
    e4: s occupies a roadway lying on (st_on_way) a highway region, or a shoulder lying on one.
    e5 (with e6): env_darkness; or env_visibility < p.lamps_required_discernment_distance; or a
        regulatory_sign of code lamps_on whose conditions hold for s (prim_conditions_hold) and
        that governs a travel region s occupies.
    e10: not ruleApplies NRS_484D_215_1_o2 with s ↦ s (exception).
    e8/e9: sig_headlamp high_beam; or low_beam and the stopping distance
        v·t_pr + v²/(2a) ≤ p.headlamp_sight_distance, written multiplied through by 2a (a + a,
        no literal two) so there is no division: (a+a)·(v·t_pr) + v·v ≤ (a+a)·D, with a the
        surface deceleration selected as a disjunction of exclusive surface cases (ice; not ice
        and wet; neither), one comparison per case.
  No choice beyond the record's own was needed; no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484D_215_1_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pHeadlampSightDistance : Term := .param "p.headlamp_sight_distance"
def pLampsRequiredDiscernmentDistance : Term := .param "p.lamps_required_discernment_distance"
def pPerceptionReactionTime : Term := .param "p.perception_reaction_time"
def pStoppingDecelerationDry : Term := .param "p.stopping_deceleration_dry"
def pStoppingDecelerationIce : Term := .param "p.stopping_deceleration_ice"
def pStoppingDecelerationWet : Term := .param "p.stopping_deceleration_wet"

/-- Class of `s` (e2, e7): ru.aggregate=DEF-NRS-484A-130::motor_vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-130::motor_vehicle"] []

/-- e3: being operated, read as not at rest (drv.motion.at_rest fails). -/
def operated : Formula := .not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])

/-- A region of kind `k` that `s` occupies and that lies on some highway. -/
def onPartOfHighway (k : String) : Formula :=
  .existsRegion (.lit k) "r"
    (.and (.atom "rel_occupies" [vS, .var "r"] [])
      (.existsRegion (.lit "highway") "h" (.atom "st_on_way" [.var "r", .var "h"] [])))

/-- e4: the traveled portion (roadway) of a highway, or the shoulder adjacent thereto. -/
def onRoadwayOrShoulder : Formula :=
  .or (onPartOfHighway "roadway") (onPartOfHighway "shoulder")

/-- e5 (borrowing e6, NRS 484D.100(1)): (a) darkness; (b) visibility below the borrowed
    1,000 feet; (c) a lamps_on regulatory sign whose conditions hold governing a travel region s
    occupies. -/
def lampTimes : Formula :=
  .or (.atom "env_darkness" [] [])
    (.or (.cmp (.measure "env_visibility" []) .lt pLampsRequiredDiscernmentDistance)
      (.existsDevice (.lit "regulatory_sign") "d"
        (.and (.atom "dev_regulatory_sign_code" [.var "d", .lit "lamps_on"] [])
          (.and (.derived "prim_conditions_hold" [.var "d", vS] [])
            (.existsRegion (.lit "travel_region") "g"
              (.and (.atom "dev_governs" [.var "d", .var "g"] [])
                (.atom "rel_occupies" [vS, .var "g"] [])))))))

/-- e10: the limitation for an oncoming vehicle within 500 feet (exception). -/
def notOncomingLimitation : Formula :=
  .not (.ruleApplies "NRS_484D_215_1_o2" [("s", "s")])

/-- Applicability: e3 (trigger): is being operated; e4 (condition): on the traveled portion of the highway, or shoulder adjacent thereto; e5 (condition): during the times specified in -/
def applicability : Formula :=
  .and operated (.and onRoadwayOrShoulder (.and lampTimes notOncomingLimitation))

def speedS : Term := .measure "kin_speed" [vS]

/-- Stopping distance at deceleration `a` within the low-beam reach, multiplied through by twice
    the deceleration: 2a·(v·t) + v² ≤ 2a·D (no division). -/
def reachAt (a : Term) : Formula :=
  .cmp (.add (.mul (.add a a) (.mul speedS pPerceptionReactionTime)) (.mul speedS speedS))
    .le (.mul (.add a a) pHeadlampSightDistance)

def iceOrSnow : Formula := .atom "env_ice_or_snow" [] []
def wetRoad : Formula := .atom "env_wet_road" [] []

/-- The surface's braking deceleration selected: ice where env.ice_or_snow holds, else wet where
    env.wet_road holds, else dry. -/
def lowBeamReachSuffices : Formula :=
  .or (.and iceOrSnow (reachAt pStoppingDecelerationIce))
    (.and (.not iceOrSnow)
      (.or (.and wetRoad (reachAt pStoppingDecelerationWet))
        (.and (.not wetRoad) (reachAt pStoppingDecelerationDry))))

/-- Obligation: e8 (obligation): shall use a distribution of light, or composite beam,; e9 (standard): directed high enough and of sufficient intensity to reveal persons and vehicles at a safe distance in advance of the vehicle -/
def obligation : Formula :=
  .or (.atom "sig_headlamp" [vS, .lit "high_beam"] [])
    (.and (.atom "sig_headlamp" [vS, .lit "low_beam"] []) lowBeamReachSuffices)

def rule : Rule :=
  { id := "NRS_484D_215_1_o1"
    laws := ["NRS-484D-215-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "directed high enough and of sufficient intensity to reveal persons and vehicles at a safe distance in advance of the vehicle"
          concepts := ["env.ice_or_snow", "env.wet_road", "kin.speed", "sig.headlamp"]
          params := ["p.headlamp_sight_distance", "p.perception_reaction_time", "p.stopping_deceleration_dry", "p.stopping_deceleration_wet", "p.stopping_deceleration_ice"]
          convention := "Stopping sight distance model of highway geometric design: a beam reveals persons and vehicles at a safe distance where its reach is at least the vehicle's stopping distance, its speed (kin.speed) times p.perception_reaction_time plus its speed squared over twice the braking deceleration the surface allows (p.stopping_deceleration_ice where env.ice_or_snow holds, else p.stopping_deceleration_wet where env.wet_road holds, else p.stopping_deceleration_dry). The lower beam reaches p.headlamp_sight_distance; the upper beam reaches farther. The upper beam (high_beam) meets the bound; the lower beam (low_beam) meets it only where the stopping distance is at most p.headlamp_sight_distance, written as a product with no division by a measured atom; headlamps off never meet it."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484D_215_1_o1
