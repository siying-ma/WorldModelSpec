/-
  NRS_484B_500 — NRS-484B-500

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    t1 (trigger): When official traffic-control devices are erected at hazardous or congested places
    s1 (subject): a person
    o1 (obligation): shall not stop, stand or park
    s2 (subject): a vehicle
    t2 (trigger): in any such designated place

  Elements (span → atoms, derived):
    t1: atoms ['dev.zone_sign', 'dev.governs', 'prim.conditions_hold'], derived []
    s1: atoms ['ru.subject'], derived []
    o1: atoms ['prim.closest_approach_distance', 'prim.closest_approach_within', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic', 'dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region', 'dev.stop_sign', 'dev.traffic_signal', 'st.lane_enters', 'st.entrance_of', 'st.stop_line', 'st.crosswalk', 'st.intersection', 'st.region_geometry'], derived ['drv.motion.at_rest', 'drv.interaction.in_path_ahead']
    s2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    t2: atoms ['rel.occupies', 'st.travel_region', 'dev.governs'], derived []

  How each span is written:
    s2: the class of s is ru_aggregate DEF-NRS-484A-320::vehicle.
    s1: ru_subject s in the applicability (agency read through the vehicle's controlled motion,
        the record's observable reading).
    t1 + t2: some zone_sign z of kind hazardous_place, not dev_zone_sign_end, with
        prim_conditions_hold z s, governs a travel region r that s occupies (rel_occupies).
    o1: ¬ drv_motion_at_rest(s; p.halt_speed_tolerance), or one of DEF-NRS-484A-260's exceptions,
        carried whole as the record states them:
        - conflict with traffic: some o ≠ s of DEF-NRS-484A-285::traffic with
          drv_interaction_in_path_ahead(s, o) ∧ rel_surface_gap(s, o) ≤ p.queue_standstill_gap, or
          prim_closest_approach_within(s, o; p.conflict_horizon) ∧
          prim_closest_approach_distance(s, o; p.conflict_horizon) < p.conflict_clearance;
        - a human_direction of role police_officer, indication stop, governing a travel region s
          occupies;
        - a travel region c s occupies that enters (st_lane_enters) an intersection i s does not
          occupy, governed by a stop_sign or by a traffic_signal showing circular_red, flashing_red,
          circular_yellow or red_arrow(any direction), with s within p.stop_point_tolerance
          (st_region_geometry_distance) of a stop line or crosswalk recorded as marking c's entrance
          (st_entrance_of), or of i where every stop line and crosswalk is observed not to mark c.
    Choices: red_arrow(dir) is spelled once per direction (the record names red_arrow without a
    direction). The approach carrier is taken lane first, as st.lane_enters' contract directs: a
    lane s occupies entering i, or a travel region of another kind entering i while no lane s
    occupies enters i. No narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_500

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- A conjunction of a list (`tt` for none). -/
def allOf : List Formula → Formula
  | [] => .tt
  | [φ] => φ
  | φ :: φs => .and φ (allOf φs)

/-- A disjunction of a list (`ff` for none). -/
def anyOf : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: φs => .or φ (anyOf φs)

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- t1 + t2: a zone sign of kind hazardous_place, not marking a zone's end, whose conditions hold
    for s, governs a travel region s's footprint overlaps (the designated place). -/
def designatedPlace : Formula :=
  .existsDevice (.lit "zone_sign") "z" (allOf
    [ .atom "dev_zone_sign_kind" [.var "z", .lit "hazardous_place"] []
    , .not (.atom "dev_zone_sign_end" [.var "z"] [])
    , .derived "prim_conditions_hold" [.var "z", vS] []
    , .existsRegion (.lit "travel_region") "r"
        (.and (.atom "dev_governs" [.var "z", .var "r"] []) (.atom "rel_occupies" [vS, .var "r"] [])) ])

/-- Applicability: t1 (trigger): When official traffic-control devices are erected at hazardous or congested places; t2 (trigger): in any such designated place; s1: the subject. -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] []) designatedPlace

/-- o1: the halt — "complete cessation from movement" within the speed tolerance. -/
def halted : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- DEF-NRS-484A-260 exception: conflict with other traffic — a member of traffic other than s in
    s's path ahead within the queue standstill gap, or approaching s within the conflict horizon to a
    closest-approach centre distance below the conflict clearance. -/
