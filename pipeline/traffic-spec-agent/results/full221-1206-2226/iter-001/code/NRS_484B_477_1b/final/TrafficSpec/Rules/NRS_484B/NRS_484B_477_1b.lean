/-
  NRS_484B_477_1b — NRS-484B-477-1b

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    t1 (exception): 1. Unless otherwise provided by ordinance of the local authority having jurisdiction
    t2 (subject): a person
    t3 (obligation): shall not: (b) Stop, stand or park
    t4 (subject): a vehicle
    t5 (condition): in any other
    t6 (condition): alley
    t7 (condition): in such a manner, or under such conditions as to leave available less than 10 feet of the width of the alley
    t8 (condition): for the free movement of vehicular traffic

  Elements (span → atoms, derived):
    t2: atoms ['ru.subject'], derived []
    t3: atoms ['rel.surface_gap', 'prim.closest_approach_within', 'prim.closest_approach_distance', 'dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region', 'dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate', 'st.intersection'], derived ['drv.motion.at_rest', 'drv.interaction.in_path_ahead', 'drv.position.halted_short_of_entrance_mark']
    t4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    t6: atoms ['rel.occupies', 'st.alley'], derived []
    t7: atoms ['st.road_edge', 'st.region_geometry', 'prim.region_lateral_offset', 'rel.surface_gap', 'rel.longitudinal_overlap', 'rel.bearing'], derived []
    t8: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic'], derived ['drv.motion.at_rest']

  Literals the text states (each written through its Units constructor):
    t7: 10 ft — 10 feet

  How each span is written:
    t1 (lifts_duty): `asm.local_ordinance_on_alley_halting` negated in the applicability.
    t5: `asm.in_business_district` negated in the applicability (an 'other' alley).
    t2/t4: s is the judged road user, of the aggregate DEF-NRS-484A-320::vehicle (its class).
    t6: some region of kind alley that s's footprint overlaps (rel.occupies).
    t7/t8: the width left available is the larger side's room; it is below 10 ft exactly where each
      side's room is below 10 ft, and a side's room is below 10 ft exactly where some bound on that
      side is: a road edge on the side (sign of prim.region_lateral_offset) at a ground distance
      (st.region_geometry) below 10 ft, or a member of traffic other than s, at rest, abreast of s
      (rel.longitudinal_overlap above zero), on that side (rel.bearing), with a lateral surface gap
      below 10 ft. A side with no such bound is not below 10 ft.
    t3: s not at rest (drv.motion.at_rest), or one excepted halt: a road user in s's path ahead
      with the gap between the bodies at most p.queue_standstill_gap, or one approaching within
      p.conflict_horizon below p.conflict_clearance; a police officer directing stop governing a
      travel region s occupies; s halted at the stopping place of its approach c into an
      intersection x with c governed by a stop sign or a signal showing a red indication; or a
      railway signal or gate active (lights flashing, or gate lowering, down or raising) governing
      a travel region s occupies.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_477_1b

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- t7: the literal width, 10 feet. -/
def tenFeet : Term := .lit (Units.feet 10) .metre

/-- drv.motion.at_rest of a road user. -/
def atRest (x : Arg) : Formula := .derived "drv_motion_at_rest" [x] [pHaltSpeedTolerance]

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- t6: s's footprint overlaps an alley. -/
def inAlley : Formula :=
  .existsRegion (.lit "alley") "a" (.atom "rel_occupies" [vS, .var "a"] [])

/-- t7: a road edge on the given side of s (sign of the lateral offset, left positive) lies at a
    ground distance below 10 feet from s's body. -/
def edgeNarrows (left : Bool) (e : String) : Formula :=
  .existsRegion (.lit "road_edge") e
    (.and (.cmp (.quantity "prim_region_lateral_offset" [vS, .var e] []) (if left then .gt else .lt) zeroMetres)
          (.cmp (.measure "st_region_geometry_distance" [vS, .var e]) .lt tenFeet))

/-- t7/t8: a member of traffic other than s, at rest, abreast of s on the given side, with a
    lateral gap between the bodies below 10 feet. -/
def memberNarrows (left : Bool) (o : String) : Formula :=
  .existsUser o
    (.and (.not (.same (.var o) vS))
      (.and (.atom "ru_aggregate" [.var o, .lit "DEF-NRS-484A-285::traffic"] [])
        (.and (atRest (.var o))
          (.and (.cmp (.measure "rel_longitudinal_overlap" [vS, .var o]) .gt zeroMetres)
            (.and (.atom "rel_bearing" [vS, .var o, .lit (if left then "left" else "right")] [])
                  (.cmp (.measure "rel_surface_gap" [vS, .var o, .lit "lateral"]) .lt tenFeet))))))

