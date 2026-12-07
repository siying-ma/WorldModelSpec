/-
  NRS_484B_293 — NRS-484B-293

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): Pedestrians shall move
    s2 (standard): whenever practicable
    s3 (obligation): upon the right half of crosswalks.

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived ['drv.motion.at_rest']
    s3: atoms ['kin.heading', 'kin.position', 'rel.occupies', 'st.crosswalk', 'st.region_geometry'], derived []

  Writing:
    s1: class `ru_aggregate s "DEF-NRS-484A-165::pedestrian"`; 'move' is `not drv_motion_at_rest(s,
        p.halt_speed_tolerance)` in the applicability.
    s3: applicability: some crosswalk c with `rel_occupies s c`. Obligation: for every crosswalk c s
        occupies (the applicability's selection restated, the duty at each), the cross product
        heading × (c's reference point − s's position) is ≥ 0, i.e. the reference point lies to s's
        left or on its line of travel (the record's narrowing on s3).
    s2: or impracticable: some other road user o (not s) with rel_bearing(s,o) lateral component
        (`y`, left positive) < 0 and rel_surface_gap(s,o) distance < p.pedestrian_passing_clearance;
        or some obstruction b with prim_region_lateral_offset(s,b) < 0 and
        st_region_geometry_distance(s,b) < p.pedestrian_passing_clearance.
  No choice beyond the record's own narrowings was needed.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_293

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianPassingClearance : Term := .param "p.pedestrian_passing_clearance"

def zeroMetres : Term := .lit Q.zero .metre

def vC : Arg := .var "c"
def vO : Arg := .var "o"
def vB : Arg := .var "b"

/-- Class of `s` (s1): ru.aggregate=DEF-NRS-484A-165::pedestrian -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-165::pedestrian"] []

/-- s3: s's footprint overlaps crosswalk `c` (rel.occupies; st.crosswalk is the quantifier's kind). -/
def onCrosswalk : Formula := .atom "rel_occupies" [vS, vC] []

/-- s1 'move': s is not at rest (drv.motion.at_rest with the halt speed tolerance). -/
def moving : Formula := .not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])

/-- Applicability: s is on some crosswalk and not at rest. -/
def applicability : Formula :=
  .and (.existsRegion (.lit "crosswalk") "c" onCrosswalk) moving

/-- s3: the lateral component, across s's heading and left positive, of the vector from s's
    position to c's reference point: hx·(cy − py) − hy·(cx − px). -/
def lateralToReference : Term :=
  .sub
    (.mul (.measure "kin_heading" [vS, .lit "x"])
          (.sub (.measure "st_region_geometry" [vC, .lit "y"]) (.measure "kin_position" [vS, .lit "y"])))
    (.mul (.measure "kin_heading" [vS, .lit "y"])
          (.sub (.measure "st_region_geometry" [vC, .lit "x"]) (.measure "kin_position" [vS, .lit "x"])))

/-- s3: s is on the right half of c: c's reference point lies to its left (or on its line). -/
def onRightHalf : Formula := .cmp lateralToReference .ge zeroMetres

/-- s2: another road user to s's right (rel.bearing lateral component negative) whose body lies
    within the passing clearance of s's (rel.surface_gap). -/
def userOnRight : Formula :=
  .existsUser "o"
    (.and (.not (.same vS vO))
      (.and (.cmp (.measure "rel_bearing" [vS, vO, .lit "y"]) .lt zeroMetres)
            (.cmp (.measure "rel_surface_gap" [vS, vO]) .lt pPedestrianPassingClearance)))

/-- s2: an obstruction to s's right (prim.region_lateral_offset negative) within the passing
    clearance of s's body (st.region_geometry distance). -/
def obstructionOnRight : Formula :=
  .existsRegion (.lit "obstruction") "b"
    (.and (.cmp (.quantity "prim_region_lateral_offset" [vS, vB] []) .lt zeroMetres)
          (.cmp (.measure "st_region_geometry_distance" [vS, vB]) .lt pPedestrianPassingClearance))

/-- s2: keeping right is impracticable. -/
def impracticable : Formula := .or userOnRight obstructionOnRight

/-- Obligation: on every crosswalk s occupies (the applicability's selection, restated), s is on
    its right half, or keeping right is impracticable. -/
def obligation : Formula :=
  .forallRegion (.lit "crosswalk") "c"
    (.implies onCrosswalk (.or onRightHalf impracticable))

def rule : Rule :=
  { id := "NRS_484B_293"
    laws := ["NRS-484B-293"]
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
          convention := "pedestrian level-of-service space: keeping to the right is impracticable where another road user to the pedestrian's right (rel.bearing, lateral component negative) lies with its body within the pedestrian passing clearance (rel.surface_gap), or an obstruction (st.obstruction) lies on the right (prim.region_lateral_offset negative) within that clearance of the pedestrian's body (st.region_geometry distance)"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_293
