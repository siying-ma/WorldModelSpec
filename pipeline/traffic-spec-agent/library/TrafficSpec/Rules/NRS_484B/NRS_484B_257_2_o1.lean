/-
  NRS_484B_257_2_o1 — NRS-484B-257-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    t01 (exception): Except when traffic is being controlled by a police officer
    t02 (exception): or a traffic-control signal
    t03 (boilerplate): 2.
    t04 (subject): The driver of a vehicle
    t05 (obligation): shall stop in obedience to a stop sign or yield in compliance with a yield sign
    t06 (reference): in compliance with the manner prescribed in subsection 1 [NRS-484B-257-1]
    t07 (condition): prior to entering an intersection
    t08 (condition): if a stop sign or a yield sign is erected at one or more entrances thereto
    t09 (condition): although not a part of a through highway
    t11 (sibling): and shall proceed cautiously, yielding to vehicles not so obligated to stop or yield
    t12 (sibling): and which are within the intersection
    t13 (sibling): or approaching so closely
    t14 (sibling): as to constitute an immediate hazard
    t15 (sibling): during the time such driver is moving across or within the intersection

  Elements (span → atoms, derived):
    t01: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived []
    t02: atoms ['st.intersection'], derived ['drv.control.stop_go_signal_operating']
    t04: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    t05: atoms ['dev.stop_sign', 'dev.yield_sign', 'dev.governs', 'kin.accel_longitudinal', 'st.stop_line', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'st.lane_enters', 'st.lane_direction', 'prim.region_offset_along', 'st.region_geometry', 'rel.occupies', 'st.lane', 'st.travel_region'], derived ['drv.motion.at_rest']
    t07: atoms ['rel.occupies', 'st.intersection'], derived ['drv.position.enters_region']
    t08: atoms ['dev.stop_sign', 'dev.yield_sign', 'dev.governs', 'st.lane_enters', 'st.lane', 'st.travel_region', 'st.intersection'], derived []
    t09: atoms ['st.highway', 'st.intersection'], derived ['drv.road.priority_way_at']

  No effect (span → node, reason; no formula reads it, its witnesses evaluate it beside this rule):
    t06: NRS_484B_257_1_o1 disjoint map {'s': 's'} — witnesses no_effect_1_target, no_effect_1_node
    t06: NRS_484B_257_1_o2 disjoint map {'s': 's'} — witnesses no_effect_2_target, no_effect_2_node

  How each span is written.
    t04  `ru_aggregate s "DEF-NRS-484A-320::vehicle"` (the binder's class).
    t07  the event: some intersection x (quantifier kind `intersection`) with
         `drv_position_enters_region s x`. "Having occupied, at the observation before, an approach
         carrier c" is read at the observation before the entry with the formula
         `since (rel_occupies s x) (¬ rel_occupies s x ∧ φ)`: at the entry (s in x now, not before)
         it is exactly φ at the previous observation (`atPrevious`). Core has no `previous`
         operator; this is the past-time `since` evaluated at the entry.
    t08  the approach carrier c (kind `travel_region`): `rel_occupies s c`, `st_lane_enters c x`, and
         the lanes-first guard (c is a lane, or s occupies no lane that enters x); governed by a stop
         sign or a yield sign (`dev_governs` under device quantifiers of kinds `stop_sign`,
         `yield_sign`).
    t09  no highway h (kind `highway`) has `drv_road_priority_way_at x h`.
    t01  lifts_duty, negated in the applicability: a device of kind `human_direction` with role
         police_officer governs a travel region s occupies, s being traffic
         (`ru_aggregate s "DEF-NRS-484A-285::traffic"`). It speaks of the road user, so it stays in
         the applicability alone.
    t02  lifts_duty: `drv_control_stop_go_signal_operating x`, negated. It speaks of the selected
         intersection, so it is part of x's selection and is carried, negated, wherever x is
         selected again (rule 3c), as is t09.
    t05  the obligation re-selects x (entry, no signal, no priority) and, at the observation before
         the entry, every approach carrier c governed by a sign (duty through each: `forallRegion`),
         and requires the act at the place on c:
           place: a stop line marked by pavement recorded as marking c (`st_stop_line_marked_by`,
             `st_entrance_of`); where no such line marks c, a crosswalk recorded as marking c, the
             halt counting only where s does not overlap it; where neither, x itself (c's entrance
             end at x), the halt counting only where s does not overlap x. Unobserved associations
             leave `st_entrance_of` unknown, so which place governs is unknown there.
           act at an observation: distance body→place (`st_region_geometry_distance`) at most
             p.stop_point_tolerance, not past the place (`prim_region_offset_along s P c` ≥ 0, read
             along c's direction `st.lane_direction`), and s at rest (`drv_motion_at_rest`,
             p.halt_speed_tolerance) or — where no stop sign governs c, i.e. only a yield sign does
             under the applicability — slowing (`kin_accel_longitudinal` < −p.deceleration_resolution).
           history bound: `since (¬ start) act`, read at the observation before the entry, where
             `start` is the approach start (s on c, short of the place and farther from it than
             p.stop_point_tolerance) or a previous entry of s into x. Nothing else ends the search;
             it reads only the recording.

  Narrowing chosen (declared in `narrowings`): t05 — where several pavement stop lines (or several
  crosswalks) are recorded as marking c, the act at any one of them is read as the act at the place.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_257_2_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pDecelerationResolution : Term := .param "p.deceleration_resolution"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Quantified variables: the intersection entered, the approach carrier. -/
def vX : Arg := .var "x"
def vC : Arg := .var "c"

def occ (a b : Arg) : Formula := .atom "rel_occupies" [a, b] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- t07: s enters x at this observation. -/
def entersX : Formula := .derived "drv_position_enters_region" [vS, vX] []

/-- t02: a traffic-control signal in stop-and-go operation at x. -/
def signalOperating : Formula := .derived "drv_control_stop_go_signal_operating" [vX] []

/-- t09: no highway is the way with priority at x. -/
def noPriorityWay : Formula :=
  .forallRegion (.lit "highway") "h" (.not (.derived "drv_road_priority_way_at" [vX, .var "h"] []))

/-- The selection of x: the entry, no stop-and-go signal at x (t02, negated), no through highway (t09). -/
def entrySelected : Formula := .and entersX (.and (.not signalOperating) noPriorityWay)

/-- φ at the observation before the entry into x: at the entry, `since` reaches back exactly one
    observation (s is in x now and was not before). -/
def atPrevious (φ : Formula) : Formula := .since (occ vS vX) (.and (.not (occ vS vX)) φ)

/-- t08 (and t05's carrier): c is an approach carrier of s into x, lanes first. -/
def laneGuard : Formula :=
  .or (.atom "st_lane" [vC] [])
      (.not (.existsRegion (.lit "lane") "l"
        (.and (occ vS (.var "l")) (.atom "st_lane_enters" [.var "l", vX] []))))
def approachCarrier : Formula :=
  .and (occ vS vC) (.and (.atom "st_lane_enters" [vC, vX] []) laneGuard)

def stopGoverned : Formula := .existsDevice (.lit "stop_sign") "d" (.atom "dev_governs" [.var "d", vC] [])
def yieldGoverned : Formula := .existsDevice (.lit "yield_sign") "d" (.atom "dev_governs" [.var "d", vC] [])
def signGoverned : Formula := .or stopGoverned yieldGoverned

/-- t01: traffic controlled by a police officer: such a direction governs a travel region s occupies. -/
def policeDirecting : Formula :=
  .existsDevice (.lit "human_direction") "dp"
    (.and (.atom "dev_human_direction_role" [.var "dp", .lit "police_officer"] [])
      (.and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-285::traffic"] [])
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "dev_governs" [.var "dp", .var "r"] []) (occ vS (.var "r"))))))

