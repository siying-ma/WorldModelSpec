/-
  LVMC_11_40_180_C_o2 — LVMC-11-40-180-C

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): (C) Whenever any person is riding a bicycle, electric bicycle, or electric scooter
    s2 (trigger): upon a sidewalk
    s3 (sibling): such person shall yield
    s4 (sibling): the right-of-way
    s5 (sibling): to any pedestrian
    s6 (obligation): and shall give audible signal
    s7 (condition): before overtaking and passing
    s8 (condition): such pedestrian

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-025::bicycle', 'ru.aggregate=DEF-LVMC-11-02-082::electric_bicycle', 'ru.aggregate=DEF-LVMC-11-02-083::electric_scooter'], derived []
    s2: atoms ['rel.occupies', 'st.sidewalk'], derived []
    s6: atoms ['sig.horn', 'sig.siren'], derived []
    s7: atoms [], derived ['drv.interaction.passes_from_behind', 'drv.interaction.wholly_behind']
    s8: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []

  How each is written:
    s1: the class of `s` is the disjunction of the three admitted aggregates (`ru_aggregate s <id>`);
        "is riding" is the record's observable reading (controlled motion), not restated.
    s2: applicability — some region of kind `sidewalk` that the subject's footprint occupies
        (`existsRegion (.lit "sidewalk") r (rel_occupies s r)`), at the judged observation.
    s8 / s7: the event — for every road user `p` of the pedestrian aggregate, the observation at
        which `s` passes `p` from behind (`drv_interaction_passes_from_behind s p`, heading tolerance
        `p.following_heading_tolerance`). Written inside the obligation as the antecedent of an
        implication, so a scene with no pedestrian passed is compliant.
    s6: the act — `sig_horn s ∨ sig_siren s`.
    History bound (record's obligation): at the pass, `since (¬WB) (WB ∧ since WB S)` with
        WB = `drv_interaction_wholly_behind s p` and S the act. The outer `since` goes back over the
        observations at which `s` is not wholly behind `p` (alongside, and the pass itself) to the
        latest observation at which it is; there the inner `since WB S` finds S at that observation,
        at an earlier one of the same unbroken run of WB, or at the observation just before the run
        (where `since` stops: WB false there). A signal given while alongside, or before an earlier
        run behind `p`, is not counted. Where the run is under way at the first observation, `since`
        decides from what the recording holds. Three-valued `since` leaves the verdict unknown only
        where an unobserved signal, bearing or overlap could change it.

  No choice beyond the record's is made: no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_40_180_C_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The pedestrian quantified over in the obligation. -/
def vP : Arg := .var "p"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-025::bicycle, ru.aggregate=DEF-LVMC-11-02-082::electric_bicycle, ru.aggregate=DEF-LVMC-11-02-083::electric_scooter -/
def clsS : Formula :=
  .or (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-025::bicycle"] [])
    (.or (.atom "ru_aggregate" [vS, .lit "DEF-LVMC-11-02-082::electric_bicycle"] [])
      (.atom "ru_aggregate" [vS, .lit "DEF-LVMC-11-02-083::electric_scooter"] []))

/-- Applicability: s2 (trigger): upon a sidewalk — the subject's footprint overlaps a sidewalk. -/
def applicability : Formula :=
  .existsRegion (.lit "sidewalk") "r" (.atom "rel_occupies" [vS, .var "r"] [])

/-- s6: the audible signal — horn or bell sounding on the subject. -/
def signal : Formula :=
  .or (.atom "sig_horn" [vS] []) (.atom "sig_siren" [vS] [])

/-- s7: the subject lies wholly behind the pedestrian. -/
def whollyBehind : Formula :=
  .derived "drv_interaction_wholly_behind" [vS, vP] []

/-- s7 / s8: the pass of a pedestrian from behind, the event the signal precedes. -/
def passesPedestrian : Formula :=
  .and (.atom "ru_aggregate" [vP, .lit "DEF-NRS-484A-165::pedestrian"] [])
    (.derived "drv_interaction_passes_from_behind" [vS, vP] [pFollowingHeadingTolerance])

/-- The signal found in the latest run of observations wholly behind the pedestrian, or at the
    observation just before that run. -/
def signalledBeforePass : Formula :=
  .since (.not whollyBehind) (.and whollyBehind (.since whollyBehind signal))

/-- Obligation: s6 (obligation): and shall give audible signal — before overtaking and passing
    such pedestrian. -/
def obligation : Formula :=
  .forallUser "p" (.implies passesPedestrian signalledBeforePass)

def rule : Rule :=
  { id := "LVMC_11_40_180_C_o2"
    laws := ["LVMC-11-40-180-C"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_40_180_C_o2
