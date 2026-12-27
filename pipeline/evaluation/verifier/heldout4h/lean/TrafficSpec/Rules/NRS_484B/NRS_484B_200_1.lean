/-
  NRS_484B_200_1 — NRS-484B-200-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 1.
    s2 (trigger): Upon all highways
    s3 (standard): of sufficient width
    s4 (subject): a vehicle
    s5 (obligation): must be driven upon the right half of the highway,
    s6 (boilerplate): except as follows:
    s7 (exception): (a) When overtaking and passing another vehicle proceeding in the same direction
    s8 (reference): under the laws governing such movements;
    s9 (exception): (b) When the right half of the highway is closed to traffic;
    s10 (exception): (c) Upon a highway divided into three lanes for traffic
    s11 (reference): under the laws applicable thereon;
    s12 (exception): (d) Upon a highway designated and posted for one-way traffic;
    s13 (boilerplate): or
    s14 (exception): (e) When the highway is not of sufficient width.

  Elements (span → atoms, derived):
    s2: atoms ['st.highway', 'st.on_way', 'rel.occupies', 'st.lane'], derived []
    s4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s5: atoms ['st.lane_direction', 'rel.occupies', 'st.lane', 'st.centre_turn_lane'], derived ['drv.motion.moves_against_carrier']
    s7: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived ['drv.interaction.passes_alongside']
    s9: atoms ['dev.regulatory_sign', 'dev.temporary_traffic_control', 'dev.governs', 'prim.conditions_hold', 'st.lane', 'st.on_way', 'st.lane_direction', 'kin.heading'], derived []
    s12: atoms ['st.one_way_roadway', 'rel.occupies', 'dev.regulatory_sign', 'dev.governs'], derived []

  Compositions (span → node, as, map):
    s8: NRS_484B_207_1_o1 as compliance map {'s': 's'}
    s8: NRS_484B_207_1_o2 as compliance map {'s': 's'}
    s8: NRS_484B_213_1 as compliance map {'s': 's'}
    s8: NRS_484B_213_2a as compliance map {'s': 's'}
    s8: NRS_484B_213_2b as compliance map {'s': 's'}
    s8: NRS_484B_213_2c as compliance map {'s': 's'}
    s8: NRS_484B_217_2 as compliance map {'s': 's'}
    s10: NRS_484B_223_2_o2 as exception map {'s': 's'}
    s11: NRS_484B_223_2_o1 as compliance map {'s': 's'}
    s11: NRS_484B_223_2_o2 as compliance map {'s': 's'}

  How each span is written:
    s4: class of s, ru_aggregate DEF-NRS-484A-320::vehicle.
    s2/s3: `onWideHighway h`: some lane w (region quantifier of kind lane) that s's footprint
      overlaps (rel_occupies) lies on h (st_on_way) and is at least p.free_passage_width wide
      (st_lane_width of w). The applicability asks for some highway h so selected; the obligation
      re-selects every such h with the same whole formula.
    s12 (lifts_duty): negated in the applicability: s occupies a region of kind one_way_roadway
      governed (dev_governs) by a regulatory sign of code one_way (dev_regulatory_sign_code). It
      speaks of the road user's place, not of the selected highway, so it stays in the
      applicability alone, as the record's applicability places it.
    s10 (exception composition): `.not (.ruleApplies "NRS_484B_223_2_o2")` in the applicability.
    s14: residue (the trigger already confines the duty to highways of sufficient width).
    s5: for every lane l (kind lane, so refining kinds included) that s's footprint overlaps and
      that lies on h, other than a centre turn lane s occupies (a region of kind centre_turn_lane
      that is l), not drv.motion.moves_against_carrier(s, l) with speed_tolerance
      p.halt_speed_tolerance and alignment_tolerance p.following_heading_tolerance.
    s7/s8 (meets_duty): some road user v, not s, of the vehicle aggregate, with
      drv.interaction.passes_alongside(s, v) (heading_tolerance p.following_heading_tolerance,
      speed_tolerance p.halt_speed_tolerance) at the observation, at some observation within
      p.pass_manoeuvre_time behind (onceWithin) or within it ahead (within); conjoined with
      compliance (`.rule`) with the seven compositions of s8.
    s9 (meets_duty): some lane m lying on h whose designated direction (st_lane_direction) has a
      dot product with s's heading (kin_heading), both read normalised, of at least
      p.following_heading_tolerance, and m is governed (dev_governs) by a regulatory sign of code
      closed_to_traffic whose conditions hold for s (prim_conditions_hold), or by a temporary
      traffic control device (device quantifier of that kind).
    Obligation: for every selected h, s5 or s7/s8 or s9; conjoined with compliance with the s11
      compositions (NRS_484B_223_2_o1, NRS_484B_223_2_o2), the laws that hold s on a three-lane
      highway. Where this rule applies NRS_484B_223_2_o2 is not engaged, so that conjunct binds only
      as those rules' own verdicts do.
  No narrowing is declared: every choice above is the record's own wording.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_200_1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pFreePassageWidth : Term := .param "p.free_passage_width"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPassManoeuvreTime : Term := .param "p.pass_manoeuvre_time"

