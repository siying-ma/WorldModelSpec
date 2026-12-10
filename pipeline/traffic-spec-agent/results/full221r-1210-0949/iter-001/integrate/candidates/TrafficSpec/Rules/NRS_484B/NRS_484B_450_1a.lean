/-
  NRS_484B_450_1a — NRS-484B-450-1a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 1.
    s2 (subject): A person
    s3 (obligation): shall not stop, stand or park
    s4 (subject): a vehicle
    s5 (exception): except when necessary to avoid conflict with other traffic
    s6 (exception): or in compliance with law
    s7 (exception): or the directions of a police officer
    s8 (exception): or official traffic-control device
    s9 (boilerplate): in any of the following places:
    s10 (boilerplate): (a)
    s11 (exception): Except as otherwise provided in subsection 3
    s12 (condition): on a sidewalk
    s13 (boilerplate): 3.
    s14 (exception): A person may park a bicycle, an electric bicycle or an electric scooter on a sidewalk provided that the bicycle, electric bicycle or electric scooter does not impede the normal and reasonable movement of pedestrians on the sidewalk

  Elements (span → atoms, derived):
    s2: atoms ['ru.subject'], derived []
    s3: atoms [], derived ['drv.motion.at_rest']
    s4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s5: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'rel.surface_gap', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.interaction.in_path_ahead']
    s7: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    s8: atoms ['dev.governs', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.travel_region', 'st.stop_line', 'st.crosswalk', 'st.entrance_of', 'st.region_geometry', 'st.intersection', 'st.lane_enters'], derived []
    s12: atoms ['rel.occupies', 'st.sidewalk'], derived []

  How each span is written:
    s4  class of s: `ru_aggregate s DEF-NRS-484A-320::vehicle`.
    s2  `ru_subject s`, conjoined into the applicability (s is the judged road user).
    s12 applicability: some region of kind `sidewalk` that s's footprint overlaps (`rel_occupies`).
    s11, s14 are residues (scope none): nothing is written for them.
    s3  the duty: s not at rest, `drv_motion_at_rest s` with p.halt_speed_tolerance, negated.
    s5  meets_duty, beside the duty: some road user o, not s (`same`, negated), of the aggregate
        DEF-NRS-484A-285::traffic, with either (a) o in s's path ahead (`drv_interaction_in_path_ahead s o`)
        and the body gap (`rel_surface_gap s o`, the distance read) at most p.queue_standstill_gap,
        or (b) `prim_closest_approach_within s o` within p.conflict_horizon and the closest-approach
        centre distance (`prim_closest_approach_distance s o`, same horizon) below p.conflict_clearance.
    s6  meets_duty: `requiredBy .halt "s"` (the node's rule_set).
    s7  meets_duty: some travel region s occupies, governed (`dev_governs`) by a `human_direction`
        device of role police_officer giving indication stop.
    s8  meets_duty: some travel region c s occupies, governed by a `stop_sign` or by a
        `traffic_signal` showing circular_red, red_arrow (any of the four arrow directions, one
        enumeration tested in disjuncts) or flashing_red; s occupies no intersection c enters
        (`st_lane_enters c i`) and no crosswalk marking c's entrance (`st_entrance_of x c`); and s's
        body lies within p.stop_point_tolerance (`st_region_geometry_distance`) of a stop line or a
        crosswalk marking c's entrance, or of the intersection c enters.
    The alternatives are joined by `.or`, the three-valued disjunction the record states.

  Choices the text did not dictate: none beyond the record's own (no narrowing declared).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_450_1a

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s12: s's footprint overlaps a sidewalk. -/
def onSidewalk : Formula :=
  .existsRegion (.lit "sidewalk") "w" (.atom "rel_occupies" [vS, .var "w"] [])

/-- Applicability: s2 (the judged road user) and s12 (on a sidewalk); s11 and s14 are residues. -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] []) onSidewalk

/-- s3: s at rest at the observation. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- s5: a conflict with other traffic. -/
def conflict : Formula :=
  let vO : Arg := .var "o"
  .existsUser "o"
    (.and (.not (.same vS vO))
      (.and (.atom "ru_aggregate" [vO, .lit "DEF-NRS-484A-285::traffic"] [])
        (.or
          (.and (.derived "drv_interaction_in_path_ahead" [vS, vO] [])
                (.cmp (.measure "rel_surface_gap" [vS, vO]) .le pQueueStandstillGap))
          (.and (.derived "prim_closest_approach_within" [vS, vO] [pConflictHorizon])
                (.cmp (.quantity "prim_closest_approach_distance" [vS, vO] [pConflictHorizon])
                  .lt pConflictClearance)))))

/-- s6: some rule of the library requires s to halt here. -/
def lawRequires : Formula := .requiredBy .halt "s"

