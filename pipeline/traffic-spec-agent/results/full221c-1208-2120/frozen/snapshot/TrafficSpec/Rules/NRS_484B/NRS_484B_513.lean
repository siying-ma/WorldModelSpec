/-
  NRS_484B_513 — NRS-484B-513

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    u1 (subject): The operator of a bus or taxicab
    u2 (obligation): shall not stop, stand or park
    u3 (condition): upon any highway
    u4 (condition): in any business district
    u5 (exception): at any place other than a bus stop or taxicab stand, respectively
    u6 (exception): except that this provision does not prohibit the driver of any such vehicle
    u7 (boilerplate): from
    u8 (standard): temporarily
    u9 (exception): stopping
    u10 (exception): in accordance with other stopping, standing or parking regulations
    u11 (exception): at any place
    u12 (exception): for the purpose of and while engaged in the
    u13 (standard): expeditious
    u14 (exception): unloading or loading of passengers

  Elements (span → atoms, derived):
    u1: atoms ['ru.aggregate=DEF-NRS-484A-030::bus', 'ru.aggregate=DEF-NRS-484A-270::taxicab'], derived []
    u2: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'rel.surface_gap', 'prim.closest_approach_within', 'prim.closest_approach_distance', 'dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region', 'st.intersection', 'dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate'], derived ['drv.motion.at_rest', 'drv.interaction.in_path_ahead', 'drv.position.halted_short_of_entrance_mark']
    u3: atoms ['rel.occupies', 'st.highway'], derived []
    u5: atoms ['rel.occupies', 'st.curb_zone', 'ru.aggregate=DEF-NRS-484A-030::bus', 'ru.aggregate=DEF-NRS-484A-270::taxicab'], derived []
    u6: atoms ['ru.aggregate=DEF-NRS-484A-030::bus', 'ru.aggregate=DEF-NRS-484A-270::taxicab'], derived []
    u9: atoms [], derived ['drv.motion.at_rest']
    u12: atoms ['sig.door_open'], derived []
    u14: atoms ['sig.door_open'], derived []

  How each is written:
    u1/u6: class of s = ru_aggregate bus ∨ ru_aggregate taxicab.
    u3: some highway region s occupies (existsRegion highway, rel_occupies).
    u4: asm.in_business_district.
    u5 (lifts_duty, negated in the applicability): no curb zone s occupies that is a bus_stop
      while s is a bus, or a taxicab_stand while s is a taxicab ("respectively").
    u2: violated where s is at rest (drv.motion.at_rest) and neither the exception of 'stop' nor
      the passenger exception holds. Exception of 'stop': (a) some other road user u of
      DEF-NRS-484A-285::traffic in s's path ahead with surface gap ≤ p.queue_standstill_gap, or
      approaching within p.conflict_horizon to a closest-approach centre distance <
      p.conflict_clearance; (b) a police officer's stop direction governing a travel region s
      occupies; s halted short of the entrance mark of an approach carrier c into an intersection
      x where a stop sign or a red / red-arrow (any direction) / flashing-red signal governs c; a
      railway signal or gate governing a travel region s occupies with lights flashing or the
      gate lowering or down.
    u6/u9/u12/u14 with u8/u13 and u10 (meets_duty, beside the duty): s at rest, a door of s open,
      sinceRise(at rest) ≤ p.passenger_loading_stop_time, sinceRise(door open) ≤
      p.door_open_passenger_time, and lawful (purpose standing_or_parking) for s.
    u11: residue (the node's).
    Case expeditious_passenger_stop (permits, on u9): shown = s at rest; when = the passenger
      situation without its `lawful` limb, since Rule.check forbids a case reading a rule-set
      operator (recorded as a doubt in node_report.json).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_513

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pDoorOpenPassengerTime : Term := .param "p.door_open_passenger_time"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPassengerLoadingStopTime : Term := .param "p.passenger_loading_stop_time"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

def aggBus : String := "DEF-NRS-484A-030::bus"
def aggTaxicab : String := "DEF-NRS-484A-270::taxicab"
def aggTraffic : String := "DEF-NRS-484A-285::traffic"

def isBus : Formula := .atom "ru_aggregate" [vS, .lit aggBus] []
def isTaxicab : Formula := .atom "ru_aggregate" [vS, .lit aggTaxicab] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-030::bus, ru.aggregate=DEF-NRS-484A-270::taxicab -/
def clsS : Formula := .or isBus isTaxicab

/-- u3: s's footprint overlaps a highway. -/
def onHighway : Formula :=
  .existsRegion (.lit "highway") "h" (.atom "rel_occupies" [vS, .var "h"] [])

/-- u5: s is a bus on a bus stop, or a taxicab on a taxicab stand. -/
def atOwnStop : Formula :=
  .existsRegion (.lit "curb_zone") "z"
    (.and (.atom "rel_occupies" [vS, .var "z"] [])
      (.or (.and isBus (.atom "st_curb_zone_kind" [.var "z", .lit "bus_stop"] []))
           (.and isTaxicab (.atom "st_curb_zone_kind" [.var "z", .lit "taxicab_stand"] []))))

/-- Applicability: u3 (condition): upon any highway; u4 (condition): in any business district; u5 (exception, lifts_duty: negated): at any place other than a bus stop or taxicab stand, respectively -/
def applicability : Formula :=
  .and onHighway (.and (.asm "asm.in_business_district") (.not atOwnStop))

/-- s at rest. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- A door of s open. -/
def doorOpen : Formula := .atom "sig_door_open" [vS] []

/-- Exception of 'stop' (a): conflict with other traffic. -/
def conflictWithTraffic : Formula :=
  .existsUser "u"
    (.and (.not (.same (.var "u") vS))
      (.and (.atom "ru_aggregate" [.var "u", .lit aggTraffic] [])
        (.or
          (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "u"] [])
                (.cmp (.measure "rel_surface_gap" [vS, .var "u"]) .le pQueueStandstillGap))
          (.and (.derived "prim_closest_approach_within" [vS, .var "u"] [pConflictHorizon])
                (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "u"] [pConflictHorizon])
                  .lt pConflictClearance)))))

