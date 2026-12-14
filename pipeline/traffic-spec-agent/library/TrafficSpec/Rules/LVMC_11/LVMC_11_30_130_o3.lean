/-
  LVMC_11_30_130_o3 — LVMC-11-30-130

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    a1 (condition): Notwithstanding the foregoing provisions of this Chapter
    a2 (subject): every driver of a vehicle
    c3 (sibling): shall exercise due care to avoid colliding with any pedestrian upon any roadway and shall give warning by sounding the horn when necessary
    c4 (obligation): and shall exercise
    c5 (standard): proper precaution
    c6 (condition): upon observing
    c7 (condition): any child
    c8 (condition): upon a roadway

  Elements (span → atoms, derived):
    a2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c4: atoms ['kin.accel_longitudinal'], derived ['drv.motion.at_rest']
    c6: atoms ['rel.visible'], derived []
    c7: atoms ['ru.child'], derived []
    c8: atoms ['rel.occupies', 'st.roadway'], derived []

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_30_130_o3

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictResponseDeceleration : Term := .param "p.conflict_response_deceleration"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianCrossingConflictClearance : Term := .param "p.pedestrian_crossing_conflict_clearance"
def pPedestrianCrossingConflictHorizon : Term := .param "p.pedestrian_crossing_conflict_horizon"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written.
    a2: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`, the binder's class.
    a1: a residue (the node's); no formula.
    c7: `ru_child k`, k a road user of the scene bound by `existsUser` (the obligation: `forallUser`).
    c8: k's footprint overlaps some region of kind `roadway` (`existsRegion "roadway" r`,
        `rel_occupies k r`).
    c6: `rel_visible s k` (k visible from s) at the judged observation.
    c5 (operationalization, surrogate): the conflict is `prim_closest_approach_within s k h` and
        `prim_closest_approach_distance s k h < clearance`, h the conflict horizon; or `rel_contact s k`.
        The duty: s at rest (`drv_motion_at_rest s` with the halt speed tolerance) or
        `kin_accel_longitudinal s ≤ −conflict_response_deceleration`; and no child the applicability
        selects (visible, on a roadway) is in contact with s.
    c4: the conduct those two limbs read.
  The obligation's "no such child" restates the applicability's selection of the child (class,
  roadway occupancy, visibility from s); the conflict disjunct of that selection is left out of the
  antecedent because, the consequent being "not in contact", (A ∧ (C ∨ contact)) → ¬contact is
  equivalent to A → ¬contact on every trace: the same set of children, no different reading.
  No choice of reading beyond the record's: `narrowings` is empty.
-/

def vK : Arg := .var "k"
def vR : Arg := .var "r"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- c7, c8, c6: k is a child, its footprint overlaps a roadway, and it is visible from s. -/
def visibleChildOnRoadway : Formula :=
  .and (.atom "ru_child" [vK] [])
    (.and (.existsRegion (.lit "roadway") "r" (.atom "rel_occupies" [vK, vR] []))
      (.atom "rel_visible" [vS, vK] []))

/-- c5: k's centre approaches s's within the conflict horizon to below the conflict clearance. -/
def inConflict : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, vK] [pPedestrianCrossingConflictHorizon])
    (.cmp (.quantity "prim_closest_approach_distance" [vS, vK] [pPedestrianCrossingConflictHorizon])
      .lt pPedestrianCrossingConflictClearance)

def inContact : Formula := .atom "rel_contact" [vS, vK] []

/-- Applicability: a1 (condition): Notwithstanding the foregoing provisions of this Chapter; c6 (condition): upon observing; c7 (condition): any child; c8 (condition): upon a roadway -/
def applicability : Formula :=
  .existsUser "k" (.and visibleChildOnRoadway (.or inConflict inContact))

/-- Obligation: c4 (obligation): and shall exercise; c5 (standard): proper precaution -/
def obligation : Formula :=
  .and
    (.or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
      (.cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pConflictResponseDeceleration)))
    (.forallUser "k" (.implies visibleChildOnRoadway (.not inContact)))

def rule : Rule :=
  { id := "LVMC_11_30_130_o3"
    laws := ["LVMC-11-30-130"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "proper precaution"
          concepts := ["drv.motion.at_rest", "kin.accel_longitudinal", "prim.closest_approach_distance", "prim.closest_approach_within", "rel.contact"]
          params := ["p.pedestrian_crossing_conflict_horizon", "p.pedestrian_crossing_conflict_clearance", "p.conflict_response_deceleration", "p.halt_speed_tolerance"]
          convention := "traffic-conflict technique: a visible child on the roadway whose centre approaches the vehicle's within the conflict horizon to below the conflict clearance calls for the vehicle to be at rest or braking at least the conflict-response deceleration; a contact is a failure of precaution."
          surrogate := true } ]
    residues := ["'Notwithstanding the foregoing provisions of this Chapter' makes the duty stand whatever those provisions provide; it neither adds a condition to this duty nor removes one."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := true
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_30_130_o3
