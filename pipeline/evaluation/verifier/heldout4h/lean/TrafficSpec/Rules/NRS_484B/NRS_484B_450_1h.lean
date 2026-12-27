/-
  NRS_484B_450_1h — NRS-484B-450-1h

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
    s10 (boilerplate): (h)
    s11 (condition): Between a safety zone and the adjacent curb
    s12 (condition): or within 30 feet of points on the curb immediately opposite the ends of a safety zone

  Elements (span → atoms, derived):
    s2: atoms ['ru.subject'], derived []
    s3: atoms [], derived ['drv.motion.at_rest']
    s4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s5: atoms ['prim.closest_approach_distance', 'prim.closest_approach_within', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived ['drv.interaction.in_path_ahead']
    s7: atoms ['dev.governs', 'dev.human_direction', 'rel.occupies', 'st.travel_region'], derived []
    s8: atoms ['dev.governs', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'st.lane_enters', 'st.region_geometry', 'st.stop_line', 'st.travel_region'], derived []
    s11: atoms ['st.safety_zone', 'st.road_edge', 'st.centre_line', 'st.highway', 'st.on_way', 'prim.region_lateral_offset', 'prim.region_gap_along', 'rel.occupies', 'st.travel_region', 'st.lane', 'st.region_geometry'], derived []
    s12: atoms ['st.safety_zone', 'st.road_edge', 'st.centre_line', 'st.highway', 'st.on_way', 'prim.region_lateral_offset', 'prim.region_gap_along', 'rel.occupies', 'st.travel_region', 'st.lane', 'st.region_geometry'], derived []

  Literals the text states (each written through its Units constructor):
    s12: 30 ft — 30 feet

  No magnitude below is this file's own: parameters name the reading, literals are the text's.

  How each span is written:
    s4: the binder class, `ru_aggregate s DEF-NRS-484A-320::vehicle`.
    s2: `ru_subject s` in the applicability.
    s11/s12: some highway h s occupies; a safety zone z and a road edge e on h (`st_on_way`); no
      centre line on h whose lateral offset from s lies strictly between z's and e's (the adjacent
      curb); and for a carrier c s occupies — a lane, or, only where s occupies no lane, any travel
      region — either (i) gap along c to z is zero and z, e have lateral offsets of opposite strict
      sign, or (ii) gap a along c to z is positive and a·a + d·d ≤ (30 ft)², d = ground distance
      from s's body to e. Opposite signs are written as two strict sign pairs.
    s3: `drv_motion_at_rest s p.halt_speed_tolerance`, negated as the duty.
    s5: some other road user u of DEF-NRS-484A-285::traffic with (in_path_ahead s u and surface
      gap ≤ p.queue_standstill_gap) or (closest approach within p.conflict_horizon and closest
      approach distance < p.conflict_clearance).
    s6: `requiredBy .halt "s"` (the node's rule_sets).
    s7: a human_direction device with role police_officer and indication stop governing a travel
      region s occupies.
    s8: an intersection x s does not occupy; an approach carrier c s occupies entering x (a lane, or
      another travel region only where no occupied lane enters x — the st.lane_enters guard); a stop
      sign, or a traffic signal showing circular_red, flashing_red or red_arrow(any direction),
      governs c; and s's ground distance to a stop line or crosswalk recorded as marking c's
      entrance, or to x, is at most p.stop_point_tolerance.
    Exceptions s5–s8 are meets_duty: joined to the duty by `.or`.
  No reading of my own is added (no narrowings).
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_450_1h

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- s12: the literal 30 feet. -/
def thirtyFeet : Term := .lit (Units.feet 30) .metre

/-- Helpers: a variable, occupancy, the way a region lies on, device governance. -/
def v (n : String) : Arg := .var n
def occ (x r : String) : Formula := .atom "rel_occupies" [v x, v r] []
def onWay (r w : String) : Formula := .atom "st_on_way" [v r, v w] []
def governs (d r : String) : Formula := .atom "dev_governs" [v d, v r] []
def lt (a b : Term) : Formula := .cmp a .lt b
def le (a b : Term) : Formula := .cmp a .le b

/-- The signed lateral offset (left positive) of region `r` from s's reference point. -/
def latOff (r : String) : Term := .quantity "prim_region_lateral_offset" [vS, v r] []
/-- The gap between s's body and region `r` along carrier `c`'s designated direction. -/
def gapAlong (r c : String) : Term := .quantity "prim_region_gap_along" [vS, v r, v c] []
/-- The ground distance between s's body outline and region `r`. -/
def distTo (r : String) : Term := .measure "st_region_geometry_distance" [vS, v r]

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s11 / s12, on carrier `c`: (i) s abreast zone `z` along `c` with `z` and edge `e` on opposite
    sides of s's reference point; (ii) s beyond an end of `z` along `c` by `a`, and
    `a² + d² ≤ (30 ft)²`, `d` the ground distance between s's body and `e`. -/
def placeOn (c : String) : Formula :=
  .or
    (.and (.cmp (gapAlong "z" c) .eq zeroMetres)
      (.or (.and (lt (latOff "z") zeroMetres) (lt zeroMetres (latOff "e")))
           (.and (lt zeroMetres (latOff "z")) (lt (latOff "e") zeroMetres))))
    (.and (lt zeroMetres (gapAlong "z" c))
      (le (.add (.mul (gapAlong "z" c) (gapAlong "z" c)) (.mul (distTo "e") (distTo "e")))
          (.mul thirtyFeet thirtyFeet)))

/-- The carrier s's footprint overlaps: a lane, or where it overlaps no lane another travel region. -/
def onCarrier : Formula :=
  .or (.existsRegion (.lit "lane") "c" (.and (occ "s" "c") (placeOn "c")))
      (.and (.not (.existsRegion (.lit "lane") "l" (occ "s" "l")))
            (.existsRegion (.lit "travel_region") "c" (.and (occ "s" "c") (placeOn "c"))))

/-- "the adjacent curb": no centre line lying on `h` has a lateral offset from s strictly between
    those of zone `z` and edge `e`. -/
def noCentreLineBetween : Formula :=
  .not (.existsRegion (.lit "centre_line") "k"
    (.and (onWay "k" "h")
      (.or (.and (lt (latOff "z") (latOff "k")) (lt (latOff "k") (latOff "e")))
           (.and (lt (latOff "e") (latOff "k")) (lt (latOff "k") (latOff "z"))))))

/-- Applicability: s11 (condition): Between a safety zone and the adjacent curb; s12 (condition): or within 30 feet of points on the curb immediately opposite the ends of a safety zone -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.existsRegion (.lit "highway") "h" (.and (occ "s" "h")
      (.existsRegion (.lit "safety_zone") "z" (.and (onWay "z" "h")
        (.existsRegion (.lit "road_edge") "e" (.and (onWay "e" "h")
          (.and noCentreLineBetween onCarrier)))))))

/-- s3: s at rest (DEF-NRS-484A-260 "any halting"). -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- s5: some other road user of the traffic aggregate holds s in place ahead, or is on a
    conflicting course. -/
def excConflict : Formula :=
  .existsUser "u" (.and (.not (.same (v "u") vS))
    (.and (.atom "ru_aggregate" [v "u", .lit "DEF-NRS-484A-285::traffic"] [])
      (.or (.and (.derived "drv_interaction_in_path_ahead" [vS, v "u"] [])
                 (le (.measure "rel_surface_gap" [vS, v "u"]) pQueueStandstillGap))
           (.and (.derived "prim_closest_approach_within" [vS, v "u"] [pConflictHorizon])
                 (lt (.quantity "prim_closest_approach_distance" [vS, v "u"] [pConflictHorizon])
                     pConflictClearance)))))

/-- s6: some rule of the library requires s to halt here. -/
def excLaw : Formula := .requiredBy .halt "s"

/-- s7: a police officer's stop direction governs a travel region s occupies. -/
def excPolice : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [v "d", .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [v "d", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "r" (.and (occ "s" "r") (governs "d" "r")))))

