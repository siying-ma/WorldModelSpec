/-
  NRS_484B_627_2 — NRS-484B-627-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 2.
    s2 (subject): A person
    s3 (obligation): shall not bring a vehicle to a complete stop
    s4 (condition): upon a roadway
    s5 (standard): so as to impede or block the normal and reasonable movement
    s6 (condition): of traffic
    s7 (exception): unless the stop is necessary for safe operation
    s8 (exception): or in compliance with law

  Elements (span → atoms, derived):
    s2: atoms ['ru.subject'], derived []
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived ['drv.motion.at_rest']
    s4: atoms ['rel.occupies', 'st.roadway'], derived []
    s6: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'rel.occupies', 'st.highway'], derived []

  How each is written:
    s2  the subject binder `s`, with ru_subject s in the applicability (the judged road user; the
        record's agency narrowing reads the person through the vehicle's controlled motion).
    s3  class of `s`: ru_aggregate s "DEF-NRS-484A-320::vehicle"; the halt is
        drv_motion_at_rest s with p.halt_speed_tolerance, judged at every observation at which s is
        at rest (the record's reading of 'bring ... to a complete stop').
    s4  some region of kind `roadway` (st.roadway, a quantifier kind) that s's footprint overlaps
        (rel_occupies s r).
    s6  the traffic member b of the obligation and c of the exception: ru_aggregate _
        "DEF-NRS-484A-285::traffic", other than s (`same`); in the obligation b's footprint overlaps
        a region of kind `highway` (rel_occupies b h, st.highway) — 'using any highway'.
    s5  (obligation) no such b has s in its path ahead (drv_interaction_in_path_ahead b s) and
        either impedes — prim_closest_approach_within b s (p.conflict_horizon) and the closest
        approach centre distance (prim_closest_approach_distance b s, p.conflict_horizon) below
        p.conflict_clearance — or blocks: `since` with that approach as its onset and, at every
        observation after it, s in b's path ahead with rel_surface_gap b s (the distance between
        the bodies, read without a component) at most p.queue_standstill_gap.
    s7  (lifts_duty, negated in the applicability) ru_disabled s; or some traffic member c other
        than s in s's path ahead (drv_interaction_in_path_ahead s c) with rel_surface_gap s c at most
        p.queue_standstill_gap; or some traffic member c other than s ahead of s (rel_bearing of c
        from s, longitudinal component `x` above zero) approaching s within p.conflict_horizon to a
        closest-approach centre distance below p.conflict_clearance.
    s8  (lifts_duty, negated in the applicability) requiredBy .halt "s", the record's rule set.

  Choices the text did not dictate: none beyond the record. The bodies' gap is read as the
  distance between the nearest points (rel_surface_gap without a component), as the convention
  states 'the gap between their bodies'.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_627_2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"

def zeroMetres : Term := .lit Q.zero .metre

/-- The admitted aggregates the node claims. -/
def vehicleAgg : String := "DEF-NRS-484A-320::vehicle"
def trafficAgg : String := "DEF-NRS-484A-285::traffic"

/-- s6: road user `v` is a member of the traffic aggregate. -/
def isTraffic (v : String) : Formula := .atom "ru_aggregate" [.var v, .lit trafficAgg] []

/-- Road user `b` lies in road user `a`'s path ahead (drv.interaction.in_path_ahead). -/
def inPathAhead (a b : String) : Formula := .derived "drv_interaction_in_path_ahead" [.var a, .var b] []

/-- The gap between the bodies of `a` and `b` (rel.surface_gap, the distance). -/
def bodyGap (a b : String) : Term := .measure "rel_surface_gap" [.var a, .var b]

/-- `a` and `b` approach within the conflict horizon to a centre distance below the conflict
    clearance (prim.closest_approach_within, prim.closest_approach_distance). -/
def conflictApproach (a b : String) : Formula :=
  .and (.derived "prim_closest_approach_within" [.var a, .var b] [pConflictHorizon])
    (.cmp (.quantity "prim_closest_approach_distance" [.var a, .var b] [pConflictHorizon]) .lt pConflictClearance)

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit vehicleAgg] []

