/-
  NRS_484B_257_2_o1 — NRS-484B-257-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    f1 (exception): Except when traffic is being controlled by a police officer or a traffic-control signal:
    f2 (subject): The driver of a vehicle
    f3 (obligation): shall stop in obedience to a stop sign or yield in compliance with a yield sign,
    f4 (reference): in compliance with the manner prescribed in subsection 1 [NRS-484B-257-1],
    f5 (condition): prior to entering an intersection
    f6 (trigger): if a stop sign or a yield sign is erected at one or more entrances thereto
    f7 (condition): although not a part of a through highway
    g1 (sibling): and shall proceed cautiously,
    g2 (sibling): yielding
    g3 (sibling): to vehicles not so obligated to stop or yield
    g4 (sibling): and which are within the intersection
    g5 (sibling): or approaching so closely
    g6 (sibling): as to constitute an immediate hazard
    g7 (sibling): during the time such driver is moving across or within the intersection.

  Elements (span → atoms, derived):
    f1: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'dev.human_direction', 'dev.traffic_signal', 'dev.inoperative', 'dev.governs', 'st.lane_enters', 'rel.occupies', 'st.intersection', 'st.lane', 'st.roadway'], derived []
    f2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    f3: atoms ['dev.stop_sign', 'dev.yield_sign', 'dev.governs', 'kin.accel_longitudinal', 'prim.region_offset_along', 'st.region_geometry', 'st.stop_line', 'st.crosswalk', 'st.entrance_of', 'st.lane_direction', 'st.sight_along_way', 'st.on_way', 'st.highway', 'rel.occupies', 'st.lane_enters', 'st.lane', 'st.roadway', 'st.intersection'], derived ['drv.motion.at_rest']
    f5: atoms ['rel.occupies', 'st.intersection', 'st.lane_enters', 'st.lane', 'st.roadway'], derived ['drv.position.enters_region']
    f6: atoms ['dev.stop_sign', 'dev.yield_sign', 'dev.governs', 'st.lane_enters', 'rel.occupies', 'st.intersection', 'st.lane', 'st.roadway'], derived []

  Compositions (span → node, as, map):
    f4: NRS_484B_257_1_o1 as compliance map {'ego': 'ego'}

  How each is written:
    f2: the binder's class, `ru_aggregate ego "DEF-NRS-484A-320::vehicle"`.
    f5: the judged observation is an entry of ego into an intersection I (`drv_position_enters_region`,
        I quantified over `intersection`); the approach carrier c is a lane or a roadway (two
        quantifiers, `lane` and `roadway`, the kinds the record names) that ego occupied at the
        observation before (`prevObs (rel_occupies ego c)`, the previous observation's value written
        through `rises`: `rises ¬φ ∨ (φ ∧ ¬rises φ)`) and that enters I (`st_lane_enters c I`).
    f6: a stop sign or a yield sign governs c (`existsDevice stop_sign/yield_sign d, dev_governs d c`);
        c is one of I's entrances by `st_lane_enters`. "erected" is the record's observable reading.
    f1 (lifts_duty): negated in the selection of (I, c): ego, traffic (`ru_aggregate ego
        "DEF-NRS-484A-285::traffic"`), is controlled where a human direction of role police_officer
        governs c or I, or a traffic signal head governing c or I is operating (not `dev_inoperative`
        and not showing `dark`). It speaks of the selected c and I, so it belongs to the selection
        and the obligation carries it again for each (I, c) (rule 3c).
    f3 + f4 (place): the three places in subsection 1's order (`tiered`): a pavement stop line that
        `st_entrance_of` records as marking c; where none is observed, a crosswalk recorded as marking c;
        where neither is, I's edge with the sight condition along an intersecting highway (one I lies on
        and c does not, `st_on_way`, `st_sight_along_way ≥ p.stop_view_sight_distance`). Distances are
        `st_region_geometry_distance`, the side `prim_region_offset_along` along c's direction.
    f3 (act): stop sign on c: halt (`drv_motion_at_rest`, p.speed_resolution) at the place; only a
        yield sign on c: that halt, or a slowing (`kin_accel_longitudinal < -p.decel_resolution`) at an
        observation at which the body is short of the place or within tolerance of it.
    History bound: `X := since notEnd (act ∧ notEnd)`, with `notEnd` = not outside the governing mark's
        stopping zone upstream on c (on c, offset along c positive, farther than
        p.stop_point_tolerance) and not an entry of ego into I. "Off the mark" is not written as a
        separate conjunct: a body farther than the tolerance from the mark does not overlap it (the
        distance is zero where they overlap). For the third place "short of I's edge" is not written
        either: c is an approach carrier whose entrance end is I, so a body on c farther than the
        tolerance from I is short of it; likewise, for a slowing at the third place, "short of" I's
        edge is the body not overlapping I (`¬ rel_occupies ego I`). At the judged entry `notEnd` is false,
        so `X` is false there and the search's value at the observation before is `rises ¬X`. A trace
        that begins inside the approach leaves `since` unknown (its unobserved past).
    f4: `.rule "NRS_484B_257_1_o1" [("ego","ego")]`, conjoined in the obligation.
    f7: residue (the node's).
  Choice (narrowing, f3): the approach start itself is not part of the search: an act at the last
    observation outside the stopping zone does not count (ψ of the since is `act ∧ notEnd`).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_257_2_o1

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pDecelResolution : Term := .param "p.decel_resolution"
def pSpeedResolution : Term := .param "p.speed_resolution"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"
def pStopViewSightDistance : Term := .param "p.stop_view_sight_distance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Variables: I the intersection, c the approach carrier, L a stop line, W a crosswalk,
    H a highway, d a device. -/
def vr (s : String) : Arg := .var s

def occ (r : String) : Formula := .atom "rel_occupies" [vEgo, vr r] []
def gov (d r : String) : Formula := .atom "dev_governs" [vr d, vr r] []
def dist (r : String) : Term := .measure "st_region_geometry_distance" [vEgo, vr r]
def offsetAlong (r : String) : Term := .quantity "prim_region_offset_along" [vEgo, vr r, vr "c"] []

/-- φ at the previous observation. -/
def prevObs (φ : Formula) : Formula := .or (.rises (.not φ)) (.and φ (.not (.rises φ)))

/-- Some / every approach carrier c: a lane (or a kind refining it) or a roadway. -/
def exCarrier (φ : Formula) : Formula :=
  .or (.existsRegion (.lit "lane") "c" φ) (.existsRegion (.lit "roadway") "c" φ)
def allCarrier (φ : Formula) : Formula :=
  .and (.forallRegion (.lit "lane") "c" φ) (.forallRegion (.lit "roadway") "c" φ)

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsEgo : Formula := .atom "ru_aggregate" [vEgo, .lit "DEF-NRS-484A-320::vehicle"] []

/-- f5: ego enters I at this observation. -/
def entersI : Formula := .derived "drv_position_enters_region" [vEgo, vr "I"] []

/-- f6: a stop sign / a yield sign governs c. -/
def stopGov : Formula := .existsDevice (.lit "stop_sign") "d" (gov "d" "c")
def yieldGov : Formula := .existsDevice (.lit "yield_sign") "d" (gov "d" "c")

/-- f1: traffic (ego) controlled by a police officer or an operating traffic-control signal
    governing c or I. -/
def controlled : Formula :=
  .and (.atom "ru_aggregate" [vEgo, .lit "DEF-NRS-484A-285::traffic"] [])
    (.or
      (.existsDevice (.lit "human_direction") "d"
        (.and (.atom "dev_human_direction_role" [vr "d", .lit "police_officer"] [])
              (.or (gov "d" "c") (gov "d" "I"))))
      (.existsDevice (.lit "traffic_signal") "d"
        (.and (.or (gov "d" "c") (gov "d" "I"))
          (.and (.not (.atom "dev_inoperative" [vr "d"] []))
                (.not (.atom "dev_traffic_signal_shows" [vr "d", .lit "dark"] []))))))

/-- The selection of (I, c): the entry into I from c, a sign governing c, the exception not holding. -/
def selection : Formula :=
  .and entersI
    (.and (prevObs (occ "c"))
      (.and (.atom "st_lane_enters" [vr "c", vr "I"] [])
        (.and (.or stopGov yieldGov) (.not controlled))))

/-- The marks of subsection 1, in order. -/
def lineFor : Formula :=
  .and (.atom "st_stop_line_marked_by" [vr "L", .lit "pavement"] [])
       (.atom "st_entrance_of" [vr "L", vr "c"] [])
def cwFor : Formula := .atom "st_entrance_of" [vr "W", vr "c"] []
def noLine : Formula := .not (.existsRegion (.lit "stop_line") "L" lineFor)
def noCw : Formula := .not (.existsRegion (.lit "crosswalk") "W" cwFor)

/-- A statement about the governing place: the stop line, else the crosswalk, else I's edge. -/
def tiered (fL fW fI : Formula) : Formula :=
  .or (.existsRegion (.lit "stop_line") "L" (.and lineFor fL))
    (.or (.and noLine (.existsRegion (.lit "crosswalk") "W" (.and cwFor fW)))
         (.and noLine (.and noCw fI)))

def nearMark (r : String) : Formula := .cmp (dist r) .le pStopPointTolerance
def shortOf (r : String) : Formula := .cmp (offsetAlong r) .gt zeroMetres

/-- Sight along an intersecting highway: one I lies on and c does not. -/
def sightOK : Formula :=
  .existsRegion (.lit "highway") "H"
    (.and (.atom "st_on_way" [vr "I", vr "H"] [])
      (.and (.not (.atom "st_on_way" [vr "c", vr "H"] []))
            (.cmp (.measure "st_sight_along_way" [vEgo, vr "H"]) .ge pStopViewSightDistance)))

/-- At the place. -/
def atPlace : Formula :=
  tiered
    (.and (nearMark "L") (.cmp (offsetAlong "L") .ge zeroMetres))
    (.and (nearMark "W") (.not (occ "W")))
    (.and (.not (occ "I")) (.and (nearMark "I") sightOK))

/-- Short of the place or within tolerance of it. -/
def nearOrShort : Formula :=
  tiered (.or (shortOf "L") (nearMark "L")) (.or (shortOf "W") (nearMark "W"))
    (.or (.not (occ "I")) (nearMark "I"))

/-- Outside the governing mark's stopping zone upstream, on c: on c, short of the mark along c's
    direction and farther than the tolerance from it ("off the mark" follows: the distance is zero
    where the body overlaps the mark). For I's edge, "short of it" follows from c being an approach
    carrier whose entrance end is I and the body not reaching I. -/
def upstreamOf (r : String) : Formula :=
  .and (occ "c") (.and (shortOf r) (.cmp (dist r) .gt pStopPointTolerance))
def upstreamOfI : Formula := .and (occ "c") (.cmp (dist "I") .gt pStopPointTolerance)
def upstream : Formula := tiered (upstreamOf "L") (upstreamOf "W") upstreamOfI

def atRest : Formula := .derived "drv_motion_at_rest" [vEgo] [pSpeedResolution]
def slowing : Formula :=
  .cmp (.measure "kin_accel_longitudinal" [vEgo]) .lt (.neg pDecelResolution)

/-- f3: the act on the approach through c. -/
def act : Formula :=
  .or (.and atRest atPlace)
      (.and (.not stopGov) (.and yieldGov (.and slowing nearOrShort)))

/-- The search's ends: the approach start and an entry into I. -/
def notEnd : Formula := .and (.not upstream) (.not entersI)

/-- The act found since the search's end, read at the observation before the entry. -/
def searched : Formula := .since notEnd (.and act notEnd)
def actDone : Formula := .rises (.not searched)

/-- Applicability: f1 (exception, lifts_duty: negated): Except when traffic is being controlled by a police officer or a traffic-control signal:; f5 (condition): prior to entering an intersection; f6 (trigger): if a stop sign or a yield sign is erected at one or more entrances thereto; f7 (condition): although not a part of a through highway -/
def applicability : Formula := .existsRegion (.lit "intersection") "I" (exCarrier selection)

/-- Obligation: f3 (obligation): shall stop in obedience to a stop sign or yield in compliance with a yield sign, -/
def obligation : Formula :=
  .and (.forallRegion (.lit "intersection") "I" (allCarrier (.implies selection actDone)))
       (.rule "NRS_484B_257_1_o1" [("ego", "ego")])

def rule : Rule :=
  { id := "NRS_484B_257_2_o1"
    laws := ["NRS-484B-257-2"]
    binders :=
      [ { name := "ego", cls := clsEgo } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := ["\"although not a part of a through highway\" states that the duty holds even where the intersection is no part of a through highway; it holds equally where it is, so the duty is the same whether or not the words hold."]  -- the node's, verbatim; not yours to change
    narrowings :=
      [ { span := "f3"
          why := "The search for the act runs from the observation after the approach start to the observation before the entry: an act at the approach start itself (the last observation outside the stopping zone upstream) is not counted."
          kind := "reading" } ]
    purposes := [.deviceInstruction]
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_257_2_o1
