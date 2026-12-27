/-
  NRS_484B_513 — NRS-484B-513

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    c1 (subject): The operator of a bus or taxicab
    c2 (obligation): shall not stop, stand or park
    c3 (trigger): upon any highway
    c4 (trigger): in any business district
    c5 (exception): at any place other than a bus stop or taxicab stand, respectively,
    c6 (exception): except that this provision does not prohibit the driver of any such vehicle from temporarily stopping
    c7 (exception): in accordance with other stopping, standing or parking regulations at any place
    c8 (exception): for the purpose of and while engaged in the
    c9 (standard): expeditious
    c10 (exception): unloading or loading of passengers.

  How each span is written:
    c1  `clsS`: s is of the aggregate DEF-NRS-484A-030::bus or DEF-NRS-484A-270::taxicab
        (`ru_aggregate` with the aggregate id).
    c3  applicability: some region of kind highway that s's footprint overlaps (`rel_occupies`).
    c4  applicability: the declared assumption `asm.in_business_district`.
    c2  obligation, the duty: s is not at rest (`drv_motion_at_rest`, p.halt_speed_tolerance).
        The exceptions the defined word "stop" (DEF-NRS-484A-260) carries are disjuncts beside it
        (`stopDefExceptions`): a road user o ≠ s in s's path ahead (`drv_interaction_in_path_ahead`)
        with the surface gap at most p.queue_standstill_gap; a road user o ≠ s whose centre
        approaches s's within p.conflict_horizon (`prim_closest_approach_within`) to a closest
        centre distance below p.conflict_clearance (`prim_closest_approach_distance`); or a device
        governing a travel region s overlaps (`dev_governs`, `rel_occupies`): a police officer
        directing stop, a stop sign, a signal head showing circular_red, red_arrow (any direction)
        or flashing_red, a railway signal or gate with lights flashing or gate lowering or down.
    c5  meets_duty, beside the duty: s of the bus aggregate on a curb zone of kind bus_stop, or of
        the taxicab aggregate on a curb zone of kind taxicab_stand ("respectively").
    c6, c8, c9, c10  meets_duty, beside the duty (`loading`): a door of s open at some observation
        of the window of p.door_open_passenger_time behind (`onceWithin`, `sig_door_open`), and s
        not at rest at every observation of that window (`not (holdsFor … at_rest)`): the
        operationalization of "expeditious".
    c7  meets_duty, conjoined to the loading exception: `lawful (purpose standingOrParking) "s"`.

  No choice beyond the record's was made: no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_513

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- Quantifier variables. -/
def vO : Arg := .var "o"
def vR : Arg := .var "r"
def vD : Arg := .var "d"
def vZ : Arg := .var "z"
def vH : Arg := .var "h"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pDoorOpenPassengerTime : Term := .param "p.door_open_passenger_time"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"

def zeroMetres : Term := .lit Q.zero .metre

/-- s is of the bus aggregate (DEF-NRS-484A-030). -/
def isBus : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-030::bus"] []

/-- s is of the taxicab aggregate (DEF-NRS-484A-270). -/
def isTaxicab : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-270::taxicab"] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-030::bus, ru.aggregate=DEF-NRS-484A-270::taxicab -/
def clsS : Formula := .or isBus isTaxicab

/-- s at rest (drv.motion.at_rest). -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- Applicability: c3 (trigger): upon any highway; c4 (trigger): in any business district -/
def applicability : Formula :=
  .and (.existsRegion (.lit "highway") "h" (.atom "rel_occupies" [vS, vH] []))
       (.asm "asm.in_business_district")

/-- s's footprint overlaps a curb zone of kind `k`. -/
def onCurbZone (k : String) : Formula :=
  .existsRegion (.lit "curb_zone") "z"
    (.and (.atom "rel_occupies" [vS, vZ] []) (.atom "st_curb_zone_kind" [vZ, .lit k] []))

/-- c5: at a bus stop (a bus) or a taxicab stand (a taxicab), respectively. -/
def atOwnStop : Formula :=
  .or (.and isBus (onCurbZone "bus_stop"))
      (.and isTaxicab (onCurbZone "taxicab_stand"))

/-- Another road user o (not s) for which `φ` holds. -/
def otherUser (φ : Formula) : Formula :=
  .existsUser "o" (.and (.not (.same vO vS)) φ)

