/-
  NRS_484B_450_1d — NRS-484B-450-1d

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
    s10 (boilerplate): (d)
    s11 (condition): Within 15 feet of a fire hydrant
    s12 (condition): in a place where parallel parking is permitted
    s13 (condition): or within 20 feet of a fire hydrant
    s14 (condition): if angle parking is permitted
    s15 (condition): and a local ordinance requires the greater distance

  Elements (span → atoms, derived):
    s2: atoms ['ru.subject'], derived []
    s3: atoms [], derived ['drv.motion.at_rest']
    s4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s5: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'rel.surface_gap', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.interaction.in_path_ahead']
    s7: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    s8: atoms ['dev.governs', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.travel_region', 'st.stop_line', 'st.crosswalk', 'st.entrance_of', 'st.region_geometry', 'st.intersection', 'st.lane_enters'], derived []
    s11: atoms ['st.fire_hydrant', 'st.region_geometry'], derived []
    s12: atoms ['dev.regulatory_sign', 'dev.governs', 'dev.governs_parking_space', 'prim.conditions_hold', 'rel.occupies', 'st.parking_space', 'st.curb_zone', 'st.travel_region'], derived []
    s13: atoms ['st.fire_hydrant', 'st.region_geometry'], derived []
    s14: atoms ['dev.regulatory_sign', 'dev.governs_parking_space', 'prim.conditions_hold', 'rel.occupies', 'st.parking_space'], derived []

  Literals the text states (each written through its Units constructor):
    s11: 15 ft — 15 feet
    s13: 20 ft — 20 feet

  No magnitude below is this file's own: parameters name the reading, literals are the text's.

  How each span is written (as the record's applicability and obligation state it; no narrowing):
    s4  class: ru_aggregate s "DEF-NRS-484A-320::vehicle".
    s2  applicability: ru_subject s.
    s11/s13  some fire_hydrant h with st_region_geometry_distance s h ≤ 15 ft / 20 ft (Units.feet).
    s12  no regulatory sign coded no_parking | no_standing | no_stopping whose conditions hold for s
         (prim_conditions_hold) governs a travel region s occupies; s occupies no curb zone of kind
         no_parking | no_stopping | fire_lane; and not s14.
    s14  some regulatory sign coded angle_parking, conditions holding for s, governs
         (dev_governs_parking_space) a parking space s occupies.
    s15  .asm "asm.local_ordinance_greater_hydrant_distance", in limb (B) only.
    s3   obligation core: ¬ drv_motion_at_rest s (p.halt_speed_tolerance).
    s5   some road user o ≠ s of DEF-NRS-484A-285::traffic with (in_path_ahead s o ∧ rel_surface_gap
         s o (the distance, no component) ≤ p.queue_standstill_gap) or (prim_closest_approach_within
         s o p.conflict_horizon ∧ prim_closest_approach_distance < p.conflict_clearance).
    s6   .requiredBy .halt "s".
    s7   a human_direction device, role police_officer, indication stop, governing a travel region s
         occupies.
    s8   a stop sign, or a traffic signal showing circular_red, red_arrow(any of the four arrow
         directions) or flashing_red, governing a travel region c s occupies; s occupies neither an
         intersection c enters nor a crosswalk marking c's entrance; and s's body lies within
         p.stop_point_tolerance of a stop line or crosswalk marking c's entrance or of the
         intersection c enters.
    s5–s8 are meets_duty: disjuncts beside ¬at_rest in the obligation.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_450_1d

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- The text's literal distances (s11, s13). -/
def fifteenFeet : Term := .lit (Units.feet 15) .metre
def twentyFeet : Term := .lit (Units.feet 20) .metre

def occ (x r : String) : Formula := .atom "rel_occupies" [.var x, .var r] []
def governs (d r : String) : Formula := .atom "dev_governs" [.var d, .var r] []
def distTo (r : String) : Term := .measure "st_region_geometry_distance" [vS, .var r]
def anyOf : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (anyOf rest)
def allOf : List Formula → Formula
  | [] => .tt
  | [φ] => φ
  | φ :: rest => .and φ (allOf rest)

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle (s4). -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s11 / s13: s's body within `bound` of some fire hydrant (ground distance, st.region_geometry). -/
def nearHydrant (bound : Term) : Formula :=
  .existsRegion (.lit "fire_hydrant") "h" (.cmp (distTo "h") .le bound)

/-- s12 / s14: an angle_parking regulatory sign whose conditions hold for s governs
    (dev.governs_parking_space) a parking space s's footprint overlaps. -/
def angleParkingPermitted : Formula :=
  .existsDevice (.lit "regulatory_sign") "a"
    (allOf
      [ .atom "dev_regulatory_sign_code" [.var "a", .lit "angle_parking"] []
      , .derived "prim_conditions_hold" [.var "a", vS] []
      , .existsRegion (.lit "parking_space") "p"
          (.and (occ "s" "p") (.atom "dev_governs_parking_space" [.var "a", .var "p"] [])) ])

/-- s12: no no_parking, no_standing or no_stopping regulatory sign whose conditions hold governs a
    travel region s's footprint overlaps. -/
def noProhibitingSign : Formula :=
  .not (.existsDevice (.lit "regulatory_sign") "d"
    (allOf
      [ anyOf
          [ .atom "dev_regulatory_sign_code" [.var "d", .lit "no_parking"] []
          , .atom "dev_regulatory_sign_code" [.var "d", .lit "no_standing"] []
          , .atom "dev_regulatory_sign_code" [.var "d", .lit "no_stopping"] [] ]
      , .derived "prim_conditions_hold" [.var "d", vS] []
      , .existsRegion (.lit "travel_region") "r" (.and (occ "s" "r") (governs "d" "r")) ]))

/-- s12: s overlaps no curb zone of kind no_parking, no_stopping or fire_lane. -/
def noProhibitingCurb : Formula :=
  .not (.existsRegion (.lit "curb_zone") "z"
    (.and (occ "s" "z")
      (anyOf
        [ .atom "st_curb_zone_kind" [.var "z", .lit "no_parking"] []
        , .atom "st_curb_zone_kind" [.var "z", .lit "no_stopping"] []
        , .atom "st_curb_zone_kind" [.var "z", .lit "fire_lane"] [] ])))

/-- s12: a place where parallel parking is permitted. -/
def parallelParkingPermitted : Formula :=
  allOf [noProhibitingSign, noProhibitingCurb, .not angleParkingPermitted]

/-- Applicability: s2 (the subject), and (A) s11 ∧ s12, or (B) s13 ∧ s14 ∧ s15. -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.or
      (.and (nearHydrant fifteenFeet) parallelParkingPermitted)
      (allOf
        [ nearHydrant twentyFeet
        , angleParkingPermitted
        , .asm "asm.local_ordinance_greater_hydrant_distance" ]))

/-- s3: s at rest (drv.motion.at_rest). -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- s5: conflict with other traffic. -/
def conflict : Formula :=
  .existsUser "o"
    (allOf
      [ .not (.same (.var "o") vS)
      , .atom "ru_aggregate" [.var "o", .lit "DEF-NRS-484A-285::traffic"] []
      , .or
          (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "o"] [])
                (.cmp (.measure "rel_surface_gap" [vS, .var "o"]) .le pQueueStandstillGap))
          (.and (.derived "prim_closest_approach_within" [vS, .var "o"] [pConflictHorizon])
                (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "o"] [pConflictHorizon])
                  .lt pConflictClearance)) ])