/-- t05: distance from s's body to the place, and the signed offset to it along c's direction. -/
def distTo (p : Arg) : Term := .measure "st_region_geometry_distance" [vS, p]
def offsetTo (p : Arg) : Term := .quantity "prim_region_offset_along" [vS, p, vC] []

/-- t05 act: at rest, or (where no stop sign governs c, only a yield sign) slowing. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]
def slowing : Formula :=
  .cmp (.measure "kin_accel_longitudinal" [vS]) .lt (.neg pDecelerationResolution)
def actMotion : Formula := .or atRest (.and (.not stopGoverned) slowing)

/-- t05 place: within the stop-point tolerance of the place and not past it; for a crosswalk or the
    intersection, not overlapping it. -/
def atPlace (p : Arg) (noOverlap : Bool) : Formula :=
  let base : Formula :=
    .and (.cmp (distTo p) .le pStopPointTolerance) (.cmp (offsetTo p) .ge zeroMetres)
  if noOverlap then .and base (.not (occ vS p)) else base

/-- The approach start (s on c, short of the place and outside its stopping zone) or a previous entry
    of s into x: where the search into the past ends. -/
def approachStart (p : Arg) : Formula :=
  .or (.and (occ vS vC)
        (.and (.cmp (offsetTo p) .gt zeroMetres) (.cmp (distTo p) .gt pStopPointTolerance)))
      entersX

/-- The act found at some observation since the approach start. -/
def search (p : Arg) (noOverlap : Bool) : Formula :=
  .since (.not (approachStart p)) (.and (atPlace p noOverlap) actMotion)

def pavementLine (l : Arg) : Formula :=
  .and (.atom "st_stop_line_marked_by" [l, .lit "pavement"] []) (.atom "st_entrance_of" [l, vC] [])
def marksCarrier (w : Arg) : Formula := .atom "st_entrance_of" [w, vC] []

/-- The place, in subsection 1's order, and the act there. -/
def duty : Formula :=
  .or (.existsRegion (.lit "stop_line") "L" (.and (pavementLine (.var "L")) (search (.var "L") false)))
      (.and (.not (.existsRegion (.lit "stop_line") "L2" (pavementLine (.var "L2"))))
            (.or (.existsRegion (.lit "crosswalk") "W" (.and (marksCarrier (.var "W")) (search (.var "W") true)))
                 (.and (.not (.existsRegion (.lit "crosswalk") "W2" (marksCarrier (.var "W2"))))
                       (search vX true))))

/-- Applicability: t01 (exception, lifts_duty: negated): Except when traffic is being controlled by a police officer; t02 (exception, lifts_duty: negated): or a traffic-control signal; t07 (condition): prior to entering an intersection; t08 (condition): if a stop sign or a yield sign is erected at one or more entrances thereto; t09 (condition): although not a part of a through highway -/
def applicability : Formula :=
  .and (.not policeDirecting)
    (.existsRegion (.lit "intersection") "x"
      (.and entrySelected
        (atPrevious (.existsRegion (.lit "travel_region") "c" (.and approachCarrier signGoverned)))))

/-- Obligation: t05 (obligation): shall stop in obedience to a stop sign or yield in compliance with a yield sign -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.implies entrySelected
      (atPrevious (.forallRegion (.lit "travel_region") "c"
        (.implies (.and approachCarrier signGoverned) duty))))

def rule : Rule :=
  { id := "NRS_484B_257_2_o1"
    laws := ["NRS-484B-257-2"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings :=
      [ { span := "t05"
          why := "Where several pavement stop lines, or several crosswalks, are recorded as marking the approach carrier, the act at any one of them is read as the act at the place."
          kind := "reading" } ]
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_257_2_o1
