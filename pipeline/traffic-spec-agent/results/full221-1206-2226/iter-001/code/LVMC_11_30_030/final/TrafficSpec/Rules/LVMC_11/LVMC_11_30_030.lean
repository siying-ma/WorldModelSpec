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
    a4: atoms [], derived ['drv.interaction.passes_from_behind']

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
  How each span is written:
    a3: the subject s is a member of DEF-NRS-484A-320::vehicle (`ru_aggregate`).
    a1: some road user w other than s, a member of DEF-NRS-484A-320::vehicle, at rest
        (`drv_motion_at_rest` with p.halt_speed_tolerance), and some crosswalk c (a region of kind
        `crosswalk`, marked or not: the kind covers both forms) whose ground distance from w's body
        (`st_region_geometry_distance`) is at most p.stop_point_tolerance.
    a2: some road user p other than s and w, a member of DEF-NRS-484A-165::pedestrian, occupying
        that crosswalk c (`rel_occupies`).
    a4: for every w selected as in a1/a2 (the whole selection written again, with its crosswalk and
        its pedestrian), s does not pass w from behind at the observation
        (`drv_interaction_passes_from_behind` s w, with p.following_heading_tolerance).
  No choice beyond the record's own narrowings was made.
-/

def vehicleId : String := "DEF-NRS-484A-320::vehicle"
def pedestrianId : String := "DEF-NRS-484A-165::pedestrian"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit vehicleId] []

/-- a1 + a2 for a road user `w`: a vehicle other than s, at rest within the stop-point tolerance
    of a crosswalk on which a pedestrian (other than s and w) is. -/
def stoppedForPedestrian (w : String) : Formula :=
  .and (.not (.same (.var w) vS))
    (.and (.atom "ru_aggregate" [.var w, .lit vehicleId] [])
      (.and (.derived "drv_motion_at_rest" [.var w] [pHaltSpeedTolerance])
        (.existsRegion (.lit "crosswalk") "c"
          (.and (.cmp (.measure "st_region_geometry_distance" [.var w, .var "c"]) .le
                  pStopPointTolerance)
            (.existsUser "p"
              (.and (.not (.same (.var "p") vS))
                (.and (.not (.same (.var "p") (.var w)))
                  (.and (.atom "ru_aggregate" [.var "p", .lit pedestrianId] [])
                    (.atom "rel_occupies" [.var "p", .var "c"] [])))))))))

/-- Applicability: a1 (trigger): Whenever any vehicle is stopped at a marked crosswalk or at any unmarked crosswalk at an intersection; a2 (condition): to permit a pedestrian to cross the roadway -/
def applicability : Formula := .existsUser "w" (stoppedForPedestrian "w")

/-- Obligation: a4 (obligation): approaching from the rear shall not overtake and pass such stopped vehicle -/
def obligation : Formula :=
  .forallUser "w"
    (.implies (stoppedForPedestrian "w")
      (.not (.derived "drv_interaction_passes_from_behind" [vS, .var "w"]
        [pFollowingHeadingTolerance])))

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
