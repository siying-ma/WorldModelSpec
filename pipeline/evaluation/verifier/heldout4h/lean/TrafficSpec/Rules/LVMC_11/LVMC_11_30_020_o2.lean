/-
  LVMC_11_30_020_o2 — LVMC-11-30-020

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    u1 (trigger): When traffic-control signals are not in place or not in operation
    u2 (sibling): the driver of a vehicle shall yield the right-of-way, slowing down or stopping if need be to so yield, to a pedestrian crossing the roadway upon which the vehicle is traveling, or when the pedestrian is approaching so closely from the opposite one-half of the roadway as to be in danger
    u3 (boilerplate): but
    u4 (subject): no pedestrian shall
    u5 (standard): suddenly
    u6 (obligation): leave a curb or other place of safety and walk or run into the path of a vehicle
    u7 (standard): which is so close that it is impossible for the driver to yield
    u8 (sibling): A pedestrians' right-of-way in a crosswalk is modified under the condition and as stated in Section 11.30.060 [LVMC-11-30-060-A, LVMC-11-30-060-B]

  Elements (span → atoms, derived):
    u1: atoms ['rel.occupies', 'st.crosswalk', 'st.intersection'], derived ['drv.control.stop_go_signal_operating']
    u4: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    u6: atoms ['rel.occupies', 'st.roadway', 'st.safety_zone', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived ['drv.position.enters_region', 'drv.position.leaves_region']

  Writing:
    u4: class of s is `ru_aggregate s DEF-NRS-484A-165::pedestrian`.
    u6 (occasion, applicability): some roadway r (quantifier kind `roadway`, st.roadway) that s
      enters (drv.position.enters_region), or that s occupies (rel.occupies) at the observation at
      which it leaves some safety zone z (kind `safety_zone`, st.safety_zone;
      drv.position.leaves_region).
    u1: for no crosswalk c (st.crosswalk) and no intersection i (st.intersection) that s occupies
      does drv.control.stop_go_signal_operating hold.
    u6/u5/u7 (obligation): for every roadway r selected as in the applicability (the whole
      selection re-written), no road user v other than s, of DEF-NRS-484A-320::vehicle, occupying r,
      with: s not at rest (drv.motion.at_rest, p.halt_speed_tolerance) at any observation of the
      time window p.pedestrian_sudden_departure_window behind (onceWithin); centres of v and s
      approaching within p.pedestrian_crossing_conflict_horizon (prim.closest_approach_within) to
      a closest distance below p.pedestrian_crossing_conflict_clearance
      (prim.closest_approach_distance); and kin.speed(v)·p.perception_reaction_time +
      kin.speed(v)²/(2·p.emergency_braking_deceleration) > rel.surface_gap(v, s) (distance read).
    "twice" is written as the deceleration added to itself, so no literal enters the rule.
  No choice beyond the record's own narrowings was made.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_30_020_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pEmergencyBrakingDeceleration : Term := .param "p.emergency_braking_deceleration"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianCrossingConflictClearance : Term := .param "p.pedestrian_crossing_conflict_clearance"
def pPedestrianCrossingConflictHorizon : Term := .param "p.pedestrian_crossing_conflict_horizon"
def pPedestrianSuddenDepartureWindow : Term := .param "p.pedestrian_sudden_departure_window"
def pPerceptionReactionTime : Term := .param "p.perception_reaction_time"

def zeroMetres : Term := .lit Q.zero .metre

def vR : Arg := .var "r"
def vZ : Arg := .var "z"
def vC : Arg := .var "c"
def vI : Arg := .var "i"
def vV : Arg := .var "v"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-165::pedestrian -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-165::pedestrian"] []

/-- u6: the selection of the roadway `r` — `s` enters it, or `s` occupies it as it leaves a
    safety zone `z`. Written whole in the applicability and again in the obligation (rule 3c). -/
def selectsRoadway : Formula :=
  .or (.derived "drv_position_enters_region" [vS, vR] [])
      (.and (.atom "rel_occupies" [vS, vR] [])
            (.existsRegion (.lit "safety_zone") "z"
              (.derived "drv_position_leaves_region" [vS, vZ] [])))

/-- u1: no crosswalk and no intersection that `s` occupies has a stop-and-go signal in operation. -/
def noSignalAtPlace : Formula :=
  .and (.not (.existsRegion (.lit "crosswalk") "c"
          (.and (.atom "rel_occupies" [vS, vC] [])
                (.derived "drv_control_stop_go_signal_operating" [vC] []))))
       (.not (.existsRegion (.lit "intersection") "i"
          (.and (.atom "rel_occupies" [vS, vI] [])
                (.derived "drv_control_stop_go_signal_operating" [vI] []))))

/-- Applicability: u1 (trigger) and the occasion of u6 (s enters a roadway, or leaves a safety
    zone while on one). -/
def applicability : Formula :=
  .and (.existsRegion (.lit "roadway") "r" selectsRoadway) noSignalAtPlace

/-- u5 "suddenly": s was not at rest at any observation of the departure window behind. -/
def sudden : Formula :=
  .not (.onceWithin .time pPedestrianSuddenDepartureWindow "s"
    (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]))

