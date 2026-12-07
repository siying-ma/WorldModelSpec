/-
  LVMC_11_52_060 — LVMC-11-52-060

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (obligation): In no case shall any part of any vehicle, part of the load of such vehicle or trailer attached to such vehicle, project into the street more than fifteen feet measured on a line at right angles to the curb

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.highway', 'st.road_edge', 'st.region_geometry', 'st.lane', 'st.roadway', 'st.lane_direction', 'kin.heading', 'kin.extent'], derived ['drv.motion.at_rest']

  Literals the text states (each written through its Units constructor):
    s1: 15 ft — fifteen feet

  No magnitude below is this file's own: parameters name the reading, literals are the text's.

  How s1 is written:
    - class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"` (a trailer is itself a member).
    - applicability: some highway (the street) s occupies (`rel_occupies`).
    - obligation: not (s at rest (drv.motion.at_rest, p.halt_speed_tolerance) and, for some lane
      or roadway c that s occupies, every road edge e gives a projection above fifteen feet).
      The projection from e is st_region_geometry_distance(s, e) + length(s)·|d×h| +
      width(s)·|d·h|, with d the normalised st_lane_direction of c and h the normalised
      kin_heading of s; kin_extent is read as the full length and width. The carriers are the
      lanes and the roadways the record names, each by its own quantifier.
    - fifteen feet is `Units.feet 15`.
  No choice beyond the record's own narrowings was made.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_52_060

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- The text's bound: fifteen feet. -/
def fifteenFeet : Term := .lit (Units.feet 15) .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: s's footprint overlaps a highway (the street). -/
def applicability : Formula :=
  .existsRegion (.lit "highway") "h" (.atom "rel_occupies" [vS, .var "h"] [])

/-- s at rest (drv.motion.at_rest, its tolerance the reading's halt speed tolerance). -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- Components of the carrier's designated direction and of s's heading, both read normalised. -/
def dX : Term := .measure "st_lane_direction" [.var "c", .lit "x"]
def dY : Term := .measure "st_lane_direction" [.var "c", .lit "y"]
def hX : Term := .measure "kin_heading" [vS, .lit "x"]
def hY : Term := .measure "kin_heading" [vS, .lit "y"]

/-- |d × h|: the share of s's length that lies across the carrier's direction (across the curb). -/
def crossDH : Term := .abs (.sub (.mul dX hY) (.mul dY hX))
/-- |d · h|: the share of s's width that lies across the carrier's direction. -/
def dotDH : Term := .abs (.add (.mul dX hX) (.mul dY hY))

/-- The projection of s from road edge `e`, measured at right angles to the carrier `c`'s
    direction: ground distance from the body to the edge, plus the body's extent across. -/
def projection : Term :=
  .add (.measure "st_region_geometry_distance" [vS, .var "e"])
    (.add (.mul (.measure "kin_extent" [vS, .lit "length"]) crossDH)
          (.mul (.measure "kin_extent" [vS, .lit "width"]) dotDH))

/-- For a carrier `c` of the given kind that s occupies, the projection from every road edge
    exceeds fifteen feet. -/
def beyondFrom (kind : String) : Formula :=
  .existsRegion (.lit kind) "c"
    (.and (.atom "rel_occupies" [vS, .var "c"] [])
      (.forallRegion (.lit "road_edge") "e" (.cmp projection .gt fifteenFeet)))

/-- Obligation: s1 — where s is at rest, no carrier (lane or roadway) it occupies gives a
    projection beyond fifteen feet from every road edge. -/
def obligation : Formula :=
  .not (.and atRest (.or (beyondFrom "lane") (beyondFrom "roadway")))

def rule : Rule :=
  { id := "LVMC_11_52_060"
    laws := ["LVMC-11-52-060"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_52_060
