/-
  LVMC_11_52_040_A — LVMC-11-52-040-A

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (reference): Except as otherwise provided in this Chapter
    s2 (subject): (A) No person
    s3 (obligation): shall stand or park
    s4 (subject): a vehicle
    s5 (condition): in a roadway
    s6 (exception): other than parallel with the edge of the roadway headed in the direction of lawful traffic movement

  Elements (span → atoms, derived):
    s2: atoms ['ru.subject'], derived []
    s3: atoms [], derived ['drv.motion.standing']
    s4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s5: atoms ['rel.occupies', 'st.roadway'], derived []
    s6: atoms ['kin.heading', 'st.lane_direction', 'rel.occupies', 'st.lane', 'st.roadway'], derived []

  Compositions (span → node, as, map):
    s1: LVMC_11_52_070 as exception map {'s': 's'}

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_52_040_A

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pParallelParkingHeadingTolerance : Term := .param "p.parallel_parking_heading_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written:
    s2 "No person": `ru_subject s` — the judged road user is the subject binder.
    s4 "a vehicle": `ru_aggregate s "DEF-NRS-484A-320::vehicle"`, the binder's class.
    s5 "in a roadway": some region of kind `roadway` (or a kind refining it) that `s` occupies
       (`rel_occupies`).
    s1 "Except as otherwise provided in this Chapter": `.not (.ruleApplies "LVMC_11_52_070" [s ↦ s])`
       in the applicability (composition `as: exception`).
    s3 "shall stand or park": the duty is `.not (drv_motion_standing s [p.halt_speed_tolerance])`.
    s6 "other than parallel … headed in the direction of lawful traffic movement" (meets_duty):
       `.or` beside the duty. For every `lane` region and every `roadway` region `s` occupies, the
       dot product of the normalised heading (kin_heading x/y) with the normalised designated
       direction (st_lane_direction x/y) is at least p.parallel_parking_heading_tolerance. The
       record's "at least one such region carries an observed direction" follows from the
       applicability (an occupied roadway) and the roadway clause, so it is no separate conjunct.
       A carrier whose direction is unobserved makes its comparison unknown, as the record states.
  No choice beyond the record's was made; no narrowing is declared.
-/

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s5: `s` occupies some roadway region. -/
def inRoadway : Formula :=
  .existsRegion (.lit "roadway") "r" (.atom "rel_occupies" [vS, .var "r"] [])

/-- Applicability: s2 subject; s5 (condition): in a roadway; s1: not where LVMC_11_52_070 applies. -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.and inRoadway
      (.not (.ruleApplies "LVMC_11_52_070" [("s", "s")])))

/-- The component of `s`'s normalised heading along the normalised designated direction of region `r`. -/
def headingAlong (r : String) : Term :=
  .add (.mul (.measure "kin_heading" [vS, .lit "x"]) (.measure "st_lane_direction" [.var r, .lit "x"]))
       (.mul (.measure "kin_heading" [vS, .lit "y"]) (.measure "st_lane_direction" [.var r, .lit "y"]))

/-- `s` is aligned with (parallel to and headed along) the designated direction of region `r`. -/
def alignedWith (r : String) : Formula :=
  .cmp (headingAlong r) .ge pParallelParkingHeadingTolerance

/-- Every occupied region of the kind is aligned with. -/
def allAligned (kind : String) : Formula :=
  .forallRegion (.lit kind) "c"
    (.implies (.atom "rel_occupies" [vS, .var "c"] []) (alignedWith "c"))

/-- s6: parallel with the edge of the roadway, headed in the direction of lawful traffic movement.
    The record's "at least one such region carries an observed direction" is not a separate
    conjunct: where the rule applies `s` occupies a roadway, so the roadway clause holding
    (decided true) already places an observed, aligned direction on an occupied carrier; a
    separate existential would never change a verdict (the gate found it vacuous). -/
def parallelHeaded : Formula :=
  .and (allAligned "lane") (allAligned "roadway")

/-- s3: standing (or parking, a kind of standing). -/
def standing : Formula := .derived "drv_motion_standing" [vS] [pHaltSpeedTolerance]

/-- Obligation: s3 (obligation): shall stand or park; s6 (exception, meets_duty: beside the duty): other than parallel with the edge of the roadway headed in the direction of lawful traffic movement -/
def obligation : Formula := .or (.not standing) parallelHeaded

def rule : Rule :=
  { id := "LVMC_11_52_040_A"
    laws := ["LVMC-11-52-040-A"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_52_040_A
