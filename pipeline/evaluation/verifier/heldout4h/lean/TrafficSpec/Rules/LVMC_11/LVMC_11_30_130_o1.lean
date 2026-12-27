/-
  LVMC_11_30_130_o1 — LVMC-11-30-130

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    a1 (condition): Notwithstanding the foregoing provisions of this Chapter
    a2 (subject): every driver of a vehicle
    a3 (obligation): shall exercise
    a4 (standard): due care to avoid colliding
    a5 (condition): with any pedestrian
    a6 (condition): upon any roadway
    a7 (sibling): and shall give warning by sounding the horn when necessary
    a8 (sibling): and shall exercise proper precaution upon observing any child upon a roadway

  Elements (span → atoms, derived):
    a2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    a3: atoms ['kin.accel_longitudinal'], derived ['drv.motion.at_rest']
    a5: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    a6: atoms ['rel.occupies', 'st.roadway'], derived []

  How each is written:
    a1: residue (the node's); no formula.
    a2: the class of `s` is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    a5 + a6: `pedOnRoadway p` — p is of the aggregate DEF-NRS-484A-165::pedestrian and its
      footprint overlaps some region of kind `roadway` (`existsRegion (.lit "roadway") r
      (rel_occupies p r)`); r is anchored through p, p through the conflict or contact with s.
    a4 (surrogate operationalization): `conflict p` — prim_closest_approach_within s p over
      p.pedestrian_crossing_conflict_horizon and the closest-approach centre distance over the same
      horizon below p.pedestrian_crossing_conflict_clearance; contact is `rel_contact s p`.
    applicability: some road user p with pedOnRoadway p and (conflict p or contact s p).
    a3 + a4 obligation: for every road user p with pedOnRoadway p, s is not in contact with p, and
      where conflict p holds, s is at rest (drv_motion_at_rest, p.halt_speed_tolerance) or its
      longitudinal acceleration is at most −p.conflict_response_deceleration.
  The road-user quantifier ranges over every road user of the scene, s included; s is never of the
  pedestrian aggregate in a scene where it is a vehicle, so no `same` exclusion is written (none is
  in the record). No choice beyond the record was needed: no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_30_130_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The pedestrian quantifier's variable and the roadway's. -/
def vP : Arg := .var "p"
def vR : Arg := .var "r"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictResponseDeceleration : Term := .param "p.conflict_response_deceleration"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianCrossingConflictClearance : Term := .param "p.pedestrian_crossing_conflict_clearance"
def pPedestrianCrossingConflictHorizon : Term := .param "p.pedestrian_crossing_conflict_horizon"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- a5 + a6: road user p is a pedestrian (aggregate) whose footprint overlaps a roadway. -/
def pedOnRoadway : Formula :=
  .and (.atom "ru_aggregate" [vP, .lit "DEF-NRS-484A-165::pedestrian"] [])
       (.existsRegion (.lit "roadway") "r" (.atom "rel_occupies" [vP, vR] []))

/-- a4: p's centre approaches s's within the conflict horizon to below the conflict clearance. -/
def conflict : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, vP] [pPedestrianCrossingConflictHorizon])
       (.cmp (.quantity "prim_closest_approach_distance" [vS, vP] [pPedestrianCrossingConflictHorizon])
             .lt pPedestrianCrossingConflictClearance)

/-- a4: the bodies of s and p touch or overlap. -/
def contact : Formula := .atom "rel_contact" [vS, vP] []

/-- a3 + a4: the response showing care — at rest, or braking at least the response deceleration. -/
def response : Formula :=
  .or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
      (.cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pConflictResponseDeceleration))

/-- Applicability: a1 (residue); a5 (condition): with any pedestrian; a6 (condition): upon any roadway;
    the danger of collision of a4. -/
def applicability : Formula :=
  .existsUser "p" (.and pedOnRoadway (.or conflict contact))

/-- Obligation: a3 (obligation): shall exercise; a4 (standard): due care to avoid colliding -/
def obligation : Formula :=
  .forallUser "p" (.implies pedOnRoadway
    (.and (.not contact) (.implies conflict response)))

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
      [ { standard := "due care to avoid colliding"
          concepts := ["drv.motion.at_rest", "kin.accel_longitudinal", "prim.closest_approach_distance", "prim.closest_approach_within", "rel.contact"]
          params := ["p.pedestrian_crossing_conflict_horizon", "p.pedestrian_crossing_conflict_clearance", "p.conflict_response_deceleration", "p.halt_speed_tolerance"]
          convention := "traffic-conflict technique: a pedestrian whose centre approaches the vehicle's within the conflict horizon to below the conflict clearance is a danger of collision; care is shown by being at rest or braking at least the conflict-response deceleration; a contact of the bodies (rel.contact) is a failure of care."
          surrogate := true } ]
    residues := ["'Notwithstanding the foregoing provisions of this Chapter' makes the duty stand whatever those provisions provide; it neither adds a condition to this duty nor removes one, so the duty is the same with or without the words."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := true
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_30_130_o1
