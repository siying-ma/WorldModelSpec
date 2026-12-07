/-
  NRS_484B_450_1o — NRS-484B-450-1o

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): 1. A person
    s2 (obligation): shall not stop, stand or park
    s3 (subject): a vehicle
    s4 (exception): except when necessary to avoid conflict with other traffic
    s5 (exception): or in compliance with law
    s6 (exception): or the directions of a police officer
    s7 (exception): or official traffic-control device
    s8 (boilerplate): in any of the following places:
    s9 (condition): (o) At any place where official traffic-control devices prohibit stopping, standing or parking.

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms [], derived ['drv.motion.at_rest', 'drv.motion.standing']
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['prim.closest_approach_distance', 'prim.closest_approach_within', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived ['drv.interaction.in_path_ahead']
    s6: atoms ['dev.governs', 'dev.human_direction', 'rel.occupies', 'st.travel_region'], derived []
    s7: atoms ['dev.governs', 'dev.railway_signal_or_gate', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.intersection', 'st.travel_region'], derived ['drv.position.halted_short_of_entrance_mark']
    s9: atoms ['dev.governs', 'dev.regulatory_sign', 'prim.conditions_hold', 'rel.occupies', 'st.curb_zone', 'st.travel_region'], derived []

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_450_1o

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pCommercialLoadingDwellTime : Term := .param "p.commercial_loading_dwell_time"
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-
  HOW EACH SPAN IS WRITTEN
    s1/s3: the binder `s`, class `ru_aggregate s DEF-NRS-484A-320::vehicle`; `ru_subject s` is
      conjoined into the applicability (the judged road user).
    s9: the applicability. A regulatory sign `d` (quantified over `regulatory_sign`) of code
      no_stopping, no_standing or no_parking, whose conditions hold for s (`prim_conditions_hold`),
      governing a travel region `r` that s's footprint overlaps (`dev_governs d r ∧ rel_occupies s r`);
      or a curb zone `z` s overlaps, of kind no_stopping or no_parking.
    s2: the duty, read respectively with each prohibiting device: for every regulatory sign that
      governs a travel region s overlaps with its conditions holding, its code selects the conduct
      forbidden — no_stopping: `drv_motion_at_rest`; no_standing: `drv_motion_standing`;
      no_parking: parked = standing, or `holdsFor .time p.commercial_loading_dwell_time s at_rest`;
      for every curb zone s overlaps, its kind selects the same way (no_stopping, no_parking).
    s4 (meets_duty): some road user `o`, not s, of DEF-NRS-484A-285::traffic, whose centre approaches
      s's within p.conflict_horizon to a closest-approach distance below p.conflict_clearance, or
      lying in s's path ahead (`drv_interaction_in_path_ahead s o`) with `rel_surface_gap s o`
      (the distance between the bodies) at most p.queue_standstill_gap.
    s5 (meets_duty): `.requiredBy .halt "s"` (the node's rule_set).
    s6 (meets_duty): a `human_direction` device of role police_officer, indication stop, governing a
      travel region s overlaps.
    s7 (meets_duty): for some travel region `c` and intersection `x`, s halted at the stopping place
      of its approach through c into x (`drv_position_halted_short_of_entrance_mark` with
      p.halt_speed_tolerance, p.stop_point_tolerance) and c governed by a stop sign or by a traffic
      signal showing circular_red, red_arrow (any direction), flashing_red or circular_yellow; or a
      railway signal or gate governing a travel region s overlaps with lights flashing or its gate
      lowering or down.
    The exceptions do not depend on the device, so "each prohibition is met where s does not show
    the prohibited conduct or one exception holds, and the duty is met where every one is met" is
    written as `(every prohibition's conduct absent) ∨ exception`, which is the same formula.
  No choice beyond the record was needed: no narrowing is declared.
-/

def atom (n : String) (args : List Arg) : Formula := .atom n args []
def v (x : String) : Arg := .var x

/-- s is at rest (drv.motion.at_rest). -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]
/-- s is standing (drv.motion.standing). -/
def standing : Formula := .derived "drv_motion_standing" [vS] [pHaltSpeedTolerance]
/-- s is parked: standing, or at rest throughout the last p.commercial_loading_dwell_time. -/
def parked : Formula :=
  .or standing (.holdsFor .time pCommercialLoadingDwellTime "s" atRest)

/-- Device `d` governs a travel region `r` that s's footprint overlaps. -/
def governsOccupied (d r : String) : Formula :=
  .existsRegion (.lit "travel_region") r
    (.and (atom "dev_governs" [v d, v r]) (atom "rel_occupies" [vS, v r]))

def code (d c : String) : Formula := atom "dev_regulatory_sign_code" [v d, .lit c]
def curbKind (z k : String) : Formula := atom "st_curb_zone_kind" [v z, .lit k]
def conditionsHold (d : String) : Formula := .derived "prim_conditions_hold" [v d, vS] []

/-- s9: a regulatory sign of a prohibiting code, its conditions holding, governs s's place. -/
def signApplies : Formula :=
  .existsDevice (.lit "regulatory_sign") "d"
    (.and (.or (code "d" "no_stopping") (.or (code "d" "no_standing") (code "d" "no_parking")))
      (.and (conditionsHold "d") (governsOccupied "d" "r")))

/-- s9: s overlaps a no_stopping or no_parking curb zone. -/
def curbApplies : Formula :=
  .existsRegion (.lit "curb_zone") "z"
    (.and (atom "rel_occupies" [vS, v "z"])
      (.or (curbKind "z" "no_stopping") (curbKind "z" "no_parking")))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"]

/-- Applicability: s9 (condition): (o) At any place where official traffic-control devices prohibit stopping, standing or parking. -/
def applicability : Formula :=
  .and (atom "ru_subject" [vS]) (.or signApplies curbApplies)

/-- s2 read respectively with each applying sign. -/
def signDuty : Formula :=
  .forallDevice (.lit "regulatory_sign") "d"
    (.implies (.and (conditionsHold "d") (governsOccupied "d" "r"))
      (.and (.implies (code "d" "no_stopping") (.not atRest))
        (.and (.implies (code "d" "no_standing") (.not standing))
          (.implies (code "d" "no_parking") (.not parked)))))

/-- s2 read respectively with each curb zone s overlaps. -/
def curbDuty : Formula :=
  .forallRegion (.lit "curb_zone") "z"
    (.implies (atom "rel_occupies" [vS, v "z"])
      (.and (.implies (curbKind "z" "no_stopping") (.not atRest))
        (.implies (curbKind "z" "no_parking") (.not parked))))

/-- s4: conflict with other traffic. -/
def conflict : Formula :=
  .existsUser "o"
    (.and (.not (.same (v "o") vS))
      (.and (atom "ru_aggregate" [v "o", .lit "DEF-NRS-484A-285::traffic"])
        (.or
          (.and (.derived "prim_closest_approach_within" [vS, v "o"] [pConflictHorizon])
            (.cmp (.quantity "prim_closest_approach_distance" [vS, v "o"] [pConflictHorizon])
              .lt pConflictClearance))
          (.and (.derived "drv_interaction_in_path_ahead" [vS, v "o"] [])
            (.cmp (.measure "rel_surface_gap" [vS, v "o"]) .le pQueueStandstillGap)))))

/-- s5: some rule of the library requires s to halt. -/
def law : Formula := .requiredBy .halt "s"

/-- s6: a police officer directs a stop on a travel region s overlaps. -/
def police : Formula :=
  .existsDevice (.lit "human_direction") "h"
    (.and (atom "dev_human_direction_role" [v "h", .lit "police_officer"])
      (.and (atom "dev_human_direction_indication" [v "h", .lit "stop"])
        (governsOccupied "h" "rh")))

def shows (g i : String) : Formula := atom "dev_traffic_signal_shows" [v g, .lit i]

/-- s7: a device directs s to halt. -/
def deviceHalt : Formula :=
  .or
    (.existsRegion (.lit "travel_region") "c"
      (.existsRegion (.lit "intersection") "x"
        (.and (.derived "drv_position_halted_short_of_entrance_mark" [vS, v "c", v "x"]
                [pHaltSpeedTolerance, pStopPointTolerance])
          (.or
            (.existsDevice (.lit "stop_sign") "g" (atom "dev_governs" [v "g", v "c"]))
            (.existsDevice (.lit "traffic_signal") "q"
              (.and (atom "dev_governs" [v "q", v "c"])
                (.or (shows "q" "circular_red")
                  (.or (shows "q" "red_arrow(left)")
                    (.or (shows "q" "red_arrow(right)")
                      (.or (shows "q" "red_arrow(straight)")
                        (.or (shows "q" "red_arrow(u_turn)")
                          (.or (shows "q" "flashing_red") (shows "q" "circular_yellow")))))))))))))
    (.existsDevice (.lit "railway_signal_or_gate") "k"
      (.and (governsOccupied "k" "rk")
        (.or (atom "dev_railway_signal_or_gate_lights" [v "k", .lit "flashing"])
          (.or (atom "dev_railway_signal_or_gate_gate" [v "k", .lit "lowering"])
            (atom "dev_railway_signal_or_gate_gate" [v "k", .lit "down"])))))

/-- Obligation: s2 (obligation): shall not stop, stand or park; s4 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; s5 (exception, meets_duty: beside the duty): or in compliance with law; s6 (exception, meets_duty: beside the duty): or the directions of a police officer; s7 (exception, meets_duty: beside the duty): or official traffic-control device -/
def obligation : Formula :=
  .or (.and signDuty curbDuty)
    (.or conflict (.or law (.or police deviceHalt)))

def rule : Rule :=
  { id := "NRS_484B_450_1o"
    laws := ["NRS-484B-450-1o"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_450_1o
