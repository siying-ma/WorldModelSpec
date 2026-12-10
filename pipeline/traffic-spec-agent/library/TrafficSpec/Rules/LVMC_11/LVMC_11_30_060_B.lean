/-
  LVMC_11_30_060_B — LVMC-11-30-060-B

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): (B) Any pedestrian
    s2 (trigger): crossing a roadway
    s3 (condition): at a point where a pedestrian tunnel or overhead pedestrian crossing has been provided
    s4 (obligation): shall yield
    s5 (standard): the right-of-way
    s6 (condition): to all vehicles upon the roadway
    s7 (exception): (C) The foregoing rules in this Section shall have no application under the conditions stated in Section 11.30.070 when pedestrians are prohibited from crossing at certain designated places

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    s2: atoms ['rel.occupies', 'st.roadway'], derived []
    s3: atoms ['st.pedestrian_grade_separation', 'rel.occupies'], derived []
    s4: atoms [], derived ['drv.motion.at_rest']
    s6: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.roadway'], derived []
    s7: atoms ['dev.regulatory_sign', 'dev.governs'], derived []

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_30_060_B

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianCrossingConflictClearance : Term := .param "p.pedestrian_crossing_conflict_clearance"
def pPedestrianCrossingConflictHorizon : Term := .param "p.pedestrian_crossing_conflict_horizon"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written.
    s1: the binder class, `ru_aggregate s DEF-NRS-484A-165::pedestrian`.
    s2: some roadway region `r` (kind `roadway`) that `s` occupies (`rel_occupies s r`).
    s3: some region `g` of kind `pedestrian_grade_separation` that `s` occupies (`rel_occupies s g`).
    s7 (lifts_duty, negated): no regulatory sign `d` of code `pedestrians_prohibited` governs that
        `r` (`dev_regulatory_sign_code d pedestrians_prohibited`, `dev_governs d r`); it speaks of the
        selected roadway, so it is part of that roadway's selection and is carried, negated, wherever
        the selection is re-bound (obligation, case).
    s6: every road user `v`, not `s`, a vehicle (`ru_aggregate v DEF-NRS-484A-320::vehicle`) that
        occupies the selected `r`.
    s5: the conflict: `prim_closest_approach_within v s horizon` and the closest-approach centre
        distance `prim_closest_approach_distance v s horizon` below the conflict clearance.
    s4: yielding is `drv_motion_at_rest s halt_speed_tolerance`; the obligation is that `s` is not
        moving while such a vehicle is in conflict with it.
  The applicability's selection (s2, s3, s7) is re-bound in the obligation and in the case's `when`.
-/

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-165::pedestrian -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-165::pedestrian"] []

/-- s7: no pedestrians_prohibited regulatory sign governs the roadway `r`. -/
def noProhibition : Formula :=
  .not (.existsDevice (.lit "regulatory_sign") "d"
    (.and (.atom "dev_regulatory_sign_code" [.var "d", .lit "pedestrians_prohibited"] [])
          (.atom "dev_governs" [.var "d", .var "r"] [])))

/-- s2, s3, s7: the roadway `r` selected — `s` occupies it and a pedestrian grade separation, and no
    pedestrians_prohibited sign governs it. -/
def selected : Formula :=
  .and (.atom "rel_occupies" [vS, .var "r"] [])
    (.and (.existsRegion (.lit "pedestrian_grade_separation") "g"
            (.atom "rel_occupies" [vS, .var "g"] []))
          noProhibition)

/-- s6: `v` is a vehicle on the selected roadway, other than `s`. -/
def vehicleOnRoadway : Formula :=
  .and (.not (.same (.var "v") vS))
    (.and (.atom "ru_aggregate" [.var "v", .lit "DEF-NRS-484A-320::vehicle"] [])
          (.atom "rel_occupies" [.var "v", .var "r"] []))

/-- s5: `v` and `s` approach within the conflict horizon to below the conflict clearance. -/
def conflict : Formula :=
  .and (.derived "prim_closest_approach_within" [.var "v", vS] [pPedestrianCrossingConflictHorizon])
    (.cmp (.quantity "prim_closest_approach_distance" [.var "v", vS] [pPedestrianCrossingConflictHorizon])
      .lt pPedestrianCrossingConflictClearance)

/-- s4: the pedestrian at rest. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- Applicability: s2 (trigger): crossing a roadway; s3 (condition): at a point where a pedestrian tunnel or overhead pedestrian crossing has been provided; s6 (condition): to all vehicles upon the roadway; s7 (exception, lifts_duty: negated): (C) The foregoing rules in this Section shall have no application under the conditions stated in Section 11.30.070 when pedestrians are prohibited from crossing at certain designated places -/
def applicability : Formula := .existsRegion (.lit "roadway") "r" selected

/-- Obligation: s4 (obligation): shall yield; s5 (standard): the right-of-way -/
def obligation : Formula :=
  .forallRegion (.lit "roadway") "r"
    (.implies selected
      (.forallUser "v"
        (.implies vehicleOnRoadway
          (.not (.and (.not atRest) conflict)))))

/-- Case s4: some vehicle on the selected roadway is in conflict with the pedestrian. -/
def caseWhen : Formula :=
  .existsRegion (.lit "roadway") "r"
    (.and selected (.existsUser "v" (.and vehicleOnRoadway conflict)))

def rule : Rule :=
  { id := "LVMC_11_30_060_B"
    laws := ["LVMC-11-30-060-B"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases :=
      [ { name := "conflict_with_vehicle_on_roadway"
          kind := .requires .halt
          shown := atRest
          when := caseWhen } ]
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "the right-of-way: precedence owed to a vehicle 'approaching under such circumstances of direction, speed and proximity as to give rise to the danger of a crash unless one grants precedence to the other'"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.pedestrian_crossing_conflict_horizon", "p.pedestrian_crossing_conflict_clearance"]
          convention := "traffic-conflict technique for vehicle-pedestrian conflicts: the direction, speed and proximity of the vehicle give rise to the danger of a crash where, under constant velocities, the pedestrian and the vehicle approach within the conflict horizon to a closest-approach centre distance below the conflict clearance; the closest-approach time and distance enter the bound"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_30_060_B
