/-
  NRS_484B_290_o2 — NRS-484B-290

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (condition): A person who is blind and who is on foot and using a service animal or carrying a cane or walking stick white in color, or white tipped with red
    s2 (condition): has the right-of-way when entering or when on a highway, street or road
    s3 (condition): of this State
    s4 (subject): Any driver of a vehicle
    s5 (trigger): who approaches or encounters such a person
    s6 (sibling): shall yield the right-of-way
    s7 (obligation): come to a full stop
    s8 (standard): if necessary
    s9 (sibling): and take precautions before proceeding to avoid a crash or injury to the person

  Elements (span → atoms, derived):
    s1: atoms ['ru.pedestrian_with_white_cane_or_guide_animal'], derived []
    s2: atoms ['rel.occupies', 'st.highway'], derived []
    s4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s5: atoms ['prim.closest_approach_within', 'rel.surface_gap'], derived []
    s7: atoms [], derived ['drv.motion.at_rest']

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_290_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"
def vP : Arg := .var "p"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianCrossingConflictHorizon : Term := .param "p.pedestrian_crossing_conflict_horizon"
def pPedestrianEncounterReach : Term := .param "p.pedestrian_encounter_reach"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written:
    s4 (subject): class of `s` — the admitted aggregate DEF-NRS-484A-320::vehicle (`ru_aggregate`).
    s1 (condition): class of `p` — `ru_pedestrian_with_white_cane_or_guide_animal`.
    s2 (condition): some highway region `h` (`st_highway`) whose polygon p's footprint overlaps
      (`rel_occupies p h`); "when entering" is the first observation of that overlap and is covered
      by "when on" at every observation.
    s3: residue (the node's).
    s5 (trigger): "approaches" — `prim_closest_approach_within s p` with
      p.pedestrian_crossing_conflict_horizon; "encounters" — the body gap `rel_surface_gap s p`
      below p.pedestrian_encounter_reach; the two joined by `or`.
    s7 + s8 (obligation, standard): where p lies in s's path ahead (`drv_interaction_in_path_ahead s p`)
      and the body gap is below p.pedestrian_encounter_reach, s is at rest (`drv_motion_at_rest s`
      with p.halt_speed_tolerance); elsewhere the duty is met (`implies`).
    Case `blind_pedestrian_in_path_ahead` (requires halt): `when` is the s8 situation, `shown` the
      at-rest conduct, exactly as the obligation reads them.
  No choice beyond the record's was needed: no narrowing is declared.
-/

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []
/-- Class of `p`: ru.pedestrian_with_white_cane_or_guide_animal -/
def clsP : Formula := .atom "ru_pedestrian_with_white_cane_or_guide_animal" [vP] []

/-- s2: p's footprint overlaps a highway region. -/
def onHighway : Formula :=
  .existsRegion (.lit "highway") "h"
    (.and (.atom "st_highway" [.var "h"] []) (.atom "rel_occupies" [vP, .var "h"] []))

/-- The gap between the bodies of s and p is below the encounter reach. -/
def gapWithinReach : Formula :=
  .cmp (.measure "rel_surface_gap" [vS, vP]) .lt pPedestrianEncounterReach

/-- s5: s approaches p (centres approach within the horizon) or encounters p (gap below the reach). -/
def approachesOrEncounters : Formula :=
  .or (.derived "prim_closest_approach_within" [vS, vP] [pPedestrianCrossingConflictHorizon])
      gapWithinReach

/-- Applicability: s1 (condition): A person who is blind and who is on foot and using a service animal or carrying a cane or walking stick white in color, or white tipped with red; s2 (condition): has the right-of-way when entering or when on a highway, street or road; s3 (condition): of this State; s5 (trigger): who approaches or encounters such a person -/
def applicability : Formula := .and onHighway approachesOrEncounters

/-- s8: a stop is necessary — p lies in s's path ahead within the encounter reach. -/
def stopNecessary : Formula :=
  .and (.derived "drv_interaction_in_path_ahead" [vS, vP] []) gapWithinReach

/-- s7: s at rest. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- Obligation: s7 (obligation): come to a full stop; s8 (standard): if necessary -/
def obligation : Formula := .implies stopNecessary atRest

def rule : Rule :=
  { id := "NRS_484B_290_o2"
    laws := ["NRS-484B-290"]
    binders :=
      [ { name := "s", cls := clsS }
      , { name := "p", cls := clsP } ]
    applicability := applicability
    obligation := obligation
    cases :=
      [ { name := "blind_pedestrian_in_path_ahead"
          kind := .requires .halt
          shown := atRest
          when := stopNecessary } ]
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "if necessary: a full stop is owed where the driver cannot otherwise avoid coming upon the blind person"
          concepts := ["drv.interaction.in_path_ahead", "rel.surface_gap"]
          params := ["p.pedestrian_encounter_reach"]
          convention := "a stop is necessary where the person lies in the vehicle's path ahead (drv.interaction.in_path_ahead: in front of it along its heading and within the width its body sweeps moving straight on) with the gap between their bodies below the encounter reach, the distance a vehicle covers at urban speed in one perception-reaction time (AASHTO): within it the vehicle cannot move on without coming up to the person"
          surrogate := false } ]
    residues := ["The words name the State whose law this is; every rule of this corpus is Nevada law applied to the ways it governs, so the driver's duty is the same whether or not a scene states it."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_290_o2
