/-
  NRS_484B_250_4_o2 — NRS-484B-250-4

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    g1 (subject): 4. When a vehicle
    g2 (trigger): enters an intersection
    g3 (trigger): controlled by a traffic-control signal
    g4 (trigger): which is installed and has its vehicular signals uncovered,
    g5 (trigger): but is inoperative at the time the vehicle enters the intersection,
    g6 (subject): the driver of the vehicle
    g7 (sibling): shall proceed as if a stop sign had been erected at each entrance to the intersection and shall stop at a clearly marked stop line or, if there is none, before entering the crosswalk on the near side of the intersection or, if there is none, at the point nearest the intersection where the driver has a view of approaching traffic on the through highway.
    g10 (condition): After making such a stop,
    g11 (standard): the driver shall proceed cautiously,
    g12 (obligation): yielding to vehicles which have previously completed a stop or are within the intersection.

  Elements (span → atoms, derived):
    g1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    g2: atoms ['rel.occupies', 'st.intersection'], derived ['drv.position.enters_region']
    g3: atoms ['dev.traffic_signal', 'dev.governs', 'st.lane_enters', 'st.lane', 'st.travel_region'], derived []
    g4: atoms ['dev.traffic_signal'], derived []
    g5: atoms ['dev.inoperative'], derived ['drv.position.enters_region']
    g6: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    g10: atoms ['prim.region_offset_along', 'rel.occupies', 'st.entrance_of', 'st.stop_line', 'st.crosswalk', 'st.region_geometry', 'st.intersection', 'st.lane_enters'], derived ['drv.motion.at_rest']
    g12: atoms ['prim.closest_approach_within', 'prim.closest_approach_distance', 'rel.occupies', 'ru.aggregate=DEF-NRS-484A-320::vehicle', 'st.intersection', 'st.lane_enters', 'st.travel_region'], derived ['drv.motion.at_rest', 'drv.position.enters_region']

  How each is written.
    g1/g6: the class of `s` is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    g2: an intersection `x` (region quantifier of kind `intersection`); the entry is
        `drv_position_enters_region s x`; "overlaps x continuously since it entered" is
        `since (rel_occupies s x) (<entry observation>)`.
    g3: the approach carrier `c` ranges over `travel_region`: `st_lane_enters c x`, `rel_occupies s c`,
        and the guard of `st.lane_enters` — `c` is a lane (`st_lane c`), or no lane `s` occupies enters
        `x`. "Controlled by a traffic-control signal": some traffic-signal head (device quantifier of
        kind `traffic_signal`) uncovered and governing `c` or `x` (`dev_governs`), at the entry.
    g4: uncovered is `dev_traffic_signal_uncovered` (the uncovered attribute of `dev.traffic_signal`);
        installed is read from the head's presence (the plan's observable reading).
    g5: every uncovered head governing `c` or `x` is `dev_inoperative`, at the entry observation.
    g10: "such a stop" — `S` = `since (rel_occupies s c ∧ ¬rel_occupies s x) (halt)`, the halt being
        `drv_motion_at_rest s` on `c`, off `x`, at the place: a pavement stop line recorded as marking
        `c` (`st_entrance_of`, `st_stop_line_marked_by … pavement`) with `s`'s reference point not past
        it along `c` (`prim_region_offset_along ≥ 0`) and its body within `p.stop_point_tolerance` of it
        (`st_region_geometry_distance`); else, no such line, a crosswalk marking `c`, `s` off it and short
        of it (offset > 0) within the tolerance; else, no such crosswalk either, short of `x` (offset > 0)
        within the tolerance. "Not followed by an entry into x before this one": `S` must hold at the
        observation before the entry; since `S` is false at the entry itself (`s` is in `x`), that is
        `rises (¬S)` at the entry observation. The halt is on `c` with `s` on `c` from it to the entry
        (the approach start on `c` bounds it).
    g11: operationalization: at every observation where the rule applies (from the entry, while `s`
        overlaps `x`), no road user `u` other than `s`, whatever its class, has
        `prim_closest_approach_within s u p.conflict_horizon` with
        `prim_closest_approach_distance s u p.conflict_horizon < p.conflict_clearance`.
    g12: at the entry observation, for every intersection `x` the obligation selects again as the
        applicability did (`s` overlaps `x`, enters it, through an approach carrier `c` written as in g3):
        (a) no vehicle `o` other than `s` overlapping `x` in conflict with `s` (the g11 test); and
        (b) no vehicle `o` other than `s`, its footprint on an approach carrier `e` into `x`
        (`travel_region`, `st_lane_enters e x`) that `s` does not occupy, off `x`, at rest, whose time
        since coming to rest (`sinceRise (drv_motion_at_rest o)`) exceeds `s`'s (it has been at rest
        without a break since before `s`'s halt began).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_250_4_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- Quantifier variables. -/
