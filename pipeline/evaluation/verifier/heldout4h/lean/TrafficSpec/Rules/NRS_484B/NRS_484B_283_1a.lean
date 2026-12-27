/-
  NRS_484B_283_1a — NRS-484B-283-1a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 1.
    s2 (reference): Except as otherwise provided in NRS 484B.287 [NRS-484B-287-1a, NRS-484B-287-1b, NRS-484B-287-1c, NRS-484B-287-1d, NRS-484B-287-1e], 484B.290 [NRS-484B-290] and 484B.350 [NRS-484B-350-1a, NRS-484B-350-1b]:
    s3 (boilerplate): (a)
    s4 (condition): When official traffic-control devices are not in place or not in operation,
    s5 (subject): the driver of a vehicle
    s6 (obligation): shall yield the right-of-way,
    s7 (standard): slowing down or stopping if need be so to yield,
    s8 (trigger): to a pedestrian crossing the highway within a crosswalk
    s9 (condition): when the pedestrian is upon the half of the highway upon which the vehicle is traveling or onto which the vehicle is turning,
    s10 (standard): or when the pedestrian is approaching so closely from the opposite half of the highway as to be in danger.
    s11 (boilerplate): 4.
    s12 (definitional): As used in this section, “half of the highway” means all traffic lanes of a highway which are designated for traffic traveling in one direction, and includes the entire highway in the case of a one-way highway.

  Elements (span → atoms, derived):
    s4: atoms ['st.crosswalk'], derived ['drv.control.stop_go_signal_operating']
    s5: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s6: atoms ['prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.motion.at_rest']
    s8: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian', 'rel.occupies', 'st.crosswalk', 'st.on_way', 'st.highway'], derived []
    s9: atoms ['rel.occupies', 'st.lane', 'st.lane_direction', 'st.lane_connectivity', 'st.on_way', 'st.highway', 'st.one_way_roadway'], derived []
    s12: atoms ['st.lane', 'st.lane_direction', 'st.one_way_roadway', 'st.on_way', 'st.highway'], derived []

  Compositions (span → node, as, map):
    s2: NRS_484B_287_1b as exception map {'s': 'p'}

  No effect (span → node, reason; no formula reads it, its witnesses evaluate it beside this rule):
    s2: NRS_484B_287_1a disjoint map {'s': 'p'} — witnesses no_effect_1_target, no_effect_1_node
    s2: NRS_484B_287_1c cumulative map {'s': 'p'} — witnesses no_effect_2_complied, no_effect_2_broken
    s2: NRS_484B_287_1d cumulative map {'s': 'p'} — witnesses no_effect_3_complied, no_effect_3_broken
    s2: NRS_484B_287_1e disjoint map {'s': 'p'} — witnesses no_effect_4_target, no_effect_4_node
    s2: NRS_484B_290_o1 cumulative map {'s': 's', 'p': 'p'} — witnesses no_effect_5_complied, no_effect_5_broken
    s2: NRS_484B_290_o2 cumulative map {'s': 's', 'p': 'p'} — witnesses no_effect_6_complied, no_effect_6_broken
    s2: NRS_484B_290_o3 cumulative map {'s': 's', 'p': 'p'} — witnesses no_effect_7_complied, no_effect_7_broken
    s2: NRS_484B_350_1a cumulative map {'s': 's'} — witnesses no_effect_8_complied, no_effect_8_broken
    s2: NRS_484B_350_1b cumulative map {'s': 's'} — witnesses no_effect_9_complied, no_effect_9_broken

  How each span is written:
    s5, s8 (classes): `ru_aggregate` of s with DEF-NRS-484A-320::vehicle, of p with
      DEF-NRS-484A-165::pedestrian.
    s8: some highway h and crosswalk c (region quantifiers over the kinds `highway`, `crosswalk`)
      with p overlapping c (rel_occupies) and c lying on h (st_on_way); 'crossing' is being within c.
    s4: the traffic-control condition is `not drv_control_stop_go_signal_operating(c)` on that c.
    s9 with s12: p overlaps a lane lp lying on h whose normalised st_lane_direction has a dot product
      at least p.following_heading_tolerance with that of a lane lying on h which s overlaps, or with
      that of a lane lying on h into which a lane s overlaps leads (st_lane_connectivity); or p and s
      overlap one one-way roadway lying on h (the whole highway is then the half).
    s10: p overlaps a lane lying on h whose direction has a dot product at most minus the tolerance
      with that of a lane s overlaps or leads into, and s and p are in conflict:
      prim_closest_approach_within over p.pedestrian_crossing_conflict_horizon and
      prim_closest_approach_distance below p.pedestrian_crossing_conflict_clearance. Placed in the
      applicability as the record's applicability places it (limb (ii)).
    s2: `not (ruleCase NRS_484B_287_1b conflict_with_vehicle_on_highway {s ↦ p})` in the
      applicability (exception).
    s6, s7: the obligation is the disjunction: drv_motion_at_rest(s, p.halt_speed_tolerance); or
      kin_accel_longitudinal(s) at most minus p.conflict_response_deceleration; or no conflict
      (closest approach not within the horizon, or its centre distance at least the clearance).
  No choice beyond the record's own wording was made: no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_283_1a

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"
def vP : Arg := .var "p"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictResponseDeceleration : Term := .param "p.conflict_response_deceleration"
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianCrossingConflictClearance : Term := .param "p.pedestrian_crossing_conflict_clearance"
def pPedestrianCrossingConflictHorizon : Term := .param "p.pedestrian_crossing_conflict_horizon"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []
/-- Class of `p`: ru.aggregate=DEF-NRS-484A-165::pedestrian -/
def clsP : Formula := .atom "ru_aggregate" [vP, .lit "DEF-NRS-484A-165::pedestrian"] []

