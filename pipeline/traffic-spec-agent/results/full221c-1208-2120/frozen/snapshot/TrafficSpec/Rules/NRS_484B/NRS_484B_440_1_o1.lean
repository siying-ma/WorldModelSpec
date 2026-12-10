/-
  NRS_484B_440_1_o1 — NRS-484B-440-1, NRS-484B-440-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (condition): 1. Upon any highway
    s2 (condition): outside of a business or residence district
    s3 (subject): no person
    s4 (obligation): shall stop, park or leave standing
    s5 (subject): any vehicle
    s6 (condition): whether attended or unattended
    s7 (condition): upon the paved or main-traveled part of the highway
    s8 (standard): when it is practicable to stop, park or so leave such vehicle off such part of the highway
    s9 (boilerplate): but in every event
    s10 (sibling): an unobstructed width of the highway opposite a standing vehicle shall be left
    s11 (sibling): for the free passage of other vehicles
    s12 (sibling): and a clear view of such stopped vehicles shall be available from a distance of 200 feet in each direction upon such highway
    s13 (exception): 2. This section shall not apply to the driver of any vehicle which is disabled
    s14 (exception): while on the paved or main-traveled portion of a highway
    s15 (exception): in such manner and to such extent that it is impossible to avoid stopping
    s16 (standard): and temporarily leaving such disabled vehicle in such position

  Elements (span → atoms, derived):
    s1: atoms ['rel.occupies', 'st.highway'], derived []
    s3: atoms ['ru.subject'], derived []
    s4: atoms ['drv.motion.at_rest', 'drv.motion.standing', 'prim.closest_approach_within', 'prim.closest_approach_distance', 'drv.interaction.in_path_ahead', 'rel.surface_gap', 'dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region', 'dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate', 'st.intersection'], derived ['drv.motion.at_rest', 'drv.motion.standing', 'drv.interaction.in_path_ahead', 'drv.position.halted_short_of_entrance_mark']
    s5: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s7: atoms ['rel.occupies', 'st.roadway', 'st.on_way'], derived []
    s13: atoms ['ru.disabled', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s14: atoms ['rel.occupies', 'st.roadway', 'st.highway', 'st.on_way'], derived []
    s15: atoms ['ru.disabled'], derived []

  How each span is written:
    s5 / s13 (any vehicle): the binder class, ru_aggregate s "DEF-NRS-484A-320::vehicle".
    s3 (no person): ru_subject s in the applicability; the person is read through the vehicle.
    s2: the assumption asm.in_business_or_residence_district, negated in the applicability.
    s1, s7: some highway h that s's footprint overlaps, and a roadway r lying on h (st_on_way r h)
      that s's footprint overlaps.
    s8 (operationalization): inside the same h, some shoulder sh lying on h whose ground distance
      from s's body (st_region_geometry_distance) is at most p.offroad_refuge_reach.
    s13–s16 (lifts_duty, negated in the applicability): s recorded disabled (ru_disabled), its
      footprint on a roadway lying on a highway, and not at rest (drv.motion.at_rest) at every
      observation of the window p.disabled_vehicle_removal_time behind (holdsFor, time).
    s4 (obligation): s is not halted (at rest, or standing for "park"/"leave standing"), or the halt
      is one the stop definition excepts: (a) another road user t (not s) in s's path ahead with
      surface gap ≤ p.queue_standstill_gap, or approaching s within p.conflict_horizon to a closest
      centre distance < p.conflict_clearance; (b) a police officer's stop direction governing a
      travel region s overlaps; (c) s halted at the stopping place of an approach carrier c into an
      intersection x (drv.position.halted_short_of_entrance_mark) with c governed by a stop sign or
      by a signal head showing circular_red, flashing_red or a red arrow of any direction, or a
      railway signal/gate with lights flashing or gate lowering/down governing a travel region s
      overlaps.
    No choice beyond the record: the record's "red_arrow" is written for every arrow direction.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_440_1_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pDisabledVehicleRemovalTime : Term := .param "p.disabled_vehicle_removal_time"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pOffroadRefugeReach : Term := .param "p.offroad_refuge_reach"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

def v (name : String) : Arg := .var name

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle (s5; s13's "any vehicle"). -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- drv.motion.at_rest of `s`, the tolerance the speed resolution. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- s1, s7, s8: a highway h that s's footprint overlaps; a roadway r lying on h that s's footprint
    overlaps; a shoulder of h within p.offroad_refuge_reach of s's body. -/
def onRoadwayWithRefuge : Formula :=
  .existsRegion (.lit "highway") "h"
    (.and (.atom "rel_occupies" [vS, v "h"] [])
      (.and
        (.existsRegion (.lit "roadway") "r"
          (.and (.atom "rel_occupies" [vS, v "r"] []) (.atom "st_on_way" [v "r", v "h"] [])))
        (.existsRegion (.lit "shoulder") "sh"
          (.and (.atom "st_on_way" [v "sh", v "h"] [])
            (.cmp (.measure "st_region_geometry_distance" [vS, v "sh"]) .le pOffroadRefugeReach)))))

/-- s14: s's footprint overlaps a roadway lying on a highway. -/
def onRoadwayOfHighway : Formula :=
  .existsRegion (.lit "highway") "h2"
    (.existsRegion (.lit "roadway") "r2"
      (.and (.atom "rel_occupies" [vS, v "r2"] []) (.atom "st_on_way" [v "r2", v "h2"] [])))

/-- s13–s16: s recorded disabled, on a roadway of a highway, and left there temporarily: not at rest
    at every observation of the window p.disabled_vehicle_removal_time behind. -/
def disabledException : Formula :=
  .and (.atom "ru_disabled" [vS] [])
    (.and onRoadwayOfHighway
      (.not (.holdsFor .time pDisabledVehicleRemovalTime "s" atRest)))

/-- Applicability: s3 (ru.subject); s2 (the assumption declared false); s1, s7, s8; s13–s16 negated. -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.and (.not (.asm "asm.in_business_or_residence_district"))
      (.and onRoadwayWithRefuge (.not disabledException)))

/-- s4: the halt — at rest (stop) or standing (park, leave standing). -/
def halted : Formula :=
  .or atRest (.derived "drv_motion_standing" [vS] [pHaltSpeedTolerance])

/-- Stop-definition exception (a): another road user t in s's path ahead within the standstill gap,
    or approaching s within the horizon to a closest centre distance below the clearance. -/
def heldByTraffic : Formula :=
  .existsUser "t"
    (.and (.not (.same (v "t") vS))
      (.or
        (.and (.derived "drv_interaction_in_path_ahead" [vS, v "t"] [])
          (.cmp (.measure "rel_surface_gap" [vS, v "t"]) .le pQueueStandstillGap))
        (.and (.derived "prim_closest_approach_within" [vS, v "t"] [pConflictHorizon])
          (.cmp (.quantity "prim_closest_approach_distance" [vS, v "t"] [pConflictHorizon]) .lt pConflictClearance))))

/-- Stop-definition exception (b): a police officer's stop direction governs a travel region s overlaps. -/
def officerDirected : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [v "d", .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [v "d", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "g"
          (.and (.atom "dev_governs" [v "d", v "g"] []) (.atom "rel_occupies" [vS, v "g"] [])))))

