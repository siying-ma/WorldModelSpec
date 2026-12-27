/-
  LVMC_11_40_180_C_o2 — LVMC-11-40-180-C

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    e1 (subject): (C) Whenever any person is riding a bicycle, electric bicycle, or electric scooter
    e2 (condition): upon a sidewalk
    f3 (sibling): such person shall yield the right-of-way to any pedestrian
    f4 (obligation): and shall give audible signal
    f5 (condition): before overtaking and passing
    f6 (condition): such pedestrian

  Elements (span → atoms, derived):
    e1: atoms ['ru.aggregate=DEF-NRS-484A-025::bicycle', 'ru.aggregate=DEF-LVMC-11-02-082::electric_bicycle', 'ru.aggregate=DEF-LVMC-11-02-083::electric_scooter'], derived []
    e2: atoms ['rel.occupies', 'st.sidewalk'], derived []
    f4: atoms ['sig.horn', 'sig.siren'], derived []
    f5: atoms [], derived ['drv.interaction.draws_ahead_from_behind', 'drv.interaction.wholly_behind']
    f6: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []

  How each span is written:
    e1: the class of `s` is the disjunction of the three admitted aggregates (`ru_aggregate`).
    e2: some region of kind `sidewalk` that `s` occupies (`rel_occupies s r`), in the applicability.
    f6: a road user `p` of the pedestrian aggregate; bound by `existsUser` in the applicability and
        by `forallUser` in the obligation, where the same selection (pedestrian aggregate and the
        draws-ahead event of `s` past it) is written again, so every pedestrian `s` draws ahead of at
        the observation owes its own signal.
    f5: the event is `drv_interaction_draws_ahead_from_behind s p`. "Before" is the record's history
        bound: with B = `drv_interaction_wholly_behind p s` (p wholly behind s) and
        A = audible signal ∧ `drv_interaction_wholly_behind s p` (s wholly behind p), the
        obligation at the event is `since B (since (¬B) A)`. At the event B holds and did not at the
        observation before (the concept's contract), so the outer `since` hands the judgment to the
        observation before the event, and the inner `since` searches back from there through the
        observations at which p does not lie wholly behind s for an observation at which A held: the
        search ends exactly at the latest earlier observation at which p lay wholly behind s (the
        previous event of s past p and its sequel), or at the recording's first observation; nothing
        else ends it, and no parameter bounds it. A signal before the previous event does not
        discharge the new one. Unknown where a signal or a relation is unobserved in the search and
        the act is found nowhere.
    f4: the audible signal is `sig_horn s ∨ sig_siren s` (horn, or bell or whistle), the record's
        reading.
  No choice beyond the record's was needed: no narrowing of this file's own.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_40_180_C_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The pedestrian passed (quantifier variable). -/
def vP : Arg := .var "p"

def zeroMetres : Term := .lit Q.zero .metre

def aggBicycle : String := "DEF-NRS-484A-025::bicycle"
def aggEBike : String := "DEF-LVMC-11-02-082::electric_bicycle"
def aggEScooter : String := "DEF-LVMC-11-02-083::electric_scooter"
def aggPedestrian : String := "DEF-NRS-484A-165::pedestrian"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-025::bicycle, ru.aggregate=DEF-LVMC-11-02-082::electric_bicycle, ru.aggregate=DEF-LVMC-11-02-083::electric_scooter -/
def clsS : Formula :=
  .or (.atom "ru_aggregate" [vS, .lit aggBicycle] [])
    (.or (.atom "ru_aggregate" [vS, .lit aggEBike] [])
      (.atom "ru_aggregate" [vS, .lit aggEScooter] []))

/-- e2: `s`'s footprint overlaps a sidewalk. -/
def onSidewalk : Formula :=
  .existsRegion (.lit "sidewalk") "r" (.atom "rel_occupies" [vS, .var "r"] [])

/-- f6 + f5: `p` is a pedestrian and `s` draws ahead of it from behind at the observation. -/
def passesPedestrian : Formula :=
  .and (.atom "ru_aggregate" [vP, .lit aggPedestrian] [])
    (.derived "drv_interaction_draws_ahead_from_behind" [vS, vP] [])

/-- Applicability: e2 (condition): upon a sidewalk; f5 (condition): before overtaking and passing; f6 (condition): such pedestrian -/
def applicability : Formula :=
  .and onSidewalk (.existsUser "p" passesPedestrian)

/-- f4: an audible signal of `s`: horn, or bell or whistle. -/
def audible : Formula :=
  .or (.atom "sig_horn" [vS] []) (.atom "sig_siren" [vS] [])

/-- p lies wholly behind s (along s's heading): the relation whose latest earlier occurrence ends
    the search. -/
def pBehindS : Formula := .derived "drv_interaction_wholly_behind" [vP, vS] []

/-- The act: the signal sounds while s lies wholly behind p (along p's heading). -/
def act : Formula :=
  .and audible (.derived "drv_interaction_wholly_behind" [vS, vP] [])

/-- The act found in the search back from the observation before the event to the latest earlier
    observation at which p lay wholly behind s (or the recording's first observation). -/
def signalledBefore : Formula :=
  .since pBehindS (.since (.not pBehindS) act)

/-- Obligation: f4 (obligation): and shall give audible signal -/
def obligation : Formula :=
  .forallUser "p" (.implies passesPedestrian signalledBefore)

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
