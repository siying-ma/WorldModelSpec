/-
  NRS_484B_450_1b — NRS-484B-450-1b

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
    s10 (boilerplate): (b)
    s11 (condition): In front of a public or private driveway

  Elements (span → atoms, derived):
    s2: atoms ['ru.subject'], derived []
    s3: atoms [], derived ['drv.motion.at_rest']
    s4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s5: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'rel.surface_gap', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.interaction.in_path_ahead']
    s7: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    s8: atoms ['dev.governs', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.travel_region', 'st.stop_line', 'st.crosswalk', 'st.entrance_of', 'st.region_geometry', 'st.intersection', 'st.lane_enters'], derived []
    s11: atoms ['prim.region_gap_along', 'rel.occupies', 'st.driveway_or_alley_entrance', 'st.lane', 'st.travel_region', 'st.region_geometry'], derived []

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_450_1b

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pCurbsideFeatureReach : Term := .param "p.curbside_feature_reach"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written.
    s4: the class of `s` is the admitted aggregate DEF-NRS-484A-320::vehicle (`ru_aggregate`).
    s2: `ru_subject s`, conjoined into the applicability (the judged road user).
    s11: some region e of kind driveway_or_alley_entrance whose kind attribute is driveway,
        private_road or property (its private attribute is not read: "public or private"), and
        either s's footprint overlaps e (`rel_occupies`), or for some carrier c s occupies —
        a lane, or a travel region of another kind where s occupies no lane (the guard of the
        `st.lane_direction` contract) — `prim_region_gap_along s e c` is zero and the ground
        distance `st_region_geometry_distance s e` is at most p.curbside_feature_reach.
    s3: the duty is `not (drv_motion_at_rest s)` with p.halt_speed_tolerance; the four
        meets_duty exceptions are disjoined beside it.
    s5: some road user o, not s, of DEF-NRS-484A-285::traffic, either in s's path ahead
        (`drv_interaction_in_path_ahead s o`) with `rel_surface_gap s o` (the distance, no
        component selected) at most p.queue_standstill_gap, or approaching within
        p.conflict_horizon (`prim_closest_approach_within`) to a closest-approach centre distance
        below p.conflict_clearance (`prim_closest_approach_distance`).
    s6: `requiredBy .halt "s"`.
    s7: a human direction of role police_officer, indication stop, governing a travel region
        s occupies.
    s8: for a travel region c s occupies, a stop sign governing c or a traffic signal governing c
        showing circular_red, a red_arrow (any direction) or flashing_red; s overlaps neither an
        intersection c enters (`st_lane_enters c i`) nor a crosswalk marking c's entrance
        (`st_entrance_of w c`); and s's ground distance to a stop line or crosswalk marking c's
        entrance, or to the intersection c enters, is at most p.stop_point_tolerance.
  No choice beyond the record's own reading was made; no narrowing is declared.
-/

def vE : Arg := .var "e"
def vC : Arg := .var "c"

def occ (x r : Arg) : Formula := .atom "rel_occupies" [x, r] []
def governs (d r : Arg) : Formula := .atom "dev_governs" [d, r] []
def distS (r : Arg) : Term := .measure "st_region_geometry_distance" [vS, r]

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s11: the entrance kinds the clause's "public or private driveway" admits. -/
def drivewayKind : Formula :=
  .or (.atom "st_driveway_or_alley_entrance_kind" [vE, .lit "driveway"] [])
    (.or (.atom "st_driveway_or_alley_entrance_kind" [vE, .lit "private_road"] [])
      (.atom "st_driveway_or_alley_entrance_kind" [vE, .lit "property"] []))

/-- s11: s's body abreast of e along carrier c and within the curbside reach of it. -/
def abreastAlong : Formula :=
  .and (.cmp (.quantity "prim_region_gap_along" [vS, vE, vC] []) .le zeroMetres)
    (.cmp (distS vE) .le pCurbsideFeatureReach)

/-- s11: in front of e. -/
def inFront : Formula :=
  .or (occ vS vE)
    (.or (.existsRegion (.lit "lane") "c" (.and (occ vS vC) abreastAlong))
      (.existsRegion (.lit "travel_region") "c"
        (.and (occ vS vC)
          (.and (.not (.existsRegion (.lit "lane") "l" (occ vS (.var "l"))))
            abreastAlong))))

/-- Applicability: s11 (condition): In front of a public or private driveway -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.existsRegion (.lit "driveway_or_alley_entrance") "e" (.and drivewayKind inFront))

