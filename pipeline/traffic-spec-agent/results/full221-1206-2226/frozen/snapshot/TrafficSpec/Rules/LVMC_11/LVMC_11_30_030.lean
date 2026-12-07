/-
  LVMC_11_30_030 — LVMC-11-30-030

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    a1 (trigger): Whenever any vehicle is stopped at a marked crosswalk or at any unmarked crosswalk at an intersection
    a2 (condition): to permit a pedestrian to cross the roadway
    a3 (subject): the driver of any other vehicle
    a4 (obligation): approaching from the rear shall not overtake and pass such stopped vehicle

  Elements (span → atoms, derived):
    a1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'st.crosswalk', 'st.region_geometry'], derived ['drv.motion.at_rest']
    a2: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian', 'rel.occupies', 'st.crosswalk'], derived []
    a3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    a4: atoms ['rel.same_direction'], derived ['drv.interaction.wholly_behind', 'drv.interaction.passes_from_behind']

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_30_030

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written.
    a3: the subject s is of the admitted aggregate DEF-NRS-484A-320::vehicle (`ru_aggregate`).
    a1: some road user w, not s, of DEF-NRS-484A-320::vehicle, at rest (`drv_motion_at_rest`
        with p.halt_speed_tolerance), and some crosswalk c (`existsRegion "crosswalk"`, which
        covers marked crossings and the unmarked prolongation of sidewalks alike) whose ground
        distance from w's body (`st_region_geometry_distance`) is at most p.stop_point_tolerance.
    a2: some road user p, neither s nor w, of DEF-NRS-484A-165::pedestrian, whose footprint
        overlaps c (`rel_occupies`).
    a4: s approaches w from the rear: headings aligned (`rel_same_direction` with
        p.following_heading_tolerance) and s wholly behind w at some observation so far
        (`.since .tt (drv_interaction_wholly_behind s w)`, no window). The duty: s does not pass w
        from behind (`drv_interaction_passes_from_behind s w` with p.following_heading_tolerance)
        for every w of the whole selection, re-bound in the obligation (vehicle, other than s,
        aligned, s once wholly behind, at rest, a crosswalk within the tolerance with a pedestrian
        on it), all read at the judged observation.
  No choice beyond the record's own narrowings was made.
-/

/-- `x` is of the admitted aggregate `agg`. -/
def isOf (x : String) (agg : String) : Formula := .atom "ru_aggregate" [.var x, .lit agg] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := isOf "s" "DEF-NRS-484A-320::vehicle"

/-- a2: a pedestrian other than s and w occupies crosswalk c. -/
def pedestrianOn : Formula :=
  .existsUser "p"
    (.and (.not (.same (.var "p") vS))
      (.and (.not (.same (.var "p") (.var "w")))
        (.and (isOf "p" "DEF-NRS-484A-165::pedestrian")
          (.atom "rel_occupies" [.var "p", .var "c"] []))))

/-- a1 + a2: some crosswalk c within the stop-point tolerance of w's body, with a pedestrian on it. -/
def stoppedAtOccupiedCrosswalk : Formula :=
  .existsRegion (.lit "crosswalk") "c"
    (.and (.cmp (.measure "st_region_geometry_distance" [.var "w", .var "c"]) .le pStopPointTolerance)
      pedestrianOn)

/-- The whole selection of w: a vehicle other than s, approached by s from the rear, at rest at a
    crosswalk a pedestrian occupies. -/
def selection : Formula :=
  .and (.not (.same (.var "w") vS))
    (.and (isOf "w" "DEF-NRS-484A-320::vehicle")
      (.and (.atom "rel_same_direction" [vS, .var "w"] [pFollowingHeadingTolerance])
        (.and (.since .tt (.derived "drv_interaction_wholly_behind" [vS, .var "w"] []))
          (.and (.derived "drv_motion_at_rest" [.var "w"] [pHaltSpeedTolerance])
            stoppedAtOccupiedCrosswalk))))

/-- Applicability: a1 (trigger): Whenever any vehicle is stopped at a marked crosswalk or at any unmarked crosswalk at an intersection; a2 (condition): to permit a pedestrian to cross the roadway -/
def applicability : Formula := .existsUser "w" selection

/-- Obligation: a4 (obligation): approaching from the rear shall not overtake and pass such stopped vehicle -/
def obligation : Formula :=
  .forallUser "w"
    (.implies selection
      (.not (.derived "drv_interaction_passes_from_behind" [vS, .var "w"] [pFollowingHeadingTolerance])))

def rule : Rule :=
  { id := "LVMC_11_30_030"
    laws := ["LVMC-11-30-030"]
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

end TrafficSpec.Rules.LVMC_11_30_030
