/-
  LVMC_11_30_130_o2 — LVMC-11-30-130

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    a1 (condition): Notwithstanding the foregoing provisions of this Chapter
    a2 (subject): every driver of a vehicle
    b3 (sibling): shall exercise due care to avoid colliding with any pedestrian upon any roadway
    b4 (obligation): and shall give warning by sounding the horn
    b5 (standard): when necessary
    b6 (sibling): and shall exercise proper precaution upon observing any child upon a roadway

  Elements (span → atoms, derived):
    a2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    b4: atoms ['sig.horn'], derived []

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_30_130_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianCrossingConflictClearance : Term := .param "p.pedestrian_crossing_conflict_clearance"
def pPedestrianCrossingConflictHorizon : Term := .param "p.pedestrian_crossing_conflict_horizon"
def pPerceptionReactionTime : Term := .param "p.perception_reaction_time"

def zeroMetres : Term := .lit Q.zero .metre

-- TODO(code): class formulas, applicability and obligation — from the node's elements,
-- operationalizations and compositions, using only the claimed names. `.tt` is the placeholder.

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .tt  -- TODO

/-- Applicability: a1 (condition): Notwithstanding the foregoing provisions of this Chapter -/
def applicability : Formula := .tt  -- TODO

/-- Obligation: b4 (obligation): and shall give warning by sounding the horn; b5 (standard): when necessary -/
def obligation : Formula := .tt  -- TODO

def rule : Rule :=
  { id := "LVMC_11_30_130_o2"
    laws := ["LVMC-11-30-130"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "when necessary"
          concepts := ["drv.motion.at_rest", "kin.time", "prim.closest_approach_distance", "prim.closest_approach_within", "rel.occupies", "st.roadway"]
          params := ["p.pedestrian_crossing_conflict_horizon", "p.pedestrian_crossing_conflict_clearance", "p.perception_reaction_time", "p.halt_speed_tolerance"]
          convention := "traffic-conflict technique: a warning is necessary while a pedestrian on a roadway is in conflict with the moving vehicle (closest approach within the conflict horizon below the conflict clearance, the vehicle not at rest); the warning is due within one driver perception-reaction time of the conflict."
          surrogate := false } ]
    residues := ["'Notwithstanding the foregoing provisions of this Chapter' makes the duty stand whatever those provisions provide; it neither adds a condition to this duty nor removes one."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_30_130_o2
