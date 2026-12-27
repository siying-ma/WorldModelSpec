/-
  NRS_484B_450_1g — NRS-484B-450-1g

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
    s10 (boilerplate): (g)
    s11 (condition): Within 30 feet
    s12 (condition): upon the approach to
    s13 (condition): any official traffic-control signal
    s14 (condition): located at the side of a highway

  Elements (span → atoms, derived):
    s2: atoms ['ru.subject'], derived []
    s3: atoms [], derived ['drv.motion.at_rest']
    s4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s5: atoms ['prim.closest_approach_distance', 'prim.closest_approach_within', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived ['drv.interaction.in_path_ahead']
    s7: atoms ['dev.governs', 'dev.human_direction', 'rel.occupies', 'st.travel_region'], derived []
    s8: atoms ['dev.governs', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'st.lane_enters', 'st.region_geometry', 'st.stop_line', 'st.travel_region'], derived []
    s11: atoms ['dev.position', 'kin.position', 'kin.heading', 'kin.extent'], derived []
    s12: atoms ['rel.occupies', 'st.travel_region', 'st.lane', 'st.lane_direction', 'dev.governs', 'dev.position', 'kin.position'], derived []
    s13: atoms ['dev.traffic_signal', 'dev.railway_signal_or_gate'], derived []
    s14: atoms ['dev.mounting'], derived []

  Literals the text states (each written through its Units constructor):
    s11: 30 ft — 30 feet

  No magnitude below is this file's own: parameters name the reading, literals are the text's.

  How each span is written:
    s2, s4: the subject `ru_subject s` (applicability) and the class `ru_aggregate s
      DEF-NRS-484A-320::vehicle`.
    s11: the ground distance from s's body outline to the head's position, computed from
      kin.position, kin.heading (read normalised) and kin.extent: the vector to dev.position is
      split into its components along and across s's heading; each component's excess over half the
      body's length / width (zero inside) gives the outline-to-point distance, compared squared with
      the literal 30 ft. To keep every figure the text's, both sides are scaled by four: with
      e = |a| + |a| − full, e + |e| is four times the excess, and 30 ft + 30 ft + 30 ft + 30 ft the
      bound. No `cond` is used (the case split of four conds overflowed the evaluator).
    s12: some travel region c s occupies is the carrier — `st_lane c`, or, where s occupies no lane,
      any travel region (the guard st.lane_direction states); a head d governs c and its position
      has a positive component along c's normalised direction from s's reference point.
    s13: the head ranges over `traffic_signal` and `railway_signal_or_gate` devices.
    s14: `dev_mounting d roadside`.
    s3: `.not (drv_motion_at_rest s p.halt_speed_tolerance)`, beside the four meets_duty exceptions.
    s5: some road user u, not s, of DEF-NRS-484A-285::traffic, either in s's path ahead with a body
      gap at most p.queue_standstill_gap, or approaching within p.conflict_horizon to a closest
      centre distance below p.conflict_clearance.
    s6: `requiredBy halt s`.
    s7: a human_direction device with role police_officer and indication stop governing a travel
      region s occupies.
    s8: a carrier c s occupies entering an intersection x (st_lane_enters), taken lane-first as
      st.lane_enters requires (c a lane, or no lane s occupies enters x); s not occupying x; a stop
      sign, or a traffic signal showing circular_red, flashing_red or a red_arrow of any direction,
      governs c; s's body within p.stop_point_tolerance of a stop line or crosswalk recorded as
      marking c's entrance (st_entrance_of), or of x itself.
  No narrowing is chosen: every span is written as the record maps it.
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

/-- s11: the literal 30 feet of the text. -/
def thirtyFeet : Term := .lit (Units.feet 30) .metre

def vC : Arg := .var "c"
def vD : Arg := .var "d"

def occ (who : Arg) (r : Arg) : Formula := .atom "rel_occupies" [who, r] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s11: the components, along and across s's heading, of the vector from s's reference point to
    the head `d`'s position. -/
def dx : Term := .sub (.measure "dev_position" [vD, .lit "x"]) (.measure "kin_position" [vS, .lit "x"])
def dy : Term := .sub (.measure "dev_position" [vD, .lit "y"]) (.measure "kin_position" [vS, .lit "y"])
def hx : Term := .measure "kin_heading" [vS, .lit "x"]
def hy : Term := .measure "kin_heading" [vS, .lit "y"]
def lon : Term := .add (.mul dx hx) (.mul dy hy)
def lat : Term := .sub (.mul dy hx) (.mul dx hy)

/-- Four times the amount by which |a| exceeds half the full size `full`, zero where it does not:
    with e = |a| + |a| − full (twice the signed excess), e + |e| is twice its positive part. So it is
    four times the outline-to-point distance component along that axis. -/
def excess4 (a full : Term) : Term :=
  let e : Term := .sub (.add (.abs a) (.abs a)) full
  .add e (.abs e)

/-- s11: the ground distance from s's body outline (position, heading, extent) to the head `d`'s
    position is at most 30 ft; both sides scaled by four and squared, so no figure but the text's. -/
def within30ft : Formula :=
  let el := excess4 lon (.measure "kin_extent" [vS, .lit "length"])
  let ew := excess4 lat (.measure "kin_extent" [vS, .lit "width"])
  let four30 : Term := .add (.add thirtyFeet thirtyFeet) (.add thirtyFeet thirtyFeet)
  .cmp (.add (.mul el el) (.mul ew ew)) .le (.mul four30 four30)

/-- s12: the head's position lies ahead of s's reference point along carrier c's designated
    direction (positive component). -/
def headAhead : Formula :=
  .cmp (.add (.mul dx (.measure "st_lane_direction" [vC, .lit "x"]))
             (.mul dy (.measure "st_lane_direction" [vC, .lit "y"]))) .gt zeroMetres

/-- s12–s14 for head `d` and carrier `c`: it directs c's traffic, is mounted at the side, lies ahead
    along c, and s's body is within 30 ft of it. -/
def headOK : Formula :=
  .and (.atom "dev_governs" [vD, vC] [])
    (.and (.atom "dev_mounting" [vD, .lit "roadside"] [])
      (.and headAhead within30ft))

/-- s13: a traffic signal head or a railway crossing signal device. -/
def signalOn : Formula :=
  .or (.existsDevice (.lit "traffic_signal") "d" headOK)
      (.existsDevice (.lit "railway_signal_or_gate") "d" headOK)

/-- s12: the carrier is a lane s occupies, or, where s occupies no lane, another travel region. -/
def carrierGuard : Formula :=
  .or (.atom "st_lane" [vC] [])
      (.not (.existsRegion (.lit "lane") "l" (occ vS (.var "l"))))

/-- Applicability: s11 (condition): Within 30 feet; s12 (condition): upon the approach to; s13 (condition): any official traffic-control signal; s14 (condition): located at the side of a highway -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.existsRegion (.lit "travel_region") "c"
      (.and (occ vS vC) (.and carrierGuard signalOn)))

