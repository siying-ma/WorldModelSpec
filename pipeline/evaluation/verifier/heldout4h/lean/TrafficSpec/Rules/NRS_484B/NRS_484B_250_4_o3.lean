/-
  NRS_484B_250_4_o3 — NRS-484B-250-4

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
    f9 (sibling): shall stop at a clearly marked stop line or, if there is none, before entering the crosswalk on the near side of the intersection or, if there is none, at the point nearest the intersection where the driver has a view of approaching traffic on the through highway
    f10 (condition): After making such a stop
    f11 (subject): the driver
    f12 (obligation): shall proceed
    f13 (standard): cautiously
    f14 (condition): yielding to vehicles which have previously completed a stop
    f15 (condition): or are within the intersection

  Elements (span → atoms, derived):
    f1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.intersection'], derived ['drv.position.enters_region']
    f2: atoms ['dev.traffic_signal', 'dev.governs', 'rel.occupies', 'st.lane', 'st.lane_enters', 'st.travel_region'], derived []
    f3: atoms ['dev.traffic_signal'], derived []
    f4: atoms ['dev.inoperative'], derived []
    f5: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    f10: atoms ['prim.region_offset_along', 'rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.lane_direction', 'st.region_geometry', 'st.stop_line'], derived ['drv.motion.at_rest']
    f11: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    f12: atoms ['rel.occupies', 'st.intersection'], derived ['drv.position.enters_region']
    f14: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.intersection', 'st.lane', 'st.lane_enters', 'st.travel_region'], derived ['drv.motion.at_rest']
    f15: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.intersection'], derived []

  How each span is written.
    f1/f5/f11: s is `ru_aggregate s DEF-NRS-484A-320::vehicle`; the entry is
      `drv_position_enters_region s x` over the intersections x of the scene (`existsRegion
      intersection`), x tied to s by `rel_occupies s x`.
    f2: the approach carrier c is a `travel_region` s occupies whose entrance end is x
      (`st_lane_enters c x`), lanes first as `st.lane_enters` states it: c is a lane
      (`existsRegion lane l, same l c`), or no lane s occupies enters x. A traffic-signal head d
      (`existsDevice traffic_signal`) governs c, or governs x itself beside that reading.
    f3/f4: `dev_traffic_signal_uncovered d` and `dev_inoperative d`, at the entry observation.
    f10: the stop is an observation at which s is at rest (`drv_motion_at_rest`, halt tolerance),
      occupies c and not x, and its body lies within p.stop_point_tolerance
      (`st_region_geometry_distance`) of the mark, the mark ahead of s's reference point along c's
      direction (`prim_region_offset_along s mark c > 0`, which reads `st.lane_direction`): the
      pavement stop line marking c (`st_entrance_of`, `st_stop_line_marked_by pavement`); where c
      has none, the crosswalk marking c, not overlapped (`rel_occupies`); where c has neither, x
      itself (the entrance end of c). "Without overlapping x" for the last place is carried by the
      stop's own "s does not occupy x" (the stop comes before this entry), stated once for all
      three places. The search bound: from the stop to the observation before the entry s
      occupied c at every observation and did not occupy x (`since`); "before this entry" is the
      rise of the negation of that search at the entry (`rises (not A)`: A held at the previous
      observation and fails at the entry, where s occupies x). So the search reaches no further
      back than s's continuous presence on c (the approach start) and no further than any
      previous presence in x.
    Applicability: some intersection x that s occupies and has occupied at every observation since
      an entry so qualified (`since (occupies s x) entry`).
    f12/f14/f15 (obligation (i)): at the entry (the whole selection of x and c re-written in the
      obligation, implication over every intersection), no vehicle v other than s occupies x; and
      no vehicle v other than s occupies an approach carrier c' into x (lanes first, as for s)
      that s does not occupy ("another approach carrier"), having been off x at every observation
      since an observation at which it was at rest on c' (`since (not occupies v x) (at_rest v
      and occupies v c')`), with the time since its halt rose larger than the time since s's halt
      rose (`Term.sinceRise` of `drv_motion_at_rest`, compared).
    f13 (obligation (ii), the record's operationalization): at every applicable observation, no
      road user u other than s has `prim_closest_approach_within s u p.conflict_horizon` with
      `prim_closest_approach_distance` below p.conflict_clearance, unless s is at rest or its
      `kin_accel_longitudinal` is at most minus p.conflict_response_deceleration.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_250_4_o3

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pConflictResponseDeceleration : Term := .param "p.conflict_response_deceleration"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

def vehicleId : String := "DEF-NRS-484A-320::vehicle"

/-- Road user `u` is a vehicle. -/
def isVehicle (u : String) : Formula := .atom "ru_aggregate" [.var u, .lit vehicleId] []

/-- `u`'s footprint overlaps region `r`. -/
def occ (u r : String) : Formula := .atom "rel_occupies" [.var u, .var r] []

/-- Carrier `c` enters intersection `x`. -/
def laneEnters (c x : String) : Formula := .atom "st_lane_enters" [.var c, .var x] []

/-- `u` at rest. -/
def atRest (u : String) : Formula := .derived "drv_motion_at_rest" [.var u] [pHaltSpeedTolerance]

/-- `u` enters region `r` here. -/
def entersRegion (u r : String) : Formula := .derived "drv_position_enters_region" [.var u, .var r] []

/-- `c` is an approach carrier of road user `u` into `x`, lanes first: `u` occupies `c`, `c` enters
    `x`, and `c` is a lane or no lane `u` occupies enters `x` (`l` a fresh variable name). -/
def approach (u c x l : String) : Formula :=
  .and (occ u c)
    (.and (laneEnters c x)
      (.or (.existsRegion (.lit "lane") l (.same (.var l) (.var c)))
           (.not (.existsRegion (.lit "lane") (l ++ "o") (.and (occ u (l ++ "o")) (laneEnters (l ++ "o") x))))))

/-- f2–f4: a traffic-signal head governing `c` (or `x`), uncovered and inoperative here. -/
def darkHead (c x : String) : Formula :=
  .existsDevice (.lit "traffic_signal") "d"
    (.and (.or (.atom "dev_governs" [.var "d", .var c] []) (.atom "dev_governs" [.var "d", .var x] []))
      (.and (.atom "dev_traffic_signal_uncovered" [.var "d"] [])
            (.atom "dev_inoperative" [.var "d"] [])))

/-- s's body within the stop-point tolerance of mark `r`, the mark ahead of s along `c`. -/
def nearUpstream (r c : String) : Formula :=
  .and (.cmp (.measure "st_region_geometry_distance" [vS, .var r]) .le pStopPointTolerance)
       (.cmp (.quantity "prim_region_offset_along" [vS, .var r, .var c] []) .gt zeroMetres)

/-- A pavement stop line `l` marking `c`'s entrance. -/
def pavementLine (l c : String) : Formula :=
  .and (.atom "st_entrance_of" [.var l, .var c] [])
       (.atom "st_stop_line_marked_by" [.var l, .lit "pavement"] [])

/-- f10: the place of such a stop on approach `c` into `x`. -/
def stopPlace (c x : String) : Formula :=
  .or (.existsRegion (.lit "stop_line") "sl" (.and (pavementLine "sl" c) (nearUpstream "sl" c)))
    (.and (.not (.existsRegion (.lit "stop_line") "sl0" (pavementLine "sl0" c)))
      (.or (.existsRegion (.lit "crosswalk") "cw"
              (.and (.atom "st_entrance_of" [.var "cw", .var c] [])
                (.and (.not (occ "s" "cw")) (nearUpstream "cw" c))))
           (.and (.not (.existsRegion (.lit "crosswalk") "cw0"
                          (.atom "st_entrance_of" [.var "cw0", .var c] [])))
                 (nearUpstream x c))))

/-- Since such a stop, s has stayed on `c` and off `x`. -/
def sinceStop (c x : String) : Formula :=
  .since (.and (occ "s" c) (.not (occ "s" x)))
    (.and (atRest "s") (.and (occ "s" c) (.and (.not (occ "s" x)) (stopPlace c x))))

/-- The entry this observation follows such a stop: the search held until the previous
    observation and fails here. -/
def afterStop (c x : String) : Formula := .rises (.not (sinceStop c x))

/-- f1–f4, f10: s enters `x` here through an approach carrier governed by an uncovered,
    inoperative signal head, after such a stop. -/
def entry (x : String) : Formula :=
  .and (entersRegion "s" x)
    (.existsRegion (.lit "travel_region") "c"
      (.and (approach "s" "c" x "l")
        (.and (darkHead "c" x) (afterStop "c" x))))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := isVehicle "s"

/-- Applicability: s occupies an intersection x and has occupied it at every observation since
    such an entry. -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.and (occ "s" "x") (.since (occ "s" "x") (entry "x")))