/-- t7: the room on a side is below 10 feet. -/
def sideNarrow (left : Bool) : Formula :=
  if left then .or (edgeNarrows true "eL") (memberNarrows true "oL")
  else .or (edgeNarrows false "eR") (memberNarrows false "oR")

/-- t7: the width left available (the larger side's room) is below 10 feet. -/
def widthBelow : Formula := .and (sideNarrow true) (sideNarrow false)

/-- Applicability: t1 (exception, lifts_duty: negated): 1. Unless otherwise provided by ordinance of the local authority having jurisdiction; t5 (condition): in any other; t6 (condition): alley; t7 (condition): in such a manner, or under such conditions as to leave available less than 10 feet of the width of the alley; t8 (condition): for the free movement of vehicular traffic -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
  (.and (.not (.asm "asm.local_ordinance_on_alley_halting"))
    (.and (.not (.asm "asm.in_business_district"))
      (.and inAlley widthBelow)))

/-- t3, exception (a), queue: a road user in s's path ahead, the gap between the bodies at most
    p.queue_standstill_gap. -/
def heldInQueue : Formula :=
  .existsUser "q"
    (.and (.not (.same (.var "q") vS))
      (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "q"] [])
            (.cmp (.measure "rel_surface_gap" [vS, .var "q"]) .le pQueueStandstillGap)))

/-- t3, exception (a), conflict: a road user approaching s within p.conflict_horizon to a
    closest-approach centre distance below p.conflict_clearance. -/
def avoidsConflict : Formula :=
  .existsUser "k"
    (.and (.not (.same (.var "k") vS))
      (.and (.derived "prim_closest_approach_within" [vS, .var "k"] [pConflictHorizon])
            (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "k"] [pConflictHorizon]) .lt pConflictClearance)))

/-- t3, exception (b): a police officer directing stop governs a travel region s occupies. -/
def officerStop : Formula :=
  .existsDevice (.lit "human_direction") "h"
    (.and (.atom "dev_human_direction_role" [.var "h", .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [.var "h", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "rh"
          (.and (.atom "dev_governs" [.var "h", .var "rh"] [])
                (.atom "rel_occupies" [vS, .var "rh"] [])))))

/-- A traffic signal showing a red indication. -/
def showsRed (d : Arg) : Formula :=
  let sh (i : String) : Formula := .atom "dev_traffic_signal_shows" [d, .lit i] []
  .or (sh "circular_red")
    (.or (sh "flashing_red")
      (.or (sh "red_arrow(left)")
        (.or (sh "red_arrow(right)")
          (.or (sh "red_arrow(straight)") (sh "red_arrow(u_turn)")))))

/-- t3, exception (c), sign or signal: s at rest at the stopping place of its approach c into an
    intersection x, c governed by a stop sign or a signal showing red. -/
def deviceHalt : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.existsRegion (.lit "travel_region") "c"
      (.and (.derived "drv_position_halted_short_of_entrance_mark" [vS, .var "c", .var "x"]
               [pHaltSpeedTolerance, pStopPointTolerance])
        (.or (.existsDevice (.lit "stop_sign") "ss" (.atom "dev_governs" [.var "ss", .var "c"] []))
             (.existsDevice (.lit "traffic_signal") "ts"
               (.and (.atom "dev_governs" [.var "ts", .var "c"] []) (showsRed (.var "ts")))))))

/-- t3, exception (c), level crossing: an active railway signal or gate governs a travel region
    s occupies. -/
def railwayHalt : Formula :=
  .existsDevice (.lit "railway_signal_or_gate") "g"
    (.and
      (.or (.atom "dev_railway_signal_or_gate_lights" [.var "g", .lit "flashing"] [])
        (.or (.atom "dev_railway_signal_or_gate_gate" [.var "g", .lit "lowering"] [])
          (.or (.atom "dev_railway_signal_or_gate_gate" [.var "g", .lit "down"] [])
               (.atom "dev_railway_signal_or_gate_gate" [.var "g", .lit "raising"] []))))
      (.existsRegion (.lit "travel_region") "rg"
        (.and (.atom "dev_governs" [.var "g", .var "rg"] [])
              (.atom "rel_occupies" [vS, .var "rg"] []))))

/-- Obligation: t3 (obligation): shall not: (b) Stop, stand or park -/
def obligation : Formula :=
  .or (.not (atRest vS))
    (.or heldInQueue
      (.or avoidsConflict
        (.or officerStop
          (.or deviceHalt railwayHalt))))

def rule : Rule :=
  { id := "NRS_484B_477_1b"
    laws := ["NRS-484B-477-1b"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := ["asm.local_ordinance_on_alley_halting", "asm.in_business_district"]
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_477_1b
