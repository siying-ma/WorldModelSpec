/-
  NRS_484B_267_1b_o1 — NRS-484B-267-1b

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    p1 (standard): 1. Upon the immediate approach of
    p2 (trigger): an authorized emergency vehicle or an official vehicle of a regulatory agency
    p3 (trigger): making use of flashing lights meeting the requirements of
    p4 (reference): subsection 3 of NRS 484A.480 [DEF-NRS-484A-480-3]
    p5 (subject): the driver of every other vehicle shall
    p6 (exception): except when otherwise directed by a law enforcement officer
    b1 (exception): (b) Except as otherwise provided in this paragraph
    b2 (standard): immediately
    b3 (obligation): drive to a position parallel to, and as close as possible to, the right-hand edge or, if applicable, curb of a highway and clear of any intersection
    b7 (sibling): The driver shall not drive to and stop in a position on a paved shoulder of a highway
    b8 (sibling): where lawfully placed signage allows a vehicle described in
    b9 (sibling): paragraphs (a) to (f), inclusive, of subsection 4 of NRS 484B.210 [list appended below]
    b10 (sibling): to drive on the shoulder
    sup (sibling): 4. The provisions of subparagraph (1) of paragraph (c) of subsection 1 do not apply to: (a) An authorized emergency vehicle described in NRS 484A.480; (b) A vehicle which has been issued a permit to operate as an authorized emergency vehicle pursuant to NRS 484A.490; (c) A traffic incident management vehicle; (d) A tow car; (e) A coroner vehicle; or (f) A public transit motor bus, that is being driven on the paved shoulder of a highway where lawfully placed signage allows that vehicle to use the shoulder in that manner.

  Elements (span → atoms, derived):
    p2: atoms ['ru.aggregate=DEF-NRS-484A-020::authorized_emergency_vehicle', 'ru.official_vehicle'], derived []
    p3: atoms ['sig.warning_lamp'], derived [], borrowing ['p4']
    p5: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    p6: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []

  Borrowed words (span → source: the words; no rule is composed, the elements naming the span carry them):
    p4: DEF-NRS-484A-480-3: at least one flashing red warning lamp visible from the front

  How each span is written:
    p5: s is of the aggregate DEF-NRS-484A-320::vehicle (`ru_aggregate`), and occupies a highway
        (`rel_occupies` on a `highway` region) in the applicability.
    p2: a road user e, not s (`same` negated), of the aggregate
        DEF-NRS-484A-020::authorized_emergency_vehicle, or `ru_official_vehicle` of kind
        `regulatory_agency` (`ru_official_vehicle_kind`).
    p3/p4: e shows a lit warning lamp red, flashing, front (`sig_warning_lamp`).
    p1: e's approach to s is immediate: `prim_closest_approach_within e s [horizon]` and
        `prim_closest_approach_distance e s [horizon]` at most the clearance.
    p6 (lifts_duty, negated in the applicability): some `human_direction` device of role
        `police_officer` governs (`dev_governs`) a `travel_region` s occupies (`rel_occupies`) and
        gives any of the indications stop, proceed, slow, turn(left|right|straight|u_turn).
    b2: the position is due once, for one such e, its class holds and its lit lamp and immediate
        approach have held at every observation of the last p.pull_over_time (`holdsFor .time`,
        read over kin.time); the obligation is that implication.
    b3: (i) parallel: s occupies a lane, a roadway or a shoulder whose designated direction
        (`st_lane_direction`) has with s's heading (`kin_heading`) a dot product of at least
        p.curb_parallel_heading_tolerance; (ii) right-hand edge: on a highway s occupies, either s
        occupies a shoulder on that highway and a road edge on it has a positive lateral offset
        (`prim_region_lateral_offset`), or s occupies a roadway on that highway and a road edge on
        it has a negative offset no smaller than minus p.pull_over_edge_offset; (iii) s occupies no
        intersection.
    b1 (meets_duty): carried by the residue (the duty is the same with or without its words); no
        formula of its own.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_267_1b_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"
