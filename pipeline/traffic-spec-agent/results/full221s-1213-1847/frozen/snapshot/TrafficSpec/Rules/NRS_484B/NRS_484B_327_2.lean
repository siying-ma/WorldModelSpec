/-
  NRS_484B_327_2 — NRS-484B-327-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    e1 (boilerplate): 2.
    e2 (obligation): It is unlawful to pass over
    e3 (condition): a highway
    e4 (condition): that is signed or barricaded
    e5 (condition): to indicate that it is closed to traffic

  Elements (span → atoms, derived):
    e2: atoms ['rel.occupies'], derived ['drv.motion.at_rest']
    e3: atoms ['rel.occupies', 'st.highway', 'st.on_way', 'st.travel_region'], derived []
    e4: atoms ['dev.governs', 'dev.regulatory_sign', 'dev.temporary_traffic_control', 'prim.conditions_hold'], derived []
    e5: atoms ['dev.regulatory_sign', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived []

  How each span is written:
    subject / e5 'traffic': the class of `s` is `ru_aggregate s "DEF-NRS-484A-285::traffic"`.
    e3: some region `r` of kind `travel_region` (the kinds a device can govern, its refinements
        included) that the footprint of `s` overlaps (`rel_occupies s r`) and that lies on some
        region `h` of kind `highway` (`st_on_way r h`).
    e4/e5: `r` is governed (`dev_governs d r`) by either a `regulatory_sign` `d` of code
        `closed_to_traffic` whose conditions hold for `s` (`prim_conditions_hold d s`), or a
        `temporary_traffic_control` device (the barricade), the two limbs joined by `or`.
    e2: the obligation is the claimed concept `drv_motion_at_rest s` with
        `p.halt_speed_tolerance`: any motion while the applicability holds is passing over the
        closed highway (the record's own narrowing). The case `on_closed_highway` requires the
        halt in the whole applicability (`when := .tt`), shown by the same concept.
  No choice beyond the record's was made; `narrowings` is empty.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_327_2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

def vR : Arg := .var "r"
def vH : Arg := .var "h"
def vD : Arg := .var "d"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-285::traffic -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-285::traffic"] []

/-- e4/e5, sign limb: a closed_to_traffic regulatory sign governing `r`, its conditions holding for `s`. -/
def closureSign : Formula :=
  .existsDevice (.lit "regulatory_sign") "d"
    (.and (.atom "dev_governs" [vD, vR] [])
      (.and (.atom "dev_regulatory_sign_code" [vD, .lit "closed_to_traffic"] [])
            (.derived "prim_conditions_hold" [vD, vS] [])))

/-- e4/e5, barricade limb: a temporary traffic control device governing `r`. -/
def barricade : Formula :=
  .existsDevice (.lit "temporary_traffic_control") "d"
    (.atom "dev_governs" [vD, vR] [])

/-- Applicability: e3 (condition): a highway; e4 (condition): that is signed or barricaded; e5 (condition): to indicate that it is closed to traffic -/
def applicability : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (.atom "rel_occupies" [vS, vR] [])
      (.and (.existsRegion (.lit "highway") "h" (.atom "st_on_way" [vR, vH] []))
            (.or closureSign barricade)))

/-- e2: the subject at rest (drv.motion.at_rest, p.halt_speed_tolerance). -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- Obligation: e2 (obligation): It is unlawful to pass over -/
def obligation : Formula := atRest

def rule : Rule :=
  { id := "NRS_484B_327_2"
    laws := ["NRS-484B-327-2"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases := [ { name := "on_closed_highway", kind := .requires .halt, shown := atRest, when := .tt } ]
    purposes := [.deviceInstruction]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_327_2
