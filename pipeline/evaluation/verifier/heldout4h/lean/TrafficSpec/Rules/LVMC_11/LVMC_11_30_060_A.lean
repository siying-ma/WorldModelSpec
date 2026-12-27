/-
  LVMC_11_30_060_A — LVMC-11-30-060-A

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): (A) Every pedestrian
    s2 (trigger): crossing a roadway
    s3 (condition): at any point other than within a marked crosswalk or within an unmarked crosswalk at an intersection
    s4 (obligation): shall yield
    s5 (standard): the right-of-way
    s6 (condition): to all vehicles upon the roadway
    s7 (exception): (C) The foregoing rules in this Section shall have no application under the conditions stated in Section 11.30.070 when pedestrians are prohibited from crossing at certain designated places

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    s2: atoms ['rel.occupies', 'st.roadway'], derived []
    s3: atoms ['st.crosswalk', 'rel.occupies'], derived []
    s4: atoms [], derived ['drv.motion.at_rest']
    s6: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.roadway'], derived []
    s7: atoms ['dev.regulatory_sign', 'dev.governs'], derived []

  How each is written:
    s1: the binder class `ru_aggregate s DEF-NRS-484A-165::pedestrian`.
    s2: some region r of kind `roadway` that s occupies (`rel_occupies s r`).
    s3: no region of kind `crosswalk` that s occupies; it speaks of the pedestrian's footprint, not
        of the selected roadway, so it stays in the applicability alone.
    s7 (lifts_duty): no `regulatory_sign` device of code `pedestrians_prohibited` governs r
        (`dev_governs d r`); it speaks of the selected roadway, so it is part of r's selection and is
        carried, negated, both in the applicability and where the obligation re-binds r.
    s6: for every roadway r re-selected as in the applicability (s occupies it, no such sign governs
        it) and every road user v other than s that is a vehicle (`ru_aggregate v
        DEF-NRS-484A-320::vehicle`) and occupies r.
    s5: the conflict: `prim_closest_approach_within s v horizon` and the closest-approach centre
        distance `prim_closest_approach_distance s v horizon` below the clearance.
    s4: not (s not at rest (`drv_motion_at_rest s halt_speed_tolerance`) while in conflict).
    Case `conflict_with_vehicle_on_roadway` (requires halt): shown is s at rest; when is the
        re-selected roadway with some vehicle on it in conflict with s.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_30_060_A

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianCrossingConflictClearance : Term := .param "p.pedestrian_crossing_conflict_clearance"
def pPedestrianCrossingConflictHorizon : Term := .param "p.pedestrian_crossing_conflict_horizon"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-165::pedestrian -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-165::pedestrian"] []

/-- s7: no pedestrians_prohibited regulatory sign governs the roadway `r`. -/
def noProhibition (r : String) : Formula :=
  .not (.existsDevice (.lit "regulatory_sign") "d"
    (.and (.atom "dev_regulatory_sign_code" [.var "d", .lit "pedestrians_prohibited"] [])
          (.atom "dev_governs" [.var "d", .var r] [])))

/-- s2 + s7: the roadway `r` is one the pedestrian occupies and no such sign governs. -/
def selected (r : String) : Formula :=
  .and (.atom "rel_occupies" [vS, .var r] []) (noProhibition r)

/-- s3: the pedestrian's footprint overlaps no crosswalk. -/
def outsideCrosswalk : Formula :=
  .not (.existsRegion (.lit "crosswalk") "c" (.atom "rel_occupies" [vS, .var "c"] []))

/-- s6: `v` is a vehicle other than s whose footprint overlaps the roadway `r`. -/
def vehicleOn (v r : String) : Formula :=
  .and (.not (.same (.var v) vS))
    (.and (.atom "ru_aggregate" [.var v, .lit "DEF-NRS-484A-320::vehicle"] [])
          (.atom "rel_occupies" [.var v, .var r] []))

/-- s5: s and `v` approach within the conflict horizon to below the conflict clearance. -/
def conflict (v : String) : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, .var v] [pPedestrianCrossingConflictHorizon])
       (.cmp (.quantity "prim_closest_approach_distance" [vS, .var v] [pPedestrianCrossingConflictHorizon])
          .lt pPedestrianCrossingConflictClearance)

/-- s4: the pedestrian at rest. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- Applicability: s2 (trigger): crossing a roadway; s3 (condition): at any point other than within a marked crosswalk or within an unmarked crosswalk at an intersection; s6 (condition): to all vehicles upon the roadway; s7 (exception, lifts_duty: negated): (C) The foregoing rules in this Section shall have no application under the conditions stated in Section 11.30.070 when pedestrians are prohibited from crossing at certain designated places -/
def applicability : Formula :=
  .and (.existsRegion (.lit "roadway") "r" (selected "r")) outsideCrosswalk

/-- Obligation: s4 (obligation): shall yield; s5 (standard): the right-of-way -/
def obligation : Formula :=
  .forallRegion (.lit "roadway") "r"
    (.implies (selected "r")
      (.forallUser "v"
        (.implies (vehicleOn "v" "r")
          (.not (.and (.not atRest) (conflict "v"))))))

/-- The case's situation: some vehicle on the re-selected roadway is in conflict with s. -/
def conflictSituation : Formula :=
  .existsRegion (.lit "roadway") "r"
    (.and (selected "r")
      (.existsUser "v" (.and (vehicleOn "v" "r") (conflict "v"))))

def rule : Rule :=
  { id := "LVMC_11_30_060_A"
    laws := ["LVMC-11-30-060-A"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases :=
      [ { name := "conflict_with_vehicle_on_roadway"
          kind := .requires .halt
          shown := atRest
          when := conflictSituation } ]
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "the right-of-way: precedence owed to a vehicle 'approaching under such circumstances of direction, speed and proximity as to give rise to the danger of a crash unless one grants precedence to the other'"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.pedestrian_crossing_conflict_horizon", "p.pedestrian_crossing_conflict_clearance"]
          convention := "traffic-conflict technique for vehicle-pedestrian conflicts: the direction, speed and proximity of the vehicle give rise to the danger of a crash where, under constant velocities, the pedestrian and the vehicle approach within the conflict horizon to a closest-approach centre distance below the conflict clearance; the closest-approach time and distance enter the bound"
          surrogate := false } ]
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_30_060_A
