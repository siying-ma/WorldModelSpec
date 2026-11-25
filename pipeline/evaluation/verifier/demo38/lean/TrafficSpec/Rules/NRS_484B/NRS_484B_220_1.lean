/-
  NRS_484B_220_1 — NRS-484B-220-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (trigger): Upon a highway designated and signposted for one-way traffic
    s2 (subject): a vehicle
    s3 (obligation): shall be driven only in the direction designated.

  Elements (span → atoms, derived):
    s1: atoms ['st.highway', 'st.one_way_roadway', 'st.on_way', 'rel.occupies', 'dev.regulatory_sign', 'dev.governs'], derived []
    s2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s3: atoms ['st.lane_direction'], derived ['drv.motion.moving_against_direction']

  How each is written:
    s2: the class of `ego` is `ru_aggregate ego "DEF-NRS-484A-320::vehicle"`.
    s1: some region R of kind `one_way_roadway` (st.one_way_roadway, as the quantifier's kind) that
        ego occupies (rel.occupies), lying on some region H of kind `highway` (st.highway as the
        quantifier's kind, st.on_way R H), and governed by some device D of kind `regulatory_sign`
        (dev.regulatory_sign as the quantifier's kind) whose code is `one_way` (dev_governs D R).
    s3: for every region R the applicability's whole selection picks (written again in full, rule
        3c), ego does not move against R's designated direction:
        `¬ drv_motion_moving_against_direction ego R [p.speed_resolution]` (the concept reads
        st.lane_direction and kin.velocity; unknown where R's direction is unobserved).
  No choice beyond the record's mapping was made: no narrowing of this session's own.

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

/-- The selection of s1 for the one-way roadway bound to `r`: ego's footprint overlaps it, it lies
    on a highway, and a regulatory sign of code `one_way` governs it. -/
def selection (r : String) : Formula :=
  .and (.atom "rel_occupies" [vEgo, .var r] [])
    (.and
      (.existsRegion (.lit "highway") "h" (.atom "st_on_way" [.var r, .var "h"] []))
      (.existsDevice (.lit "regulatory_sign") "d"
        (.and (.atom "dev_regulatory_sign_code" [.var "d", .lit "one_way"] [])
              (.atom "dev_governs" [.var "d", .var r] []))))

/-- Applicability: s1 (trigger): Upon a highway designated and signposted for one-way traffic -/
def applicability : Formula :=
  .existsRegion (.lit "one_way_roadway") "r" (selection "r")

/-- Obligation: s3 (obligation): shall be driven only in the direction designated. -/
def obligation : Formula :=
  .forallRegion (.lit "one_way_roadway") "r"
    (.implies (selection "r")
      (.not (.derived "drv_motion_moving_against_direction" [vEgo, .var "r"] [pSpeedResolution])))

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
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_220_1
