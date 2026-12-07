/-
  LVMC_11_52_130_A5 — LVMC-11-52-130-A5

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
    p1 (condition): (5) In front of any sidewalk elevator or chute
    p2 (condition): or within a space of five feet on each side of such sidewalk elevator or chute

  Elements (span → atoms, derived):
    a1: atoms ['ru.subject'], derived []
    a2: atoms [], derived ['drv.motion.at_rest', 'drv.motion.standing']
    a3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    a4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'rel.occupies', 'st.highway', 'rel.surface_gap'], derived ['drv.interaction.in_path_ahead']
    a6: atoms ['dev.human_direction', 'dev.governs', 'dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate', 'rel.occupies', 'st.travel_region', 'st.entrance_of', 'st.stop_line', 'st.crosswalk', 'st.lane_enters', 'st.intersection', 'st.railway_crossing', 'st.region_geometry'], derived []
    p1: atoms ['st.obstruction', 'st.region_geometry', 'rel.occupies', 'st.travel_region', 'prim.region_gap_along'], derived []
    p2: atoms ['prim.region_gap_along', 'st.region_geometry'], derived []

  Literals the text states (each written through its Units constructor):
    p2: 5 ft — five feet

  How each span is written:
    a1/a3: `s` is the subject (`ru_subject`, in the applicability) and a member of the aggregate
      DEF-NRS-484A-320::vehicle (its class).
    a2: the obligation is that the subject is neither at rest (`drv_motion_at_rest`) nor standing
      (`drv_motion_standing`), both with p.halt_speed_tolerance: violated wherever it is at rest.
    p1+p2: one place, as the record states it: some obstruction of kind sidewalk_elevator_or_chute
      whose ground distance from the subject's body (`st_region_geometry_distance`) is at most
      p.curbside_frontage_reach and whose gap along some travel region the subject occupies
      (`prim_region_gap_along`, zero where abreast: p1) is at most five feet (p2).
    a4: some other road user (not `s`) of the aggregate DEF-NRS-484A-285::traffic occupying a
      highway region, in the subject's path ahead (`drv_interaction_in_path_ahead`) with the body
      gap (`rel_surface_gap`, the distance) at most p.queue_standstill_gap; negated.
    a5: `requiredBy .halt "s"`; negated.
    a6: (i) a human direction of role police_officer, indication stop, governing a travel region
      the subject occupies; (ii) a stop sign, or a traffic signal showing circular_red, a red
      arrow (any direction) or flashing_red, governing a travel region the subject occupies, the
      subject within p.stop_point_tolerance of a stop line or crosswalk marking that carrier's
      entrance or, where neither marks it, of the intersection the carrier enters, not occupying
      that intersection; (iii) a railway signal or gate with lights flashing or gate lowering or
      down governing a travel region the subject occupies, the subject occupying no railway
      crossing; negated.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_52_130_A5

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pCurbsideFrontageReach : Term := .param "p.curbside_frontage_reach"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- p2: "five feet". -/
def fiveFeet : Term := .lit (Units.feet 5) .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Ground distance from the subject's body to region `r`. -/
def distTo (r : String) : Term := .measure "st_region_geometry_distance" [vS, .var r]

/-- p1 + p2: a sidewalk elevator or chute in front of which, or within five feet of it on either
    side along a carrier the subject occupies, the subject's body lies, within the frontage reach. -/
def place : Formula :=
  .existsRegion (.lit "obstruction") "o"
    (.and (.atom "st_obstruction_kind" [.var "o", .lit "sidewalk_elevator_or_chute"] [])
      (.and (.cmp (distTo "o") .le pCurbsideFrontageReach)
        (.existsRegion (.lit "travel_region") "c"
          (.and (.atom "rel_occupies" [vS, .var "c"] [])
            (.cmp (.quantity "prim_region_gap_along" [vS, .var "o", .var "c"] []) .le fiveFeet)))))

/-- a4: another road user of the traffic aggregate, on a highway, in the subject's path ahead,
    the gap between the bodies at most the standstill gap. -/
def avoidConflict : Formula :=
  .existsUser "u"
    (.and (.not (.same (.var "u") vS))
      (.and (.atom "ru_aggregate" [.var "u", .lit "DEF-NRS-484A-285::traffic"] [])
        (.and (.existsRegion (.lit "highway") "h" (.atom "rel_occupies" [.var "u", .var "h"] []))
          (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "u"] [])
            (.cmp (.measure "rel_surface_gap" [vS, .var "u"]) .le pQueueStandstillGap)))))

/-- a5: some rule of the library requires the subject to halt. -/
def requiredHalt : Formula := .requiredBy .halt "s"