/-- rel.occupies: road user `x`'s footprint overlaps region `r`. -/
def occ (x r : String) : Formula := .atom "rel_occupies" [.var x, .var r] []
/-- st.on_way: region `r` lies on the highway `h`. -/
def onWay (r h : String) : Formula := .atom "st_on_way" [.var r, .var h] []
/-- st.lane_connectivity: lane `a` leads into lane `b`. -/
def leadsInto (a b : String) : Formula := .atom "st_lane_connectivity" [.var a, .var b] []

/-- The dot product of the normalised designated directions (st.lane_direction) of lanes `a`, `b`. -/
def dirDot (a b : String) : Term :=
  .add (.mul (.measure "st_lane_direction" [.var a, .lit "x"]) (.measure "st_lane_direction" [.var b, .lit "x"]))
       (.mul (.measure "st_lane_direction" [.var a, .lit "y"]) (.measure "st_lane_direction" [.var b, .lit "y"]))
/-- The two lanes are designated for one direction (cosine at least the tolerance). -/
def agrees (a b : String) : Formula := .cmp (dirDot a b) .ge pFollowingHeadingTolerance
/-- The two lanes are designated for opposed directions (cosine at most minus the tolerance). -/
def opposed (a b : String) : Formula := .cmp (dirDot a b) .le (.neg pFollowingHeadingTolerance)

/-- s6/s7/s10: s and p approach within the horizon to a closest-approach centre distance below the
    clearance (the conflict of the traffic-conflict technique). -/
def conflict : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, vP] [pPedestrianCrossingConflictHorizon])
       (.cmp (.quantity "prim_closest_approach_distance" [vS, vP] [pPedestrianCrossingConflictHorizon])
          .lt pPedestrianCrossingConflictClearance)

/-- s9 with s12, for the lane `lp` p overlaps on highway `h`: its direction agrees with that of a
    lane lying on h that s overlaps (the half on which s travels), or with that of a lane lying on h
    into which a lane s overlaps leads (the half onto which s turns). -/
def sameHalfAs (lp : String) : Formula :=
  .or (.existsRegion (.lit "lane") "ls"
        (.and (occ "s" "ls") (.and (onWay "ls" "h") (agrees lp "ls"))))
      (.existsRegion (.lit "lane") "la"
        (.and (occ "s" "la")
          (.existsRegion (.lit "lane") "lt"
            (.and (leadsInto "la" "lt") (.and (onWay "lt" "h") (agrees lp "lt"))))))

