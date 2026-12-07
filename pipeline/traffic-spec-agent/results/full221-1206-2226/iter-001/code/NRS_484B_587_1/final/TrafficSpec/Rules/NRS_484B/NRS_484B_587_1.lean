/-
  NRS_484B_587_1 — NRS-484B-587-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 1.
    s2 (trigger): When official traffic-control devices are erected giving notice thereof,
    s3 (subject): a person
    s4 (obligation): shall not drive a vehicle onto or from any controlled-access highway
    s7 (exception): except at those entrances and exits which are indicated by such devices.

  Elements (span → atoms, derived):
    s2: atoms ['dev.regulatory_sign', 'dev.governs', 'st.ramp_lane'], derived []
    s3: atoms ['ru.subject'], derived []
    s4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.controlled_access'], derived ['drv.position.enters_region', 'drv.position.leaves_region']
    s7: atoms ['rel.occupies', 'st.ramp_lane', 'dev.regulatory_sign', 'dev.governs'], derived []

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_587_1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written.
    s3: `ru_subject s` in the applicability; the class of `s` is the admitted aggregate
        `ru_aggregate s "DEF-NRS-484A-320::vehicle"` (s4's 'vehicle').
    s4: the entry onto / departure from a controlled-access region `h` (quantified over kind
        `controlled_access`) is the claimed concept `drv_position_enters_region s h`, respectively
        `drv_position_leaves_region s h`. In the applicability: some such `h` entered or left.
    s2: the devices are erected: some ramp lane `r` of the scene is governed (`dev_governs`) by a
        regulatory sign `d` of code `entrance` or `exit` (`dev_regulatory_sign_code`).
    s7 (meets_duty, beside the duty in the obligation): for every controlled-access `h`,
        - not entering `h`, or, at the entry observation, `s` occupies a ramp lane governed by a
          regulatory sign of code `entrance`;
        - not leaving `h`, or `since (¬ occupies s h) (occupies s h ∧ s occupies a ramp lane
          governed by a sign of code `exit`)`: at the observation before it left (the last at
          which it was on `h`) it overlapped such an exit lane — the record's past reading.
  No choice beyond the record's was made; no narrowing is declared.
-/

def vH : Arg := .var "h"
def vR : Arg := .var "r"
def vD : Arg := .var "d"

/-- `s`'s footprint overlaps region `x`. -/
def occ (x : Arg) : Formula := .atom "rel_occupies" [vS, x] []

/-- Sign `d` has code `c`. -/
def code (c : String) : Formula := .atom "dev_regulatory_sign_code" [vD, .lit c] []

/-- Some regulatory sign whose code satisfies `codeTest` governs region `r`. -/
def signedBy (codeTest : Formula) : Formula :=
  .existsDevice (.lit "regulatory_sign") "d"
    (.and (.atom "dev_governs" [vD, vR] []) codeTest)

/-- `s` occupies a ramp lane governed by a regulatory sign of the code. -/
def onIndicatedLane (c : String) : Formula :=
  .existsRegion (.lit "ramp_lane") "r" (.and (occ vR) (signedBy (code c)))

def entersH : Formula := .derived "drv_position_enters_region" [vS, vH] []
def leavesH : Formula := .derived "drv_position_leaves_region" [vS, vH] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s2: entrance or exit signs govern a ramp lane of the scene. -/
def devicesErected : Formula :=
  .existsRegion (.lit "ramp_lane") "r" (signedBy (.or (code "entrance") (code "exit")))

/-- Applicability: s3 the subject; s4 it enters or leaves a controlled-access region; s2 the
    devices are erected. -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.and (.existsRegion (.lit "controlled_access") "h" (.or entersH leavesH))
      devicesErected)

/-- Obligation: s4 (obligation): shall not drive a vehicle onto or from any controlled-access highway; s7 (exception, meets_duty: beside the duty): except at those entrances and exits which are indicated by such devices. -/
def obligation : Formula :=
  .forallRegion (.lit "controlled_access") "h"
    (.and
      (.or (.not entersH) (onIndicatedLane "entrance"))
      (.or (.not leavesH)
        (.since (.not (occ vH)) (.and (occ vH) (onIndicatedLane "exit")))))

def rule : Rule :=
  { id := "NRS_484B_587_1"
    laws := ["NRS-484B-587-1"]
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

end TrafficSpec.Rules.NRS_484B_587_1