/-- a6 (i): a police officer directing stop, governing a travel region the subject occupies. -/
def officerStop : Formula :=
  .existsDevice (.lit "human_direction") "h"
    (.and (.atom "dev_human_direction_role" [.var "h", .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [.var "h", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "g"
          (.and (.atom "dev_governs" [.var "h", .var "g"] [])
            (.atom "rel_occupies" [vS, .var "g"] [])))))

/-- A traffic signal head `d` showing a red indication. -/
def showsRed (d : String) : Formula :=
  .or (.atom "dev_traffic_signal_shows" [.var d, .lit "circular_red"] [])
    (.or (.atom "dev_traffic_signal_shows" [.var d, .lit "flashing_red"] [])
      (.or (.atom "dev_traffic_signal_shows" [.var d, .lit "red_arrow(left)"] [])
        (.or (.atom "dev_traffic_signal_shows" [.var d, .lit "red_arrow(right)"] [])
          (.or (.atom "dev_traffic_signal_shows" [.var d, .lit "red_arrow(straight)"] [])
            (.atom "dev_traffic_signal_shows" [.var d, .lit "red_arrow(u_turn)"] [])))))

/-- The subject at the stop point of carrier `c`: within the tolerance of a stop line or crosswalk
    marking `c`'s entrance, or, with no such mark, of the intersection `c` enters, not in it. -/
def atStopPoint (c : String) : Formula :=
  .or
    (.existsRegion (.lit "stop_line") "l"
      (.and (.atom "st_entrance_of" [.var "l", .var c] [])
        (.cmp (distTo "l") .le pStopPointTolerance)))
    (.or
      (.existsRegion (.lit "crosswalk") "w"
        (.and (.atom "st_entrance_of" [.var "w", .var c] [])
          (.cmp (distTo "w") .le pStopPointTolerance)))
      (.and
        (.and
          (.not (.existsRegion (.lit "stop_line") "l2" (.atom "st_entrance_of" [.var "l2", .var c] [])))
          (.not (.existsRegion (.lit "crosswalk") "w2" (.atom "st_entrance_of" [.var "w2", .var c] []))))
        (.existsRegion (.lit "intersection") "i"
          (.and (.atom "st_lane_enters" [.var c, .var "i"] [])
            (.and (.cmp (distTo "i") .le pStopPointTolerance)
              (.not (.atom "rel_occupies" [vS, .var "i"] [])))))))

/-- a6 (ii): a stop sign, or a traffic signal showing red, governing a carrier the subject
    occupies, the subject at that carrier's stop point. -/
def deviceStop : Formula :=
  .existsRegion (.lit "travel_region") "k"
    (.and (.atom "rel_occupies" [vS, .var "k"] [])
      (.and
        (.or
          (.existsDevice (.lit "stop_sign") "d1" (.atom "dev_governs" [.var "d1", .var "k"] []))
          (.existsDevice (.lit "traffic_signal") "d2"
            (.and (.atom "dev_governs" [.var "d2", .var "k"] []) (showsRed "d2"))))
        (atStopPoint "k")))

/-- a6 (iii): an active railway signal or gate governing a carrier the subject occupies, the
    subject not on the crossing. -/
def railStop : Formula :=
  .and
    (.existsRegion (.lit "travel_region") "q"
      (.and (.atom "rel_occupies" [vS, .var "q"] [])
        (.existsDevice (.lit "railway_signal_or_gate") "r"
          (.and (.atom "dev_governs" [.var "r", .var "q"] [])
            (.or (.atom "dev_railway_signal_or_gate_lights" [.var "r", .lit "flashing"] [])
              (.or (.atom "dev_railway_signal_or_gate_gate" [.var "r", .lit "lowering"] [])
                (.atom "dev_railway_signal_or_gate_gate" [.var "r", .lit "down"] [])))))))
    (.not (.existsRegion (.lit "railway_crossing") "x" (.atom "rel_occupies" [vS, .var "x"] [])))

/-- a6: directions of a police officer or a traffic control device to halt. -/
def directedHalt : Formula := .or officerStop (.or deviceStop railStop)

/-- Applicability: a4 (exception, lifts_duty: negated): except when necessary to avoid conflict with other traffic; a5 (exception, lifts_duty: negated): in compliance with law; a6 (exception, lifts_duty: negated): or the directions of a police officer or a traffic control device; p1 (condition): (5) In front of any sidewalk elevator or chute; p2 (condition): or within a space of five feet on each side of such sidewalk elevator or chute -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.and place
      (.and (.not avoidConflict)
        (.and (.not requiredHalt) (.not directedHalt))))

/-- Obligation: a2 (obligation): shall stop, stand or park -/
def obligation : Formula :=
  .and (.not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]))
    (.not (.derived "drv_motion_standing" [vS] [pHaltSpeedTolerance]))

def rule : Rule :=
  { id := "LVMC_11_52_130_A5"
    laws := ["LVMC-11-52-130-A5"]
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

end TrafficSpec.Rules.LVMC_11_52_130_A5