def vX : Arg := .var "x"
def vC : Arg := .var "c"
def vK : Arg := .var "k"
def vD : Arg := .var "d"
def vL : Arg := .var "l"
def vW : Arg := .var "w"
def vE : Arg := .var "e"
def vO : Arg := .var "o"
def vU : Arg := .var "u"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

def vehicleAggregate : String := "DEF-NRS-484A-320::vehicle"

/-- Membership of the admitted aggregate `DEF-NRS-484A-320::vehicle`. -/
def isVehicle (a : Arg) : Formula := .atom "ru_aggregate" [a, .lit vehicleAggregate] []

def occ (a r : Arg) : Formula := .atom "rel_occupies" [a, r] []
def entersInto (c x : Arg) : Formula := .atom "st_lane_enters" [c, x] []
def marks (m c : Arg) : Formula := .atom "st_entrance_of" [m, c] []
def atRest (a : Arg) : Formula := .derived "drv_motion_at_rest" [a] [pHaltSpeedTolerance]
def entersX : Formula := .derived "drv_position_enters_region" [vS, vX] []

/-- Signed distance from `s`'s reference point to region `r` along carrier `c`. -/
def offsetAlong (r : Arg) : Term := .quantity "prim_region_offset_along" [vS, r, vC] []
/-- Ground distance from `s`'s body to region `r`, within the stop-point tolerance. -/
def nearTo (r : Arg) : Formula :=
  .cmp (.measure "st_region_geometry_distance" [vS, r]) .le pStopPointTolerance

/-- A conflict of `s` with road user `a`: the centres approach within the horizon to below the
    clearance. -/
def conflictWith (a : Arg) : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, a] [pConflictHorizon])
       (.cmp (.quantity "prim_closest_approach_distance" [vS, a] [pConflictHorizon]) .lt pConflictClearance)

/-- g3: `c` is an approach carrier of `s` into `x`: it enters `x`, `s` occupies it, and it is a lane
    or no lane `s` occupies enters `x`. -/
def approachCarrier : Formula :=
  .and (entersInto vC vX)
    (.and (occ vS vC)
      (.or (.atom "st_lane" [vC] [])
           (.not (.existsRegion (.lit "lane") "k" (.and (occ vS vK) (entersInto vK vX))))))

/-- g3–g5: some uncovered traffic-signal head governs `c` or `x`, and every uncovered head
    governing `c` or `x` is inoperative. -/
def signalInoperative : Formula :=
  .and
    (.existsDevice (.lit "traffic_signal") "d"
      (.and (.atom "dev_traffic_signal_uncovered" [vD] [])
            (.or (.atom "dev_governs" [vD, vC] []) (.atom "dev_governs" [vD, vX] []))))
    (.forallDevice (.lit "traffic_signal") "d"
      (.implies
        (.and (.atom "dev_traffic_signal_uncovered" [vD] [])
              (.or (.atom "dev_governs" [vD, vC] []) (.atom "dev_governs" [vD, vX] [])))
        (.atom "dev_inoperative" [vD] [])))

