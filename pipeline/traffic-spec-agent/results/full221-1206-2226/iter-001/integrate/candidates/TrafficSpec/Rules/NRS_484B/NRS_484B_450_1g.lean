/-
  NRS_484B_450_1g — NRS-484B-450-1g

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
    p1 (condition): (g) Within 30 feet upon the approach to
    p2 (condition): any official traffic-control signal
    p3 (condition): located at the side of a highway;

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms [], derived ['drv.motion.at_rest', 'drv.motion.standing']
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['rel.surface_gap', 'prim.closest_approach_within', 'prim.closest_approach_distance', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived ['drv.interaction.in_path_ahead']
    s6: atoms ['dev.governs', 'dev.human_direction', 'rel.occupies', 'st.travel_region'], derived []
    s7: atoms ['dev.governs', 'dev.railway_signal_or_gate', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.intersection', 'st.travel_region'], derived ['drv.position.halted_short_of_entrance_mark']
    p1: atoms ['dev.governs', 'dev.position', 'kin.position', 'kin.extent', 'st.lane_direction', 'rel.occupies', 'st.travel_region', 'st.lane_enters', 'st.intersection'], derived []
    p2: atoms ['dev.traffic_signal'], derived []
    p3: atoms ['dev.traffic_signal'], derived []

  Literals the text states (each written through its Units constructor):
    p1: 30 ft — 30 feet

  How each span is written:
    s1, s3 (class of s): ru_subject of s and ru_aggregate of s with DEF-NRS-484A-320::vehicle.
    p2, p3: some device of kind traffic_signal h whose mounting is roadside (any indication).
    p1: some travel region c that s occupies, h governing c, or h governing an intersection x that
      c enters; the component `a` of (dev_position h − kin_position s) along st_lane_direction c
      (read normalised by Core) is positive, and a − length/2 ≤ 30 ft, written without a
      divisor as 2a − length ≤ 30 ft + 30 ft (kin_extent "length" is the full length): the
      same comparison.
    s2: not drv_motion_at_rest s and not drv_motion_standing s, with p.halt_speed_tolerance.
    s4: some road user t of DEF-NRS-484A-285::traffic, not s, with drv_interaction_in_path_ahead s t
      and rel_surface_gap s t ≤ p.queue_standstill_gap; or prim_closest_approach_within s t over
      p.conflict_horizon with prim_closest_approach_distance < p.conflict_clearance.
    s5: requiredBy halt s.
    s6: some human_direction d, role police_officer, indication stop, governing a travel region s
      occupies.
    s7: drv_position_halted_short_of_entrance_mark s c x (c a travel region, x an intersection)
      while a stop sign, or a traffic signal showing circular_red, red_arrow(any dir) or
      flashing_red, governs c; or a railway signal or gate with lights flashing or gate lowering
      or down governing a travel region s occupies.
    The four exceptions are meets_duty: joined by `or` beside the duty in the obligation.
  No choice beyond the record was made; no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_450_1g

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- The literal of span p1: 30 feet. -/
def thirtyFeet : Term := .lit (Units.feet 30) .metre

def vH : Arg := .var "h"
def vC : Arg := .var "c"
def vX : Arg := .var "x"
def vT : Arg := .var "t"
def vD : Arg := .var "d"
def vR : Arg := .var "r"

def occupies (x r : Arg) : Formula := .atom "rel_occupies" [x, r] []
def governs (d r : Arg) : Formula := .atom "dev_governs" [d, r] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_subject" [vS] [])
       (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- The component, along c's designated direction, of the vector from s's reference point to h. -/
def alongC : Term :=
  .add
    (.mul (.sub (.measure "dev_position" [vH, .lit "x"]) (.measure "kin_position" [vS, .lit "x"]))
          (.measure "st_lane_direction" [vC, .lit "x"]))
    (.mul (.sub (.measure "dev_position" [vH, .lit "y"]) (.measure "kin_position" [vS, .lit "y"]))
          (.measure "st_lane_direction" [vC, .lit "y"]))

/-- Span p1: the head ahead of s along c, s's front within 30 feet of it
    (a − length/2 ≤ 30 ft, written 2a − length ≤ 2 · 30 ft). -/
def withinApproach : Formula :=
  .and (.cmp alongC .gt zeroMetres)
       (.cmp (.sub (.add alongC alongC) (.measure "kin_extent" [vS, .lit "length"]))
             .le (.add thirtyFeet thirtyFeet))

/-- Applicability: p1 (condition): (g) Within 30 feet upon the approach to; p2 (condition): any official traffic-control signal; p3 (condition): located at the side of a highway; -/
def applicability : Formula :=
  .existsDevice (.lit "traffic_signal") "h"
    (.and (.atom "dev_traffic_signal_mounting" [vH, .lit "roadside"] [])
      (.existsRegion (.lit "travel_region") "c"
        (.and (occupies vS vC)
          (.and
            (.or (governs vH vC)
                 (.existsRegion (.lit "intersection") "x"
                    (.and (governs vH vX) (.atom "st_lane_enters" [vC, vX] []))))
            withinApproach))))

/-- s2: s neither at rest nor standing. -/
def duty : Formula :=
  .and (.not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]))
       (.not (.derived "drv_motion_standing" [vS] [pHaltSpeedTolerance]))

/-- s4: to avoid conflict with other traffic. -/
def excConflict : Formula :=
  .existsUser "t"
    (.and (.atom "ru_aggregate" [vT, .lit "DEF-NRS-484A-285::traffic"] [])
      (.and (.not (.same vT vS))
        (.or
          (.and (.derived "drv_interaction_in_path_ahead" [vS, vT] [])
                (.cmp (.measure "rel_surface_gap" [vS, vT]) .le pQueueStandstillGap))
          (.and (.derived "prim_closest_approach_within" [vS, vT] [pConflictHorizon])
                (.cmp (.quantity "prim_closest_approach_distance" [vS, vT] [pConflictHorizon])
                      .lt pConflictClearance)))))

/-- s5: in compliance with law. -/
def excLaw : Formula := .requiredBy .halt "s"

/-- s6: the directions of a police officer. -/
def excPolice : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [vD, .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [vD, .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "r"
          (.and (occupies vS vR) (governs vD vR)))))

