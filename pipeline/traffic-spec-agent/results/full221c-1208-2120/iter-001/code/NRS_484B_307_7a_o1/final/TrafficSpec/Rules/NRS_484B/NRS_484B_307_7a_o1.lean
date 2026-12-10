/-
  NRS_484B_307_7a_o1 — NRS-484B-307-7a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    t1 (trigger): 7. Where the signal is a flashing yellow turn arrow, displayed alone or in combination with another signal:
    s1 (subject): (a) Vehicular traffic
    c1 (condition): facing the signal
    st1 (standard): is permitted to cautiously enter the intersection
    o1 (obligation): only to make the movement indicated by the arrow signal,
    e1 (exception): or other such movement
    c2 (condition): as is permitted
    c3 (condition): by other signal indications displayed at the same time.
    x1 (sibling): Such vehicular traffic must yield the right-of-way to pedestrians lawfully within the intersection or an adjacent crosswalk and yield the right-of-way to other traffic lawfully within the intersection.

  Elements (span → atoms, derived):
    t1: atoms ['dev.traffic_signal'], derived []
    s1: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c1: atoms ['dev.governs', 'rel.occupies', 'st.intersection', 'st.lane_enters', 'st.travel_region'], derived ['drv.position.enters_region']
    o1: atoms ['rel.occupies', 'st.intersection'], derived ['drv.motion.heading_change_since_entry', 'drv.position.leaves_region']
    e1: atoms ['rel.occupies', 'st.intersection'], derived ['drv.motion.heading_change_since_entry', 'drv.position.leaves_region']
    c3: atoms ['dev.traffic_signal', 'dev.governs'], derived []

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_7a_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pConflictResponseDeceleration : Term := .param "p.conflict_response_deceleration"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pHeadingSinceStepCarlaSceneGraph : Term := .param "p.heading_since_step_carla_scene_graph"
def pPedestrianCrossingConflictClearance : Term := .param "p.pedestrian_crossing_conflict_clearance"
def pPedestrianCrossingConflictHorizon : Term := .param "p.pedestrian_crossing_conflict_horizon"
def pTurnHeadingMin : Term := .param "p.turn_heading_min"
def pUTurnHeadingMin : Term := .param "p.u_turn_heading_min"

def zeroMetres : Term := .lit Q.zero .metre

-- TODO(code): class formulas, applicability and obligation — from the node's elements,
-- operationalizations and compositions, using only the claimed names. `.tt` is the placeholder.

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-285::traffic, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .tt  -- TODO

/-- Applicability: t1 (trigger): 7. Where the signal is a flashing yellow turn arrow, displayed alone or in combination with another signal:; c1 (condition): facing the signal; c2 (condition): as is permitted; c3 (condition): by other signal indications displayed at the same time. -/
def applicability : Formula := .tt  -- TODO

/-- Obligation: st1 (standard): is permitted to cautiously enter the intersection; o1 (obligation): only to make the movement indicated by the arrow signal,; e1 (exception, meets_duty: beside the duty): or other such movement -/
def obligation : Formula := .tt  -- TODO

def rule : Rule :=
  { id := "NRS_484B_307_7a_o1"
    laws := ["NRS-484B-307-7a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := ["asm.no_red_permission_beside_flashing_yellow_arrow"]
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "cautiously"
          concepts := ["drv.motion.at_rest", "drv.position.enters_region", "kin.accel_longitudinal", "prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.conflict_horizon", "p.conflict_clearance", "p.pedestrian_crossing_conflict_horizon", "p.pedestrian_crossing_conflict_clearance", "p.conflict_response_deceleration", "p.halt_speed_tolerance"]
          convention := "Traffic-conflict technique: an entry is cautious where, at the observation of entry into the intersection, no road user other than the subject approaches it within the time-to-collision horizon to below the clearance at which bodies nearly touch (the pedestrian horizon and clearance for a pedestrian), or, where one does, the subject is at rest or decelerating at least the conflict-response deceleration, above coasting and engine-braking levels."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_307_7a_o1