def vE : Arg := .var "e"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pCurbParallelHeadingTolerance : Term := .param "p.curb_parallel_heading_tolerance"
def pPullOverEdgeOffset : Term := .param "p.pull_over_edge_offset"
def pPullOverTime : Term := .param "p.pull_over_time"
def pSirenWarningClearance : Term := .param "p.siren_warning_clearance"
def pSirenWarningHorizon : Term := .param "p.siren_warning_horizon"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s occupies a highway. -/
def onHighway : Formula :=
  .existsRegion (.lit "highway") "h0" (.atom "rel_occupies" [vS, .var "h0"] [])

/-- p2: e is an authorized emergency vehicle or an official vehicle of a regulatory agency. -/
def clsE : Formula :=
  .or (.atom "ru_aggregate" [vE, .lit "DEF-NRS-484A-020::authorized_emergency_vehicle"] [])
      (.and (.atom "ru_official_vehicle" [vE] [])
            (.atom "ru_official_vehicle_kind" [vE, .lit "regulatory_agency"] []))

/-- p3/p4: a lit flashing red warning lamp facing front on e. -/
def lampE : Formula := .atom "sig_warning_lamp" [vE, .lit "red", .lit "flashing", .lit "front"] []

/-- p1: e's approach to s is immediate. -/
def approachE : Formula :=
  .and (.derived "prim_closest_approach_within" [vE, vS] [pSirenWarningHorizon])
       (.cmp (.quantity "prim_closest_approach_distance" [vE, vS] [pSirenWarningHorizon]) .le
             pSirenWarningClearance)

/-- p6: a police officer governing a travel region s occupies gives an indication. -/
def indicates (d : Arg) : Formula :=
  let ind := fun (v : String) => Formula.atom "dev_human_direction_indication" [d, .lit v] []
  .or (ind "stop") (.or (ind "proceed") (.or (ind "slow")
    (.or (ind "turn(left)") (.or (ind "turn(right)") (.or (ind "turn(straight)") (ind "turn(u_turn)"))))))

def officerDirects : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [.var "d", .lit "police_officer"] [])
      (.and (.existsRegion (.lit "travel_region") "r"
              (.and (.atom "dev_governs" [.var "d", .var "r"] [])
                    (.atom "rel_occupies" [vS, .var "r"] [])))
            (indicates (.var "d"))))

/-- Applicability: p2 (trigger): an authorized emergency vehicle or an official vehicle of a regulatory agency; p3 (trigger): making use of flashing lights meeting the requirements of; p6 (exception, lifts_duty: negated): except when otherwise directed by a law enforcement officer -/
def applicability : Formula :=
  .and onHighway
    (.and (.existsUser "e" (.and (.not (.same vE vS)) (.and clsE (.and lampE approachE))))
          (.not officerDirects))

/-- b2: for one such e, the lit lamp and the immediate approach have held for the pull-over time. -/
def positionDue : Formula :=
  .existsUser "e"
    (.and (.not (.same vE vS))
      (.and clsE (.holdsFor .time pPullOverTime "s" (.and lampE approachE))))

/-- The dot product of s's heading with the designated direction of region `r`. -/
def headingDot (r : String) : Term :=
  .add (.mul (.measure "kin_heading" [vS, .lit "x"]) (.measure "st_lane_direction" [.var r, .lit "x"]))
       (.mul (.measure "kin_heading" [vS, .lit "y"]) (.measure "st_lane_direction" [.var r, .lit "y"]))

def parallelIn (kind r : String) : Formula :=
  .existsRegion (.lit kind) r
    (.and (.atom "rel_occupies" [vS, .var r] [])
          (.cmp (headingDot r) .ge pCurbParallelHeadingTolerance))

/-- b3 (i): parallel to the lane, roadway or shoulder s occupies. -/
def parallel : Formula :=
  .or (parallelIn "lane" "l1") (.or (parallelIn "roadway" "l2") (parallelIn "shoulder" "l3"))

def offsetOf (g : String) : Term := .quantity "prim_region_lateral_offset" [vS, .var g] []