/-- A traffic signal head showing a halt indication. -/
def showsHalt (d : Arg) : Formula :=
  .or (.atom "dev_traffic_signal_shows" [d, .lit "circular_red"] [])
    (.or (.atom "dev_traffic_signal_shows" [d, .lit "red_arrow(left)"] [])
      (.or (.atom "dev_traffic_signal_shows" [d, .lit "red_arrow(right)"] [])
        (.or (.atom "dev_traffic_signal_shows" [d, .lit "red_arrow(straight)"] [])
          (.or (.atom "dev_traffic_signal_shows" [d, .lit "red_arrow(u_turn)"] [])
            (.atom "dev_traffic_signal_shows" [d, .lit "flashing_red"] [])))))

/-- s7: an official traffic-control device. -/
def excDevice : Formula :=
  .or
    (.existsRegion (.lit "travel_region") "c"
      (.existsRegion (.lit "intersection") "x"
        (.and (.derived "drv_position_halted_short_of_entrance_mark" [vS, vC, vX]
                 [pHaltSpeedTolerance, pStopPointTolerance])
          (.or (.existsDevice (.lit "stop_sign") "d" (governs vD vC))
               (.existsDevice (.lit "traffic_signal") "d" (.and (governs vD vC) (showsHalt vD)))))))
    (.existsDevice (.lit "railway_signal_or_gate") "d"
      (.and
        (.or (.atom "dev_railway_signal_or_gate_lights" [vD, .lit "flashing"] [])
          (.or (.atom "dev_railway_signal_or_gate_gate" [vD, .lit "lowering"] [])
               (.atom "dev_railway_signal_or_gate_gate" [vD, .lit "down"] [])))
        (.existsRegion (.lit "travel_region") "r"
          (.and (occupies vS vR) (governs vD vR)))))

/-- Obligation: s2 (obligation): shall not stop, stand or park; s4 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; s5 (exception, meets_duty: beside the duty): or in compliance with law; s6 (exception, meets_duty: beside the duty): or the directions of a police officer; s7 (exception, meets_duty: beside the duty): or official traffic-control device -/
def obligation : Formula :=
  .or duty (.or excConflict (.or excLaw (.or excPolice excDevice)))

def rule : Rule :=
  { id := "NRS_484B_450_1g"
    laws := ["NRS-484B-450-1g"]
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
    narrowings := []
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_450_1g
