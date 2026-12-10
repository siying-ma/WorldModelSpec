/-
  LVMC_11_40_180_A — LVMC-11-40-180-A

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (obligation): (A) It shall be unlawful for any person to ride
    s2 (subject): a bicycle, electric bicycle, or electric scooter
    s3 (condition): upon the sidewalks
    s4 (condition): on Fremont Street between Main Street and Seventh Street
    s5 (condition): This area shall be posted with signs indicating that the riding of bicycles, electric bicycles, or electric scooters on the sidewalk is prohibited

  Elements (span → atoms, derived):
    s1: atoms [], derived ['drv.motion.at_rest']
    s2: atoms ['ru.aggregate=DEF-NRS-484A-025::bicycle', 'ru.aggregate=DEF-LVMC-11-02-082::electric_bicycle', 'ru.aggregate=DEF-LVMC-11-02-083::electric_scooter'], derived []
    s3: atoms ['rel.occupies', 'st.sidewalk'], derived []

  How each is written:
    s2: the class of `s` is the disjunction of `ru_aggregate` over the three admitted aggregate ids,
        never expanded into classes.
    s3 + s4: the applicability is "some sidewalk region w (the quantifier kind `sidewalk`, st.sidewalk)
        that the subject's footprint overlaps (rel_occupies s w) and for which the source declares
        fact.lies_on_named_street_segment of w". The fact is the region's map record, as the node
        declares it; it is unknown where undeclared.
    s1: riding is the device not at rest (the record's observable reading): the obligation is
        drv.motion.at_rest of `s` with the tolerance p.halt_speed_tolerance. The obligation does not
        name the region, so no region selection is restated there.
    s5: residue (the signs are the City's duty), not written.
    Case riding_on_listed_sidewalk (requires halt): its situation is the applicability itself, so
        `when` is `.tt`; `shown` is drv.motion.at_rest of `s`.

  No choice beyond the record's was needed: no narrowing of this session.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_40_180_A

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The sidewalk region the applicability selects. -/
def vW : Arg := .var "w"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-025::bicycle, ru.aggregate=DEF-LVMC-11-02-082::electric_bicycle, ru.aggregate=DEF-LVMC-11-02-083::electric_scooter -/
def clsS : Formula :=
  .or (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-025::bicycle"] [])
    (.or (.atom "ru_aggregate" [vS, .lit "DEF-LVMC-11-02-082::electric_bicycle"] [])
      (.atom "ru_aggregate" [vS, .lit "DEF-LVMC-11-02-083::electric_scooter"] []))

/-- Applicability: s3 (condition): upon the sidewalks; s4 (condition): on Fremont Street between Main Street and Seventh Street; s5 (condition): residue -/
def applicability : Formula :=
  .existsRegion (.lit "sidewalk") "w"
    (.and (.atom "rel_occupies" [vS, vW] [])
      (.fact "fact.lies_on_named_street_segment" [vW]))

/-- s1: the device at rest (riding read as its motion). -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- Obligation: s1 (obligation): (A) It shall be unlawful for any person to ride -/
def obligation : Formula := atRest

def rule : Rule :=
  { id := "LVMC_11_40_180_A"
    laws := ["LVMC-11-40-180-A"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases :=
      [ { name := "riding_on_listed_sidewalk"
          kind := .requires .halt
          shown := atRest
          when := .tt } ]
    assumptions := []
    intentions := []
    facts := ["fact.lies_on_named_street_segment"]
    operationalizations := []
    residues := ["the sentence directs the City to post the area; the riders' prohibition of the first sentence holds whether or not the signs are in place, so the duty is the same either way"]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_40_180_A
