/-
  NRS_484B_227_1_o1 — NRS-484B-227-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): Every vehicle
    s2 (trigger): driven upon a divided highway
    s3 (obligation): must be driven only upon the right-hand roadway
    s4 (sibling): and must not be driven over, across or within any dividing space, barrier or section
    s5 (sibling): or make any left turn, semicircular turn or U-turn,
    s6 (sibling): except through an opening in the barrier or dividing section or space or at a crossover or intersection established by a public authority.

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s2: atoms ['st.highway', 'st.roadway', 'st.median_or_divider', 'st.on_way', 'rel.occupies'], derived []
    s3: atoms ['st.roadway', 'rel.occupies', 'st.lane_direction'], derived ['drv.motion.moving_against_direction']

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_227_1_o1

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pSpeedResolution : Term := .param "p.speed_resolution"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written.
    s1: `ru_aggregate ego "DEF-NRS-484A-320::vehicle"`, the admitted aggregate claimed whole.
    s2: the divided-highway configuration on the highway the node binds: a highway `h`
        (st.highway, as quantifier kind) and a roadway `r` (st.roadway) that the subject occupies
        (rel.occupies) and that lies on `h` (st.on_way), with a median or divider `md`
        (st.median_or_divider) lying on `h` and a roadway `r2` other than `r` lying on `h`.
    s3: for every such `r` — the obligation repeats the applicability's whole selection of `h`
        and `r` (rule 3c) — the subject does not move against `r`'s designated direction
        (drv.motion.moving_against_direction(ego, r) with p.speed_resolution; the concept reads
        st.lane_direction and kin.velocity).
  No choice beyond the record's own narrowings was needed.
-/

/-- `r` lies on highway `h`, which also carries a median or divider and a roadway other than `r`:
    the divided-highway configuration of s2, for the roadway `r` the subject is upon. -/
def dividedHighwayRoadway (h r : String) : Formula :=
  .and (.atom "st_on_way" [.var r, .var h] [])
    (.and
      (.existsRegion (.lit "median_or_divider") "md"
        (.atom "st_on_way" [.var "md", .var h] []))
      (.existsRegion (.lit "roadway") "r2"
        (.and (.atom "st_on_way" [.var "r2", .var h] [])
              (.not (.same (.var "r2") (.var r))))))

/-- The subject is upon roadway `r` of divided highway `h`. -/
def onDividedRoadway (h r : String) : Formula :=
  .and (.atom "rel_occupies" [vEgo, .var r] []) (dividedHighwayRoadway h r)

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsEgo : Formula := .atom "ru_aggregate" [vEgo, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: s2 (trigger): driven upon a divided highway -/
def applicability : Formula :=
  .existsRegion (.lit "highway") "h"
    (.existsRegion (.lit "roadway") "r" (onDividedRoadway "h" "r"))

/-- Obligation: s3 (obligation): must be driven only upon the right-hand roadway -/
def obligation : Formula :=
  .forallRegion (.lit "highway") "h"
    (.forallRegion (.lit "roadway") "r"
      (.implies (onDividedRoadway "h" "r")
        (.not (.derived "drv_motion_moving_against_direction" [vEgo, .var "r"] [pSpeedResolution]))))

def rule : Rule :=
  { id := "NRS_484B_227_1_o1"
    laws := ["NRS-484B-227-1"]
    binders :=
      [ { name := "ego", cls := clsEgo } ]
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

end TrafficSpec.Rules.NRS_484B_227_1_o1
