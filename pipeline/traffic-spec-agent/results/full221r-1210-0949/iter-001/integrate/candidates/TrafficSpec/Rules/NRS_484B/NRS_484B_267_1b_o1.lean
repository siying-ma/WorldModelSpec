/-
  NRS_484B_267_1b_o1 — NRS-484B-267-1b

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    a1 (standard): 1. Upon the immediate approach of
    a2 (trigger): an authorized emergency vehicle or an official vehicle of a regulatory agency,
    a3 (trigger): making use of flashing lights
    a4 (reference): meeting the requirements of subsection 3 of NRS 484A.480 [DEF-NRS-484A-480-3],
    a5 (subject): the driver of every other vehicle shall,
    a6 (exception): except when otherwise directed by a law enforcement officer:
    a7 (exception): (b) Except as otherwise provided in this paragraph,
    a8 (standard): immediately
    a9 (obligation): drive to a position parallel to,
    a10 (standard): and as close as possible to,
    a11 (condition): the right-hand edge or, if applicable, curb of a highway
    a12 (condition): and clear of any intersection.
    a13 (sibling): The driver shall not drive to and stop in a position on a paved shoulder of a highway where lawfully placed signage allows a vehicle described in paragraphs (a) to (f), inclusive, of subsection 4 of NRS 484B.210 [list appended below] to drive on the shoulder.
    a14 (sibling): 4. The provisions of subparagraph (1) of paragraph (c) of subsection 1 do not apply to: (a) An authorized emergency vehicle described in NRS 484A.480; (b) A vehicle which has been issued a permit to operate as an authorized emergency vehicle pursuant to NRS 484A.490; (c) A traffic incident management vehicle; (d) A tow car; (e) A coroner vehicle; or (f) A public transit motor bus, that is being driven on the paved shoulder of a highway where lawfully placed signage allows that vehicle to use the shoulder in that manner.

  Elements (span → atoms, derived):
    a2: atoms ['ru.aggregate=DEF-NRS-484A-020::authorized_emergency_vehicle', 'ru.official_vehicle'], derived []
    a3: atoms ['sig.warning_lamp'], derived [], borrowing ['a4']
    a5: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    a6: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    a9: atoms ['kin.heading', 'st.lane_direction', 'rel.occupies', 'st.lane', 'st.shoulder', 'st.travel_region'], derived []
    a11: atoms ['st.road_edge', 'st.highway', 'st.on_way', 'st.lane', 'st.lane_adjacency', 'rel.occupies'], derived []
    a12: atoms ['rel.occupies', 'st.intersection'], derived []

  Borrowed words (span → source: the words; no rule is composed, the elements naming the span carry them):
    a4: DEF-NRS-484A-480-3: at least one flashing red warning lamp visible from the front

  How each is written:
    class (a5): ru_aggregate s DEF-NRS-484A-320::vehicle.
    applicability: some road user e, not s, at whose observation the conjunction rises (true here,
      not at the previous observation): a2 — e in the authorized emergency vehicle aggregate, or
      ru_official_vehicle with kind regulatory_agency; a3/a4 — sig_warning_lamp e red flashing front;
      a1 — prim_closest_approach_within e s (p.siren_warning_horizon) and the closest-approach
      distance below p.siren_warning_clearance. a6 (lifts_duty), negated: no human_direction device
      of role police_officer governs a travel region s occupies. a7 is the record's residue.
    obligation: `within .time p.pull_over_time` (a8) of the position, which is the conjunction of
      (a10/a11) some road_edge region on a highway s occupies (st_on_way) with
      |prim_region_lateral_offset s r| ≤ p.pull_over_edge_offset; (a11 right-hand) every lane s
      occupies has no st_lane_adjacency right neighbour; (a9) where s occupies a lane, the heading
      dot product with every occupied lane's st_lane_direction ≥ p.curb_parallel_heading_tolerance,
      and where it occupies none, with an occupied shoulder's; (a12) no intersection occupied.
    The dot product is the sum of the products of the normalised x and y components.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_267_1b_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pCurbParallelHeadingTolerance : Term := .param "p.curb_parallel_heading_tolerance"
def pPullOverEdgeOffset : Term := .param "p.pull_over_edge_offset"
def pPullOverTime : Term := .param "p.pull_over_time"
def pSirenWarningClearance : Term := .param "p.siren_warning_clearance"
def pSirenWarningHorizon : Term := .param "p.siren_warning_horizon"

def zeroMetres : Term := .lit Q.zero .metre

/-- Quantifier variables. -/
def vE : Arg := .var "e"
def vD : Arg := .var "d"
def vR : Arg := .var "r"
def vH : Arg := .var "h"
def vL : Arg := .var "l"
def vN : Arg := .var "n"
def vI : Arg := .var "i"
def vC : Arg := .var "c"

def occ (x : Arg) : Formula := .atom "rel_occupies" [vS, x] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- a2: an authorized emergency vehicle, or an official vehicle of kind regulatory_agency. -/
def emergencyOrRegulatory : Formula :=
  .or (.atom "ru_aggregate" [vE, .lit "DEF-NRS-484A-020::authorized_emergency_vehicle"] [])
      (.and (.atom "ru_official_vehicle" [vE] [])
            (.atom "ru_official_vehicle_kind" [vE, .lit "regulatory_agency"] []))