/-- "necessary to avoid conflict with other traffic": a road user in s's path ahead within the
    queue standstill gap. -/
def queueAhead : Formula :=
  otherUser (.and (.derived "drv_interaction_in_path_ahead" [vS, vO] [])
                  (.cmp (.measure "rel_surface_gap" [vS, vO]) .le pQueueStandstillGap))

/-- "necessary to avoid conflict with other traffic": a road user approaching s within the
    conflict horizon below the conflict clearance. -/
def conflictApproach : Formula :=
  otherUser (.and (.derived "prim_closest_approach_within" [vS, vO] [pConflictHorizon])
                  (.cmp (.quantity "prim_closest_approach_distance" [vS, vO] [pConflictHorizon])
                        .lt pConflictClearance))

/-- A device of kind `k` showing `φ` governs the travel region r. -/
def governing (k : String) (φ : Formula) : Formula :=
  .existsDevice (.lit k) "d" (.and (.atom "dev_governs" [vD, vR] []) φ)

/-- The red indications of a signal head that direct a halt. -/
def redShown : Formula :=
  .or (.atom "dev_traffic_signal_shows" [vD, .lit "circular_red"] [])
  (.or (.atom "dev_traffic_signal_shows" [vD, .lit "flashing_red"] [])
  (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(left)"] [])
  (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(right)"] [])
  (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(straight)"] [])
       (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(u_turn)"] [])))))

/-- "in compliance with the directions of a police officer or official traffic-control device":
    a directing device governing a travel region s overlaps. -/
def directedToStop : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (.atom "rel_occupies" [vS, vR] [])
      (.or (governing "human_direction"
              (.and (.atom "dev_human_direction_role" [vD, .lit "police_officer"] [])
                    (.atom "dev_human_direction_indication" [vD, .lit "stop"] [])))
      (.or (governing "stop_sign" (.atom "dev_stop_sign" [vD] []))
      (.or (governing "traffic_signal" redShown)
           (governing "railway_signal_or_gate"
              (.or (.atom "dev_railway_signal_or_gate_lights" [vD, .lit "flashing"] [])
              (.or (.atom "dev_railway_signal_or_gate_gate" [vD, .lit "lowering"] [])
                   (.atom "dev_railway_signal_or_gate_gate" [vD, .lit "down"] []))))))))

/-- c2: the exceptions the defined word "stop" (DEF-NRS-484A-260) carries. -/
def stopDefExceptions : Formula :=
  .or queueAhead (.or conflictApproach directedToStop)

/-- c6–c10 with c7: temporarily stopping for the expeditious loading or unloading of passengers,
    in accordance with the standing-or-parking rules. -/
def loading : Formula :=
  .and (.onceWithin .time pDoorOpenPassengerTime "s" (.atom "sig_door_open" [vS] []))
    (.and (.not (.holdsFor .time pDoorOpenPassengerTime "s" atRest))
          (.lawful (.purpose .standingOrParking) "s"))

/-- Obligation: c2 (obligation): shall not stop, stand or park; c5 (exception, meets_duty: beside the duty): at any place other than a bus stop or taxicab stand, respectively,; c6 (exception, meets_duty: beside the duty): except that this provision does not prohibit the driver of any such vehicle from temporarily stopping; c7 (exception, meets_duty: beside the duty): in accordance with other stopping, standing or parking regulations at any place; c8 (exception, meets_duty: beside the duty): for the purpose of and while engaged in the; c9 (standard): expeditious; c10 (exception, meets_duty: beside the duty): unloading or loading of passengers. -/
def obligation : Formula :=
  .or (.not atRest)
    (.or atOwnStop
      (.or stopDefExceptions loading))

def rule : Rule :=
  { id := "NRS_484B_513"
    laws := ["NRS-484B-513"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := ["asm.in_business_district"]
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "expeditious"
          concepts := ["drv.motion.at_rest", "kin.time", "sig.door_open"]
          params := ["p.door_open_passenger_time"]
          convention := "passenger boarding and alighting time with belongings: a halt with a door open counts as expeditious loading or unloading of passengers until s has been at rest throughout a window of length p.door_open_passenger_time"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_513
