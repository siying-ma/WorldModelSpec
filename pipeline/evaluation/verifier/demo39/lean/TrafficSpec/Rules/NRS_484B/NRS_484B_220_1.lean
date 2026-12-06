/-
  NRS_484B_220_1 — NRS-484B-220-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    u0 (boilerplate): 1.
    u1 (trigger): Upon a highway designated and signposted for one-way traffic
    u2 (subject): a vehicle
    u3 (obligation): shall be driven only in the direction designated

  Elements (span → atoms, derived):
    u1: atoms ['st.one_way_roadway', 'rel.occupies', 'dev.regulatory_sign', 'dev.governs'], derived []
    u2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    u3: atoms ['st.lane_direction'], derived ['drv.motion.against_carrier_direction']

  How each span is written:
    u2: `ru_aggregate ego "DEF-NRS-484A-320::vehicle"` as the class of ego.
    u1: the selection of a roadway R — a region of kind `one_way_roadway` (st.one_way_roadway, the
        quantifier's kind) that ego occupies (rel.occupies) and that a device of kind
        `regulatory_sign` (dev.regulatory_sign, the quantifier's kind) with code `one_way`
        (dev_regulatory_sign_code) governs (dev.governs). The applicability is that some such R
        exists.
    u3: for every R of the same whole selection (re-written in the obligation, rule 3c), ego does not
        move against R's designated direction: `drv_motion_against_carrier_direction ego R` with
        `p.speed_resolution` as its speed tolerance is false. The concept reads st.lane_direction
        and kin.velocity. Violated where it holds for some selected R.
  No reading was chosen beyond the record's: no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_220_1

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pSpeedResolution : Term := .param "p.speed_resolution"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsEgo : Formula := .atom "ru_aggregate" [vEgo, .lit "DEF-NRS-484A-320::vehicle"] []

/-- The roadway `r` is signposted for one-way traffic: a regulatory sign of code `one_way`
    governs it. -/
def signposted (r : String) : Formula :=
  .existsDevice (.lit "regulatory_sign") "d"
    (.and (.atom "dev_regulatory_sign_code" [.var "d", .lit "one_way"] [])
          (.atom "dev_governs" [.var "d", .var r] []))

/-- The record's whole selection of the roadway `r`: occupied by ego, signposted one-way. -/
def selected (r : String) : Formula :=
  .and (.atom "rel_occupies" [vEgo, .var r] []) (signposted r)

/-- Applicability: u1 (trigger): Upon a highway designated and signposted for one-way traffic -/
def applicability : Formula :=
  .existsRegion (.lit "one_way_roadway") "r" (selected "r")

/-- Obligation: u3 (obligation): shall be driven only in the direction designated -/
def obligation : Formula :=
  .forallRegion (.lit "one_way_roadway") "r"
    (.implies (selected "r")
      (.not (.derived "drv_motion_against_carrier_direction" [vEgo, .var "r"] [pSpeedResolution])))

def rule : Rule :=
  { id := "NRS_484B_220_1"
    laws := ["NRS-484B-220-1"]
    binders :=
      [ { name := "ego", cls := clsEgo } ]
    applicability := applicability
    obligation := obligation
    purposes := [.deviceInstruction]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_220_1
