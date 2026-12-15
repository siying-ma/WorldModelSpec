/-
  LVMC_11_30_140_B_o2 — LVMC-11-30-140-B

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    b1 (boilerplate): (B)
    b2 (subject): Any pedestrian
    b3 (condition): who is not wholly or partially blind
    b4 (subject): or any driver of any vehicle
    b5 (standard): who approaches
    b6 (trigger): or comes in contact with
    b7 (trigger): a person wholly or partially blind
    b8 (condition): carrying a cane or walking stick white in color, or white tipped in red
    b9 (condition): or being assisted by a person
    b10 (condition): with wisdom
    b11 (sibling): shall immediately
    b12 (sibling): come to a full stop
    b13 (obligation): and take such precautions before proceeding
    b14 (standard): as may be necessary to avoid an accident or injury
    b15 (condition): to the person wholly or partially blind

  Elements (span → atoms, derived):
    b2: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    b3: atoms ['ru.pedestrian_with_white_cane_or_guide_animal'], derived []
    b4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    b6: atoms ['rel.contact'], derived []
    b7: atoms ['ru.pedestrian_with_white_cane_or_guide_animal'], derived []
    b8: atoms ['ru.pedestrian_with_white_cane_or_guide_animal'], derived []
    b9: atoms ['ru.pedestrian_with_white_cane_or_guide_animal'], derived []
    b13: atoms [], derived ['drv.motion.at_rest']
    b15: atoms ['ru.pedestrian_with_white_cane_or_guide_animal'], derived []

  How each is written:
    b2/b4  class of `s`: ru_aggregate s "DEF-NRS-484A-165::pedestrian" ∨ ru_aggregate s
           "DEF-NRS-484A-320::vehicle".
    b3     applicability: the pedestrian limb carries ¬ru_pedestrian_with_white_cane_or_guide_animal s;
           the vehicle limb does not ("pedestrian not blind, or vehicle").
    b7/b8/b9/b15  one quantified road user p (≠ s) of ru_pedestrian_with_white_cane_or_guide_animal,
           in the applicability (∃p) and again in the obligation (∀p): the marks are read together
           through the class.
    b5/b6  the trigger "approaches or comes in contact with" p: the b5 operationalization (centres
           approach within p.pedestrian_crossing_conflict_horizon to a closest centre distance below
           p.pedestrian_crossing_conflict_clearance) or rel_contact s p. This is what ties the
           quantified p to the subject in the applicability.
    b13    proceeding = `rises (¬ drv_motion_at_rest s [p.halt_speed_tolerance])`: not at rest here,
           at rest at the previous observation.
    b14    at a proceeding observation, for every blind p: ¬rel_contact s p and no closest-approach
           conflict (within the horizon and below the clearance). Surrogate, as the node declares.
    b10    residue (the node's).
    b11/b12 sibling spans, not this node's.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_30_140_B_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The quantified blind person. -/
def vP : Arg := .var "p"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianCrossingConflictClearance : Term := .param "p.pedestrian_crossing_conflict_clearance"
def pPedestrianCrossingConflictHorizon : Term := .param "p.pedestrian_crossing_conflict_horizon"

def zeroMetres : Term := .lit Q.zero .metre

/-- b2: the subject is of the pedestrian aggregate. -/
def pedestrianS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-165::pedestrian"] []

/-- b4: the subject is of the vehicle aggregate. -/
def vehicleS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- b3/b7/b8/b9/b15: a road user of the blind-pedestrian class. -/
def blind (x : Arg) : Formula := .atom "ru_pedestrian_with_white_cane_or_guide_animal" [x] []

/-- b6: the bodies of s and p touch or overlap. -/
def contactSP : Formula := .atom "rel_contact" [vS, vP] []

/-- b5/b14: the centres of s and p approach within the conflict horizon to a closest centre distance
    below the conflict clearance. -/
def conflictSP : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, vP] [pPedestrianCrossingConflictHorizon])
    (.cmp (.quantity "prim_closest_approach_distance" [vS, vP] [pPedestrianCrossingConflictHorizon])
      .lt pPedestrianCrossingConflictClearance)

/-- p is a blind road user other than the subject. -/
def blindOther : Formula := .and (blind vP) (.not (.same vP vS))

/-- b13: the subject proceeds — not at rest here, at rest at the previous observation. -/
def proceeds : Formula :=
  .rises (.not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-165::pedestrian, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .or pedestrianS vehicleS

/-- Applicability: a pedestrian not blind (b2, b3) or a vehicle (b4), who approaches (b5) or comes in
    contact with (b6) a blind person (b7, b8, b9, b15). -/
def applicability : Formula :=
  .and (.or (.and pedestrianS (.not (blind vS))) vehicleS)
    (.existsUser "p" (.and blindOther (.or conflictSP contactSP)))

/-- Obligation: when proceeding (b13), for every blind person p, no contact and no conflict (b5, b14). -/
def obligation : Formula :=
  .implies proceeds
    (.forallUser "p" (.implies blindOther (.and (.not contactSP) (.not conflictSP))))

def rule : Rule :=
  { id := "LVMC_11_30_140_B_o2"
    laws := ["LVMC-11-30-140-B"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "approaches (a blind person)"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.pedestrian_crossing_conflict_horizon", "p.pedestrian_crossing_conflict_clearance"]
          convention := "traffic-conflict technique: the subject approaches the person where the two would come within the conflict clearance within the conflict time-to-collision horizon"
          surrogate := false }
      , { standard := "such precautions as may be necessary to avoid an accident or injury"
          concepts := ["drv.motion.at_rest", "prim.closest_approach_distance", "prim.closest_approach_within", "rel.contact"]
          params := ["p.pedestrian_crossing_conflict_horizon", "p.pedestrian_crossing_conflict_clearance", "p.halt_speed_tolerance"]
          convention := "traffic-conflict technique: the precaution before proceeding is shown where the subject moves off from rest only when neither a time-to-collision conflict below the clearance within the horizon nor a contact with the blind person holds"
          surrogate := true } ]
    residues := ["Every mark of a blind pedestrian is read together through ru.pedestrian_with_white_cane_or_guide_animal ('a law that names fewer of the marks is read with all of them'), so a quality of the assisting person restricts nothing: the duty is the same whether or not the assistant has it."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := true
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_30_140_B_o2
