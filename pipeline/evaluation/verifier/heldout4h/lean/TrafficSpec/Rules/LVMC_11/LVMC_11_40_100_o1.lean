/-
  LVMC_11_40_100_o1 — LVMC-11-40-100

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): Every person operating a bicycle, electric bicycle, or electric scooter
    s2 (trigger): upon a roadway
    s3 (obligation): shall ride as near to the right-hand side of the roadway
    s4 (standard): as practicable
    s5 (sibling): exercising
    s6 (sibling): due care
    s7 (sibling): when passing
    s8 (sibling): a standing vehicle
    s9 (sibling): or one proceeding in the same direction

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-025::bicycle', 'ru.aggregate=DEF-LVMC-11-02-082::electric_bicycle', 'ru.aggregate=DEF-LVMC-11-02-083::electric_scooter'], derived []
    s2: atoms ['rel.occupies', 'st.roadway'], derived []
    s3: atoms ['prim.region_lateral_offset', 'st.road_edge'], derived ['drv.motion.at_rest']

  How each is written:
    s1: the class of `s` is the disjunction of `ru_aggregate` for the three admitted ids.
    s2: some region of kind `roadway` (st.roadway as the quantifier's kind) that the subject's
        footprint overlaps (`rel_occupies`, which anchors it).
    s3 'ride': `drv_motion_at_rest` of the subject with p.halt_speed_tolerance, negated, in the
        applicability (the record's applicability places it there).
    s3/s4: the obligation is a disjunction: the subject passes alongside some road user `o`
        (`drv_interaction_passes_alongside` [s, o], tolerances p.following_heading_tolerance and
        p.halt_speed_tolerance) — the relief the operationalization names — or some region of kind
        `road_edge` has `prim_region_lateral_offset` from the subject in [-p.bicycle_right_edge_offset, 0]
        (on the right, within the bound). The region is anchored by the comparison reading `s` and `e`.
    No choice beyond the record's: the record's narrowings (agency, right edge, as practicable)
    are its own and not restated.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_40_100_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pBicycleRightEdgeOffset : Term := .param "p.bicycle_right_edge_offset"
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-025::bicycle, ru.aggregate=DEF-LVMC-11-02-082::electric_bicycle, ru.aggregate=DEF-LVMC-11-02-083::electric_scooter -/
def clsS : Formula :=
  .or (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-025::bicycle"] [])
    (.or (.atom "ru_aggregate" [vS, .lit "DEF-LVMC-11-02-082::electric_bicycle"] [])
      (.atom "ru_aggregate" [vS, .lit "DEF-LVMC-11-02-083::electric_scooter"] []))

/-- s2: the subject's footprint overlaps some roadway (rel.occupies, st.roadway as the quantifier's
    kind); s3 'ride': the subject is not at rest (drv.motion.at_rest negated). -/
def applicability : Formula :=
  .and (.existsRegion (.lit "roadway") "r" (.atom "rel_occupies" [vS, .var "r"] []))
    (.not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]))

/-- The signed lateral offset (m, left positive) of road-edge region `e` from the subject. -/
def edgeOffset : Term := .quantity "prim_region_lateral_offset" [vS, .var "e"] []

/-- s3: some road-edge region lies on the subject's right within p.bicycle_right_edge_offset. -/
def nearRightEdge : Formula :=
  .existsRegion (.lit "road_edge") "e"
    (.and (.cmp edgeOffset .le zeroMetres)
      (.cmp edgeOffset .ge (.neg pBicycleRightEdgeOffset)))

/-- s4 'as practicable': relief while the subject passes alongside another road user. -/
def passingAlongside : Formula :=
  .existsUser "o"
    (.derived "drv_interaction_passes_alongside" [vS, .var "o"]
      [pFollowingHeadingTolerance, pHaltSpeedTolerance])

/-- Obligation: s3 (obligation): shall ride as near to the right-hand side of the roadway; s4 (standard): as practicable -/
def obligation : Formula := .or passingAlongside nearRightEdge

def rule : Rule :=
  { id := "LVMC_11_40_100_o1"
    laws := ["LVMC-11-40-100"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "as practicable"
          concepts := ["drv.interaction.passes_alongside", "prim.region_lateral_offset", "st.road_edge"]
          params := ["p.bicycle_right_edge_offset", "p.following_heading_tolerance", "p.halt_speed_tolerance"]
          convention := "bicyclist operating space at the right of a shared roadway: a rider keeps within the gutter and edge shy distance plus half a bicycle's operating width of the right edge (p.bicycle_right_edge_offset), except while it passes alongside another road user (drv.interaction.passes_alongside, heading tolerance p.following_heading_tolerance, speed resolution p.halt_speed_tolerance), when keeping to the edge is not practicable"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_40_100_o1
