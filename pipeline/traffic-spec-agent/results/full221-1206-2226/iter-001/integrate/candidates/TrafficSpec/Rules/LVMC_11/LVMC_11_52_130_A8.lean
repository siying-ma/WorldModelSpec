/-
  LVMC_11_52_130_A8 — LVMC-11-52-130-A8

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
    p1 (condition): (8) Within fifty feet of the nearest rail of a railroad track

  Elements (span → atoms, derived):
    a1: atoms ['ru.subject'], derived []
    a2: atoms [], derived ['drv.motion.at_rest', 'drv.motion.standing']
    a3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    a4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'rel.occupies', 'st.highway', 'rel.surface_gap'], derived ['drv.interaction.in_path_ahead']
    a6: atoms ['dev.human_direction', 'dev.governs', 'dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate', 'rel.occupies', 'st.travel_region', 'st.entrance_of', 'st.stop_line', 'st.crosswalk', 'st.lane_enters', 'st.intersection', 'st.railway_crossing', 'st.region_geometry'], derived []
    p1: atoms ['st.railway_track', 'st.region_geometry'], derived []

  Literals the text states (each written through its Units constructor):
    p1: 50 ft — fifty feet

  No magnitude below is this file's own: parameters name the reading, literals are the text's.

  How each span is written:
    a1, a3: the subject binder's class — ru_subject(s) ∧ ru_aggregate(s, DEF-NRS-484A-320::vehicle).
    p1: some region of kind railway_track with st_railway_track_kind = railroad whose ground distance
        from s's body (st_region_geometry_distance) is ≤ Units.feet 50. Streetcar tracks are left out.
    a4 (lifts_duty, negated in the applicability): some road user o, not s (`same` negated), of the
        aggregate DEF-NRS-484A-285::traffic, occupying some highway region, in s's path ahead
        (drv_interaction_in_path_ahead s o), with rel_surface_gap(s, o) (the distance) ≤
        p.queue_standstill_gap.
    a5 (lifts_duty, negated): `.requiredBy .halt "s"`, as the record's rule_sets entry states.
    a6 (lifts_duty, negated), three limbs joined by `or`:
      (i)  a human_direction device of role police_officer, indication stop, governing a
           travel_region s occupies;
      (ii) a stop_sign, or a traffic_signal showing circular_red, flashing_red or red_arrow(<dir>)
           (each of the four arrow directions spelled out), governing a travel_region c s occupies,
           with s at c's halt point: within p.stop_point_tolerance of a stop_line or a crosswalk
           recorded as marking c's entrance (st_entrance_of), or — where no stop line and no
           crosswalk marks c's entrance — within that tolerance of the intersection c enters
           (st_lane_enters) and not occupying it. "not in it" is attached to the intersection
           limb only, as the record's sentence places it;
      (iii) a railway_signal_or_gate with lights flashing, or gate lowering or down, governing a
           travel_region s occupies, s occupying no railway_crossing region.
    a2: obligation ¬at_rest(s) ∧ ¬standing(s), both with p.halt_speed_tolerance. standing implies
        at_rest, so the second conjunct never decides on its own; both are written as claimed.
  Purposes: standingOrParking. No narrowing of this file's own.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_52_130_A8

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- p1's literal: fifty feet. -/
def fiftyFeet : Term := .lit (Units.feet 50) .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_subject" [vS] []) (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- p1: some railway track of kind railroad lies within fifty feet of the subject's body outline
    (st.region_geometry ground distance, zero where they overlap). -/
def nearRailroad : Formula :=
  .existsRegion (.lit "railway_track") "k"
    (.and (.atom "st_railway_track_kind" [.var "k", .lit "railroad"] [])
      (.cmp (.measure "st_region_geometry_distance" [vS, .var "k"]) .le fiftyFeet))

/-- a4: another road user of the traffic aggregate, occupying a highway, lies in the subject's
    path ahead with the gap between their bodies at most the standstill gap. -/
def avoidConflict : Formula :=
  .existsUser "o"
    (.and (.not (.same (.var "o") vS))
      (.and (.atom "ru_aggregate" [.var "o", .lit "DEF-NRS-484A-285::traffic"] [])
        (.and (.existsRegion (.lit "highway") "h" (.atom "rel_occupies" [.var "o", .var "h"] []))
          (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "o"] [])
            (.cmp (.measure "rel_surface_gap" [vS, .var "o"]) .le pQueueStandstillGap)))))

/-- a5: some rule of the library requires the subject to halt here. -/
def complianceWithLaw : Formula := .requiredBy .halt "s"

/-- a6 (i): a police officer directing stop, governing a travel region the subject occupies. -/
def policeDirects : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [.var "d", .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "dev_governs" [.var "d", .var "r"] [])
            (.atom "rel_occupies" [vS, .var "r"] [])))))