/-- A travel region s's footprint overlaps that device `d` governs. -/
def governsOccupied (d : String) : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (.atom "rel_occupies" [vS, .var "r"] []) (.atom "dev_governs" [.var d, .var "r"] []))

/-- Exception of 'stop' (b): a police officer's stop direction. -/
def officerStop : Formula :=
  .existsDevice (.lit "human_direction") "dh"
    (.and (.and (.atom "dev_human_direction_role" [.var "dh", .lit "police_officer"] [])
                (.atom "dev_human_direction_indication" [.var "dh", .lit "stop"] []))
          (governsOccupied "dh"))

/-- A red indication of a signal head: circular red, a red arrow of any direction, flashing red. -/
def showsRed (d : String) : Formula :=
  let sh := fun (k : String) => Formula.atom "dev_traffic_signal_shows" [.var d, .lit k] []
  .or (sh "circular_red")
    (.or (sh "red_arrow(left)")
      (.or (sh "red_arrow(right)")
        (.or (sh "red_arrow(straight)")
          (.or (sh "red_arrow(u_turn)") (sh "flashing_red")))))

/-- Exception of 'stop' (b): halted at the stopping place of an approach governed by a stop sign
    or a red signal. -/
def haltedForDevice : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.existsRegion (.lit "travel_region") "c"
      (.and (.derived "drv_position_halted_short_of_entrance_mark" [vS, .var "c", .var "x"]
               [pHaltSpeedTolerance, pStopPointTolerance])
        (.or (.existsDevice (.lit "stop_sign") "ds" (.atom "dev_governs" [.var "ds", .var "c"] []))
             (.existsDevice (.lit "traffic_signal") "dt"
               (.and (.atom "dev_governs" [.var "dt", .var "c"] []) (showsRed "dt"))))))

/-- Exception of 'stop' (b): a railway signal or gate showing a stop. -/
def railwayStop : Formula :=
  .existsDevice (.lit "railway_signal_or_gate") "dr"
    (.and (governsOccupied "dr")
      (.or (.atom "dev_railway_signal_or_gate_lights" [.var "dr", .lit "flashing"] [])
        (.or (.atom "dev_railway_signal_or_gate_gate" [.var "dr", .lit "lowering"] [])
             (.atom "dev_railway_signal_or_gate_gate" [.var "dr", .lit "down"] []))))

def stopException : Formula :=
  .or conflictWithTraffic (.or officerStop (.or haltedForDevice railwayStop))

/-- u8 temporarily: the time since s came to rest is at most p.passenger_loading_stop_time. -/
def temporarily : Formula := .cmp (.sinceRise atRest) .le pPassengerLoadingStopTime

/-- u13 expeditious: the time since a door of s opened is at most p.door_open_passenger_time. -/
def expeditious : Formula := .cmp (.sinceRise doorOpen) .le pDoorOpenPassengerTime

/-- The passenger situation, without the `lawful` limb (a case may not read it). -/
def passengerStop : Formula := .and atRest (.and doorOpen (.and temporarily expeditious))

/-- u6/u9/u10/u12/u14: the passenger exception. -/
def passengerException : Formula :=
  .and passengerStop (.lawful (.purpose .standingOrParking) "s")

/-- Obligation: u2 (obligation): shall not stop, stand or park; u6 (exception, meets_duty: beside the duty): except that this provision does not prohibit the driver of any such vehicle; u8 (standard): temporarily; u9 (exception, meets_duty: beside the duty): stopping; u10 (exception, meets_duty: beside the duty): in accordance with other stopping, standing or parking regulations; u11 (exception, meets_duty: beside the duty): at any place; u12 (exception, meets_duty: beside the duty): for the purpose of and while engaged in the; u13 (standard): expeditious; u14 (exception, meets_duty: beside the duty): unloading or loading of passengers -/
def obligation : Formula :=
  .or (.not atRest) (.or stopException passengerException)

def rule : Rule :=
  { id := "NRS_484B_513"
    laws := ["NRS-484B-513"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases :=
      [ { name := "expeditious_passenger_stop"
          kind := .permits
          shown := atRest
          when := passengerStop } ]
    assumptions := ["asm.in_business_district"]
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "temporarily"
          concepts := ["drv.motion.at_rest", "kin.time"]
          params := ["p.passenger_loading_stop_time"]
          convention := "the halt is temporary while the time since s last came to rest (Term.sinceRise of drv.motion.at_rest, on kin.time) is at most p.passenger_loading_stop_time, the longest curbside halt for loading or unloading a few passengers"
          surrogate := false }
      , { standard := "expeditious"
          concepts := ["kin.time", "sig.door_open"]
          params := ["p.door_open_passenger_time"]
          convention := "the loading or unloading is expeditious while the time since a door of s last opened (Term.sinceRise of sig.door_open, on kin.time) is at most p.door_open_passenger_time, the time a passenger needs to board or alight with belongings"
          surrogate := false } ]
    residues := ["'at any place' places no restriction on where the temporary stop may be made: the duty and the exception are the same wherever s halts."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_513
