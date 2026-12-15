/-
  LVMC_11_40_140_o1 — LVMC-11-40-140

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): The operator of a bicycle, electric bicycle, or electric scooter
    s2 (condition): within a business or residence district
    s3 (trigger): entering into or emerging from an alley, driveway or building
    s4 (obligation): shall stop such vehicle
    s5 (condition): immediately prior to driving onto a sidewalk or onto the sidewalk area extending across any alleyway, driveway or building
    s6 (sibling): yielding the right-of-way to
    s7 (sibling): any pedestrian
    s8 (sibling): as may be necessary to avoid collision

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-025::bicycle', 'ru.aggregate=DEF-LVMC-11-02-082::electric_bicycle', 'ru.aggregate=DEF-LVMC-11-02-083::electric_scooter'], derived []
    s3: atoms ['rel.occupies', 'st.driveway_or_alley_entrance'], derived ['drv.position.leaves_region']
    s4: atoms [], derived ['drv.motion.at_rest']
    s5: atoms ['kin.path_length', 'rel.occupies', 'st.sidewalk'], derived ['drv.position.enters_region']

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_40_140_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written:
    s1: the disjunction of the three admitted aggregates, `ru_aggregate s <id>`.
    s2: the declared assumption `asm.in_business_or_residence_district`.
    s3: for some region e of kind `driveway_or_alley_entrance` (any kind of entrance: driveway,
        private road, alley, property — no kind is singled out), `rel_occupies s e` or
        `drv_position_leaves_region s e` (the footprint on e here or at the observation before).
    s5: for a region w of kind `sidewalk`, `drv_position_enters_region s w` at the judged
        observation. 'immediately prior' is a `.path` window of `p.stop_point_tolerance` behind
        the entry (distance the subject travelled, kin.path_length), cut at the recording's start.
    s4: inside that window, some observation at which `drv_motion_at_rest s p.halt_speed_tolerance`
        holds with the footprint not on w (`not (rel_occupies s w)`).
  The obligation repeats the whole selection of w (entry from an entrance occupied or just left)
  and owes the halt for every such w. No reading beyond the record's was chosen.
-/

def vW : Arg := .var "w"
def vE : Arg := .var "e"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-025::bicycle, ru.aggregate=DEF-LVMC-11-02-082::electric_bicycle, ru.aggregate=DEF-LVMC-11-02-083::electric_scooter -/
def clsS : Formula :=
  .or (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-025::bicycle"] [])
    (.or (.atom "ru_aggregate" [vS, .lit "DEF-LVMC-11-02-082::electric_bicycle"] [])
         (.atom "ru_aggregate" [vS, .lit "DEF-LVMC-11-02-083::electric_scooter"] []))

/-- s3: at an entrance (alley, driveway or building), now or at the observation just before. -/
def atEntrance : Formula :=
  .existsRegion (.lit "driveway_or_alley_entrance") "e"
    (.or (.atom "rel_occupies" [vS, vE] [])
         (.derived "drv_position_leaves_region" [vS, vE] []))

/-- s3 + s5: the selection of the sidewalk region w: entered here, from an entrance. -/
def entersFromEntrance : Formula :=
  .and (.derived "drv_position_enters_region" [vS, vW] []) atEntrance

/-- Applicability: s2 (condition): within a business or residence district; s3 (trigger): entering into or emerging from an alley, driveway or building; s5 (condition): immediately prior to driving onto a sidewalk or onto the sidewalk area extending across any alleyway, driveway or building -/
def applicability : Formula :=
  .and (.asm "asm.in_business_or_residence_district")
    (.existsRegion (.lit "sidewalk") "w" entersFromEntrance)

/-- s4 + s5 'immediately prior': at rest, short of w, within the last stop-point tolerance of path. -/
def haltedShortOf : Formula :=
  .onceWithin .path pStopPointTolerance "s"
    (.and (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
          (.not (.atom "rel_occupies" [vS, vW] [])))

/-- Obligation: s4 (obligation): shall stop such vehicle -/
def obligation : Formula :=
  .forallRegion (.lit "sidewalk") "w"
    (.implies entersFromEntrance haltedShortOf)

def rule : Rule :=
  { id := "LVMC_11_40_140_o1"
    laws := ["LVMC-11-40-140"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := ["asm.in_business_or_residence_district"]
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_40_140_o1
