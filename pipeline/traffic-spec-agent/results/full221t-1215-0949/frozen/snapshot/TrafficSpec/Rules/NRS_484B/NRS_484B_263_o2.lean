/-
  NRS_484B_263_o2 — NRS-484B-263

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    t1 (subject): The driver of a vehicle
    t2 (trigger): about to enter or exit a controlled-access highway
    t3 (sibling): shall yield the right-of-way
    t4 (condition): to all vehicles approaching on the highway
    t5 (standard): whose proximity constitutes an immediate hazard
    t6 (obligation): and shall continue to yield the right-of-way to that traffic
    t7 (standard): until the driver may proceed with reasonable safety

  Elements (span → atoms, derived):
    t1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    t2: atoms ['st.controlled_access', 'st.lane', 'st.ramp_lane', 'rel.occupies'], derived ['drv.position.enters_region']
    t4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.controlled_access', 'st.lane'], derived []
    t6: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic'], derived ['drv.motion.at_rest']

  How each is written:
    t1: the class of `s` is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    t2: some region `ca` of kind `controlled_access` that `s` occupies; some region `R` of kind
        `ramp_lane` and some region `T` of kind `lane` that is no ramp lane (no `ramp_lane` region
        is the same as `T`), both occupied by `s`; and `s` is in the movement between them in one
        direction or the other: since `s` entered the target lane (`drv_position_enters_region`)
        while occupying the lane it leaves, it has occupied both (`since`). The entry is the last
        one: a later re-entry restarts the `since`.
    t4: in the obligation, some road user `v` other than `s` (`same` negated), of the vehicle
        aggregate, whose footprint overlaps a `controlled_access` region `ca` that `s` occupies
        (the applicability's whole selection of `ca`, restated) and a `lane` region.
    t5: `prim_closest_approach_within s v p.yield_critical_gap` and the closest centre distance
        (`prim_closest_approach_distance`, same horizon) at most `p.conflict_clearance`.
    t6/t7: `v` also of the traffic aggregate ("that traffic"); no reasonable safety yet where `v`
        approaches within `p.conflict_horizon` to a closest centre distance at most
        `p.conflict_clearance`; yielding is `drv_motion_at_rest s p.halt_speed_tolerance`.
        Obligation: at rest, or no such `v`.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_263_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pYieldCriticalGap : Term := .param "p.yield_critical_gap"

def zeroMetres : Term := .lit Q.zero .metre

def occ (x r : String) : Formula := .atom "rel_occupies" [.var x, .var r] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- `s` is in the movement from lane `src` into lane `dst`: since it entered `dst` while
    occupying `src`, it has occupied both. -/
def movement (dst src : String) : Formula :=
  .since (.and (occ "s" dst) (occ "s" src))
    (.and (.derived "drv_position_enters_region" [vS, .var dst] []) (occ "s" src))

/-- The lane `T` is no ramp lane. -/
def notRamp (t : String) : Formula :=
  .not (.existsRegion (.lit "ramp_lane") "q" (.same (.var "q") (.var t)))

/-- Applicability: t2 (trigger): about to enter or exit a controlled-access highway -/
def applicability : Formula :=
  .existsRegion (.lit "controlled_access") "ca"
    (.and (occ "s" "ca")
      (.existsRegion (.lit "ramp_lane") "R"
        (.existsRegion (.lit "lane") "T"
          (.and (notRamp "T")
            (.and (occ "s" "R")
              (.and (occ "s" "T")
                (.or (movement "T" "R") (movement "R" "T"))))))))

/-- `v` approaches `s` within the horizon to a closest centre distance at most the clearance. -/
def approaches (h : Term) : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, .var "v"] [h])
    (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "v"] [h]) .le pConflictClearance)

/-- t4 + t5 + t6 + t7: a vehicle of that traffic approaching on the highway whose proximity is
    an immediate hazard and leaves the subject no reasonable safety to proceed yet. -/
def hazard : Formula :=
  .existsUser "v"
    (.and (.not (.same (.var "v") vS))
      (.and (.atom "ru_aggregate" [.var "v", .lit "DEF-NRS-484A-320::vehicle"] [])
        (.and (.atom "ru_aggregate" [.var "v", .lit "DEF-NRS-484A-285::traffic"] [])
          (.and (.existsRegion (.lit "controlled_access") "ca" (.and (occ "s" "ca") (occ "v" "ca")))
            (.and (.existsRegion (.lit "lane") "L" (occ "v" "L"))
              (.and (approaches pYieldCriticalGap) (approaches pConflictHorizon)))))))

/-- Obligation: t5 (standard): whose proximity constitutes an immediate hazard; t6 (obligation): and shall continue to yield the right-of-way to that traffic; t7 (standard): until the driver may proceed with reasonable safety -/
def obligation : Formula :=
  .or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]) (.not hazard)

def rule : Rule :=
  { id := "NRS_484B_263_o2"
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
          surrogate := false }
      , { standard := "until the driver may proceed with reasonable safety"
          concepts := ["drv.motion.at_rest", "prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.conflict_horizon", "p.conflict_clearance", "p.halt_speed_tolerance"]
          convention := "traffic-conflict technique: the subject may proceed with reasonable safety at an observation where no vehicle of that traffic approaches it within the time-to-collision threshold p.conflict_horizon to a closest centre distance at most p.conflict_clearance; while one does, proceeding (moving, beyond p.halt_speed_tolerance) is not yielding"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_263_o2
