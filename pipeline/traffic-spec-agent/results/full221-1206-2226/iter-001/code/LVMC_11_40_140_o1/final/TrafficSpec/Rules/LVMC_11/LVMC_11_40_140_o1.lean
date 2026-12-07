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
    s3: atoms ['rel.occupies', 'st.driveway_or_alley_entrance'], derived []
    s4: atoms [], derived ['drv.motion.at_rest']
    s5: atoms ['kin.path_length', 'rel.occupies', 'st.sidewalk'], derived ['drv.position.enters_region']

  How each is written:
    s1: the class of `s` is the disjunction of the three `ru_aggregate` atoms with the admitted ids.
    s2: `.asm "asm.in_business_or_residence_district"` in the applicability.
    s3: some region of kind `driveway_or_alley_entrance` (any kind of entrance) that the subject's
        footprint occupies at the judged observation or at the one before; "at the one before" is
        `rises (not occupies)` (not occupied here, occupied at the previous observation), so the
        disjunction is exactly occupied-now ∨ occupied-before, false at the first observation's
        missing predecessor.
    s5: some `sidewalk` region `w` that the subject enters here (drv.position.enters_region); the
        "immediately prior" window is a `.path` window of p.stop_point_tolerance (kin.path_length).
    s4: within that window, an observation at which drv.motion.at_rest (p.halt_speed_tolerance)
        holds and the footprint does not occupy `w` (`onceWithin .path`).
    The obligation repeats the applicability's whole selection of `w` (entered, from an entrance)
    and requires the halt for every selected sidewalk (each entry owes its own halt).
  No choice beyond the record was made; no narrowing is declared.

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

/-- s1: membership of one admitted aggregate. -/
def agg (id : String) : Formula := .atom "ru_aggregate" [vS, .lit id] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-025::bicycle, ru.aggregate=DEF-LVMC-11-02-082::electric_bicycle, ru.aggregate=DEF-LVMC-11-02-083::electric_scooter -/
def clsS : Formula :=
  .or (agg "DEF-NRS-484A-025::bicycle")
    (.or (agg "DEF-LVMC-11-02-082::electric_bicycle") (agg "DEF-LVMC-11-02-083::electric_scooter"))

/-- rel.occupies of the subject's footprint on a region variable. -/
def occ (r : String) : Formula := .atom "rel_occupies" [vS, .var r] []

/-- s5: the subject's footprint enters the sidewalk region `w` at this observation. -/
def entersW : Formula := .derived "drv_position_enters_region" [vS, .var "w"] []

/-- s3: the subject's footprint overlaps a driveway or alley entrance `e` (any kind) here or at
    the observation before: occupied here, or not here having been at the previous observation
    (`rises (not occ)`), i.e. occ-now ∨ occ-previous. -/
def atEntrance : Formula :=
  .existsRegion (.lit "driveway_or_alley_entrance") "e" (.or (occ "e") (.rises (.not (occ "e"))))

/-- The record's whole selection of the sidewalk `w`: entered here, from an entrance. -/
def selected : Formula := .and entersW atEntrance

/-- Applicability: s2 (condition): within a business or residence district; s3 (trigger): entering into or emerging from an alley, driveway or building; s5 (condition): immediately prior to driving onto a sidewalk or onto the sidewalk area extending across any alleyway, driveway or building -/
def applicability : Formula :=
  .and (.asm "asm.in_business_or_residence_district")
    (.existsRegion (.lit "sidewalk") "w" selected)

/-- s4: at rest (DEF-NRS-484A-255), with the footprint off the sidewalk `w` entered. -/
def haltShort : Formula := .and (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]) (.not (occ "w"))

/-- Obligation: s4 (obligation): shall stop such vehicle — for every sidewalk selected as in the
    applicability, a halt off it at some observation within the last p.stop_point_tolerance of
    distance travelled (a .path window over kin.path_length, cut at the recording's start). -/
def obligation : Formula :=
  .forallRegion (.lit "sidewalk") "w"
    (.implies selected (.onceWithin .path pStopPointTolerance "s" haltShort))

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
