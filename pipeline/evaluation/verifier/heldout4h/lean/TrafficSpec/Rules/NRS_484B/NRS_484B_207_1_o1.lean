/-
  NRS_484B_207_1_o1 — NRS-484B-207-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 1.
    s2 (subject): The driver of a vehicle
    s3 (trigger): overtaking another vehicle proceeding in the same direction
    s4 (obligation): shall pass to the left thereof
    s5 (standard): at a safe distance
    s6 (sibling): and shall not again drive to the right side of the highway
    s7 (sibling): until safely clear of the overtaken vehicle.

  Elements (span → atoms, derived):
    s2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived ['drv.interaction.passes_alongside']
    s4: atoms ['rel.bearing'], derived []

  How each is written:
    s2: class of `s` = `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    s3: applicability = some road user `v`, not `s`, of the same aggregate, with
        `drv_interaction_passes_alongside s v` (heading tolerance p.following_heading_tolerance,
        speed tolerance p.halt_speed_tolerance, as the record's applicability names them).
    s4: `rel_bearing s v "right"` (v's lateral bearing from s negative: s passes on v's left).
    s5: `rel_surface_gap s v "lateral" ≥ p.passing_lateral_clearance` (the operationalization).
    Obligation: for every `v` satisfying the s3 selection (restated whole), s4 ∧ s5.
    s6, s7 are the sibling node's. No choice beyond the record's was made; no narrowing added.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_207_1_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPassingLateralClearance : Term := .param "p.passing_lateral_clearance"

def zeroMetres : Term := .lit Q.zero .metre

/-- The road user overtaken, bound by the formulas' own user quantifiers. -/
def vV : Arg := .var "v"

/-- The admitted aggregate the node claims (DEF-NRS-484A-320, "vehicle"). -/
def aggVehicle : Arg := .lit "DEF-NRS-484A-320::vehicle"

/-- s2: the subject is of the vehicle aggregate ("driver" read through its controlled motion, the
    record's observable reading). -/
def clsS : Formula := .atom "ru_aggregate" [vS, aggVehicle] []

/-- s3: `s` passes alongside `v` (abreast, aligned headings, faster) and `v`, another road user, is
    of the vehicle aggregate ("another vehicle proceeding in the same direction"). -/
def overtakes (v : Arg) : Formula :=
  .and (.not (.same vS v))
    (.and (.atom "ru_aggregate" [v, aggVehicle] [])
      (.derived "drv_interaction_passes_alongside" [vS, v]
        [pFollowingHeadingTolerance, pHaltSpeedTolerance]))

/-- Applicability: s3 — some other vehicle that `s` passes alongside. -/
def applicability : Formula := .existsUser "v" (overtakes vV)

/-- s4: the overtaken vehicle lies on `s`'s right (the lateral component of its bearing negative),
    i.e. `s` passes to its left. -/
def passesToLeft (v : Arg) : Formula := .atom "rel_bearing" [vS, v, .lit "right"] []

/-- s5: the lateral component of the surface gap is at least p.passing_lateral_clearance. -/
def safeLateralGap (v : Arg) : Formula :=
  .cmp (.measure "rel_surface_gap" [vS, v, .lit "lateral"]) .ge pPassingLateralClearance

/-- Obligation: s4, s5 — for every vehicle `s` passes alongside, it lies on `s`'s right and the
    lateral gap between the bodies is at least the clearance. -/
def obligation : Formula :=
  .forallUser "v" (.implies (overtakes vV) (.and (passesToLeft vV) (safeLateralGap vV)))

def rule : Rule :=
  { id := "NRS_484B_207_1_o1"
    laws := ["NRS-484B-207-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "at a safe distance"
          concepts := ["rel.surface_gap"]
          params := ["p.passing_lateral_clearance"]
          convention := "lateral passing clearance: while abreast, the lateral component of the gap between the two bodies (rel.surface_gap, \"distance between the nearest points of two bodies\") is at least p.passing_lateral_clearance, the clearance between two passenger cars travelling centred in adjacent design lanes less their lateral wander"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_207_1_o1
