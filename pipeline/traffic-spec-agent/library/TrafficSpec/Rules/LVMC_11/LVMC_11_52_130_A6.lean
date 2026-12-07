/-
  LVMC_11_52_130_A6 — LVMC-11-52-130-A6

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    a1 (subject): (A) No person
    a2 (obligation): shall stop, stand or park
    a3 (subject): a vehicle
    a4 (exception): except when necessary to avoid conflict with other traffic
    a5 (exception): in compliance with law
    a6 (exception): or the directions of a police officer or a traffic control device
    a7 (boilerplate): in any of the following places
    p1 (condition): (6) On or blocking a sidewalk

  Elements (span → atoms, derived):
    a1: atoms ['ru.subject'], derived []
    a2: atoms [], derived ['drv.motion.at_rest', 'drv.motion.standing']
    a3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    a4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'rel.occupies', 'st.highway', 'rel.surface_gap'], derived ['drv.interaction.in_path_ahead']
    a6: atoms ['dev.human_direction', 'dev.governs', 'dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate', 'rel.occupies', 'st.travel_region', 'st.entrance_of', 'st.stop_line', 'st.crosswalk', 'st.lane_enters', 'st.intersection', 'st.railway_crossing', 'st.region_geometry'], derived []
    p1: atoms ['rel.occupies', 'st.sidewalk'], derived []

  How each span is written:
    a1: `ru_subject s` in the applicability: the rule judges the subject's conduct (the record's
        observable reading of "No person ... a vehicle" through the vehicle's motion).
    a3: the class of `s`, `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    p1: some sidewalk region the subject occupies (`existsRegion sidewalk w (rel_occupies s w)`).
    a2: obligation `¬ drv_motion_at_rest s ∧ ¬ drv_motion_standing s`, both with
        p.halt_speed_tolerance: stopping (any halt) and standing/parking (a standing) are both
        excluded; violated at every observation at which the subject is at rest.
    a4 (lifts_duty, negated in the applicability): some road user `o`, not the subject, member of
        DEF-NRS-484A-285::traffic, occupying a highway region, lying in the subject's path ahead
        (drv_interaction_in_path_ahead s o) with the surface gap (distance) at most
        p.queue_standstill_gap.
    a5 (lifts_duty, negated): `requiredBy .halt "s"`, the record's rule-set operator.
    a6 (lifts_duty, negated), three limbs as the record lists them:
        (i) a human_direction device of role police_officer, indication stop, governing a travel
            region the subject occupies;
        (ii) a travel region (carrier) the subject occupies, governed by a stop sign or by a traffic
            signal showing circular_red, a red_arrow (any direction) or flashing_red, the subject's
            body within p.stop_point_tolerance (st_region_geometry_distance) of a stop line or a
            crosswalk recorded as marking that carrier's entrance (st_entrance_of), or, where no
            stop line and no crosswalk marks it, of the intersection the carrier enters
            (st_lane_enters), the subject not occupying that intersection;
        (iii) a railway signal or gate with lights flashing or gate lowering or down governing a
            travel region the subject occupies, the subject occupying no railway crossing.
    a7: boilerplate, nothing written.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_52_130_A6

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- a1: the subject judged. -/
def isSubject : Formula := .atom "ru_subject" [vS] []

/-- p1: the subject's footprint overlaps a sidewalk region. -/
def onSidewalk : Formula :=
  .existsRegion (.lit "sidewalk") "w" (.atom "rel_occupies" [vS, .var "w"] [])

/-- a4: another road user of the traffic aggregate, on a highway, in the subject's path ahead
    within the standstill gap. -/
def avoidsConflict : Formula :=
  .existsUser "o"
    (.and (.not (.same (.var "o") vS))
      (.and (.atom "ru_aggregate" [.var "o", .lit "DEF-NRS-484A-285::traffic"] [])
        (.and (.existsRegion (.lit "highway") "h" (.atom "rel_occupies" [.var "o", .var "h"] []))
          (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "o"] [])
            (.cmp (.measure "rel_surface_gap" [vS, .var "o"]) .le pQueueStandstillGap)))))

/-- a5: some rule of the library requires the subject to halt. -/
def requiredHalt : Formula := .requiredBy .halt "s"

/-- a6 (i): a police officer directing stop, governing a travel region the subject occupies. -/
def policeDirects : Formula :=
  .existsDevice (.lit "human_direction") "dh"
    (.and (.atom "dev_human_direction_role" [.var "dh", .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [.var "dh", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "rp"
          (.and (.atom "rel_occupies" [vS, .var "rp"] [])
            (.atom "dev_governs" [.var "dh", .var "rp"] [])))))

/-- A traffic signal head showing a red indication that requires a halt. -/
def showsRed (d : String) : Formula :=
  let shows (i : String) : Formula := .atom "dev_traffic_signal_shows" [.var d, .lit i] []
  .or (shows "circular_red")
    (.or (shows "flashing_red")
      (.or (shows "red_arrow(left)")
        (.or (shows "red_arrow(right)")
          (.or (shows "red_arrow(straight)") (shows "red_arrow(u_turn)")))))

/-- The ground distance from the subject's body to a region, within the stop-point tolerance. -/
def nearRegion (r : String) : Formula :=
  .cmp (.measure "st_region_geometry_distance" [vS, .var r]) .le pStopPointTolerance

/-- At the stopping place of carrier `c`: within tolerance of a stop line or crosswalk marking its
    entrance, or, where none marks it, of the intersection it enters, not in that intersection. -/
def atStopPoint (c : String) : Formula :=
  .or (.existsRegion (.lit "stop_line") "m1"
        (.and (.atom "st_entrance_of" [.var "m1", .var c] []) (nearRegion "m1")))
    (.or (.existsRegion (.lit "crosswalk") "m2"
          (.and (.atom "st_entrance_of" [.var "m2", .var c] []) (nearRegion "m2")))
      (.and (.not (.existsRegion (.lit "stop_line") "m3" (.atom "st_entrance_of" [.var "m3", .var c] [])))
        (.and (.not (.existsRegion (.lit "crosswalk") "m4" (.atom "st_entrance_of" [.var "m4", .var c] [])))
          (.existsRegion (.lit "intersection") "i"
            (.and (.atom "st_lane_enters" [.var c, .var "i"] [])
              (.and (nearRegion "i")
                (.not (.atom "rel_occupies" [vS, .var "i"] []))))))))

/-- a6 (ii): a stop sign, or a traffic signal showing red, governing a carrier the subject
    occupies, the subject at that carrier's stopping place. -/
def deviceDirects : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (.atom "rel_occupies" [vS, .var "c"] [])
      (.and (.or (.existsDevice (.lit "stop_sign") "ds" (.atom "dev_governs" [.var "ds", .var "c"] []))
                 (.existsDevice (.lit "traffic_signal") "dt"
                   (.and (.atom "dev_governs" [.var "dt", .var "c"] []) (showsRed "dt"))))
        (atStopPoint "c")))

/-- a6 (iii): an active railway signal or gate governing a carrier the subject occupies, the
    subject not on the crossing. -/
def railwayDirects : Formula :=
  .and
    (.existsDevice (.lit "railway_signal_or_gate") "dr"
      (.and (.or (.atom "dev_railway_signal_or_gate_lights" [.var "dr", .lit "flashing"] [])
                 (.or (.atom "dev_railway_signal_or_gate_gate" [.var "dr", .lit "lowering"] [])
                      (.atom "dev_railway_signal_or_gate_gate" [.var "dr", .lit "down"] [])))
        (.existsRegion (.lit "travel_region") "rr"
          (.and (.atom "rel_occupies" [vS, .var "rr"] [])
            (.atom "dev_governs" [.var "dr", .var "rr"] [])))))
    (.not (.existsRegion (.lit "railway_crossing") "x" (.atom "rel_occupies" [vS, .var "x"] [])))

/-- a6: directed to halt by a police officer or a traffic control device. -/
def directedToHalt : Formula :=
  .or policeDirects (.or deviceDirects railwayDirects)

/-- Applicability: a4 (exception, lifts_duty: negated): except when necessary to avoid conflict with other traffic; a5 (exception, lifts_duty: negated): in compliance with law; a6 (exception, lifts_duty: negated): or the directions of a police officer or a traffic control device; p1 (condition): (6) On or blocking a sidewalk -/
def applicability : Formula :=
  .and isSubject
    (.and onSidewalk
      (.and (.not avoidsConflict)
        (.and (.not requiredHalt) (.not directedToHalt))))

/-- Obligation: a2 (obligation): shall stop, stand or park -/
def obligation : Formula :=
  .and (.not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]))
    (.not (.derived "drv_motion_standing" [vS] [pHaltSpeedTolerance]))

def rule : Rule :=
  { id := "LVMC_11_52_130_A6"
    laws := ["LVMC-11-52-130-A6"]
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
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_52_130_A6
