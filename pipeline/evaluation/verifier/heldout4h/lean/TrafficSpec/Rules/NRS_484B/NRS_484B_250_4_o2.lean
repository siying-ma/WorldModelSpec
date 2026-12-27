/-
  NRS_484B_250_4_o2 — NRS-484B-250-4

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    f1 (trigger): 4. When a vehicle enters an intersection
    f2 (condition): controlled by a traffic-control signal
    f3 (condition): which is installed and has its vehicular signals uncovered
    f4 (condition): but is inoperative at the time the vehicle enters the intersection
    f5 (subject): the driver of the vehicle
    f6 (sibling): shall proceed
    f7 (sibling): as if a stop sign had been erected at each entrance to the intersection
    f8 (boilerplate): and
    f9 (obligation): shall stop at a clearly marked stop line or, if there is none, before entering the crosswalk on the near side of the intersection or, if there is none, at the point nearest the intersection where the driver has a view of approaching traffic on the through highway
    f10 (sibling): After making such a stop
    f11 (sibling): the driver
    f12 (sibling): shall proceed
    f13 (sibling): cautiously
    f14 (sibling): yielding to vehicles which have previously completed a stop
    f15 (sibling): or are within the intersection

  Elements (span → atoms, derived):
    f1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.intersection'], derived ['drv.position.enters_region']
    f2: atoms ['dev.traffic_signal', 'dev.governs', 'rel.occupies', 'st.lane', 'st.lane_enters', 'st.travel_region'], derived []
    f3: atoms ['dev.traffic_signal'], derived []
    f4: atoms ['dev.inoperative'], derived []
    f5: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    f9: atoms ['prim.region_offset_along', 'rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'st.lane_direction', 'st.lane_enters', 'st.region_geometry', 'st.stop_line'], derived ['drv.motion.at_rest']

  How each is written.
    f5 / class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    f1: an intersection x (quantifier of kind `intersection`) that s enters here
        (`drv_position_enters_region s x`): the rule is judged at the entry observation only.
    f2: an approach carrier c into x: a lane (quantifier of kind `lane`, refinements included) s
        occupies with `st_lane_enters c x`; or, where no lane s occupies enters x, a travel region
        (quantifier of kind `travel_region`) s occupies that enters x — the guard the contract of
        `st.lane_enters` prescribes. A traffic signal head d (quantifier of kind `traffic_signal`)
        governs c, or governs x itself beside that reading (`dev_governs d c ∨ dev_governs d x`).
    f3: `dev_traffic_signal_uncovered d`.
    f4: `dev_inoperative d`, read at the entry observation (the applicability is an event there).
    f9: for every such carrier c (the selection is restated whole in the obligation), the place:
        a stop line L marking c (`st_entrance_of L c`) marked on the pavement
        (`st_stop_line_marked_by L pavement`); where none, a crosswalk W marking c; where none, x
        itself (c's entrance end at x's edge). "At the place" (`atPlace`): s's body within
        p.stop_point_tolerance of the mark (`st_region_geometry_distance`) and on its upstream side
        along c's direction (`prim_region_offset_along s R c ≥ 0`), s's footprint overlapping
        neither W (crosswalk) nor x (edge). The halt: `drv_motion_at_rest s` (p.halt_speed_tolerance)
        while s occupies c at the place. The search end ("approach start"): s on c, short of the
        place (offset > 0) and farther than p.stop_point_tolerance from it; or s's previous entry
        into x. At the entry observation k the search reads the observations before k through
        `prev(Z) := since (enters s x) (Z ∧ ¬ enters s x)` (at an entry observation this is Z at
        the observation before). With H := since (¬ end) halt and E := since (¬ halt) (end ∧ ¬ halt),
        the obligation is `definedWhen (prev H ∨ prev E) (prev H)`: compliant where the halt is
        found, violated where an end is reached without it, unknown where neither (the recording
        begins inside the zone with no halt), as the record states. No window, no path length.
  Choices left open by the record, taken here (narrowings):
    f9: "on its upstream side" admits the reference point on the mark itself (offset zero); the
        halt also requires s to occupy c ("the place on c's approach").

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_250_4_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

def vX : Arg := .var "x"
def vC : Arg := .var "c"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s enters x here (f1). -/
def entersX : Formula := .derived "drv_position_enters_region" [vS, vX] []

/-- s occupies carrier c, which enters x (f2). -/
def onApproach : Formula :=
  .and (.atom "rel_occupies" [vS, vC] []) (.atom "st_lane_enters" [vC, vX] [])

/-- No lane s occupies enters x: the guard under which another travel region is the carrier. -/
def noLaneApproach : Formula :=
  .not (.existsRegion (.lit "lane") "l"
    (.and (.atom "rel_occupies" [vS, .var "l"] []) (.atom "st_lane_enters" [.var "l", vX] [])))

/-- A traffic signal head governing c (or x itself), uncovered and inoperative (f2, f3, f4). -/
def darkHead : Formula :=
  .existsDevice (.lit "traffic_signal") "d"
    (.and (.or (.atom "dev_governs" [.var "d", vC] []) (.atom "dev_governs" [.var "d", vX] []))
      (.and (.atom "dev_traffic_signal_uncovered" [.var "d"] [])
        (.atom "dev_inoperative" [.var "d"] [])))

/-- The carrier selection: c an approach carrier into x under a dark head. -/
def laneSel : Formula := .and onApproach darkHead
def otherSel : Formula := .and onApproach (.and noLaneApproach darkHead)

/-- Applicability: f1 (trigger): 4. When a vehicle enters an intersection; f2 (condition): controlled by a traffic-control signal; f3 (condition): which is installed and has its vehicular signals uncovered; f4 (condition): but is inoperative at the time the vehicle enters the intersection -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.and entersX
      (.or (.existsRegion (.lit "lane") "c" laneSel)
           (.existsRegion (.lit "travel_region") "c" otherSel)))