/-- v's speed. -/
def speedV : Term := .measure "kin_speed" [vV]

/-- u7: v's stopping distance (reaction distance plus full-braking distance) exceeds its surface
    gap to s; the braking term's divisor (twice the deceleration) is constant. -/
def cannotYield : Formula :=
  .cmp (.add (.mul speedV pPerceptionReactionTime)
             (.div (.mul speedV speedV) (.add pEmergencyBrakingDeceleration pEmergencyBrakingDeceleration)))
       .gt (.measure "rel_surface_gap" [vV, vS])

/-- u6 "into the path of a vehicle" with u7's closeness: the centres approach within the horizon to
    below the clearance. -/
def inPath : Formula :=
  .and (.derived "prim_closest_approach_within" [vV, vS] [pPedestrianCrossingConflictHorizon])
       (.cmp (.quantity "prim_closest_approach_distance" [vV, vS] [pPedestrianCrossingConflictHorizon])
             .lt pPedestrianCrossingConflictClearance)

/-- Obligation: u5 (standard): suddenly; u6 (obligation): leave a curb or other place of safety and walk or run into the path of a vehicle; u7 (standard): which is so close that it is impossible for the driver to yield -/
def obligation : Formula :=
  .forallRegion (.lit "roadway") "r"
    (.implies selectsRoadway
      (.not (.existsUser "v"
        (.and (.not (.same vV vS))
          (.and (.atom "ru_aggregate" [vV, .lit "DEF-NRS-484A-320::vehicle"] [])
            (.and (.atom "rel_occupies" [vV, vR] [])
              (.and sudden (.and inPath cannotYield))))))))

def rule : Rule :=
  { id := "LVMC_11_30_020_o2"
    laws := ["LVMC-11-30-020"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "suddenly"
          concepts := ["drv.motion.at_rest"]
          params := ["p.halt_speed_tolerance", "p.pedestrian_sudden_departure_window"]
          convention := "A departure is sudden where it comes without a halt at the edge that an approaching driver could act on: the pedestrian was not at rest (within the source's speed resolution) at any observation of the window of one driver perception-reaction time behind the observation at which it leaves the place of safety."
          surrogate := false }
      , { standard := "which is so close that it is impossible for the driver to yield"
          concepts := ["kin.speed", "prim.closest_approach_distance", "prim.closest_approach_within", "rel.surface_gap"]
          params := ["p.pedestrian_crossing_conflict_horizon", "p.pedestrian_crossing_conflict_clearance", "p.perception_reaction_time", "p.emergency_braking_deceleration"]
          convention := "Stopping-distance model (AASHTO; Green 2000): a vehicle cannot yield where its stopping distance, its speed times the perception-reaction time plus its speed squared over twice the full-braking deceleration, exceeds the surface gap between its body and the pedestrian; the pedestrian is in its path where their centres approach within the conflict horizon to below the conflict clearance under constant velocities (traffic conflict technique). “The driver” is read through the vehicle's motion and braking capability."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_30_020_o2