/-- s3: s at rest at the observation. -/
def halted : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- s4: s's footprint overlaps a roadway. -/
def onRoadway : Formula := .existsRegion (.lit "roadway") "r" (.atom "rel_occupies" [vS, .var "r"] [])

/-- s7: the stop is necessary for safe operation. -/
def necessaryForSafeOperation : Formula :=
  .or (.atom "ru_disabled" [vS] [])
    (.or
      (.existsUser "c"
        (.and (isTraffic "c")
          (.and (.not (.same vS (.var "c")))
            (.and (inPathAhead "s" "c") (.cmp (bodyGap "s" "c") .le pQueueStandstillGap)))))
      (.existsUser "c"
        (.and (isTraffic "c")
          (.and (.not (.same vS (.var "c")))
            (.and (.cmp (.measure "rel_bearing" [vS, .var "c", .lit "x"]) .gt zeroMetres)
              (conflictApproach "c" "s"))))))

/-- s8: in compliance with law — some rule of the library requires s to halt here. -/
def inComplianceWithLaw : Formula := .requiredBy .halt "s"

/-- Applicability: s4 (condition): upon a roadway; s6 (condition): of traffic; s7 (exception, lifts_duty: negated): unless the stop is necessary for safe operation; s8 (exception, lifts_duty: negated): or in compliance with law -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
  (.and halted
    (.and onRoadway
      (.and (.not necessaryForSafeOperation) (.not inComplianceWithLaw))))

/-- s5 impede: b closes on s to a conflict. -/
def impedes : Formula := conflictApproach "b" "s"

/-- s5 block: after such an approach, b has since been held behind s at queue spacing. -/
def blocks : Formula :=
  .since (.and (inPathAhead "b" "s") (.cmp (bodyGap "b" "s") .le pQueueStandstillGap)) impedes

/-- Obligation: s3 (obligation): shall not bring a vehicle to a complete stop; s5 (standard): so as to impede or block the normal and reasonable movement -/
def obligation : Formula :=
  .not (.existsUser "b"
    (.and (isTraffic "b")
      (.and (.not (.same vS (.var "b")))
        (.and (.existsRegion (.lit "highway") "h" (.atom "rel_occupies" [.var "b", .var "h"] []))
          (.and (inPathAhead "b" "s") (.or impedes blocks))))))

def rule : Rule :=
  { id := "NRS_484B_627_2"
    laws := ["NRS-484B-627-2"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "so as to impede or block the normal and reasonable movement"
          concepts := ["drv.interaction.in_path_ahead", "prim.closest_approach_distance", "prim.closest_approach_within", "rel.surface_gap"]
          params := ["p.conflict_horizon", "p.conflict_clearance", "p.queue_standstill_gap"]
          convention := "traffic-conflict technique and queue standstill spacing: the halted vehicle impedes a traffic member b when s lies in b's path ahead (drv.interaction.in_path_ahead of b and s) and b closes on s within the conflict horizon to a closest-approach centre distance below the conflict clearance (b must slow or stop for s), and blocks it when, after such an approach, b has since been held behind s with s in its path ahead and the gap between their bodies (rel.surface_gap) at most the standstill spacing of queued vehicles"
          surrogate := false }
      , { standard := "necessary for safe operation"
          concepts := ["drv.interaction.in_path_ahead", "prim.closest_approach_distance", "prim.closest_approach_within", "rel.bearing", "rel.surface_gap", "ru.disabled"]
          params := ["p.queue_standstill_gap", "p.conflict_horizon", "p.conflict_clearance"]
          convention := "traffic-conflict technique and queue standstill spacing: the halt is necessary where s cannot move on without a conflict — a traffic member c (other than s) lies in s's path ahead (drv.interaction.in_path_ahead of s and c) with the gap between bodies (rel.surface_gap) at most the standstill spacing of queued vehicles, or a traffic member c ahead of s (rel.bearing of c from s, longitudinal component positive) approaches s within the conflict horizon to a closest-approach centre distance below the conflict clearance — or where s cannot move under its own power (ru.disabled)"
          surrogate := false } ]
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_627_2