/-- b3 (ii): as close as possible to the right-hand edge of a highway s occupies. -/
def atRightEdge : Formula :=
  .existsRegion (.lit "highway") "h"
    (.and (.atom "rel_occupies" [vS, .var "h"] [])
      (.or
        (.existsRegion (.lit "shoulder") "sh"
          (.and (.atom "rel_occupies" [vS, .var "sh"] [])
            (.and (.atom "st_on_way" [.var "sh", .var "h"] [])
              (.existsRegion (.lit "road_edge") "g1"
                (.and (.atom "st_on_way" [.var "g1", .var "h"] [])
                      (.cmp (offsetOf "g1") .gt zeroMetres))))))
        (.existsRegion (.lit "roadway") "rw"
          (.and (.atom "rel_occupies" [vS, .var "rw"] [])
            (.and (.atom "st_on_way" [.var "rw", .var "h"] [])
              (.existsRegion (.lit "road_edge") "g2"
                (.and (.atom "st_on_way" [.var "g2", .var "h"] [])
                  (.and (.cmp (offsetOf "g2") .lt zeroMetres)
                        (.cmp (offsetOf "g2") .ge (.neg pPullOverEdgeOffset))))))))))

/-- b3 (iii): clear of any intersection. -/
def clearOfIntersection : Formula :=
  .not (.existsRegion (.lit "intersection") "i" (.atom "rel_occupies" [vS, .var "i"] []))

/-- Obligation: p1 (standard): 1. Upon the immediate approach of; b1 (exception, meets_duty: beside the duty): (b) Except as otherwise provided in this paragraph; b2 (standard): immediately; b3 (obligation): drive to a position parallel to, and as close as possible to, the right-hand edge or, if applicable, curb of a highway and clear of any intersection -/
def obligation : Formula :=
  .implies positionDue (.and parallel (.and atRightEdge clearOfIntersection))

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
          convention := "an emergency vehicle's approach is immediate where, under constant velocities, it approaches the subject within the time other road users need to perceive it and clear its path (p.siren_warning_horizon) to a closest centre distance within which the paths conflict (p.siren_warning_clearance)"
          surrogate := false }
      , { standard := "immediately"
          concepts := ["kin.time"]
          params := ["p.pull_over_time"]
          convention := "the subject drives to the position immediately where it is in position once the emergency vehicle's immediate approach has held for the time a driver needs to perceive it and move to the right-hand edge (p.pull_over_time); before that time has elapsed the position is not yet due"
          surrogate := false }
      , { standard := "as close as possible to"
          concepts := ["kin.heading", "prim.region_lateral_offset", "rel.occupies", "st.highway", "st.intersection", "st.lane", "st.lane_direction", "st.on_way", "st.road_edge", "st.roadway", "st.shoulder"]
          params := ["p.pull_over_edge_offset", "p.curb_parallel_heading_tolerance"]
          convention := "a vehicle is as close as possible to the right-hand edge where it stands on the shoulder beyond the right edge of the roadway, or on the roadway with that edge (st.road_edge, \"curb or edge of the roadway\") on its right (prim.region_lateral_offset negative, left positive) no farther from its reference point than half a car's width plus a curb shy distance (p.pull_over_edge_offset); 'parallel' is a heading (kin.heading) whose dot product with the designated direction (st.lane_direction) of the lane, roadway or shoulder it occupies is at least p.curb_parallel_heading_tolerance; 'clear of any intersection' is a footprint that overlaps no st.intersection (rel.occupies); the edge, shoulder and roadway lie on the highway (st.highway, st.on_way) the subject occupies"
          surrogate := false } ]
    residues := ["What this paragraph otherwise provides is its second sentence, the prohibition of driving to and stopping on a paved shoulder where signage allows the listed vehicles to drive on it, planned as NRS_484B_267_1b_o2. This node's position 'as close as possible to, the right-hand edge or, if applicable, curb of a highway' is met at the right edge of the roadway as well as beyond it on the shoulder, so a subject that keeps off a signed shoulder still meets this duty at the roadway edge: the duty is the same whether or not the exception's words hold."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := ["equipment_specification_of_observed_use"] }

end TrafficSpec.Rules.NRS_484B_267_1b_o1
