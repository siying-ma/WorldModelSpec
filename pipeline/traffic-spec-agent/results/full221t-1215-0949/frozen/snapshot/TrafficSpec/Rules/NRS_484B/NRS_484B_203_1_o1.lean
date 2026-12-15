/-
  NRS_484B_203_1_o1 — NRS-484B-203-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 1.
    s2 (subject): Drivers of vehicles
    s3 (condition): proceeding in opposite directions
    s4 (obligation): shall pass each other keeping to the right
    s5 (boilerplate): and
    s6 (sibling): upon highways having width for not more than one line of traffic in each direction
    s7 (sibling): each driver
    s8 (sibling): shall give to the other at least one-half of the paved portion of the highway
    s9 (sibling): as nearly as possible

  Elements (span → atoms, derived):
    s2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s3: atoms [], derived ['drv.interaction.passes_oncoming', 'drv.motion.at_rest']
    s4: atoms ['rel.bearing'], derived ['drv.interaction.passes_oncoming']

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_203_1_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pOncomingHeadingTolerance : Term := .param "p.oncoming_heading_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written:
    s2: the subject's class is `ru_aggregate s DEF-NRS-484A-320::vehicle`; the other vehicle of the
        pair is a road user `o` quantified in each formula, carrying the same aggregate.
    s3: "proceeding" is `not (drv_motion_at_rest x)` for each of s and o with p.halt_speed_tolerance;
        "in opposite directions" (and the meeting the duty speaks of) is
        `drv_interaction_passes_oncoming s o` with p.oncoming_heading_tolerance.
    s4: "pass each other keeping to the right" — every such o lies on the left of s:
        `rel_bearing s o "left"` (lateral component of the bearing positive, a's frame), as the
        record's own narrowing on s4 reads it. The selection of o is restated whole in the
        obligation (o ≠ s, a vehicle, not at rest, passing s oncoming).
  No reading of this file's own beyond the record's.
-/

def vO : Arg := .var "o"
def vehicleAgg : Arg := .lit "DEF-NRS-484A-320::vehicle"

def isVehicle (x : Arg) : Formula := .atom "ru_aggregate" [x, vehicleAgg] []
def proceeding (x : Arg) : Formula := .not (.derived "drv_motion_at_rest" [x] [pHaltSpeedTolerance])

/-- The other vehicle `o` of the pair: another road user, a vehicle, moving, passing s oncoming. -/
def oncomingPartner : Formula :=
  .and (.not (.same vS vO))
    (.and (isVehicle vO)
      (.and (proceeding vO)
        (.derived "drv_interaction_passes_oncoming" [vS, vO] [pOncomingHeadingTolerance])))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := isVehicle vS

/-- Applicability: s3 (condition): proceeding in opposite directions -/
def applicability : Formula :=
  .and (proceeding vS) (.existsUser "o" oncomingPartner)

/-- Obligation: s4 (obligation): shall pass each other keeping to the right -/
def obligation : Formula :=
  .forallUser "o" (.implies oncomingPartner (.atom "rel_bearing" [vS, vO, .lit "left"] []))

def rule : Rule :=
  { id := "NRS_484B_203_1_o1"
    laws := ["NRS-484B-203-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_203_1_o1
