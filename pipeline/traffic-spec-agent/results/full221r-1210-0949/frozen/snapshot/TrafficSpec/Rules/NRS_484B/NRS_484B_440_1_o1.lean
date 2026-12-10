/-
  NRS_484B_440_1_o1 — NRS-484B-440-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    a1 (boilerplate): 1.
    a2 (condition): Upon any highway
    a3 (condition): outside of a business or residence district
    a4 (subject): no person
    a5 (obligation): shall stop, park or leave standing
    a6 (subject): any vehicle
    a7 (condition): whether attended or unattended
    a8 (condition): upon the paved or main-traveled part of the highway
    a9 (standard): when it is practicable to stop, park or so leave such vehicle off such part of the highway
    a10 (boilerplate): but in every event
    a11 (sibling): an unobstructed width of the highway opposite a standing vehicle shall be left
    a12 (sibling): for the free passage of other vehicles
    a13 (sibling): and a clear view of such stopped vehicles shall be available from a distance of 200 feet in each direction
    a14 (sibling): upon such highway
    a15 (boilerplate): 2.
    a16 (exception): This section shall not apply to the driver of any vehicle which is disabled while on the paved or main-traveled portion of a highway
    a17 (exception): in such manner and to such extent that it is impossible to avoid stopping and temporarily leaving such disabled vehicle in such position

  Elements (span → atoms, derived):
    a2: atoms ['rel.occupies', 'st.highway'], derived []
    a4: atoms ['ru.subject'], derived []
    a5: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'rel.surface_gap', 'prim.closest_approach_within', 'prim.closest_approach_distance', 'dev.human_direction', 'dev.governs', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.travel_region', 'st.stop_line', 'st.crosswalk', 'st.entrance_of', 'st.region_geometry', 'st.intersection', 'st.lane_enters'], derived ['drv.motion.at_rest', 'drv.interaction.in_path_ahead']
    a6: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    a8: atoms ['rel.occupies', 'st.roadway', 'st.on_way'], derived []
    a16: atoms ['ru.disabled', 'rel.occupies', 'st.roadway', 'st.on_way', 'st.highway'], derived []
    a17: atoms ['ru.disabled'], derived []

  How each is written:
    class (a6): ru_aggregate s DEF-NRS-484A-320::vehicle.
    a4: ru_subject s, conjoined into the applicability.
    a2 + a8: some highway h that s occupies, and some roadway r s occupies lying on h (st_on_way r h).
    a3: the assumption read false (the scene is outside the districts).
    a16/a17 (lifts_duty): negated in the applicability: s recorded disabled (ru_disabled) while it
      occupies a roadway lying on a highway. It speaks of the road user, so it is not repeated in the
      obligation.
    a5: the halt is drv.motion.at_rest (p.halt_speed_tolerance); the DEF-NRS-484A-260 exceptions are a
      disjunction that removes the halt from the duty: (i) another road user o of the traffic
      aggregate in s's path ahead (drv.interaction.in_path_ahead) with body gap <= queue gap, or whose
      centre approaches s's within the horizon (prim.closest_approach_within) to a centre distance
      below the clearance; (ii) a human direction, role police_officer, indication stop, governing a
      travel region s occupies; (iii) a stop sign, or a signal head showing circular_red,
      flashing_red or red_arrow(any direction), governing a travel region c s occupies, s overlapping
      neither an intersection c enters nor a crosswalk marking c's entrance, and within
      p.stop_point_tolerance of a stop line or crosswalk marking c's entrance or of the intersection
      c enters. The carrier c ranges over every travel region s occupies, as the record states; no
      lane-first guard is added (st.lane is not claimed), and a carrier no device governs decides
      the conjunct false whatever its entry record.
    a9 (operationalization): some shoulder lying on the selected highway h (the applicability's
      whole selection of h, written again) within p.offroad_refuge_reach of s's body
      (st_region_geometry_distance).
    The obligation: not (at rest, no exception, a shoulder at hand).
    a7: residue (no halt excluded).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_440_1_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pOffroadRefugeReach : Term := .param "p.offroad_refuge_reach"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

def vO : Arg := .var "o"
def vH : Arg := .var "h"
def vR : Arg := .var "r"
def vSh : Arg := .var "sh"
def vC : Arg := .var "c"
def vD : Arg := .var "d"
def vI : Arg := .var "i"
def vW : Arg := .var "w"
def vL : Arg := .var "l"

def occ (x r : Arg) : Formula := .atom "rel_occupies" [x, r] []
def onWay (r w : Arg) : Formula := .atom "st_on_way" [r, w] []
def dist (x r : Arg) : Term := .measure "st_region_geometry_distance" [x, r]
def governs (d r : Arg) : Formula := .atom "dev_governs" [d, r] []
def entranceOf (l c : Arg) : Formula := .atom "st_entrance_of" [l, c] []
def laneEnters (c i : Arg) : Formula := .atom "st_lane_enters" [c, i] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- a2 + a8: s's footprint on a highway h and on a roadway lying on h. -/
def onRoadwayOf (h : Arg) (r : String) : Formula :=
  .and (occ vS h) (.existsRegion (.lit "roadway") r (.and (occ vS (.var r)) (onWay (.var r) h)))