/-- s9 with s12: p is upon the half of h on which s travels or onto which it turns; on a one-way
    highway the half is the whole: p and s overlap one and the same one-way roadway lying on h. -/
def uponHalf : Formula :=
  .or (.existsRegion (.lit "lane") "lp"
        (.and (occ "p" "lp") (.and (onWay "lp" "h") (sameHalfAs "lp"))))
      (.existsRegion (.lit "one_way_roadway") "o"
        (.and (occ "p" "o") (.and (occ "s" "o") (onWay "o" "h"))))

/-- s10: p overlaps a lane lying on h whose direction is opposed to that of a lane s overlaps or of
    a lane into which a lane s overlaps leads (the opposite half). -/
def oppositeHalf : Formula :=
  .existsRegion (.lit "lane") "lq"
    (.and (occ "p" "lq") (.and (onWay "lq" "h")
      (.or (.existsRegion (.lit "lane") "lr" (.and (occ "s" "lr") (opposed "lq" "lr")))
           (.existsRegion (.lit "lane") "lb"
             (.and (occ "s" "lb")
               (.existsRegion (.lit "lane") "lc" (.and (leadsInto "lb" "lc") (opposed "lq" "lc"))))))))

/-- Applicability: s4 (condition): When official traffic-control devices are not in place or not in operation,; s8 (trigger): to a pedestrian crossing the highway within a crosswalk; s9 (condition): when the pedestrian is upon the half of the highway upon which the vehicle is traveling or onto which the vehicle is turning; s10: or approaching so closely from the opposite half as to be in danger; s2: except where the case conflict_with_vehicle_on_highway of NRS_484B_287_1b holds for p. -/
def applicability : Formula :=
  .and
    (.existsRegion (.lit "highway") "h"
      (.existsRegion (.lit "crosswalk") "c"
        (.and (occ "p" "c")
          (.and (onWay "c" "h")
            (.and (.not (.derived "drv_control_stop_go_signal_operating" [.var "c"] []))
              (.or uponHalf (.and oppositeHalf conflict)))))))
    (.not (.ruleCase "NRS_484B_287_1b" "conflict_with_vehicle_on_highway" [("s", "p")]))

/-- Obligation: s6 (obligation): shall yield the right-of-way,; s7 (standard): slowing down or stopping if need be so to yield: s at rest, or decelerating at least the response deceleration, or no conflict with p. -/
def obligation : Formula :=
  .or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
    (.or (.cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pConflictResponseDeceleration))
      (.or (.not (.derived "prim_closest_approach_within" [vS, vP] [pPedestrianCrossingConflictHorizon]))
        (.cmp (.quantity "prim_closest_approach_distance" [vS, vP] [pPedestrianCrossingConflictHorizon])
          .ge pPedestrianCrossingConflictClearance)))

def rule : Rule :=
  { id := "NRS_484B_283_1a"
    laws := ["NRS-484B-283-1a"]
    binders :=
      [ { name := "s", cls := clsS }
      , { name := "p", cls := clsP } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "slowing down or stopping if need be so to yield"
          concepts := ["drv.motion.at_rest", "kin.accel_longitudinal", "prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.halt_speed_tolerance", "p.conflict_response_deceleration", "p.pedestrian_crossing_conflict_horizon", "p.pedestrian_crossing_conflict_clearance"]
          convention := "traffic-conflict technique: a need to yield exists where s and p approach within the time-to-collision horizon to a closest-approach centre distance below the conflict clearance; slowing is a longitudinal deceleration above coasting and engine-braking levels; stopping is a sampled speed at the standstill noise floor"
          surrogate := false }
      , { standard := "approaching so closely from the opposite half of the highway as to be in danger"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within", "rel.occupies", "st.lane", "st.lane_direction"]
          params := ["p.pedestrian_crossing_conflict_horizon", "p.pedestrian_crossing_conflict_clearance", "p.following_heading_tolerance"]
          convention := "traffic-conflict technique: p, on a lane of h whose direction is opposed to s's lane within the cosine tolerance, is in danger where s and p approach within the time-to-collision horizon to a closest-approach centre distance below the pedestrian conflict clearance"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_283_1a