/-- A signal head displaying circular_red, red_arrow (any direction) or flashing_red. -/
def showsRed (d : Arg) : Formula :=
  let shows := fun (i : String) => Formula.atom "dev_traffic_signal_shows" [d, .lit i] []
  .or (shows "circular_red")
    (.or (shows "flashing_red")
      (.or (shows "red_arrow(left)")
        (.or (shows "red_arrow(right)")
          (.or (shows "red_arrow(straight)") (shows "red_arrow(u_turn)")))))

/-- Stop-definition exception (c), devices at an intersection: s halted at the stopping place of an
    approach carrier c into an intersection x, c governed by a stop sign or by a red signal head. -/
def haltedForDevice : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.existsRegion (.lit "intersection") "x"
      (.and (.derived "drv_position_halted_short_of_entrance_mark" [vS, v "c", v "x"]
              [pHaltSpeedTolerance, pStopPointTolerance])
        (.or
          (.existsDevice (.lit "stop_sign") "d1" (.atom "dev_governs" [v "d1", v "c"] []))
          (.existsDevice (.lit "traffic_signal") "d2"
            (.and (.atom "dev_governs" [v "d2", v "c"] []) (showsRed (v "d2")))))))

/-- Stop-definition exception (c), railway: a railway signal or gate with lights flashing or gate
    lowering or down governs a travel region s overlaps. -/
def railwayHeld : Formula :=
  .existsDevice (.lit "railway_signal_or_gate") "d3"
    (.and
      (.or (.atom "dev_railway_signal_or_gate_lights" [v "d3", .lit "flashing"] [])
        (.or (.atom "dev_railway_signal_or_gate_gate" [v "d3", .lit "lowering"] [])
          (.atom "dev_railway_signal_or_gate_gate" [v "d3", .lit "down"] [])))
      (.existsRegion (.lit "travel_region") "g3"
        (.and (.atom "dev_governs" [v "d3", v "g3"] []) (.atom "rel_occupies" [vS, v "g3"] []))))

/-- Obligation: s4 — s is not halted, or its halt is one the stop definition excepts. -/
def obligation : Formula :=
  .or (.not halted)
    (.or heldByTraffic
      (.or officerDirected
        (.or haltedForDevice railwayHeld)))

def rule : Rule :=
  { id := "NRS_484B_440_1_o1"
    laws := ["NRS-484B-440-1", "NRS-484B-440-2"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := ["asm.in_business_or_residence_district"]
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "practicable to stop, park or so leave such vehicle off such part of the highway"
          concepts := ["st.on_way", "st.region_geometry", "st.shoulder"]
          params := ["p.offroad_refuge_reach"]
          convention := "geometric design: stopping off the roadway is practicable where a shoulder (st.shoulder) lying on the same highway h (st.on_way) lies within ground distance p.offroad_refuge_reach of s's body (st.region_geometry), about one lane width, the lateral move a driver makes to leave the traveled way."
          surrogate := false }
      , { standard := "temporarily leaving such disabled vehicle in such position"
          concepts := ["drv.motion.at_rest"]
          params := ["p.disabled_vehicle_removal_time", "p.halt_speed_tolerance"]
          convention := "incident clearance time: leaving the disabled vehicle is temporary unless s has been at rest (drv.motion.at_rest) at every observation of the window of length p.disabled_vehicle_removal_time behind the observation."
          surrogate := false } ]
    residues := ["'whether attended or unattended' adds no restriction: the duty is the same whether or not anyone is in or with the vehicle."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_440_1_o1
