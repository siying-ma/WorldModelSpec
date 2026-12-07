/-
  LVMC_11_22_040_o1 — LVMC-11-22-040

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): The driver of a vehicle
    o1 (obligation): shall not drive within any sidewalk area
    e1 (exception): except at a permanent or temporary driveway
    o2 (sibling): or permit such vehicle to stand thereon

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    o1: atoms ['st.sidewalk', 'rel.occupies'], derived ['drv.motion.at_rest']
    e1: atoms ['st.driveway_or_alley_entrance', 'rel.occupies'], derived []

  How each span is written:
    s1: the class of `s` is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`; "the driver" is the
        record's observable reading (the vehicle's own motion), not restated here.
    o1: "within any sidewalk area" is some region of kind `sidewalk` the subject's footprint
        overlaps (`existsRegion sidewalk w (rel_occupies s w)`), in the applicability; "shall not
        drive" there is the obligation that the subject be at rest, `drv_motion_at_rest s` with
        `p.halt_speed_tolerance` (moving there violates; at rest complies; unknown speed is unknown).
    e1: lifts_duty, negated in the applicability: no region of kind `driveway_or_alley_entrance`
        that the subject's footprint overlaps and whose private attribute is recorded true
        (`st_driveway_or_alley_entrance_private`); an overlapped entrance whose private attribute is
        unrecorded leaves the applicability unknown. "permanent or temporary" adds no restriction.
        The exception speaks of where the vehicle is (at a driveway), not of the sidewalk region
        selected, so it stays in the applicability alone; the obligation quantifies over no region.
    case within_sidewalk_area (requires halt): its `when` is the whole applicability (sidewalk
        overlapped, no private entrance overlapped); `shown` is the subject at rest.

  No choice beyond the record's was made; no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_22_040_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- o1: the subject's footprint overlaps some sidewalk region. -/
def withinSidewalk : Formula :=
  .existsRegion (.lit "sidewalk") "w" (.atom "rel_occupies" [vS, .var "w"] [])

/-- e1: the subject's footprint overlaps some driveway entrance recorded private. -/
def atDriveway : Formula :=
  .existsRegion (.lit "driveway_or_alley_entrance") "e"
    (.and (.atom "rel_occupies" [vS, .var "e"] [])
          (.atom "st_driveway_or_alley_entrance_private" [.var "e"] []))

/-- Applicability: o1's place, with e1 (exception, lifts_duty: negated): except at a permanent or temporary driveway -/
def applicability : Formula := .and withinSidewalk (.not atDriveway)

/-- The subject at rest (drv.motion.at_rest). -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- Obligation: o1 (obligation): shall not drive within any sidewalk area -/
def obligation : Formula := atRest

def rule : Rule :=
  { id := "LVMC_11_22_040_o1"
    laws := ["LVMC-11-22-040"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases :=
      [ { name := "within_sidewalk_area"
          kind := .requires .halt
          shown := atRest
          when := applicability } ]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_22_040_o1