/-- s8: a red display of signal head `g`. -/
def redShown (g : String) : Formula :=
  let shows (i : String) : Formula := .atom "dev_traffic_signal_shows" [v g, .lit i] []
  .or (shows "circular_red")
    (.or (shows "flashing_red")
      (.or (shows "red_arrow(left)")
        (.or (shows "red_arrow(right)")
          (.or (shows "red_arrow(straight)") (shows "red_arrow(u_turn)")))))

/-- s8, through carrier `c` entering intersection `x`: a stop sign or a red signal governs `c`, and
    s's body is within the stop-point tolerance of a stop line or crosswalk marking `c`'s entrance,
    or of `x`. -/
def deviceHaltOn (c x : String) : Formula :=
  .and (occ "s" c)
    (.and (.atom "st_lane_enters" [v c, v x] [])
      (.and
        (.or (.existsDevice (.lit "stop_sign") "g" (governs "g" c))
             (.existsDevice (.lit "traffic_signal") "g" (.and (governs "g" c) (redShown "g"))))
        (.or (.existsRegion (.lit "stop_line") "m"
                (.and (.atom "st_entrance_of" [v "m", v c] []) (le (distTo "m") pStopPointTolerance)))
          (.or (.existsRegion (.lit "crosswalk") "w"
                  (.and (.atom "st_entrance_of" [v "w", v c] []) (le (distTo "w") pStopPointTolerance)))
               (le (distTo x) pStopPointTolerance)))))

/-- s8: the approach carrier is a lane s occupies that enters `x`, or another travel region only
    where no lane s occupies enters `x`; s outside `x`. -/
def excDevice : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.and (.not (occ "s" "x"))
      (.or (.existsRegion (.lit "lane") "c" (deviceHaltOn "c" "x"))
           (.and (.not (.existsRegion (.lit "lane") "l"
                    (.and (occ "s" "l") (.atom "st_lane_enters" [v "l", v "x"] []))))
                 (.existsRegion (.lit "travel_region") "c" (deviceHaltOn "c" "x")))))

/-- Obligation: s3 (obligation): shall not stop, stand or park; s5 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; s6 (exception, meets_duty: beside the duty): or in compliance with law; s7 (exception, meets_duty: beside the duty): or the directions of a police officer; s8 (exception, meets_duty: beside the duty): or official traffic-control device -/
def obligation : Formula :=
  .or (.not atRest) (.or excConflict (.or excLaw (.or excPolice excDevice)))

def rule : Rule :=
  { id := "NRS_484B_450_1h"
    laws := ["NRS-484B-450-1h"]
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

end TrafficSpec.Rules.NRS_484B_450_1h
