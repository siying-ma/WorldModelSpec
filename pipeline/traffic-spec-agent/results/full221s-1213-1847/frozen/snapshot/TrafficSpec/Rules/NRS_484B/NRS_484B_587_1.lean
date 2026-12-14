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
    s2: atoms ['dev.regulatory_sign', 'dev.governs', 'st.ramp_lane', 'st.on_way', 'st.controlled_access'], derived []
    s3: atoms ['ru.subject'], derived []
    s4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.controlled_access'], derived ['drv.position.enters_region', 'drv.position.leaves_region']
    s7: atoms ['rel.occupies', 'st.ramp_lane', 'st.on_way', 'dev.regulatory_sign', 'dev.governs'], derived []

  How each span is written:
    s3: `ru_subject s`; the class of `s` is the aggregate DEF-NRS-484A-320::vehicle (`ru_aggregate`).
    s4: for a controlled-access region h (`existsRegion controlled_access`), the vehicle's entry
        (`drv_position_enters_region s h`) or departure (`drv_position_leaves_region s h`) at the
        observation.
    s2: the selection of h is completed by some ramp lane r lying on h (`st_on_way r h`) governed
        (`dev_governs d r`) by a regulatory sign d whose code is `entrance` or `exit`.
    s7 (meets_duty): beside the duty (no entry and no departure), an entry made while the footprint
        overlaps (`rel_occupies s r`) a ramp lane r lying on h governed by an `entrance` sign, or a
        departure such that, at the last observation at which s was on h, it overlapped a ramp lane
        lying on h governed by an `exit` sign: `since (¬ occupies s h) (occupies s h ∧ exitLane)`,
        the past operator the record names.
    The obligation re-binds h with the applicability's whole selection (entry or departure, and an
    entrance or exit sign governing a ramp lane lying on h) and states the duty for every such h.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_587_1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

def zeroMetres : Term := .lit Q.zero .metre

def vH : Arg := .var "h"
def vR : Arg := .var "r"
def vD : Arg := .var "d"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s4: s enters h at the observation. -/
def entersH : Formula := .derived "drv_position_enters_region" [vS, vH] []

/-- s4: s leaves h at the observation. -/
def leavesH : Formula := .derived "drv_position_leaves_region" [vS, vH] []

/-- s4: s drives onto or from h. -/
def movesH : Formula := .or entersH leavesH

/-- A regulatory sign of code `code` governs the region bound to `r`. -/
def signedBy (code : String) : Formula :=
  .existsDevice (.lit "regulatory_sign") "d"
    (.and (.atom "dev_governs" [vD, vR] [])
      (.atom "dev_regulatory_sign_code" [vD, .lit code] []))

/-- s2: some ramp lane lying on h is governed by a regulatory sign of code entrance or exit. -/
def noticeH : Formula :=
  .existsRegion (.lit "ramp_lane") "r"
    (.and (.atom "st_on_way" [vR, vH] [])
      (.existsDevice (.lit "regulatory_sign") "d"
        (.and (.atom "dev_governs" [vD, vR] [])
          (.or (.atom "dev_regulatory_sign_code" [vD, .lit "entrance"] [])
               (.atom "dev_regulatory_sign_code" [vD, .lit "exit"] [])))))

/-- The whole selection of h: s enters or leaves it, and devices give notice of its access points. -/
def selectionH : Formula := .and movesH noticeH

/-- s7: s's footprint overlaps a ramp lane lying on h governed by a regulatory sign of code `code`. -/
def onIndicated (code : String) : Formula :=
  .existsRegion (.lit "ramp_lane") "r"
    (.and (.atom "rel_occupies" [vS, vR] [])
      (.and (.atom "st_on_way" [vR, vH] []) (signedBy code)))

/-- s7: at the last observation at which s was on h, it overlapped an indicated exit lane of h. -/
def leftAtExit : Formula :=
  .since (.not (.atom "rel_occupies" [vS, vH] []))
    (.and (.atom "rel_occupies" [vS, vH] []) (onIndicated "exit"))

/-- s7 (meets_duty): the entry at an indicated entrance, the departure at an indicated exit. -/
def exceptionH : Formula :=
  .or (.and entersH (onIndicated "entrance")) (.and leavesH leftAtExit)

/-- Applicability: s3 the subject; s4 + s2: some controlled-access region h that s enters or leaves,
    with a ramp lane lying on h governed by an entrance or exit sign. -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.existsRegion (.lit "controlled_access") "h" selectionH)

/-- Obligation: s4 (obligation): shall not drive a vehicle onto or from any controlled-access highway; s7 (exception, meets_duty: beside the duty): except at those entrances and exits which are indicated by such devices. -/
def obligation : Formula :=
  .forallRegion (.lit "controlled_access") "h"
    (.implies selectionH (.or (.not movesH) exceptionH))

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
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_587_1
