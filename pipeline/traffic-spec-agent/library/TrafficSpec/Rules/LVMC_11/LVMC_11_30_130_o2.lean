/-
  LVMC_11_30_130_o2 — LVMC-11-30-130

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (condition): Notwithstanding the foregoing provisions of this Chapter
    s2 (subject): every driver of a vehicle
    s3 (sibling): shall exercise due care
    s4 (sibling): to avoid colliding with
    s5 (condition): any pedestrian
    s6 (condition): upon any roadway
    s7 (obligation): and shall give warning by sounding the horn
    s8 (standard): when necessary
    s9 (sibling): and shall exercise
    s10 (sibling): proper precaution
    s11 (sibling): upon observing
    s12 (sibling): any child
    s13 (sibling): or any confused or incapacitated person
    s14 (sibling): upon a roadway

  Elements (span → atoms, derived):
    s2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s5: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    s6: atoms ['rel.occupies', 'st.roadway'], derived []
    s7: atoms ['sig.horn'], derived []

  How each is written:
    s2 — the class of binder `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`. The applicability
         is the subject being a vehicle (the record's applicability), so it adds nothing beyond the
         class: `.tt`.
    s1 — a residue (the node's): no formula.
    s5, s6, s8 — the occasion on which the warning is necessary, inside the obligation (the record
         quantifies the pedestrian inside it; a vehicle with no pedestrian in conflict owes nothing
         and complies): the subject not at rest (`drv_motion_at_rest` with p.halt_speed_tolerance,
         negated) and some road user `p` that is a pedestrian (`ru_aggregate p
         "DEF-NRS-484A-165::pedestrian"`), occupies some region of kind roadway (`existsRegion
         roadway r`, `rel_occupies p r`), approaches the subject within
         p.pedestrian_crossing_conflict_horizon (`prim_closest_approach_within s p`) and whose
         centre distance at closest approach (`prim_closest_approach_distance s p`) is below
         p.pedestrian_crossing_conflict_clearance.
    s7 — the duty: `sig_horn s` at the observation, or at some observation of the time window of
         length p.pedestrian_crossing_conflict_horizon behind it (`onceWithin .time`).

  No choice beyond the record's obligation text was made: no narrowing of this session's own.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_30_130_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The pedestrian and the roadway the obligation quantifies over. -/
def vP : Arg := .var "p"
def vR : Arg := .var "r"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianCrossingConflictClearance : Term := .param "p.pedestrian_crossing_conflict_clearance"
def pPedestrianCrossingConflictHorizon : Term := .param "p.pedestrian_crossing_conflict_horizon"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: the subject is a vehicle (its class); s1 is a residue; s5 and s6 are read inside
    the obligation, as the record quantifies the pedestrian there. -/
def applicability : Formula := .tt

/-- s8: the subject is moving (not at rest). -/
def moving : Formula := .not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])

/-- s5, s6, s8: a pedestrian on a roadway in a time-to-collision conflict with the subject. -/
def pedestrianConflict : Formula :=
  .existsUser "p"
    (.and (.atom "ru_aggregate" [vP, .lit "DEF-NRS-484A-165::pedestrian"] [])
      (.and (.existsRegion (.lit "roadway") "r" (.atom "rel_occupies" [vP, vR] []))
        (.and (.derived "prim_closest_approach_within" [vS, vP] [pPedestrianCrossingConflictHorizon])
          (.cmp (.quantity "prim_closest_approach_distance" [vS, vP] [pPedestrianCrossingConflictHorizon])
            .lt pPedestrianCrossingConflictClearance))))

/-- s7: the subject's horn sounds here, or sounded within the conflict horizon behind. -/
def hornWarning : Formula :=
  .or (.atom "sig_horn" [vS] [])
    (.onceWithin .time pPedestrianCrossingConflictHorizon "s" (.atom "sig_horn" [vS] []))

/-- Obligation: s7 (obligation): and shall give warning by sounding the horn; s8 (standard): when necessary -/
def obligation : Formula :=
  .implies (.and moving pedestrianConflict) hornWarning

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
      [ { standard := "when necessary (a horn warning to a pedestrian)"
          concepts := ["drv.motion.at_rest", "prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.pedestrian_crossing_conflict_horizon", "p.pedestrian_crossing_conflict_clearance", "p.halt_speed_tolerance"]
          convention := "traffic-conflict technique: a warning to a pedestrian on the roadway is necessary where the moving vehicle and the pedestrian approach within the conflict time-to-collision horizon to a closest centre distance below the conflict clearance; the warning counts where the horn sounded within that horizon"
          surrogate := false } ]
    residues := ["The words state only that no other provision of the chapter relieves this duty; the rule judges its own duty on its own words, so its verdict is the same whether or not another provision applies."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_30_130_o2