/-- The places of f9, in the words' order. -/
def lineMarksC (v : String) : Formula :=
  .and (.atom "st_entrance_of" [.var v, vC] []) (.atom "st_stop_line_marked_by" [.var v, .lit "pavement"] [])
def cwMarksC (v : String) : Formula := .atom "st_entrance_of" [.var v, vC] []
def hasLine : Formula := .existsRegion (.lit "stop_line") "ln" (lineMarksC "ln")
def hasCrosswalk : Formula := .existsRegion (.lit "crosswalk") "cw" (cwMarksC "cw")

def offsetTo (v : Arg) : Term := .quantity "prim_region_offset_along" [vS, v, vC] []
def distTo (v : Arg) : Term := .measure "st_region_geometry_distance" [vS, v]

/-- s's body within the tolerance of mark `v`, on its upstream side along c. -/
def nearUp (v : Arg) : Formula :=
  .and (.cmp (distTo v) .le pStopPointTolerance) (.cmp (offsetTo v) .ge zeroMetres)
/-- s short of mark `v` along c and farther than the tolerance from it: outside the stopping zone upstream. -/
def farUp (v : Arg) : Formula :=
  .and (.cmp (offsetTo v) .gt zeroMetres) (.cmp (distTo v) .gt pStopPointTolerance)

/-- s at the place (f9): the stop line; else before the crosswalk; else at x's edge. -/
def atPlace : Formula :=
  .or (.existsRegion (.lit "stop_line") "ln" (.and (lineMarksC "ln") (nearUp (.var "ln"))))
    (.and (.not hasLine)
      (.or (.existsRegion (.lit "crosswalk") "cw"
              (.and (cwMarksC "cw") (.and (nearUp (.var "cw")) (.not (.atom "rel_occupies" [vS, .var "cw"] [])))))
        (.and (.not hasCrosswalk)
          (.and (nearUp vX) (.not (.atom "rel_occupies" [vS, vX] []))))))

/-- s, on c, outside the place's stopping zone upstream: the approach start. -/
def outsideZone : Formula :=
  .and (.atom "rel_occupies" [vS, vC] [])
    (.or (.existsRegion (.lit "stop_line") "ln" (.and (lineMarksC "ln") (farUp (.var "ln"))))
      (.and (.not hasLine)
        (.or (.existsRegion (.lit "crosswalk") "cw" (.and (cwMarksC "cw") (farUp (.var "cw"))))
          (.and (.not hasCrosswalk) (farUp vX)))))

/-- The halt: s at rest, on c, at the place. -/
def halted : Formula :=
  .and (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
    (.and (.atom "rel_occupies" [vS, vC] []) atPlace)

/-- An end of the search: the approach start, or an entry of s into x. -/
def searchEnd : Formula := .or outsideZone entersX

/-- The halt found since the last end. -/
def haltFound : Formula := .since (.not searchEnd) halted
/-- An end reached with no halt since. -/
def endReached : Formula := .since (.not halted) (.and searchEnd (.not halted))

/-- Z at the observation before an entry of s into x (read at that entry). -/
def prevAtEntry (z : Formula) : Formula := .since entersX (.and z (.not entersX))

/-- The duty through one carrier: compliant on a halt found, violated on an end reached without
    one, unknown where the recording reaches neither. -/
def stoppedThrough : Formula :=
  .definedWhen (.or (prevAtEntry haltFound) (prevAtEntry endReached)) (prevAtEntry haltFound)

/-- Obligation: f9 (obligation): shall stop at a clearly marked stop line or, if there is none, before entering the crosswalk on the near side of the intersection or, if there is none, at the point nearest the intersection where the driver has a view of approaching traffic on the through highway -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.implies entersX
      (.and (.forallRegion (.lit "lane") "c" (.implies laneSel stoppedThrough))
            (.forallRegion (.lit "travel_region") "c" (.implies otherSel stoppedThrough))))

def rule : Rule :=
  { id := "NRS_484B_250_4_o2"
    laws := ["NRS-484B-250-4"]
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
      [ { span := "f9"
          why := "'on its upstream side' of the mark is read as a non-negative offset along the carrier's direction (the reference point on the mark itself counts), and the halt is counted only while s occupies the approach carrier c."
          kind := "reading" } ]
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_250_4_o2
