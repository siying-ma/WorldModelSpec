/-
  LVMC_11_30_040 — LVMC-11-30-040

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    b1 (subject): Pedestrians shall move
    b2 (standard): whenever practicable
    b3 (obligation): upon the right one-half of crosswalks

  Elements (span → atoms, derived):
    b1: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived ['drv.motion.at_rest']
    b3: atoms ['rel.occupies', 'st.crosswalk', 'st.region_geometry', 'kin.position', 'kin.heading'], derived []

  How each is written:
    b1: class `ru_aggregate s "DEF-NRS-484A-165::pedestrian"`; "shall move" is the applicability
        conjunct `¬ drv_motion_at_rest s [p.halt_speed_tolerance]`.
    b3: applicability `∃ crosswalk c, rel_occupies s c`; the obligation quantifies again over every
        crosswalk with the same selection (`rel_occupies s c →`), so each occupied crosswalk is held.
        The right half: (px − cx)(−hy) + (py − cy)(hx) ≤ 0, with kin_position of s,
        st_region_geometry (reference point) of c and kin_heading of s, as the record states.
    b2: disjoined with the right half inside the crosswalk quantifier: some other road user o
        (`¬ same s o`) with `rel_bearing s o "right"` (lateral component negative) and
        `rel_surface_gap s o` < p.pedestrian_passing_clearance; or some obstruction r with
        `prim_region_lateral_offset s r` < 0 and `st_region_geometry_distance s r` <
        p.pedestrian_passing_clearance.
  No choice beyond the record's own narrowings was needed; `narrowings` is empty.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_30_040

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianPassingClearance : Term := .param "p.pedestrian_passing_clearance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Quantifier variables. -/
def vC : Arg := .var "c"
def vO : Arg := .var "o"
def vR : Arg := .var "r"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-165::pedestrian -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-165::pedestrian"] []

/-- b1 "shall move": s is not at rest (drv.motion.at_rest on the halt tolerance). -/
def moving : Formula := .not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])

/-- b3 "crosswalks": s occupies crosswalk `c` (bound by the caller's quantifier). -/
def onCrosswalk : Formula := .atom "rel_occupies" [vS, vC] []

/-- Applicability: s occupies some crosswalk and is not at rest. -/
def applicability : Formula :=
  .and (.existsRegion (.lit "crosswalk") "c" onCrosswalk) moving

/-- b3 "the right one-half": the component of (s's position − c's reference point) along the left
    normal (−hy, hx) of s's heading is not positive. -/
def rightHalf : Formula :=
  let px : Term := .measure "kin_position" [vS, .lit "x"]
  let py : Term := .measure "kin_position" [vS, .lit "y"]
  let cx : Term := .measure "st_region_geometry" [vC, .lit "x"]
  let cy : Term := .measure "st_region_geometry" [vC, .lit "y"]
  let hx : Term := .measure "kin_heading" [vS, .lit "x"]
  let hy : Term := .measure "kin_heading" [vS, .lit "y"]
  .cmp (.add (.mul (.sub px cx) (.neg hy)) (.mul (.sub py cy) hx)) .le zeroMetres

/-- b2 "whenever practicable" (operationalization): another road user on s's right (rel.bearing,
    lateral component negative) at a surface gap below the passing clearance. -/
def userOnRight : Formula :=
  .existsUser "o"
    (.and (.not (.same vS vO))
      (.and (.atom "rel_bearing" [vS, vO, .lit "right"] [])
        (.cmp (.measure "rel_surface_gap" [vS, vO]) .lt pPedestrianPassingClearance)))

/-- b2: an obstruction on s's right (prim.region_lateral_offset negative) at a ground distance
    (st.region_geometry) below the passing clearance. -/
def obstructionOnRight : Formula :=
  .existsRegion (.lit "obstruction") "r"
    (.and (.cmp (.quantity "prim_region_lateral_offset" [vS, vR] []) .lt zeroMetres)
      (.cmp (.measure "st_region_geometry_distance" [vS, vR]) .lt pPedestrianPassingClearance))

/-- b2: keeping to the right half is impracticable. -/
def impracticable : Formula := .or userOnRight obstructionOnRight

/-- Obligation: for every crosswalk c that s occupies, s is on c's right one-half, or keeping to it
    is impracticable. -/
def obligation : Formula :=
  .forallRegion (.lit "crosswalk") "c"
    (.implies onCrosswalk (.or rightHalf impracticable))

def rule : Rule :=
  { id := "LVMC_11_30_040"
    laws := ["LVMC-11-30-040"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "whenever practicable"
          concepts := ["prim.region_lateral_offset", "rel.bearing", "rel.surface_gap", "st.obstruction", "st.region_geometry"]
          params := ["p.pedestrian_passing_clearance"]
          convention := "Pedestrian level-of-service space (Highway Capacity Manual body ellipse and shy distance): keeping to the right half is impracticable where the room on the pedestrian's right is taken, by another road user's body on its right (rel.bearing lateral component negative) at a surface gap below the passing clearance, or by an obstruction on its right (prim.region_lateral_offset negative) at a ground distance below that clearance."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_30_040