/-- g10: the place of the stop on `c` into `x`. -/
def stopPlace : Formula :=
  .or
    (.existsRegion (.lit "stop_line") "l"
      (.and (marks vL vC)
        (.and (.atom "st_stop_line_marked_by" [vL, .lit "pavement"] [])
          (.and (.cmp (offsetAlong vL) .ge zeroMetres) (nearTo vL)))))
    (.and
      (.not (.existsRegion (.lit "stop_line") "l"
        (.and (marks vL vC) (.atom "st_stop_line_marked_by" [vL, .lit "pavement"] []))))
      (.or
        (.existsRegion (.lit "crosswalk") "w"
          (.and (marks vW vC)
            (.and (.not (occ vS vW))
              (.and (.cmp (offsetAlong vW) .gt zeroMetres) (nearTo vW)))))
        (.and
          (.not (.existsRegion (.lit "crosswalk") "w" (marks vW vC)))
          (.and (.cmp (offsetAlong vX) .gt zeroMetres) (nearTo vX)))))

/-- g10: since the halt at the place, `s` stayed on `c` and off `x`. -/
def stoppedOnApproach : Formula :=
  .since (.and (occ vS vC) (.not (occ vS vX)))
    (.and (atRest vS) (.and (occ vS vC) (.and (.not (occ vS vX)) stopPlace)))

/-- g10: "after making such a stop", read at the entry: the stop held at the observation before. -/
def afterStop : Formula := .rises (.not stoppedOnApproach)

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := isVehicle vS

/-- Applicability: g2 (trigger): enters an intersection; g3 (trigger): controlled by a traffic-control signal; g4 (trigger): which is installed and has its vehicular signals uncovered,; g5 (trigger): but is inoperative at the time the vehicle enters the intersection,; g10 (condition): After making such a stop, -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.existsRegion (.lit "travel_region") "c"
      (.since (occ vS vX)
        (.and entersX (.and approachCarrier (.and signalInoperative afterStop)))))

/-- g12 (a): no vehicle other than `s` within `x` in conflict with `s`. -/
def yieldWithin : Formula :=
  .not (.existsUser "o"
    (.and (.not (.same vO vS)) (.and (isVehicle vO) (.and (occ vO vX) (conflictWith vO)))))

/-- g12 (b): no vehicle other than `s` that completed a stop before `s` on another approach into `x`
    and is still waiting there. -/
def yieldStopped : Formula :=
  .not (.existsUser "o"
    (.and (.not (.same vO vS))
      (.and (isVehicle vO)
        (.and (.existsRegion (.lit "travel_region") "e"
                (.and (entersInto vE vX) (.and (occ vO vE) (.not (occ vS vE)))))
          (.and (.not (occ vO vX))
            (.and (atRest vO)
              (.cmp (.sinceRise (atRest vO)) .gt (.sinceRise (atRest vS)))))))))

/-- g11: no road user of the scene other than `s`, whatever its class, in conflict with `s`. -/
def cautious : Formula :=
  .not (.existsUser "u" (.and (.not (.same vU vS)) (conflictWith vU)))

/-- Obligation: g11 (standard): the driver shall proceed cautiously,; g12 (obligation): yielding to vehicles which have previously completed a stop or are within the intersection. -/
def obligation : Formula :=
  .and
    (.forallRegion (.lit "intersection") "x"
      (.implies
        (.and (occ vS vX)
          (.and entersX (.existsRegion (.lit "travel_region") "c" approachCarrier)))
        (.and yieldWithin yieldStopped)))
    cautious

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
    operationalizations :=
      [ { standard := "proceed cautiously"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within", "rel.occupies", "st.intersection"]
          params := ["p.conflict_clearance", "p.conflict_horizon"]
          convention := "Traffic-conflict technique: from its entry into the intersection, at each observation while its footprint overlaps it, s proceeds cautiously where no road user of the scene other than s, whatever its class, approaches it within the time-to-collision threshold p.conflict_horizon to a closest-approach centre distance below p.conflict_clearance."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_250_4_o2