def conflictWithTraffic : Formula :=
  .existsUser "o" (allOf
    [ .not (.same (.var "o") vS)
    , .atom "ru_aggregate" [.var "o", .lit "DEF-NRS-484A-285::traffic"] []
    , .or
        (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "o"] [])
              (.cmp (.measure "rel_surface_gap" [vS, .var "o"]) .le pQueueStandstillGap))
        (.and (.derived "prim_closest_approach_within" [vS, .var "o"] [pConflictHorizon])
              (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "o"] [pConflictHorizon]) .lt pConflictClearance)) ])

/-- DEF-NRS-484A-260 exception: direction of a police officer — a police_officer direction with
    indication stop governs a travel region s occupies. -/
def officerDirection : Formula :=
  .existsDevice (.lit "human_direction") "h" (allOf
    [ .atom "dev_human_direction_role" [.var "h", .lit "police_officer"] []
    , .atom "dev_human_direction_indication" [.var "h", .lit "stop"] []
    , .existsRegion (.lit "travel_region") "q"
        (.and (.atom "dev_governs" [.var "h", .var "q"] []) (.atom "rel_occupies" [vS, .var "q"] [])) ])

/-- A signal head `g` displaying a halting indication. -/
def showsHalt (g : String) : Formula :=
  anyOf ([ "circular_red", "flashing_red", "circular_yellow",
           "red_arrow(left)", "red_arrow(right)", "red_arrow(straight)", "red_arrow(u_turn)" ].map
    fun i => Formula.atom "dev_traffic_signal_shows" [.var g, .lit i] [])

/-- A stop sign, or a signal head displaying a halting indication, governs carrier `c`. -/
def haltDeviceGoverns (c : String) : Formula :=
  .or
    (.existsDevice (.lit "stop_sign") "g" (.atom "dev_governs" [.var "g", .var c] []))
    (.existsDevice (.lit "traffic_signal") "k"
      (.and (.atom "dev_governs" [.var "k", .var c] []) (showsHalt "k")))

/-- s's body within the stop-point tolerance of a stop line or crosswalk recorded as marking
    carrier `c`'s entrance, or of intersection `i` where the carrier's marks are observed and none
    is recorded. -/
def atStopPoint (c i : String) : Formula :=
  anyOf
    [ .existsRegion (.lit "stop_line") "l"
        (.and (.atom "st_entrance_of" [.var "l", .var c] [])
              (.cmp (.measure "st_region_geometry_distance" [vS, .var "l"]) .le pStopPointTolerance))
    , .existsRegion (.lit "crosswalk") "w"
        (.and (.atom "st_entrance_of" [.var "w", .var c] [])
              (.cmp (.measure "st_region_geometry_distance" [vS, .var "w"]) .le pStopPointTolerance))
    , allOf
        [ .forallRegion (.lit "stop_line") "l2" (.not (.atom "st_entrance_of" [.var "l2", .var c] []))
        , .forallRegion (.lit "crosswalk") "w2" (.not (.atom "st_entrance_of" [.var "w2", .var c] []))
        , .cmp (.measure "st_region_geometry_distance" [vS, .var i]) .le pStopPointTolerance ] ]

/-- DEF-NRS-484A-260 exception: compliance with an official traffic-control device — s overlaps an
    approach carrier into an intersection that a stop sign or a halting signal governs, overlaps no
    part of that intersection, and is at the carrier's stop point. -/
def approachThrough (kind : String) (guard : Bool) : Formula :=
  .existsRegion (.lit kind) "c" (.and
    (.atom "rel_occupies" [vS, .var "c"] [])
    (.existsRegion (.lit "intersection") "i" (allOf
      ([ .atom "st_lane_enters" [.var "c", .var "i"] [] ] ++
       (if guard then
          [ Formula.not (.existsRegion (.lit "lane") "n"
              (.and (.atom "rel_occupies" [vS, .var "n"] []) (.atom "st_lane_enters" [.var "n", .var "i"] []))) ]
        else []) ++
      [ .not (.atom "rel_occupies" [vS, .var "i"] [])
      , haltDeviceGoverns "c"
      , atStopPoint "c" "i" ]))))

/-- The approach carriers, lane first (st.lane_enters): a lane s occupies that enters the
    intersection, or a carrier of another travel-region kind that enters it while no lane s occupies
    enters it. -/
def deviceHalt : Formula :=
  .or (approachThrough "lane" false) (approachThrough "travel_region" true)

/-- Obligation: o1 (obligation): shall not stop, stand or park — s is not at rest, or an exception
    of DEF-NRS-484A-260 holds. -/
def obligation : Formula :=
  anyOf [ .not halted, conflictWithTraffic, officerDirection, deviceHalt ]

def rule : Rule :=
  { id := "NRS_484B_500"
    laws := ["NRS-484B-500"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    purposes := [.standingOrParking]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_500
