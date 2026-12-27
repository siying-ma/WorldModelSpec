/-
  LVMC_11_30_030 — LVMC-11-30-030

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    t1 (trigger): Whenever any vehicle is stopped at a marked crosswalk or at any unmarked crosswalk at an intersection
    t2 (trigger): to permit a pedestrian to cross the roadway
    t3 (subject): the driver of any other vehicle
    t4 (trigger): approaching from the rear
    t5 (obligation): shall not overtake and pass such stopped vehicle

  Elements (span → atoms, derived):
    t1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'st.crosswalk', 'st.region_geometry'], derived ['drv.motion.at_rest']
    t2: atoms ['rel.occupies', 'ru.aggregate=DEF-NRS-484A-165::pedestrian', 'st.crosswalk'], derived []
    t3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    t4: atoms ['rel.same_direction'], derived ['drv.interaction.wholly_behind']
    t5: atoms [], derived ['drv.interaction.draws_ahead_from_behind']

  How each span is written:
    t3: the subject `s` is of the aggregate DEF-NRS-484A-320::vehicle (`ru_aggregate`); "other" is
        `.not (.same v s)` on the stopped vehicle `v`.
    t1: a road user `v` of the same aggregate, at rest (`drv_motion_at_rest`, p.halt_speed_tolerance),
        and a region `c` of kind `crosswalk` (the quantifier kind: the contract's crosswalk already
        covers the unmarked one at an intersection, so no marking is read) whose ground distance from
        v's body (`st_region_geometry_distance`) is at most p.stop_point_tolerance.
    t2: some road user `p` of the aggregate DEF-NRS-484A-165::pedestrian whose footprint overlaps the
        same crosswalk `c` (`rel_occupies`).
    t4: `s` travels the same way as `v` (`rel_same_direction`, p.following_heading_tolerance) and lay
        wholly behind `v` (`drv_interaction_wholly_behind` of s and v) at some observation of the
        recording, written `.since .tt (…)` (once in the past, the judged observation included: the
        language has no strictly-previous operator; at an observation where s lies wholly behind v
        now, the obligation's event cannot hold, so the inclusion moves no violation).
    t5: for every such `v` and `c` (the applicability's whole selection written again, rule 3c), the
        event `drv_interaction_draws_ahead_from_behind` of s and v does not hold at the observation.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_30_030

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The quantified road users and region. -/
def vV : Arg := .var "v"
def vP : Arg := .var "p"
def vC : Arg := .var "c"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Membership of the vehicle aggregate DEF-NRS-484A-320::vehicle. -/
def vehicle (x : Arg) : Formula := .atom "ru_aggregate" [x, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Membership of the pedestrian aggregate DEF-NRS-484A-165::pedestrian. -/
def pedestrian (x : Arg) : Formula := .atom "ru_aggregate" [x, .lit "DEF-NRS-484A-165::pedestrian"] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := vehicle vS

/-- t1: `v` is stopped at crosswalk `c` (at rest, within the stop-point tolerance of it). -/
def stoppedAt : Formula :=
  .and (.derived "drv_motion_at_rest" [vV] [pHaltSpeedTolerance])
    (.cmp (.measure "st_region_geometry_distance" [vV, vC]) .le pStopPointTolerance)

/-- t2: some pedestrian's footprint overlaps the crosswalk `c`. -/
def pedestrianCrossing : Formula :=
  .existsUser "p" (.and (pedestrian vP) (.atom "rel_occupies" [vP, vC] []))

/-- t4: `s` approaches `v` from the rear: same direction, and wholly behind `v` at some observation. -/
def approachingFromRear : Formula :=
  .and (.atom "rel_same_direction" [vS, vV] [pFollowingHeadingTolerance])
    (.since .tt (.derived "drv_interaction_wholly_behind" [vS, vV] []))

/-- The selection of the stopped vehicle `v` and its crosswalk `c` (t1, t2, t3's "other", t4). -/
def selection : Formula :=
  .and (.not (.same vV vS))
    (.and (vehicle vV)
      (.and stoppedAt
        (.and pedestrianCrossing approachingFromRear)))

/-- Applicability: t1 (trigger): Whenever any vehicle is stopped at a marked crosswalk or at any unmarked crosswalk at an intersection; t2 (trigger): to permit a pedestrian to cross the roadway; t4 (trigger): approaching from the rear -/
def applicability : Formula :=
  .existsUser "v" (.existsRegion (.lit "crosswalk") "c" selection)

/-- Obligation: t5 (obligation): shall not overtake and pass such stopped vehicle -/
def obligation : Formula :=
  .forallUser "v" (.forallRegion (.lit "crosswalk") "c"
    (.implies selection
      (.not (.derived "drv_interaction_draws_ahead_from_behind" [vS, vV] []))))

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
