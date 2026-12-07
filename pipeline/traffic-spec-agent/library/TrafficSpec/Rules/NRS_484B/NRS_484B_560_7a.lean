/-
  NRS_484B_560_7a — NRS-484B-560-7a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    z1 (boilerplate): 7.
    z2 (subject): It is unlawful for the driver of any vehicle:
    z3 (boilerplate): (a)
    z4 (trigger): When crossing at grade any track or tracks of a railroad,
    z5 (obligation): to fail to completely cross the track or tracks without stopping
    z6 (condition): due to insufficient:
    z7 (condition): (1) Space for the vehicle on the opposite side of the railroad crossing;
    z8 (boilerplate): or
    z9 (condition): (2) Undercarriage clearance of the vehicle;
    z10 (boilerplate): or
    z11 (definitional): 8. As used in this section, “completely cross” means to travel across a railroad track or tracks in such a manner that the trailing end of the vehicle is 15 feet or more past the nearest rail of the railroad track or tracks.

  Elements (span → atoms, derived):
    z2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    z4: atoms ['st.railway_crossing', 'st.region_geometry', 'rel.occupies'], derived []
    z5: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'prim.closest_approach_within', 'prim.closest_approach_distance', 'dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region', 'st.intersection', 'dev.stop_sign', 'dev.traffic_signal'], derived ['drv.motion.at_rest', 'drv.position.halted_short_of_entrance_mark']
    z6: atoms [], derived ['drv.motion.at_rest']
    z7: atoms ['rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived ['drv.interaction.in_path_ahead']
    z9: atoms ['kin.throttle'], derived ['drv.motion.at_rest']
    z11: atoms ['st.railway_crossing', 'st.region_geometry'], derived []

  Literals the text states (each written through its Units constructor):
    z11: 15 ft — 15 feet

  No magnitude below is this file's own: parameters name the reading, literals are the text's.

  How each span is written:
    z2: the class of s is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    z4/z11: applicability: some region r of kind railway_crossing with
      `st_railway_crossing_kind r railroad`, and `since (ground distance s–r < 15 ft) (rel_occupies s r)`:
      s's footprint overlapped the crossing (ground distance zero) at some observation, and the
      ground distance (`st_region_geometry_distance`) has stayed below the literal 15 ft since.
      Once it reaches 15 ft s has completely crossed and the rule no longer applies.
    z5/z6: obligation `(at rest ∧ cause) → excuse`; at rest is `drv_motion_at_rest s
      p.halt_speed_tolerance`. The excuses are written as the record lists them:
      conflict (`prim_closest_approach_within` within p.conflict_horizon and
      `prim_closest_approach_distance` below p.conflict_clearance, for a road user of
      DEF-NRS-484A-285::traffic other than s); police stop direction (a `human_direction` device
      of role police_officer, indication stop, governing a travel region s occupies); stop sign or
      red signal (`drv_position_halted_short_of_entrance_mark s c x` over intersections x and
      travel regions c, with a stop sign, or a signal head showing circular_red, red_arrow of any
      of the four directions, or flashing_red, governing c).
    z7: a road user u of traffic other than s with `drv_interaction_in_path_ahead s u` and
      `rel_surface_gap s u ≤ p.queue_standstill_gap`.
    z9: `kin_throttle s > p.throttle_resolution` (s's being at rest is the shared conjunct).
  No reading of this file's own: every choice above is the record's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_560_7a

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"
def pThrottleResolution : Term := .param "p.throttle_resolution"

def zeroMetres : Term := .lit Q.zero .metre

/-- z11: the text's literal, 15 feet, through its Units constructor. -/
def fifteenFeet : Term := .lit (Units.feet 15) .metre

/-- Class of `s` (z2): ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Membership of a road user in DEF-NRS-484A-285::traffic (z5, z7). -/
def traffic (u : String) : Formula := .atom "ru_aggregate" [.var u, .lit "DEF-NRS-484A-285::traffic"] []

/-- The ground distance between s's body and the crossing `r` (st.region_geometry). -/
def distToCrossing : Term := .measure "st_region_geometry_distance" [vS, .var "r"]

/-- Applicability (z4, z11): some railway crossing r of kind railroad such that s's body has stayed
    closer than 15 ft to it since the last observation at which s's footprint overlapped it: s has
    entered the crossing at grade and not yet completely crossed it. -/
def applicability : Formula :=
  .existsRegion (.lit "railway_crossing") "r"
    (.and (.atom "st_railway_crossing_kind" [.var "r", .lit "railroad"] [])
      (.since (.cmp distToCrossing .lt fifteenFeet)
              (.atom "rel_occupies" [vS, .var "r"] [])))

/-- z5/z6/z9: s at rest (DEF-NRS-484A-260 'stopping'). -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- z7: insufficient space on the opposite side — a road user of traffic other than s in s's path
    ahead, its body within the standstill gap of s's. -/
def queuedAhead : Formula :=
  .existsUser "u"
    (.and (.not (.same (.var "u") vS))
      (.and (traffic "u")
        (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "u"] [])
          (.cmp (.measure "rel_surface_gap" [vS, .var "u"]) .le pQueueStandstillGap))))