def zeroMetres : Term := .lit Q.zero .metre

/-- The admitted aggregate of the node's claims. -/
def aggVehicle : String := "DEF-NRS-484A-320::vehicle"

/-- A road user of the vehicle aggregate (s4, s7). -/
def vehicle (u : String) : Formula := .atom "ru_aggregate" [.var u, .lit aggVehicle] []

/-- Footprint overlap (rel.occupies). -/
def occ (u r : String) : Formula := .atom "rel_occupies" [.var u, .var r] []
/-- Region `r` lies on way `h` (st.on_way). -/
def onWay (r h : String) : Formula := .atom "st_on_way" [.var r, .var h] []

/-- s2, s3: highway `h` is one s is upon, of sufficient width: some lane lying on `h` that s's
    footprint overlaps is at least p.free_passage_width wide (st.lane_width). -/
def onWideHighway (h : String) : Formula :=
  .existsRegion (.lit "lane") "w"
    (.and (occ "s" "w")
      (.and (onWay "w" h)
        (.cmp (.measure "st_lane_width" [.var "w"]) .ge pFreePassageWidth)))

/-- s12: s is on a one-way roadway governed by a regulatory sign of code one_way. -/
def onPostedOneWay : Formula :=
  .existsRegion (.lit "one_way_roadway") "r"
    (.and (occ "s" "r")
      (.existsDevice (.lit "regulatory_sign") "g"
        (.and (.atom "dev_regulatory_sign_code" [.var "g", .lit "one_way"] [])
              (.atom "dev_governs" [.var "g", .var "r"] []))))

/-- s5: lane `l` is a centre turn lane s occupies (it lies on neither half). -/
def centreTurnLane (l : String) : Formula :=
  .existsRegion (.lit "centre_turn_lane") "ct"
    (.and (occ "s" "ct") (.same (.var "ct") (.var l)))

/-- s5: s moves along `l` against its designated direction. -/
def movesAgainst (l : String) : Formula :=
  .derived "drv_motion_moves_against_carrier" [vS, .var l] [pHaltSpeedTolerance, pFollowingHeadingTolerance]

/-- s5: s is driven on the right half of `h`: it moves against the designated direction of no lane
    lying on `h` that its footprint overlaps, other than a centre turn lane. -/
def rightHalf (h : String) : Formula :=
  .forallRegion (.lit "lane") "l"
    (.implies (.and (occ "s" "l") (.and (onWay "l" h) (.not (centreTurnLane "l"))))
      (.not (movesAgainst "l")))

/-- s7: s passes alongside `v`. -/
def passes (v : String) : Formula :=
  .derived "drv_interaction_passes_alongside" [vS, .var v] [pFollowingHeadingTolerance, pHaltSpeedTolerance]

/-- s8: the laws governing overtaking and passing, each complied with. -/
def overtakingLaws : Formula :=
  .and (.rule "NRS_484B_207_1_o1" [("s", "s")])
   (.and (.rule "NRS_484B_207_1_o2" [("s", "s")])
    (.and (.rule "NRS_484B_213_1" [("s", "s")])
     (.and (.rule "NRS_484B_213_2a" [("s", "s")])
      (.and (.rule "NRS_484B_213_2b" [("s", "s")])
       (.and (.rule "NRS_484B_213_2c" [("s", "s")])
             (.rule "NRS_484B_217_2" [("s", "s")]))))))

