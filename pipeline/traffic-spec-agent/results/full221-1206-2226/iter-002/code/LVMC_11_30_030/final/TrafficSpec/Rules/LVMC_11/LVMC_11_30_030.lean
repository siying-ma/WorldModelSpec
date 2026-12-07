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

  How each span is written:
    a3: the subject `s` is of the admitted aggregate DEF-NRS-484A-320::vehicle (its class formula).
    a1: some road user `w` other than `s`, of DEF-NRS-484A-320::vehicle, at rest
        (drv_motion_at_rest with p.halt_speed_tolerance), and some region `c` of kind `crosswalk`
        (the quantifier kind carries st.crosswalk, marked or unmarked alike) whose ground distance
        from w's body (st_region_geometry_distance) is at most p.stop_point_tolerance.
    a2: some road user `p`, other than `s` and `w`, of DEF-NRS-484A-165::pedestrian, whose
        footprint overlaps `c` (rel_occupies).
    a4: "approaching from the rear" (part of the selection of `w`): rel_same_direction(s, w) with
        p.following_heading_tolerance, and drv_interaction_wholly_behind(s, w) at some observation
        up to the judged one (`since tt`, no window). "shall not overtake and pass such stopped
        vehicle": for every `w` selected again with the whole selection, not
        drv_interaction_passes_from_behind(s, w) with p.following_heading_tolerance.
  `selection w` is written once and used in both the applicability (existentially) and the
  obligation (universally, as the antecedent), so the obligation's `w`, `c` and `p` denote the
  applicability's. No choice beyond the record's was made.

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

def vehicleId : String := "DEF-NRS-484A-320::vehicle"
def pedestrianId : String := "DEF-NRS-484A-165::pedestrian"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit vehicleId] []

/-- a2: a pedestrian other than `s` and `w` whose footprint overlaps crosswalk `c`. -/
def pedestrianOn (w c : String) : Formula :=
  .existsUser "p"
    (.and (.not (.same (.var "p") vS))
      (.and (.not (.same (.var "p") (.var w)))
        (.and (.atom "ru_aggregate" [.var "p", .lit pedestrianId] [])
          (.atom "rel_occupies" [.var "p", .var c] []))))

/-- a1 + a2: a crosswalk within the stop-point tolerance of `w`'s body, with a pedestrian on it. -/
def crosswalkAt (w : String) : Formula :=
  .existsRegion (.lit "crosswalk") "c"
    (.and (.cmp (.measure "st_region_geometry_distance" [.var w, .var "c"]) .le pStopPointTolerance)
      (pedestrianOn w "c"))

/-- The whole selection of the stopped vehicle `w` (a1, a2 and the approach from the rear of a4). -/
def selection (w : String) : Formula :=
  .and (.not (.same (.var w) vS))
    (.and (.atom "ru_aggregate" [.var w, .lit vehicleId] [])
      (.and (.derived "drv_motion_at_rest" [.var w] [pHaltSpeedTolerance])
        (.and (crosswalkAt w)
          (.and (.atom "rel_same_direction" [vS, .var w] [pFollowingHeadingTolerance])
            (.since .tt (.derived "drv_interaction_wholly_behind" [vS, .var w] []))))))

/-- Applicability: a1 (trigger): Whenever any vehicle is stopped at a marked crosswalk or at any unmarked crosswalk at an intersection; a2 (condition): to permit a pedestrian to cross the roadway -/
def applicability : Formula := .existsUser "w" (selection "w")

/-- Obligation: a4 (obligation): approaching from the rear shall not overtake and pass such stopped vehicle -/
def obligation : Formula :=
  .forallUser "w"
    (.implies (selection "w")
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
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_30_030
