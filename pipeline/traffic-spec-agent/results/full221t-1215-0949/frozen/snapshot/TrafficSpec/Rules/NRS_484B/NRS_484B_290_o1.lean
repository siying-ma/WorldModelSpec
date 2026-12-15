/-
  NRS_484B_290_o1 — NRS-484B-290

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (condition): A person who is blind and who is on foot and using a service animal or carrying a cane or walking stick white in color, or white tipped with red
    s2 (condition): has the right-of-way when entering or when on a highway, street or road
    s3 (condition): of this State
    s4 (subject): Any driver of a vehicle
    s5 (trigger): who approaches or encounters such a person
    s6 (obligation): shall yield the right-of-way
    s7 (sibling): come to a full stop, if necessary
    s8 (sibling): and take precautions before proceeding to avoid a crash or injury to the person

  Elements (span → atoms, derived):
    s1: atoms ['ru.pedestrian_with_white_cane_or_guide_animal'], derived []
    s2: atoms ['rel.occupies', 'st.highway'], derived []
    s4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s5: atoms ['prim.closest_approach_within', 'rel.surface_gap'], derived []
    s6: atoms ['prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.motion.at_rest']

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_290_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"
def vP : Arg := .var "p"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianCrossingConflictClearance : Term := .param "p.pedestrian_crossing_conflict_clearance"
def pPedestrianCrossingConflictHorizon : Term := .param "p.pedestrian_crossing_conflict_horizon"
def pPedestrianEncounterReach : Term := .param "p.pedestrian_encounter_reach"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written:
    s4: class of `s` — `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    s1: class of `p` — `ru_pedestrian_with_white_cane_or_guide_animal p`.
    s2: some region of kind `highway` (a quantifier over the kind, which covers every kind refining
        it) whose footprint overlap with `p` holds (`rel_occupies p h`).
    s3: residue (the node's).
    s5: approaches — `prim_closest_approach_within s p` over the conflict horizon; or encounters —
        the surface gap between `s` and `p` (distance read, no component) below the encounter reach.
    s6: yields — `drv_motion_at_rest s` with the halt-speed tolerance, or no approach within the
        horizon, or the closest-approach centre distance not below the conflict clearance.
  No choice beyond the record's was made: no narrowing.
-/

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []
/-- Class of `p`: ru.pedestrian_with_white_cane_or_guide_animal -/
def clsP : Formula := .atom "ru_pedestrian_with_white_cane_or_guide_animal" [vP] []

/-- s2: `p` on a highway, street or road. -/
def onHighway : Formula :=
  .existsRegion (.lit "highway") "h" (.atom "rel_occupies" [vP, .var "h"] [])

/-- s5 'approaches': the centres approach within the conflict horizon. -/
def approaches : Formula :=
  .derived "prim_closest_approach_within" [vS, vP] [pPedestrianCrossingConflictHorizon]

/-- s5 'encounters': the gap between the bodies is below the encounter reach. -/
def encounters : Formula :=
  .cmp (.measure "rel_surface_gap" [vS, vP]) .lt pPedestrianEncounterReach

/-- Applicability: s1 (condition): A person who is blind and who is on foot and using a service animal or carrying a cane or walking stick white in color, or white tipped with red; s2 (condition): has the right-of-way when entering or when on a highway, street or road; s3 (condition): of this State; s5 (trigger): who approaches or encounters such a person -/
def applicability : Formula :=
  .and onHighway (.or approaches encounters)

/-- s6: the closest approach within the horizon comes within the conflict clearance. -/
def conflict : Formula :=
  .and approaches
    (.cmp (.quantity "prim_closest_approach_distance" [vS, vP] [pPedestrianCrossingConflictHorizon])
      .lt pPedestrianCrossingConflictClearance)

/-- Obligation: s6 (obligation): shall yield the right-of-way -/
def obligation : Formula :=
  .or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]) (.not conflict)

def rule : Rule :=
  { id := "NRS_484B_290_o1"
    laws := ["NRS-484B-290"]
    binders :=
      [ { name := "s", cls := clsS }
      , { name := "p", cls := clsP } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := ["The words name the State whose law this is; every rule of this corpus is Nevada law applied to the ways it governs, so the driver's duty is the same whether or not a scene states it."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_290_o1
