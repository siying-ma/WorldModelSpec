/-
  LVMC_11_40_180_B — LVMC-11-40-180-B

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (condition): (B) The Director of Public Works is authorized to erect signs
    s2 (condition): on any other sidewalk or any roadway
    s3 (condition): in the City
    s4 (condition): prohibiting the riding of
    s5 (subject): bicycles, electric bicycles, or electric scooters thereon by any person
    s6 (condition): when the Director after consultation with the City Traffic Engineer and the Las Vegas Metropolitan Police Department determines that the use of bicycles, electric bicycles, or electric scooters on the sidewalk or roadway in question will impede or interfere with the flow of pedestrian or vehicular traffic
    s7 (condition): and when such signs are in place
    s8 (obligation): it shall be unlawful for any person to disobey the same

  Elements (span → atoms, derived):
    s1: atoms ['dev.regulatory_sign'], derived []
    s2: atoms ['dev.governs_sidewalk', 'dev.governs', 'st.sidewalk', 'st.roadway', 'st.lane', 'rel.occupies'], derived []
    s4: atoms ['dev.regulatory_sign'], derived []
    s5: atoms ['ru.aggregate=DEF-NRS-484A-025::bicycle', 'ru.aggregate=DEF-LVMC-11-02-082::electric_bicycle', 'ru.aggregate=DEF-LVMC-11-02-083::electric_scooter'], derived []
    s6: atoms ['dev.regulatory_sign'], derived []
    s7: atoms ['prim.conditions_hold'], derived []
    s8: atoms [], derived ['drv.motion.at_rest']

  How each is written:
    s5: the class of `s` is the disjunction of the three admitted aggregates (`ru_aggregate`).
    s1, s4, s6: some device `g` of kind `regulatory_sign` (the quantifier kind carries
      dev.regulatory_sign) whose code is `bicycle_ebike_escooter_prohibited`, or
      `bicycles_prohibited` where `s` is of the bicycle aggregate (that code concerns bicycles alone).
    s7: `prim_conditions_hold g s`.
    s2: `g` governs a region `s` occupies: a sidewalk (`dev_governs_sidewalk`, quantifier kind
      `sidewalk`), a roadway (`dev_governs`, kind `roadway`) or a lane (`dev_governs`, kind `lane`);
      each region anchored to `s` by `rel_occupies`.
    s3: the assumption `asm.within_city_limits`.
    s8: the obligation is `drv.motion.at_rest s` with `p.halt_speed_tolerance`: any motion on the
      governed region disobeys the riding prohibition. The obligation reads no region, so no region
      selection is repeated there (it is judged only where the applicability holds).
    Case `on_signed_region` (requires halt): its situation is the applicability itself (`when := .tt`),
      `shown` the subject at rest.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_40_180_B

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

def aggBicycle : String := "DEF-NRS-484A-025::bicycle"
def aggEbike : String := "DEF-LVMC-11-02-082::electric_bicycle"
def aggEscooter : String := "DEF-LVMC-11-02-083::electric_scooter"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-025::bicycle, ru.aggregate=DEF-LVMC-11-02-082::electric_bicycle, ru.aggregate=DEF-LVMC-11-02-083::electric_scooter -/
def clsS : Formula :=
  .or (.atom "ru_aggregate" [vS, .lit aggBicycle] [])
    (.or (.atom "ru_aggregate" [vS, .lit aggEbike] [])
      (.atom "ru_aggregate" [vS, .lit aggEscooter] []))

def vG : Arg := .var "g"
def vR : Arg := .var "r"

/-- s4: the sign's code prohibits riding the subject's device. -/
def codeBinds : Formula :=
  .or (.atom "dev_regulatory_sign_code" [vG, .lit "bicycle_ebike_escooter_prohibited"] [])
    (.and (.atom "dev_regulatory_sign_code" [vG, .lit "bicycles_prohibited"] [])
      (.atom "ru_aggregate" [vS, .lit aggBicycle] []))

/-- s2: the sign governs a sidewalk, a roadway or a lane the subject's footprint overlaps. -/
def governsOccupied : Formula :=
  .or (.existsRegion (.lit "sidewalk") "r"
        (.and (.atom "dev_governs_sidewalk" [vG, vR] []) (.atom "rel_occupies" [vS, vR] [])))
    (.or (.existsRegion (.lit "roadway") "r"
          (.and (.atom "dev_governs" [vG, vR] []) (.atom "rel_occupies" [vS, vR] [])))
      (.existsRegion (.lit "lane") "r"
          (.and (.atom "dev_governs" [vG, vR] []) (.atom "rel_occupies" [vS, vR] []))))

/-- Applicability: s1 (condition): (B) The Director of Public Works is authorized to erect signs; s2 (condition): on any other sidewalk or any roadway; s3 (condition): in the City; s4 (condition): prohibiting the riding of; s6 (condition): when the Director after consultation with the City Traffic Engineer and the Las Vegas Metropolitan Police Department determines that the use of bicycles, electric bicycles, or electric scooters on the sidewalk or roadway in question will impede or interfere with the flow of pedestrian or vehicular traffic; s7 (condition): and when such signs are in place -/
def applicability : Formula :=
  .and (.asm "asm.within_city_limits")
    (.existsDevice (.lit "regulatory_sign") "g"
      (.and codeBinds
        (.and (.derived "prim_conditions_hold" [vG, vS] []) governsOccupied)))

/-- s8: the subject at rest. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- Obligation: s8 (obligation): it shall be unlawful for any person to disobey the same -/
def obligation : Formula := atRest

def rule : Rule :=
  { id := "LVMC_11_40_180_B"
    laws := ["LVMC-11-40-180-B"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases := [ { name := "on_signed_region", kind := .requires .halt, shown := atRest, when := .tt } ]
    purposes := [.deviceInstruction]
    assumptions := ["asm.within_city_limits"]
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_40_180_B
