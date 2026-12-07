/-
  LVMC_11_30_130_o1 — LVMC-11-30-130

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (condition): Notwithstanding the foregoing provisions of this Chapter
    s2 (subject): every driver of a vehicle
    s3 (standard): shall exercise due care
    s4 (obligation): to avoid colliding with
    s5 (condition): any pedestrian
    s6 (condition): upon any roadway
    s7 (sibling): and shall give warning by sounding the horn
    s8 (sibling): when necessary
    s9 (sibling): and shall exercise
    s10 (sibling): proper precaution
    s11 (sibling): upon observing
    s12 (sibling): any child
    s13 (sibling): or any confused or incapacitated person
    s14 (sibling): upon a roadway

  Elements (span → atoms, derived):
    s2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['rel.contact'], derived ['drv.motion.at_rest']
    s5: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    s6: atoms ['rel.occupies', 'st.roadway'], derived []

  How each is written:
    s1: residue (the node's); no formula.
    s2: binder class `ru_aggregate s "DEF-NRS-484A-320::vehicle"`; 'driver' read through the
        vehicle's motion (the node's observable reading).
    s5, s6: inside the obligation, `∀ p, ru_aggregate p "DEF-NRS-484A-165::pedestrian" ∧
        ∃ r : roadway, rel_occupies p r → …`; the applicability is the record's ("the subject is a
        vehicle"), so a scene with no pedestrian on a roadway is compliant (branch_1).
    s4: `rel_contact s p → drv_motion_at_rest s (p.halt_speed_tolerance)`: contact while the
        subject is not at rest is a collision it makes.
    s3 (surrogate operationalization): `prim_closest_approach_within s p (horizon) ∧
        prim_closest_approach_distance s p (horizon) < clearance → at_rest s ∨
        kin_accel_longitudinal s ≤ −p.conflict_response_deceleration`; the distance is read only
        under the `within` conjunct, where it is defined.
    Every clause is judged at each observation; no window. No choice was left open by the record.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_30_130_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictResponseDeceleration : Term := .param "p.conflict_response_deceleration"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianCrossingConflictClearance : Term := .param "p.pedestrian_crossing_conflict_clearance"
def pPedestrianCrossingConflictHorizon : Term := .param "p.pedestrian_crossing_conflict_horizon"

def zeroMetres : Term := .lit Q.zero .metre

/-- The pedestrian the duty quantifies over. -/
def vP : Arg := .var "p"
def vR : Arg := .var "r"

/-- Class of `s` (s2): ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: the record's — "The subject is a vehicle", which the class states. s1 is a
    residue; s5 and s6 select the pedestrians inside the obligation (quantified there, never a
    binder), so no condition is left for the applicability. -/
def applicability : Formula := .tt

/-- s5 + s6: `p` is a pedestrian (DEF-NRS-484A-165::pedestrian) whose footprint overlaps a roadway. -/
def pedestrianOnRoadway : Formula :=
  .and (.atom "ru_aggregate" [vP, .lit "DEF-NRS-484A-165::pedestrian"] [])
       (.existsRegion (.lit "roadway") "r" (.atom "rel_occupies" [vP, vR] []))

/-- The subject at rest (drv.motion.at_rest with p.halt_speed_tolerance). -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- s4: no collision with `p` while the subject moves. -/
def noCollisionWhileMoving : Formula :=
  .implies (.atom "rel_contact" [vS, vP] []) atRest

/-- s3 (surrogate): a time-to-collision conflict with `p` — approach within the horizon to a
    closest centre distance below the clearance. -/
def conflict : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, vP] [pPedestrianCrossingConflictHorizon])
       (.cmp (.quantity "prim_closest_approach_distance" [vS, vP] [pPedestrianCrossingConflictHorizon])
             .lt pPedestrianCrossingConflictClearance)

/-- s3: in a conflict the subject is at rest or brakes at least at the response deceleration. -/
def careInConflict : Formula :=
  .implies conflict
    (.or atRest
         (.cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pConflictResponseDeceleration)))

/-- Obligation: s3 (standard): shall exercise due care; s4 (obligation): to avoid colliding with;
    s5/s6: any pedestrian upon any roadway. -/
def obligation : Formula :=
  .forallUser "p"
    (.implies pedestrianOnRoadway (.and noCollisionWhileMoving careInConflict))

def rule : Rule :=
  { id := "LVMC_11_30_130_o1"
    laws := ["LVMC-11-30-130"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "due care to avoid colliding with a pedestrian"
          concepts := ["drv.motion.at_rest", "kin.accel_longitudinal", "prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.pedestrian_crossing_conflict_horizon", "p.pedestrian_crossing_conflict_clearance", "p.conflict_response_deceleration", "p.halt_speed_tolerance"]
          convention := "traffic-conflict technique: care toward a pedestrian on the roadway is shown where, whenever the vehicle and the pedestrian approach within the conflict time-to-collision horizon to a closest centre distance below the conflict clearance, the vehicle is at rest or braking at least at the response deceleration"
          surrogate := true } ]
    residues := ["The words state only that no other provision of the chapter relieves this duty; the rule judges its own duty on its own words, so its verdict is the same whether or not another provision of the chapter also applies."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := true
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_30_130_o1