/-- s7, s8 (exception (a)): s passes alongside another vehicle at the observation or within
    p.pass_manoeuvre_time behind or ahead of it, under the laws governing such movements. -/
def overtaking : Formula :=
  .and
    (.existsUser "v"
      (.and (.not (.same (.var "v") vS))
        (.and (vehicle "v")
          (.or (passes "v")
            (.or (.onceWithin .time pPassManoeuvreTime "s" (passes "v"))
                 (.within .time pPassManoeuvreTime "s" (passes "v")))))))
    overtakingLaws

/-- s9 (exception (b)): a lane lying on `h` whose designated direction is aligned with s's heading
    is governed by a closed_to_traffic regulatory sign whose conditions hold, or by a temporary
    traffic control device. -/
def rightHalfClosed (h : String) : Formula :=
  let dot : Term :=
    .add (.mul (.measure "st_lane_direction" [.var "m", .lit "x"]) (.measure "kin_heading" [vS, .lit "x"]))
         (.mul (.measure "st_lane_direction" [.var "m", .lit "y"]) (.measure "kin_heading" [vS, .lit "y"]))
  .existsRegion (.lit "lane") "m"
    (.and (onWay "m" h)
      (.and (.cmp dot .ge pFollowingHeadingTolerance)
        (.or
          (.existsDevice (.lit "regulatory_sign") "g"
            (.and (.atom "dev_regulatory_sign_code" [.var "g", .lit "closed_to_traffic"] [])
              (.and (.atom "dev_governs" [.var "g", .var "m"] [])
                    (.derived "prim_conditions_hold" [.var "g", vS] []))))
          (.existsDevice (.lit "temporary_traffic_control") "d"
            (.atom "dev_governs" [.var "d", .var "m"] [])))))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := vehicle "s"

/-- Applicability: s2 (trigger): Upon all highways; s10 (exception, lifts_duty: negated): (c) Upon a highway divided into three lanes for traffic; s12 (exception, lifts_duty: negated): (d) Upon a highway designated and posted for one-way traffic;; s14 (exception, lifts_duty: negated): (e) When the highway is not of sufficient width. -/
def applicability : Formula :=
  .and (.existsRegion (.lit "highway") "h" (onWideHighway "h"))
    (.and (.not onPostedOneWay)
          (.not (.ruleApplies "NRS_484B_223_2_o2" [("s", "s")])))

/-- Obligation: s3 (standard): of sufficient width; s5 (obligation): must be driven upon the right half of the highway,; s7 (exception, meets_duty: beside the duty): (a) When overtaking and passing another vehicle proceeding in the same direction; s9 (exception, meets_duty: beside the duty): (b) When the right half of the highway is closed to traffic; s11 (reference): the laws applicable on a three-lane highway, complied with. -/
def obligation : Formula :=
  .and
    (.forallRegion (.lit "highway") "h"
      (.implies (onWideHighway "h")
        (.or (rightHalf "h") (.or overtaking (rightHalfClosed "h")))))
    (.and (.rule "NRS_484B_223_2_o1" [("s", "s")])
          (.rule "NRS_484B_223_2_o2" [("s", "s")]))

def rule : Rule :=
  { id := "NRS_484B_200_1"
    laws := ["NRS-484B-200-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "of sufficient width"
          concepts := ["rel.occupies", "st.lane", "st.lane_width"]
          params := ["p.free_passage_width"]
          convention := "design lane width: a highway is of sufficient width for the right-half rule where the lane the vehicle occupies on it is at least p.free_passage_width wide, the clear width a passing vehicle needs (a design passenger vehicle's width plus lateral clearances, a narrow lane width), so that each half carries a line of traffic; the measured width enters the bound itself"
          surrogate := false } ]
    residues := ["The trigger already confines the duty to highways of sufficient width (operationalization of s3); a highway that is not of sufficient width is outside the duty whether or not this exception is read, so the duty is the same either way."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_200_1
