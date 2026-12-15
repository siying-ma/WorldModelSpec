/-
  LVMC_11_30_130_o2 — LVMC-11-30-130

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    a1 (condition): Notwithstanding the foregoing provisions of this Chapter
    a2 (subject): every driver of a vehicle
    b3 (sibling): shall exercise due care to avoid colliding
    b4 (condition): with any pedestrian
    b5 (condition): upon any roadway
    b6 (obligation): and shall give warning by sounding the horn
    b7 (standard): when necessary
    b8 (sibling): and shall exercise proper precaution upon observing any child upon a roadway

  Elements (span → atoms, derived):
    a2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    b4: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    b5: atoms ['rel.occupies', 'st.roadway'], derived []
    b6: atoms ['sig.horn'], derived []

  How each is written:
    a1: the record's residue; nothing in the formulas.
    a2: binder class `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    b4: `existsUser p` with `ru_aggregate p "DEF-NRS-484A-165::pedestrian"` ('any pedestrian').
    b5: `existsRegion roadway r (rel_occupies p r)` — the pedestrian's footprint overlaps a roadway
        (st.roadway is the region kind quantified over).
    b7: the conflict = not drv.motion.at_rest(s, p.halt_speed_tolerance) and, for that p,
        prim.closest_approach_within(s, p, horizon) and prim.closest_approach_distance(s, p, horizon)
        < p.pedestrian_crossing_conflict_clearance; the warning is necessary where the conflict has
        held throughout the last p.perception_reaction_time (`holdsFor .time`): applicability.
    b6: obligation `since conflict (conflict ∧ sig_horn s)`: the horn sounded at an observation of
        the current conflict, as the record's obligation states.
  Choices the record left open: the primitives' argument order (s, p) — the centre distance and
  the approach are symmetric, so the order decides nothing. No narrowing of my own.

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

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle (a2; 'driver' read through the vehicle's
    controlled motion, the record's observable reading). -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- The quantified pedestrian and the roadway it is upon. -/
def vP : Arg := .var "p"
def vR : Arg := .var "r"

/-- b5: the pedestrian's footprint overlaps some roadway (rel.occupies over the regions of kind
    `roadway`, st.roadway). -/
def pedUponRoadway : Formula :=
  .existsRegion (.lit "roadway") "r" (.atom "rel_occupies" [vP, vR] [])

/-- b7, the pedestrian's half of the conflict: the centres of s and p approach within the
    pedestrian horizon (prim.closest_approach_within) to a closest-approach centre distance below
    the pedestrian conflict clearance (prim.closest_approach_distance). -/
def approachConflict : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, vP] [pPedestrianCrossingConflictHorizon])
       (.cmp (.quantity "prim_closest_approach_distance" [vS, vP] [pPedestrianCrossingConflictHorizon])
             .lt pPedestrianCrossingConflictClearance)

/-- The conflict at an observation (b4, b5, b7): s not at rest (drv.motion.at_rest), and some road
    user p of the pedestrian aggregate upon a roadway in conflict with it. -/
def conflict : Formula :=
  .and (.not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]))
       (.existsUser "p"
         (.and (.atom "ru_aggregate" [vP, .lit "DEF-NRS-484A-165::pedestrian"] [])
           (.and pedUponRoadway approachConflict)))

/-- Applicability: b7 'when necessary' — the conflict has held at every observation of the last
    p.perception_reaction_time (holdsFor, time). a1 is a residue and adds nothing. -/
def applicability : Formula :=
  .holdsFor .time pPerceptionReactionTime "s" conflict

/-- Obligation: b6 — s's horn has sounded during the current conflict: the conflict since an
    observation at which it held and the horn sounded (sig.horn). -/
def obligation : Formula :=
  .since conflict (.and conflict (.atom "sig_horn" [vS] []))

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
          concepts := ["drv.motion.at_rest", "prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.pedestrian_crossing_conflict_horizon", "p.pedestrian_crossing_conflict_clearance", "p.perception_reaction_time", "p.halt_speed_tolerance"]
          convention := "traffic-conflict technique: a warning is necessary while a pedestrian on a roadway is in conflict with the moving vehicle (its centre approaches the vehicle's within the pedestrian time-to-collision horizon to below the pedestrian conflict clearance, the vehicle not at rest); a conflict that has lasted one driver perception-reaction time without a warning given during it is a warning omitted."
          surrogate := false } ]
    residues := ["'Notwithstanding the foregoing provisions of this Chapter' makes the duty stand whatever those provisions provide; it neither adds a condition to this duty nor removes one, so the duty is the same with or without the words."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_30_130_o2