/-- s3: s at rest. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- s5: a halt necessary to avoid conflict with other traffic. -/
def conflictException : Formula :=
  let vO : Arg := .var "o"
  .existsUser "o"
    (.and (.not (.same vO vS))
      (.and (.atom "ru_aggregate" [vO, .lit "DEF-NRS-484A-285::traffic"] [])
        (.or
          (.and (.derived "drv_interaction_in_path_ahead" [vS, vO] [])
            (.cmp (.measure "rel_surface_gap" [vS, vO]) .le pQueueStandstillGap))
          (.and (.derived "prim_closest_approach_within" [vS, vO] [pConflictHorizon])
            (.cmp (.quantity "prim_closest_approach_distance" [vS, vO] [pConflictHorizon])
              .lt pConflictClearance)))))

/-- s6: a halt some rule of the library requires of s. -/
def lawException : Formula := .requiredBy .halt "s"

/-- s7: a police officer's stop direction governing a travel region s occupies. -/
def policeException : Formula :=
  let vD : Arg := .var "d"
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [vD, .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [vD, .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "r" (.and (occ vS (.var "r")) (governs vD (.var "r"))))))

/-- s8: a device directing a halt on carrier c. -/
def deviceDirectsHalt : Formula :=
  let vD : Arg := .var "d"
  .or (.existsDevice (.lit "stop_sign") "d" (governs vD vC))
    (.existsDevice (.lit "traffic_signal") "d"
      (.and (governs vD vC)
        (.or (.atom "dev_traffic_signal_shows" [vD, .lit "circular_red"] [])
          (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(left)"] [])
            (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(right)"] [])
              (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(straight)"] [])
                (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(u_turn)"] [])
                  (.atom "dev_traffic_signal_shows" [vD, .lit "flashing_red"] []))))))))

/-- s8: s overlaps neither the intersection c enters nor a crosswalk marking c's entrance. -/
def notPastMark : Formula :=
  .and
    (.not (.existsRegion (.lit "intersection") "i"
      (.and (.atom "st_lane_enters" [vC, .var "i"] []) (occ vS (.var "i")))))
    (.not (.existsRegion (.lit "crosswalk") "w"
      (.and (.atom "st_entrance_of" [.var "w", vC] []) (occ vS (.var "w")))))

/-- s8: s's body within the stop-point tolerance of the place the device fixes. -/
def atStopPoint : Formula :=
  .or (.existsRegion (.lit "stop_line") "k"
        (.and (.atom "st_entrance_of" [.var "k", vC] []) (.cmp (distS (.var "k")) .le pStopPointTolerance)))
    (.or (.existsRegion (.lit "crosswalk") "w"
        (.and (.atom "st_entrance_of" [.var "w", vC] []) (.cmp (distS (.var "w")) .le pStopPointTolerance)))
      (.existsRegion (.lit "intersection") "i"
        (.and (.atom "st_lane_enters" [vC, .var "i"] []) (.cmp (distS (.var "i")) .le pStopPointTolerance))))

/-- s8: an official traffic-control device directing the halt where s is. -/
def deviceException : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (occ vS vC) (.and deviceDirectsHalt (.and notPastMark atStopPoint)))

/-- Obligation: s3 (obligation): shall not stop, stand or park; s5 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; s6 (exception, meets_duty: beside the duty): or in compliance with law; s7 (exception, meets_duty: beside the duty): or the directions of a police officer; s8 (exception, meets_duty: beside the duty): or official traffic-control device -/
def obligation : Formula :=
  .or (.not atRest)
    (.or conflictException (.or lawException (.or policeException deviceException)))

def rule : Rule :=
  { id := "NRS_484B_450_1b"
    laws := ["NRS-484B-450-1b"]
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

end TrafficSpec.Rules.NRS_484B_450_1b
