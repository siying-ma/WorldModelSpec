/-
  LVMC_11_30_140_B_o1 — LVMC-11-30-140-B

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
    b11 (standard): shall immediately
    b12 (obligation): come to a full stop
    b13 (sibling): and take such precautions before proceeding
    b14 (sibling): as may be necessary to avoid an accident or injury
    b15 (sibling): to the person wholly or partially blind

  Elements (span → atoms, derived):
    b2: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    b3: atoms ['ru.pedestrian_with_white_cane_or_guide_animal'], derived []
    b4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    b6: atoms ['rel.contact'], derived []
    b7: atoms ['ru.pedestrian_with_white_cane_or_guide_animal'], derived []
    b8: atoms ['ru.pedestrian_with_white_cane_or_guide_animal'], derived []
    b9: atoms ['ru.pedestrian_with_white_cane_or_guide_animal'], derived []
    b12: atoms [], derived ['drv.motion.at_rest']

  How each is written:
    b2/b3/b4: the subject qualifies where it is a pedestrian (ru_aggregate, 165::pedestrian) not
      of the blind class, or a vehicle (ru_aggregate, 320::vehicle); the binder's class is the
      union of the two aggregates, the "not blind" condition sits in the applicability.
    b7–b9: the blind person is a road user p, quantified inside each formula (existsUser in the
      applicability, forallUser in the obligation), other than the subject (`same` negated) and
      of ru_pedestrian_with_white_cane_or_guide_animal; p is tied to the subject by the
      closest-approach primitives and rel_contact.
    b5: approaches = the subject not at rest (drv_motion_at_rest, p.halt_speed_tolerance), and
      prim_closest_approach_within (p.pedestrian_crossing_conflict_horizon), and the
      prim_closest_approach_distance below p.pedestrian_crossing_conflict_clearance.
    b6: rel_contact between subject and p, joined to b5 by `or`.
    b11/b12: at each observation where approach-or-contact with such a p rises, the subject is
      at rest at some observation of the window ahead of length p.immediate_stop_window.
    b10: the record's residue. b13–b15: siblings, not this rule.
  No choice beyond the record's applicability/obligation text; no narrowing of my own.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_30_140_B_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pImmediateStopWindow : Term := .param "p.immediate_stop_window"
def pPedestrianCrossingConflictClearance : Term := .param "p.pedestrian_crossing_conflict_clearance"
def pPedestrianCrossingConflictHorizon : Term := .param "p.pedestrian_crossing_conflict_horizon"

def zeroMetres : Term := .lit Q.zero .metre

/-- The quantified blind person (b7), bound inside each formula, never a binder. -/
def vP : Arg := .var "p"

/-- b2: a pedestrian (DEF-NRS-484A-165::pedestrian). -/
def isPedestrian (x : Arg) : Formula := .atom "ru_aggregate" [x, .lit "DEF-NRS-484A-165::pedestrian"] []

/-- b4: a vehicle (DEF-NRS-484A-320::vehicle); its driver is read through the vehicle's motion. -/
def isVehicle (x : Arg) : Formula := .atom "ru_aggregate" [x, .lit "DEF-NRS-484A-320::vehicle"] []

/-- b3, b7–b9: a person wholly or partially blind with one of the marks, read through the class. -/
def isBlind (x : Arg) : Formula := .atom "ru_pedestrian_with_white_cane_or_guide_animal" [x] []

/-- b12: at rest ("complete cessation from movement"). -/
def atRest (x : Arg) : Formula := .derived "drv_motion_at_rest" [x] [pHaltSpeedTolerance]

/-- b5: the subject, moving, approaches p — the centres come within the conflict clearance within
    the conflict time-to-collision horizon. -/
def approaches (x y : Arg) : Formula :=
  .and (.not (atRest x))
    (.and (.derived "prim_closest_approach_within" [x, y] [pPedestrianCrossingConflictHorizon])
      (.cmp (.quantity "prim_closest_approach_distance" [x, y] [pPedestrianCrossingConflictHorizon])
        .lt pPedestrianCrossingConflictClearance))

/-- b6: comes in contact with p. -/
def contacts (x y : Arg) : Formula := .atom "rel_contact" [x, y] []

/-- b5 / b6: approaches or comes in contact with. -/
def encounter (x y : Arg) : Formula := .or (approaches x y) (contacts x y)

/-- p is another road user, of the blind class (b7–b9). -/
def blindOther (y : Arg) : Formula := .and (.not (.same y vS)) (isBlind y)

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-165::pedestrian, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .or (isPedestrian vS) (isVehicle vS)

/-- b2+b3 / b4: a pedestrian not wholly or partially blind, or a vehicle. -/
def subjectQualifies : Formula := .or (.and (isPedestrian vS) (.not (isBlind vS))) (isVehicle vS)

/-- Applicability: b3 (condition): who is not wholly or partially blind; b6 (trigger): or comes in contact with; b7 (trigger): a person wholly or partially blind; b8 (condition): carrying a cane or walking stick white in color, or white tipped in red; b9 (condition): or being assisted by a person; b10 (condition): with wisdom -/
def applicability : Formula :=
  .and subjectQualifies (.existsUser "p" (.and (blindOther vP) (encounter vS vP)))

/-- Obligation: b5 (standard): who approaches; b11 (standard): shall immediately; b12 (obligation): come to a full stop -/
def obligation : Formula :=
  .forallUser "p"
    (.implies (.and (blindOther vP) (.rises (encounter vS vP)))
      (.within .time pImmediateStopWindow "s" (atRest vS)))

def rule : Rule :=
  { id := "LVMC_11_30_140_B_o1"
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
          concepts := ["drv.motion.at_rest", "prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.pedestrian_crossing_conflict_horizon", "p.pedestrian_crossing_conflict_clearance", "p.halt_speed_tolerance"]
          convention := "traffic-conflict technique: the subject, moving, approaches the person where the two would come within the conflict clearance within the conflict time-to-collision horizon"
          surrogate := false }
      , { standard := "immediately (come to a full stop)"
          concepts := ["drv.motion.at_rest"]
          params := ["p.immediate_stop_window", "p.halt_speed_tolerance"]
          convention := "stopping-time model: a stop made immediately is reached within a perception-reaction time plus the braking time from an urban speed at a comfortable deceleration"
          surrogate := false } ]
    residues := ["Under the ontology's reading of the marks of a blind pedestrian, every mark is read together through ru.pedestrian_with_white_cane_or_guide_animal ('a law that names fewer of the marks is read with all of them'), so a quality of the assisting person restricts nothing: the duty is the same whether or not the assistant has it."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_30_140_B_o1