/-- a3 + a4 (borrowed): a lit warning lamp, red, flashing, facing front. -/
def flashingRedFront : Formula :=
  .atom "sig_warning_lamp" [vE, .lit "red", .lit "flashing", .lit "front"] []

/-- a1 (immediate approach): the centres approach within the horizon to a distance below the clearance. -/
def immediateApproach : Formula :=
  .and (.derived "prim_closest_approach_within" [vE, vS] [pSirenWarningHorizon])
       (.cmp (.quantity "prim_closest_approach_distance" [vE, vS] [pSirenWarningHorizon]) .lt
             pSirenWarningClearance)

/-- The immediate approach of some road user e other than s rises here. -/
def approachRises : Formula :=
  .existsUser "e"
    (.and (.not (.same vE vS))
          (.rises (.and emergencyOrRegulatory (.and flashingRedFront immediateApproach))))

/-- a6: a police officer's direction governs a travel region s occupies. -/
def policeDirects : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [vD, .lit "police_officer"] [])
          (.existsRegion (.lit "travel_region") "r"
            (.and (occ vR) (.atom "dev_governs" [vD, vR] []))))

/-- Applicability: a1/a2/a3 (the rising immediate approach), a6 (lifts_duty, negated). -/
def applicability : Formula :=
  .and approachRises (.not policeDirects)

/-- The dot product of s's heading with the designated direction of carrier `c`. -/
def headingDot (c : Arg) : Term :=
  .add (.mul (.measure "kin_heading" [vS, .lit "x"]) (.measure "st_lane_direction" [c, .lit "x"]))
       (.mul (.measure "kin_heading" [vS, .lit "y"]) (.measure "st_lane_direction" [c, .lit "y"]))

/-- a10/a11: some road edge on the highway s is on lies within the offset across s's heading. -/
def nearEdge : Formula :=
  .existsRegion (.lit "highway") "h"
    (.and (occ vH)
          (.existsRegion (.lit "road_edge") "r"
            (.and (.atom "st_on_way" [vR, vH] [])
                  (.cmp (.abs (.quantity "prim_region_lateral_offset" [vS, vR] [])) .le
                        pPullOverEdgeOffset))))

/-- a11 (right-hand): every lane s occupies has no neighbouring lane of the same direction on its right. -/
def rightHand : Formula :=
  .forallRegion (.lit "lane") "l"
    (.implies (occ vL)
      (.not (.existsRegion (.lit "lane") "n" (.atom "st_lane_adjacency" [vL, .lit "right", vN] []))))

/-- a9 (parallel): heading with the carrier's direction — every lane s occupies, or, where it
    occupies no lane, the shoulder it occupies. -/
def parallel : Formula :=
  .or (.and (.existsRegion (.lit "lane") "l" (occ vL))
            (.forallRegion (.lit "lane") "l"
              (.implies (occ vL) (.cmp (headingDot vL) .ge pCurbParallelHeadingTolerance))))
      (.and (.not (.existsRegion (.lit "lane") "l" (occ vL)))
            (.existsRegion (.lit "shoulder") "c"
              (.and (occ vC) (.cmp (headingDot vC) .ge pCurbParallelHeadingTolerance))))

/-- a12: s's footprint overlaps no intersection. -/
def clearOfIntersection : Formula :=
  .not (.existsRegion (.lit "intersection") "i" (occ vI))

/-- The position of a9–a12. -/
def position : Formula :=
  .and nearEdge (.and rightHand (.and parallel clearOfIntersection))

/-- Obligation: a8 (immediately): the position at some observation within p.pull_over_time ahead. -/
def obligation : Formula :=
  .within .time pPullOverTime "s" position

def rule : Rule :=
  { id := "NRS_484B_267_1b_o1"
    laws := ["NRS-484B-267-1b"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "immediate approach"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.siren_warning_horizon", "p.siren_warning_clearance"]
          convention := "An emergency vehicle is on its immediate approach where its centre and s's approach each other within the time road users need to perceive it and clear its path (p.siren_warning_horizon) to a centre distance within which their paths conflict (p.siren_warning_clearance)."
          surrogate := false }
      , { standard := "immediately"
          concepts := ["kin.time"]
          params := ["p.pull_over_time"]
          convention := "The time a driver needs, on the immediate approach of an emergency vehicle, to perceive it and move to the right-hand edge of the highway (catalogue p.pull_over_time): the position is reached within that time after the immediate approach begins."
          surrogate := false }
      , { standard := "as close as possible to"
          concepts := ["prim.region_lateral_offset", "st.road_edge"]
          params := ["p.pull_over_edge_offset"]
          convention := "Largest lateral distance from a vehicle's reference point to the right edge of the roadway at which it stands as close as possible to that edge (catalogue p.pull_over_edge_offset): the magnitude of prim.region_lateral_offset of the road edge region from s is at most it."
          surrogate := false } ]
    residues := ["What the paragraph otherwise provides is its prohibition on driving to and stopping on a signed paved shoulder. This node's position is read at the roadway's edge or curb, reachable within p.pull_over_edge_offset without entering the shoulder, so the duty never requires what that sentence forbids and the carve-out removes no case from it."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := ["equipment_specification_of_observed_use"] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_267_1b_o1