/-- A stop line or crosswalk marking carrier `c`'s entrance. -/
def marksEntrance (kind : String) (m c : String) : Formula :=
  .existsRegion (.lit kind) m (.atom "st_entrance_of" [.var m, .var c] [])

/-- The halt point of carrier `c`: the subject's body within the stop-point tolerance of a stop line
    or crosswalk marking `c`'s entrance or, with no such mark, of the intersection `c` enters, not in it. -/
def atHaltPoint (c : String) : Formula :=
  .or
    (.existsRegion (.lit "stop_line") "ml"
      (.and (.atom "st_entrance_of" [.var "ml", .var c] [])
        (.cmp (.measure "st_region_geometry_distance" [vS, .var "ml"]) .le pStopPointTolerance)))
    (.or
      (.existsRegion (.lit "crosswalk") "mc"
        (.and (.atom "st_entrance_of" [.var "mc", .var c] [])
          (.cmp (.measure "st_region_geometry_distance" [vS, .var "mc"]) .le pStopPointTolerance)))
      (.and (.not (marksEntrance "stop_line" "nl" c))
        (.and (.not (marksEntrance "crosswalk" "nc" c))
          (.existsRegion (.lit "intersection") "i"
            (.and (.atom "st_lane_enters" [.var c, .var "i"] [])
              (.and (.cmp (.measure "st_region_geometry_distance" [vS, .var "i"]) .le pStopPointTolerance)
                (.not (.atom "rel_occupies" [vS, .var "i"] []))))))))

/-- A device `d` governing a carrier the subject occupies, at that carrier's halt point. -/
def governedHaltPoint (d : String) : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (.atom "dev_governs" [.var d, .var "c"] [])
      (.and (.atom "rel_occupies" [vS, .var "c"] [])
        (atHaltPoint "c")))

/-- a6 (ii): a stop sign, or a traffic signal showing circular red, a red arrow or flashing red. -/
def stopSignDirects : Formula :=
  .existsDevice (.lit "stop_sign") "ds" (governedHaltPoint "ds")

def signalRed (d : String) : Formula :=
  .or (.atom "dev_traffic_signal_shows" [.var d, .lit "circular_red"] [])
    (.or (.atom "dev_traffic_signal_shows" [.var d, .lit "flashing_red"] [])
      (.or (.atom "dev_traffic_signal_shows" [.var d, .lit "red_arrow(left)"] [])
        (.or (.atom "dev_traffic_signal_shows" [.var d, .lit "red_arrow(right)"] [])
          (.or (.atom "dev_traffic_signal_shows" [.var d, .lit "red_arrow(straight)"] [])
            (.atom "dev_traffic_signal_shows" [.var d, .lit "red_arrow(u_turn)"] [])))))

def signalDirects : Formula :=
  .existsDevice (.lit "traffic_signal") "dt" (.and (signalRed "dt") (governedHaltPoint "dt"))

/-- a6 (iii): a railway signal or gate with lights flashing or gate lowering or down, governing a
    carrier the subject occupies, the subject not on a railway crossing. -/
def railwayDeviceDirects : Formula :=
  .existsDevice (.lit "railway_signal_or_gate") "dr"
    (.and
      (.or (.atom "dev_railway_signal_or_gate_lights" [.var "dr", .lit "flashing"] [])
        (.or (.atom "dev_railway_signal_or_gate_gate" [.var "dr", .lit "lowering"] [])
          (.atom "dev_railway_signal_or_gate_gate" [.var "dr", .lit "down"] [])))
      (.and
        (.existsRegion (.lit "travel_region") "cr"
          (.and (.atom "dev_governs" [.var "dr", .var "cr"] [])
            (.atom "rel_occupies" [vS, .var "cr"] [])))
        (.not (.existsRegion (.lit "railway_crossing") "x"
          (.atom "rel_occupies" [vS, .var "x"] [])))))

def directed : Formula :=
  .or policeDirects (.or stopSignDirects (.or signalDirects railwayDeviceDirects))

/-- Applicability: a4 (exception, lifts_duty: negated): except when necessary to avoid conflict with other traffic; a5 (exception, lifts_duty: negated): in compliance with law; a6 (exception, lifts_duty: negated): or the directions of a police officer or a traffic control device; p1 (condition): (8) Within fifty feet of the nearest rail of a railroad track -/
def applicability : Formula :=
  .and nearRailroad
    (.and (.not avoidConflict)
      (.and (.not complianceWithLaw) (.not directed)))

/-- Obligation: a2 (obligation): shall stop, stand or park — neither at rest nor standing. -/
def obligation : Formula :=
  .and (.not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]))
    (.not (.derived "drv_motion_standing" [vS] [pHaltSpeedTolerance]))

def rule : Rule :=
  { id := "LVMC_11_52_130_A8"
    laws := ["LVMC-11-52-130-A8"]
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

end TrafficSpec.Rules.LVMC_11_52_130_A8