/-- s7: a police officer's stop direction governs a travel region s occupies. -/
def policeDirects : Formula :=
  let vC : Arg := .var "cp"
  let vH : Arg := .var "h"
  .existsRegion (.lit "travel_region") "cp"
    (.and (.atom "rel_occupies" [vS, vC] [])
      (.existsDevice (.lit "human_direction") "h"
        (.and (.atom "dev_governs" [vH, vC] [])
          (.and (.atom "dev_human_direction_role" [vH, .lit "police_officer"] [])
                (.atom "dev_human_direction_indication" [vH, .lit "stop"] [])))))

/-- s8: the red indications of a signal head that direct a halt. -/
def showsRed (g : Arg) : Formula :=
  .or (.atom "dev_traffic_signal_shows" [g, .lit "circular_red"] [])
    (.or (.atom "dev_traffic_signal_shows" [g, .lit "red_arrow(left)"] [])
      (.or (.atom "dev_traffic_signal_shows" [g, .lit "red_arrow(right)"] [])
        (.or (.atom "dev_traffic_signal_shows" [g, .lit "red_arrow(straight)"] [])
          (.or (.atom "dev_traffic_signal_shows" [g, .lit "red_arrow(u_turn)"] [])
               (.atom "dev_traffic_signal_shows" [g, .lit "flashing_red"] [])))))

/-- s8: a device directing a halt governs carrier `c`. -/
def deviceHaltOn (vC : Arg) : Formula :=
  .or (.existsDevice (.lit "stop_sign") "d" (.atom "dev_governs" [.var "d", vC] []))
      (.existsDevice (.lit "traffic_signal") "g"
        (.and (.atom "dev_governs" [.var "g", vC] []) (showsRed (.var "g"))))

/-- s8: the halt is at the place the instruction fixes for carrier `c`. -/
def atStopPoint (vC : Arg) : Formula :=
  let notInIntersection : Formula :=
    .not (.existsRegion (.lit "intersection") "i"
      (.and (.atom "st_lane_enters" [vC, .var "i"] []) (.atom "rel_occupies" [vS, .var "i"] [])))
  let notInCrosswalk : Formula :=
    .not (.existsRegion (.lit "crosswalk") "x"
      (.and (.atom "st_entrance_of" [.var "x", vC] []) (.atom "rel_occupies" [vS, .var "x"] [])))
  let nearStopLine : Formula :=
    .existsRegion (.lit "stop_line") "l"
      (.and (.atom "st_entrance_of" [.var "l", vC] [])
            (.cmp (.measure "st_region_geometry_distance" [vS, .var "l"]) .le pStopPointTolerance))
  let nearCrosswalk : Formula :=
    .existsRegion (.lit "crosswalk") "xn"
      (.and (.atom "st_entrance_of" [.var "xn", vC] [])
            (.cmp (.measure "st_region_geometry_distance" [vS, .var "xn"]) .le pStopPointTolerance))
  let nearIntersection : Formula :=
    .existsRegion (.lit "intersection") "in"
      (.and (.atom "st_lane_enters" [vC, .var "in"] [])
            (.cmp (.measure "st_region_geometry_distance" [vS, .var "in"]) .le pStopPointTolerance))
  .and notInIntersection
    (.and notInCrosswalk (.or nearStopLine (.or nearCrosswalk nearIntersection)))

/-- s8: an official traffic-control device directs the halt where s is. -/
def deviceDirects : Formula :=
  let vC : Arg := .var "c"
  .existsRegion (.lit "travel_region") "c"
    (.and (.atom "rel_occupies" [vS, vC] [])
      (.and (deviceHaltOn vC) (atStopPoint vC)))

/-- Obligation: s3 (obligation): shall not stop, stand or park; s5 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; s6 (exception, meets_duty: beside the duty): or in compliance with law; s7 (exception, meets_duty: beside the duty): or the directions of a police officer; s8 (exception, meets_duty: beside the duty): or official traffic-control device -/
def obligation : Formula :=
  .or (.not atRest)
    (.or conflict (.or lawRequires (.or policeDirects deviceDirects)))

def rule : Rule :=
  { id := "NRS_484B_450_1a"
    laws := ["NRS-484B-450-1a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := ["subsection 3 provides otherwise only for a bicycle, an electric bicycle or an electric scooter, none of which is a vehicle under DEF-NRS-484A-320 ('except: 1. Devices moved by human power ... 2. Electric bicycles; ... 4. An electric scooter'), the only road users this duty binds; the duty is the same whether or not subsection 3 holds", "the permission reaches only a bicycle, an electric bicycle or an electric scooter, each excluded from the vehicle aggregate DEF-NRS-484A-320 the duty binds ('Devices moved by human power', 'Electric bicycles', 'An electric scooter'); it relieves no road user of this duty, so the duty is the same whether or not its words, the condition on pedestrians' movement included, hold"]
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_450_1a
