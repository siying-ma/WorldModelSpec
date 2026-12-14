/-
  NRS_484B_290_o3 — NRS-484B-290

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (condition): A person who is blind and who is on foot and using a service animal or carrying a cane or walking stick white in color, or white tipped with red
    s2 (condition): has the right-of-way when entering or when on a highway, street or road
    s3 (condition): of this State
    s4 (subject): Any driver of a vehicle
    s5 (trigger): who approaches or encounters such a person
    s6 (sibling): shall yield the right-of-way
    s7 (sibling): come to a full stop, if necessary
    s8 (obligation): and take precautions before proceeding
    s9 (standard): to avoid a crash or injury to the person

  Elements (span → atoms, derived):
    s1: atoms ['ru.pedestrian_with_white_cane_or_guide_animal'], derived []
    s2: atoms ['rel.occupies', 'st.highway'], derived []
    s4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s5: atoms ['prim.closest_approach_within', 'rel.surface_gap'], derived []
    s8: atoms [], derived ['drv.motion.at_rest']

  How each is written:
    s1: the class of binder p, `ru_pedestrian_with_white_cane_or_guide_animal p`.
    s4: the class of binder s, `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    s2: some region of kind `highway` (a quantifier over the kind st.highway) that p occupies
        (`rel_occupies p h`); "when on" is the overlap at the observation, which also holds at its
        first observation ("when entering").
    s5: `prim_closest_approach_within s p` over p.pedestrian_crossing_conflict_horizon ("approaches")
        or the gap between the bodies (`rel_surface_gap s p`, the distance) below
        p.pedestrian_encounter_reach ("encounters").
    s8: "proceeding" is `rises (not (drv_motion_at_rest s))` with p.halt_speed_tolerance: at rest at
        the observation before, not at rest here.
    s9 (surrogate standard): `not (rel_contact s p)` at every observation; and, where s proceeds,
        not (p in s's path ahead (`drv_interaction_in_path_ahead s p`) with the surface gap below
        p.pedestrian_encounter_reach), and not (the centres approach within the horizon
        (`prim_closest_approach_within`) with the centre distance at closest approach
        (`prim_closest_approach_distance`) below p.pedestrian_crossing_conflict_clearance).
    s3: residue (the node's).

  No choice beyond the record's obligation text was made; no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_290_o3

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"
def vP : Arg := .var "p"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianCrossingConflictClearance : Term := .param "p.pedestrian_crossing_conflict_clearance"
def pPedestrianCrossingConflictHorizon : Term := .param "p.pedestrian_crossing_conflict_horizon"
def pPedestrianEncounterReach : Term := .param "p.pedestrian_encounter_reach"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []
/-- Class of `p`: ru.pedestrian_with_white_cane_or_guide_animal -/
def clsP : Formula := .atom "ru_pedestrian_with_white_cane_or_guide_animal" [vP] []

/-- s2: p's footprint overlaps a highway region (the whole way: street or road). -/
def onHighway : Formula :=
  .existsRegion (.lit "highway") "h" (.atom "rel_occupies" [vP, .var "h"] [])

/-- s5 "approaches": the centres approach within the conflict horizon. -/
def approaches : Formula :=
  .derived "prim_closest_approach_within" [vS, vP] [pPedestrianCrossingConflictHorizon]

/-- The gap between the bodies of s and p below the encounter reach. -/
def withinReach : Formula :=
  .cmp (.measure "rel_surface_gap" [vS, vP]) .lt pPedestrianEncounterReach

/-- Applicability: s1, s2 (p on a highway), s5 (s approaches or encounters p). -/
def applicability : Formula :=
  .and onHighway (.or approaches withinReach)

/-- s8 "proceeding": at rest at the previous observation, not at rest here. -/
def proceeds : Formula :=
  .rises (.not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]))

/-- p lies in s's path ahead with the gap between the bodies below the encounter reach. -/
def inPathWithinReach : Formula :=
  .and (.derived "drv_interaction_in_path_ahead" [vS, vP] []) withinReach

/-- s's approach brings the centres within the conflict clearance within the horizon. -/
def conflict : Formula :=
  .and approaches
    (.cmp (.quantity "prim_closest_approach_distance" [vS, vP] [pPedestrianCrossingConflictHorizon])
      .lt pPedestrianCrossingConflictClearance)

/-- Obligation: s8, s9 — no contact; on proceeding from rest, p not in the path ahead within reach
    and no conflict. -/
def obligation : Formula :=
  .and (.not (.atom "rel_contact" [vS, vP] []))
    (.implies proceeds (.and (.not inPathWithinReach) (.not conflict)))

def rule : Rule :=
  { id := "NRS_484B_290_o3"
    laws := ["NRS-484B-290"]
    binders :=
      [ { name := "s", cls := clsS }
      , { name := "p", cls := clsP } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "take precautions ... to avoid a crash or injury to the person"
          concepts := ["drv.interaction.in_path_ahead", "prim.closest_approach_distance", "prim.closest_approach_within", "rel.contact", "rel.surface_gap"]
          params := ["p.pedestrian_crossing_conflict_horizon", "p.pedestrian_crossing_conflict_clearance", "p.pedestrian_encounter_reach"]
          convention := "traffic-conflict technique: the precautions are read through the outcome they secure; the vehicle never touches the person (rel.contact), and it moves on from rest only where the person is not in its path ahead within the encounter reach (AASHTO perception-reaction distance at urban speed) and its approach does not bring the centres within the conflict clearance within the time-to-collision horizon"
          surrogate := true } ]
    residues := ["The words name the State whose law this is; every rule of this corpus is Nevada law applied to the ways it governs, so the driver's duty is the same whether or not a scene states it."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := true
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_290_o3