/-- f15: a vehicle other than s within `x`. -/
def withinX (x : String) : Formula :=
  .existsUser "v1" (.and (.not (.same (.var "v1") vS)) (.and (isVehicle "v1") (occ "v1" x)))

/-- f14: a vehicle other than s waiting on another approach into `x`, having come to rest there
    before s's halt began, and off `x` since. -/
def waitingEarlier (x : String) : Formula :=
  .existsUser "v2"
    (.and (.not (.same (.var "v2") vS))
      (.and (isVehicle "v2")
        (.existsRegion (.lit "travel_region") "c2"
          (.and (approach "v2" "c2" x "l2")
            (.and (.not (occ "s" "c2"))
              (.and (.since (.not (occ "v2" x)) (.and (atRest "v2") (occ "v2" "c2")))
                    (.cmp (.sinceRise (atRest "v2")) .gt (.sinceRise (atRest "s")))))))))

/-- f12, f14, f15: at such an entry, s yields. -/
def yields : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.implies (.and (occ "s" "x") (entry "x"))
      (.and (.not (withinX "x")) (.not (waitingEarlier "x"))))

/-- f13: a road user other than s in conflict with s. -/
def conflict (u : String) : Formula :=
  .and (.not (.same (.var u) vS))
    (.and (.derived "prim_closest_approach_within" [vS, .var u] [pConflictHorizon])
          (.cmp (.quantity "prim_closest_approach_distance" [vS, .var u] [pConflictHorizon]) .lt pConflictClearance))

/-- f13: proceeding cautiously. -/
def cautious : Formula :=
  .or (.not (.existsUser "u" (conflict "u")))
    (.or (atRest "s")
         (.cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pConflictResponseDeceleration)))

/-- Obligation: f12 (obligation): shall proceed; f13 (standard): cautiously -/
def obligation : Formula := .and yields cautious

def rule : Rule :=
  { id := "NRS_484B_250_4_o3"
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
          concepts := ["drv.motion.at_rest", "kin.accel_longitudinal", "prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.conflict_horizon", "p.conflict_clearance", "p.conflict_response_deceleration", "p.halt_speed_tolerance"]
          convention := "traffic-conflict technique: while s proceeds into and through the intersection, any other road user whose centre and s's approach within the time-to-collision horizon p.conflict_horizon to below the clearance p.conflict_clearance is a conflict; caution is shown where s is then at rest or decelerating by at least p.conflict_response_deceleration, a deceleration above coasting levels."
          surrogate := false } ]
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_250_4_o3
