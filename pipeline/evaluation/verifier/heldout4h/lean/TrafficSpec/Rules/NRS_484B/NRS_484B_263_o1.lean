/-
  NRS_484B_263_o1 — NRS-484B-263

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    t1 (subject): The driver of a vehicle
    t2 (trigger): about to enter or exit a controlled-access highway
    t3 (obligation): shall yield the right-of-way
    t4 (condition): to all vehicles approaching on the highway
    t5 (standard): whose proximity constitutes an immediate hazard
    t6 (sibling): and shall continue to yield the right-of-way to that traffic
    t7 (sibling): until the driver may proceed with reasonable safety

  Elements (span → atoms, derived):
    t1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    t2: atoms ['st.controlled_access', 'st.lane', 'st.ramp_lane', 'rel.occupies'], derived ['drv.position.enters_region']
    t3: atoms [], derived ['drv.motion.at_rest']
    t4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.controlled_access', 'st.lane'], derived []

  How each is written:
    t1: the class of s is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    t2: some controlled-access region ca (quantifier of kind `controlled_access`) that s occupies
        (`rel_occupies s ca`); some lane L (quantifier of kind `lane`, ramp lanes included as a
        refinement) that s enters (`drv_position_enters_region s L`); some lane L0 that s occupies
        (`rel_occupies s L0`), with exactly one of L and L0 a ramp lane (`st_ramp_lane`): from an
        entrance lane onto a through lane, or from a through lane into an exit lane. L ≠ L0 follows
        from the formula (an entered lane is occupied, and one region cannot both be and not be a
        ramp lane), so no `same` is written.
    t3: s yields by not moving at the entry: the duty is met where `drv_motion_at_rest s` holds
        (p.halt_speed_tolerance).
    t4: some road user v, not s (`.not (.same v s)`), of the aggregate vehicle, whose footprint
        overlaps the controlled-access region s occupies (ca re-selected in the obligation by the
        relation that selected it in the applicability: `rel_occupies s ca`) and some lane of the
        scene (`rel_occupies v L1`, kind `lane`).
    t5: v approaches s within p.yield_critical_gap (`prim_closest_approach_within s v`) to a
        closest centre distance at most p.conflict_clearance (`prim_closest_approach_distance s v`
        with the same horizon, `le`). The distance is undefined where there is no approach within
        the horizon; the `and` with the approach decides it false there.
    t6, t7: siblings, not this node's.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_263_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pYieldCriticalGap : Term := .param "p.yield_critical_gap"

def zeroMetres : Term := .lit Q.zero .metre

def aggVehicle : Arg := .lit "DEF-NRS-484A-320::vehicle"

def occupies (who region : String) : Formula := .atom "rel_occupies" [.var who, .var region] []
def isRamp (region : String) : Formula := .atom "st_ramp_lane" [.var region] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, aggVehicle] []

/-- t2: s, in a controlled-access region, enters a lane L while occupying a lane L0, exactly one of
    the two a ramp lane. -/
def entersOrExits : Formula :=
  .existsRegion (.lit "controlled_access") "ca"
    (.and (occupies "s" "ca")
      (.existsRegion (.lit "lane") "L"
        (.and (.derived "drv_position_enters_region" [vS, .var "L"] [])
          (.existsRegion (.lit "lane") "L0"
            (.and (occupies "s" "L0")
              (.or (.and (isRamp "L0") (.not (isRamp "L")))
                   (.and (isRamp "L") (.not (isRamp "L0")))))))))

/-- Applicability: t2 (trigger): about to enter or exit a controlled-access highway; t4 (condition): to all vehicles approaching on the highway -/
def applicability : Formula := entersOrExits

/-- t4 + t5: a vehicle v other than s, on the controlled-access region s occupies and on a lane,
    whose proximity constitutes an immediate hazard. -/
def hazardousApproach : Formula :=
  .existsRegion (.lit "controlled_access") "ca"
    (.and (occupies "s" "ca")
      (.existsUser "v"
        (.and (.atom "ru_aggregate" [.var "v", aggVehicle] [])
          (.and (.not (.same (.var "v") vS))
            (.and (occupies "v" "ca")
              (.and (.existsRegion (.lit "lane") "L1" (occupies "v" "L1"))
                (.and (.derived "prim_closest_approach_within" [vS, .var "v"] [pYieldCriticalGap])
                  (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "v"] [pYieldCriticalGap])
                    .le pConflictClearance))))))))

/-- Obligation: t3 (obligation): shall yield the right-of-way; t5 (standard): whose proximity constitutes an immediate hazard -/
def obligation : Formula :=
  .or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]) (.not hazardousApproach)

def rule : Rule :=
  { id := "NRS_484B_263_o1"
    laws := ["NRS-484B-263"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "whose proximity constitutes an immediate hazard"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.yield_critical_gap", "p.conflict_clearance"]
          convention := "gap acceptance: a vehicle's proximity constitutes an immediate hazard where, under constant velocities, it approaches the subject within the critical gap p.yield_critical_gap to a closest centre distance at most p.conflict_clearance"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_263_o1