/-- s6: in compliance with law — some rule of the library requires s's halt here. -/
def law : Formula := .requiredBy .halt "s"

/-- s7: a police officer's stop direction governs a travel region s's footprint overlaps. -/
def police : Formula :=
  .existsDevice (.lit "human_direction") "q"
    (allOf
      [ .atom "dev_human_direction_role" [.var "q", .lit "police_officer"] []
      , .atom "dev_human_direction_indication" [.var "q", .lit "stop"] []
      , .existsRegion (.lit "travel_region") "r" (.and (occ "s" "r") (governs "q" "r")) ])

/-- s8: device `d` governs a travel region c s's footprint overlaps; s overlaps neither the
    intersection c enters nor a crosswalk marking c's entrance; s's body lies within
    p.stop_point_tolerance of a stop line or crosswalk marking c's entrance, or of the intersection
    c enters. -/
def haltPlaceFor (d : String) : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (allOf
      [ occ "s" "c"
      , governs d "c"
      , .not (.existsRegion (.lit "intersection") "i"
          (.and (.atom "st_lane_enters" [.var "c", .var "i"] []) (occ "s" "i")))
      , .not (.existsRegion (.lit "crosswalk") "w"
          (.and (.atom "st_entrance_of" [.var "w", .var "c"] []) (occ "s" "w")))
      , anyOf
          [ .existsRegion (.lit "stop_line") "l"
              (.and (.atom "st_entrance_of" [.var "l", .var "c"] [])
                    (.cmp (distTo "l") .le pStopPointTolerance))
          , .existsRegion (.lit "crosswalk") "k"
              (.and (.atom "st_entrance_of" [.var "k", .var "c"] [])
                    (.cmp (distTo "k") .le pStopPointTolerance))
          , .existsRegion (.lit "intersection") "j"
              (.and (.atom "st_lane_enters" [.var "c", .var "j"] [])
                    (.cmp (distTo "j") .le pStopPointTolerance)) ] ])

/-- s8: a stop sign, or a traffic signal head showing circular_red, a red arrow or flashing_red. -/
def device : Formula :=
  .or
    (.existsDevice (.lit "stop_sign") "d" (haltPlaceFor "d"))
    (.existsDevice (.lit "traffic_signal") "g"
      (.and
        (anyOf
          [ .atom "dev_traffic_signal_shows" [.var "g", .lit "circular_red"] []
          , .atom "dev_traffic_signal_shows" [.var "g", .lit "red_arrow(left)"] []
          , .atom "dev_traffic_signal_shows" [.var "g", .lit "red_arrow(right)"] []
          , .atom "dev_traffic_signal_shows" [.var "g", .lit "red_arrow(straight)"] []
          , .atom "dev_traffic_signal_shows" [.var "g", .lit "red_arrow(u_turn)"] []
          , .atom "dev_traffic_signal_shows" [.var "g", .lit "flashing_red"] [] ])
        (haltPlaceFor "g")))

/-- Obligation: s3 not at rest, or a meets_duty exception: s5, s6, s7, s8. -/
def obligation : Formula :=
  anyOf [.not atRest, conflict, law, police, device]

def rule : Rule :=
  { id := "NRS_484B_450_1d"
    laws := ["NRS-484B-450-1d"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := ["asm.local_ordinance_greater_hydrant_distance"]
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_450_1d