/-- a16/a17: s recorded disabled while its footprint overlaps a roadway lying on a highway. -/
def disabledOnRoadway : Formula :=
  .and (.atom "ru_disabled" [vS] [])
    (.existsRegion (.lit "highway") "h2"
      (.existsRegion (.lit "roadway") "r2" (.and (occ vS (.var "r2")) (onWay (.var "r2") (.var "h2")))))

/-- Applicability: a2 (condition): Upon any highway; a3 (condition): outside of a business or residence district; a7 (condition): whether attended or unattended; a8 (condition): upon the paved or main-traveled part of the highway; a16 (exception, lifts_duty: negated): This section shall not apply to the driver of any vehicle which is disabled while on the paved or main-traveled portion of a highway; a17 (exception, lifts_duty: negated): in such manner and to such extent that it is impossible to avoid stopping and temporarily leaving such disabled vehicle in such position -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.and (.existsRegion (.lit "highway") "h" (onRoadwayOf vH "r"))
      (.and (.not (.asm "asm.in_business_or_residence_district"))
        (.not disabledOnRoadway)))

/-- a5: the halt (DEF-NRS-484A-255 via drv.motion.at_rest). -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- a5, DEF-NRS-484A-260 exception (i): a halt to avoid conflict with other traffic. -/
def conflictExcepted : Formula :=
  .existsUser "o"
    (.and (.not (.same vO vS))
      (.and (.atom "ru_aggregate" [vO, .lit "DEF-NRS-484A-285::traffic"] [])
        (.or
          (.and (.derived "drv_interaction_in_path_ahead" [vS, vO] [])
            (.cmp (.measure "rel_surface_gap" [vS, vO]) .le pQueueStandstillGap))
          (.and (.derived "prim_closest_approach_within" [vS, vO] [pConflictHorizon])
            (.cmp (.quantity "prim_closest_approach_distance" [vS, vO] [pConflictHorizon]) .lt pConflictClearance)))))

/-- a5, DEF-NRS-484A-260 exception (ii): a police officer's direction to stop governing a travel
    region s occupies. -/
def officerExcepted : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [vD, .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [vD, .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "c" (.and (governs vD vC) (occ vS vC)))))

/-- A traffic signal head displaying a red indication that requires a halt. -/
def redShown (d : Arg) : Formula :=
  let shows (k : String) : Formula := .atom "dev_traffic_signal_shows" [d, .lit k] []
  .or (shows "circular_red")
    (.or (shows "flashing_red")
      (.or (shows "red_arrow(left)")
        (.or (shows "red_arrow(right)")
          (.or (shows "red_arrow(straight)") (shows "red_arrow(u_turn)")))))

/-- a5, DEF-NRS-484A-260 exception (iii): a halt at the stopping point a stop sign or a red signal
    governing a travel region c s occupies requires. -/
def deviceExcepted : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (occ vS vC)
      (.and
        (.or (.existsDevice (.lit "stop_sign") "d" (governs vD vC))
          (.existsDevice (.lit "traffic_signal") "d" (.and (governs vD vC) (redShown vD))))
        (.and (.not (.existsRegion (.lit "intersection") "i" (.and (laneEnters vC vI) (occ vS vI))))
          (.and (.not (.existsRegion (.lit "crosswalk") "w" (.and (entranceOf vW vC) (occ vS vW))))
            (.or (.existsRegion (.lit "stop_line") "l"
                    (.and (entranceOf vL vC) (.cmp (dist vS vL) .le pStopPointTolerance)))
              (.or (.existsRegion (.lit "crosswalk") "w"
                      (.and (entranceOf vW vC) (.cmp (dist vS vW) .le pStopPointTolerance)))
                (.existsRegion (.lit "intersection") "i"
                  (.and (laneEnters vC vI) (.cmp (dist vS vI) .le pStopPointTolerance)))))))))

/-- a9 (operationalization): a shoulder lying on the highway s's roadway lies on, within
    p.offroad_refuge_reach of s's body. The highway is selected again as the applicability selects it. -/
def refugeAtHand : Formula :=
  .existsRegion (.lit "highway") "h"
    (.and (onRoadwayOf vH "r")
      (.existsRegion (.lit "shoulder") "sh"
        (.and (onWay vSh vH) (.cmp (dist vS vSh) .le pOffroadRefugeReach))))

/-- Obligation: a5 (obligation): shall stop, park or leave standing; a9 (standard): when it is practicable to stop, park or so leave such vehicle off such part of the highway -/
def obligation : Formula :=
  .not (.and atRest
    (.and (.not (.or conflictExcepted (.or officerExcepted deviceExcepted))) refugeAtHand))

def rule : Rule :=
  { id := "NRS_484B_440_1_o1"
    laws := ["NRS-484B-440-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := ["asm.in_business_or_residence_district"]
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "when it is practicable to stop, park or so leave such vehicle off such part of the highway"
          concepts := ["st.on_way", "st.region_geometry", "st.shoulder"]
          params := ["p.offroad_refuge_reach"]
          convention := "Halting off the roadway is practicable where a place off it is at hand: a shoulder (st.shoulder, 'the part of the highway beside the roadway not intended for vehicular traffic') lying on the same highway (st.on_way) lies within p.offroad_refuge_reach of s's body (st.region_geometry distance), the reach of the catalogue's convention: about one lane width, the lateral move a driver makes to leave the traveled way."
          surrogate := false } ]
    residues := ["'whether attended or unattended' excludes no halt: the duty is the same whether or not a person is in or with the vehicle"]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_440_1_o1
