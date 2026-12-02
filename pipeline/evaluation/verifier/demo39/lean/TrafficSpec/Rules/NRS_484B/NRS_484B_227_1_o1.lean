/-
  NRS_484B_227_1_o1 — NRS-484B-227-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    t0 (boilerplate): 1.
    t1 (subject): Every vehicle
    t2 (trigger): driven upon a divided highway
    t3 (obligation): must be driven only upon the right-hand roadway
    t4 (sibling): and must not be driven over, across or within any dividing space, barrier or section
    t5 (sibling): or make any left turn, semicircular turn or U-turn
    t6 (sibling): except through an opening in the barrier or dividing section or space or at a crossover or intersection established by a public authority

  Elements (span → atoms, derived):
    t1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    t2: atoms ['st.roadway', 'st.highway', 'st.on_way', 'st.median_or_divider', 'rel.occupies'], derived []
    t3: atoms ['st.roadway', 'st.lane_direction', 'rel.occupies'], derived ['drv.motion.against_carrier_direction']

  How each is written:
    t1: the binder class is `ru_aggregate ego "DEF-NRS-484A-320::vehicle"`.
    t2: a roadway R (quantifier over kind `roadway`, refinements included) whose footprint
        ego overlaps (`rel_occupies ego R`), lying on a highway H (quantifier over kind `highway`,
        `st_on_way R H`) on which a median or divider M lies (quantifier over kind
        `median_or_divider`, `st_on_way M H`). "driven" is the record's observable reading
        (agency): read through the vehicle's motion, nothing written for it.
    t3: for every roadway R selected exactly as in t2 (the whole selection re-written in the
        obligation), `drv_motion_against_carrier_direction ego R` with `p.speed_resolution` is
        false. st.lane_direction is read through that concept (its body reads it).
  No choice beyond the record's own narrowings was made; `narrowings` is empty.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_227_1_o1

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pSpeedResolution : Term := .param "p.speed_resolution"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsEgo : Formula := .atom "ru_aggregate" [vEgo, .lit "DEF-NRS-484A-320::vehicle"] []

/-- The roadway `r` (bound by the caller's `st.roadway` quantifier) is one of a divided highway
    that ego is driven upon: ego's footprint overlaps it (rel.occupies), and it lies on a highway H
    (st.highway, st.on_way) on which a median or divider M also lies (st.median_or_divider,
    st.on_way). The record's whole selection, written once and used in both formulas so that the
    obligation re-binds the same roadways the applicability selects. -/
def dividedRoadwayOccupied (r : String) : Formula :=
  .and (.atom "rel_occupies" [vEgo, .var r] [])
    (.existsRegion (.lit "highway") "H"
      (.and (.atom "st_on_way" [.var r, .var "H"] [])
        (.existsRegion (.lit "median_or_divider") "M"
          (.atom "st_on_way" [.var "M", .var "H"] []))))

/-- Applicability: t2 (trigger): driven upon a divided highway -/
def applicability : Formula :=
  .existsRegion (.lit "roadway") "R" (dividedRoadwayOccupied "R")

/-- Obligation: t3 (obligation): must be driven only upon the right-hand roadway — on every
    roadway R selected as in the applicability, ego does not move against R's designated
    direction (drv.motion.against_carrier_direction, tolerance p.speed_resolution). -/
def obligation : Formula :=
  .forallRegion (.lit "roadway") "R"
    (.implies (dividedRoadwayOccupied "R")
      (.not (.derived "drv_motion_against_carrier_direction" [vEgo, .var "R"]
        [pSpeedResolution])))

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