/-- s3: s at rest. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- s5: some other road user of the traffic aggregate holds s in place directly ahead, or is on a
    conflicting course with it. -/
def exConflict : Formula :=
  .existsUser "u"
    (.and (.not (.same (.var "u") vS))
      (.and (.atom "ru_aggregate" [.var "u", .lit "DEF-NRS-484A-285::traffic"] [])
        (.or (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "u"] [])
                   (.cmp (.measure "rel_surface_gap" [vS, .var "u"]) .le pQueueStandstillGap))
             (.and (.derived "prim_closest_approach_within" [vS, .var "u"] [pConflictHorizon])
                   (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "u"] [pConflictHorizon])
                     .lt pConflictClearance)))))

/-- s6: some rule of the library requires s to be at rest here. -/
def exLaw : Formula := .requiredBy .halt "s"

/-- s7: a police officer directing stop governs a travel region s occupies. -/
def exOfficer : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (occ vS (.var "r"))
      (.existsDevice (.lit "human_direction") "h"
        (.and (.atom "dev_governs" [.var "h", .var "r"] [])
          (.and (.atom "dev_human_direction_role" [.var "h", .lit "police_officer"] [])
                (.atom "dev_human_direction_indication" [.var "h", .lit "stop"] [])))))

/-- s8: a stop sign, or a signal head displaying a red indication, governs carrier c. -/
def haltDevice : Formula :=
  .or (.existsDevice (.lit "stop_sign") "e" (.atom "dev_governs" [.var "e", vC] []))
      (.existsDevice (.lit "traffic_signal") "e"
        (.and (.atom "dev_governs" [.var "e", vC] [])
          (.or (.atom "dev_traffic_signal_shows" [.var "e", .lit "circular_red"] [])
            (.or (.atom "dev_traffic_signal_shows" [.var "e", .lit "flashing_red"] [])
              (.or (.atom "dev_traffic_signal_shows" [.var "e", .lit "red_arrow(left)"] [])
                (.or (.atom "dev_traffic_signal_shows" [.var "e", .lit "red_arrow(right)"] [])
                  (.or (.atom "dev_traffic_signal_shows" [.var "e", .lit "red_arrow(straight)"] [])
                       (.atom "dev_traffic_signal_shows" [.var "e", .lit "red_arrow(u_turn)"] []))))))))

/-- s8: s's body within the stop-point tolerance of a stop line or crosswalk recorded as marking
    c's entrance, or of the intersection x itself. -/
def atStopPoint : Formula :=
  .or (.existsRegion (.lit "stop_line") "k"
        (.and (.atom "st_entrance_of" [.var "k", vC] [])
              (.cmp (.measure "st_region_geometry_distance" [vS, .var "k"]) .le pStopPointTolerance)))
    (.or (.existsRegion (.lit "crosswalk") "k"
          (.and (.atom "st_entrance_of" [.var "k", vC] [])
                (.cmp (.measure "st_region_geometry_distance" [vS, .var "k"]) .le pStopPointTolerance)))
         (.cmp (.measure "st_region_geometry_distance" [vS, .var "x"]) .le pStopPointTolerance))

/-- s8: the approach carrier, as `st.lane_enters` takes it: a lane entering x, or another carrier
    entering x where no lane s occupies enters x. -/
def approachGuard : Formula :=
  .or (.atom "st_lane" [vC] [])
      (.not (.existsRegion (.lit "lane") "l"
        (.and (occ vS (.var "l")) (.atom "st_lane_enters" [.var "l", .var "x"] []))))

/-- s8: an official traffic-control device instructs the halt where s stands. -/
def exDevice : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (occ vS vC)
      (.existsRegion (.lit "intersection") "x"
        (.and (.atom "st_lane_enters" [vC, .var "x"] [])
          (.and approachGuard
            (.and (.not (occ vS (.var "x")))
              (.and haltDevice atStopPoint))))))

/-- Obligation: s3 (obligation): shall not stop, stand or park; s5 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; s6 (exception, meets_duty: beside the duty): or in compliance with law; s7 (exception, meets_duty: beside the duty): or the directions of a police officer; s8 (exception, meets_duty: beside the duty): or official traffic-control device -/
def obligation : Formula :=
  .or (.not atRest)
    (.or exConflict (.or exLaw (.or exOfficer exDevice)))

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
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_450_1g