/-- z9: insufficient undercarriage clearance — propulsion demanded (with s at rest, `atRest`). -/
def throttleDemanded : Formula :=
  .cmp (.measure "kin_throttle" [vS]) .gt pThrottleResolution

/-- z6: the halt is due to z7 or z9. -/
def cause : Formula := .or queuedAhead throttleDemanded

/-- z5 exception (DEF-NRS-484A-260): necessary to avoid conflict with other traffic — a road user of
    traffic other than s approaching s within the conflict horizon to a closest-approach centre
    distance below the conflict clearance. -/
def conflict : Formula :=
  .existsUser "v"
    (.and (.not (.same (.var "v") vS))
      (.and (traffic "v")
        (.and (.derived "prim_closest_approach_within" [vS, .var "v"] [pConflictHorizon])
          (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "v"] [pConflictHorizon])
            .lt pConflictClearance))))

/-- z5 exception: in compliance with the directions of a police officer — a human direction of role
    police_officer showing stop governs a travel region s's footprint overlaps. -/
def policeStop : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [.var "d", .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "g"
          (.and (.atom "dev_governs" [.var "d", .var "g"] [])
                (.atom "rel_occupies" [vS, .var "g"] [])))))

/-- A traffic signal head `f` displaying a red indication: circular red, a red arrow of any
    direction, or flashing red. -/
def showsRed (f : String) : Formula :=
  let shows (i : String) : Formula := .atom "dev_traffic_signal_shows" [.var f, .lit i] []
  .or (shows "circular_red")
    (.or (shows "red_arrow(left)")
      (.or (shows "red_arrow(right)")
        (.or (shows "red_arrow(straight)")
          (.or (shows "red_arrow(u_turn)") (shows "flashing_red")))))

/-- z5 exception: in compliance with an official traffic-control device — s at rest at the stopping
    place of an approach carrier c into an intersection x where a stop sign, or a traffic signal
    head displaying red, governs c. -/
def deviceStop : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.existsRegion (.lit "travel_region") "c"
      (.and (.derived "drv_position_halted_short_of_entrance_mark" [vS, .var "c", .var "x"]
              [pHaltSpeedTolerance, pStopPointTolerance])
        (.or (.existsDevice (.lit "stop_sign") "e" (.atom "dev_governs" [.var "e", .var "c"] []))
             (.existsDevice (.lit "traffic_signal") "f"
               (.and (.atom "dev_governs" [.var "f", .var "c"] []) (showsRed "f"))))))

/-- Obligation (z5, z6, z7, z9): violated where s is at rest, the halt is due to insufficient space
    or clearance, and no exception of the definition of stopping holds. -/
def obligation : Formula :=
  .implies (.and atRest cause) (.or conflict (.or policeStop deviceStop))

def rule : Rule :=
  { id := "NRS_484B_560_7a"
    laws := ["NRS-484B-560-7a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_560_7a
