/-
  NRS_484B_250_4_o2 — NRS-484B-250-4

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (trigger): When a vehicle enters an intersection
    s2 (condition): controlled by a traffic-control signal which is installed and has its vehicular signals uncovered, but is inoperative at the time the vehicle enters the intersection,
    s3 (subject): the driver of the vehicle
    s4 (sibling): shall proceed as if a stop sign had been erected at each entrance to the intersection and shall stop at a clearly marked stop line or, if there is none, before entering the crosswalk on the near side of the intersection or, if there is none, at the point nearest the intersection where the driver has a view of approaching traffic on the through highway.
    t1 (condition): After making such a stop, the driver
    t2 (standard): shall proceed cautiously,
    t3 (obligation): yielding
    t4 (condition): to vehicles which have previously completed a stop
    t5 (condition): or are within the intersection.

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.intersection', 'st.lane_enters', 'st.lane', 'st.roadway'], derived ['drv.position.enters_region']
    s2: atoms ['dev.traffic_signal', 'dev.inoperative', 'dev.governs', 'st.lane_enters', 'rel.occupies', 'st.intersection', 'st.lane', 'st.roadway'], derived []
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    t1: atoms ['prim.region_offset_along', 'rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.highway', 'st.intersection', 'st.lane_direction', 'st.lane_enters', 'st.on_way', 'st.region_geometry', 'st.sight_along_way', 'st.stop_line', 'st.lane', 'st.roadway'], derived ['drv.motion.at_rest']
    t3: atoms ['rel.occupies', 'st.intersection'], derived ['drv.motion.at_rest']
    t4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.lane_enters', 'st.entrance_of', 'st.stop_line', 'st.crosswalk', 'st.region_geometry', 'st.intersection', 'st.lane', 'st.roadway'], derived ['drv.motion.at_rest']
    t5: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.intersection'], derived []

  How each span is written:
    s1/s3: the subject is ru_aggregate DEF-NRS-484A-320::vehicle; the entry is
      drv_position_enters_region of an intersection I (st.intersection) at an observation at
      which ego also occupies (rel_occupies) a carrier c — a lane or a roadway recorded as a
      directed approach (st.lane, st.roadway) — with st_lane_enters c I. The judged observations
      are those at which ego occupies I and has occupied it continuously since that entry
      (`since`), the record's t3 narrowing.
    s2: at the entry observation, some traffic_signal head governs (dev_governs) c or I, and every
      head that governs c or I is uncovered (dev_traffic_signal_uncovered) and inoperative
      (dev_inoperative).
    t1 (with s4): "such a stop" is searched back from the entry over the stretch ego occupied c
      (`since (occupies c)`): ego at rest (drv_motion_at_rest, p.speed_resolution) on c, outside
      I, at the place s4 orders: (a) a stop line marking c (st_entrance_of) within
      p.stop_point_tolerance of the body (st_region_geometry_distance); else (b) a crosswalk
      marking c, not occupied, ahead along c (prim_region_offset_along > 0, along
      st.lane_direction) and within the tolerance; else (c) neither marking c, I ahead along c,
      and the sight along a through highway (a highway I lies on that c does not, st_on_way) at
      least p.stop_view_sight_distance (st_sight_along_way).
    t4: another vehicle v (ru_aggregate, not ego) on a carrier c2 ≠ c entering I, whose latest
      halt on c2 outside I within the tolerance of the stop line or crosswalk marking c2 or, where
      neither marks it, of I, began earlier than ego's latest halt at the place on c: sinceRise of
      v's halt greater than sinceRise of ego's.
    t5: another vehicle v that occupies I.
    t2/t3: through every selected (I, c) and to every vehicle owed precedence, ego is at rest or
      not in conflict: not both prim_closest_approach_within (p.right_of_way_horizon) and
      prim_closest_approach_distance below p.right_of_way_clearance.
  Choices the record left open: none on the duty or the standard; the conditions are carried as
  mapped (the place of t1 as written above).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_250_4_o2

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pRightOfWayClearance : Term := .param "p.right_of_way_clearance"
def pRightOfWayHorizon : Term := .param "p.right_of_way_horizon"
def pSpeedResolution : Term := .param "p.speed_resolution"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"
def pStopViewSightDistance : Term := .param "p.stop_view_sight_distance"

def zeroMetres : Term := .lit Q.zero .metre

/-! ### Leaves -/

def av (n : String) : Arg := .var n

/-- ru.aggregate=DEF-NRS-484A-320::vehicle (s1, s3, t4, t5). -/
def vehicle (u : String) : Formula :=
  .atom "ru_aggregate" [av u, .lit "DEF-NRS-484A-320::vehicle"] []

/-- rel.occupies: the road user's footprint overlaps the region. -/
def occ (u r : String) : Formula := .atom "rel_occupies" [av u, av r] []

/-- st.lane_enters: carrier `c` is an approach to intersection `i`. -/
def entersI (c i : String) : Formula := .atom "st_lane_enters" [av c, av i] []

/-- st.entrance_of: line or crossing `mk` marks carrier `c`'s entrance. -/
def entranceOf (mk c : String) : Formula := .atom "st_entrance_of" [av mk, av c] []

/-- drv.motion.at_rest with the speed resolution. -/
def atRest (u : String) : Formula := .derived "drv_motion_at_rest" [av u] [pSpeedResolution]

/-- st.region_geometry: the body's ground distance to the region is within the stop-point tolerance. -/
def nearMark (u r : String) : Formula :=
  .cmp (.measure "st_region_geometry_distance" [av u, av r]) .le pStopPointTolerance

/-- prim.region_offset_along: region `r` lies ahead of `u`'s reference point along carrier `c`. -/
def ahead (u r c : String) : Formula :=
  .cmp (.quantity "prim_region_offset_along" [av u, av r, av c] []) .gt zeroMetres

/-- A directed approach carrier: a lane (or a kind refining it) or a roadway recorded as one
    (st.lane, st.roadway, the carrier kinds the elements name). -/
def existsCarrier (x : String) (φ : Formula) : Formula :=
  .or (.existsRegion (.lit "lane") x φ) (.existsRegion (.lit "roadway") x φ)

def forallCarrier (x : String) (φ : Formula) : Formula :=
  .and (.forallRegion (.lit "lane") x φ) (.forallRegion (.lit "roadway") x φ)

/-- Some region of `kind` marks carrier `c`'s entrance (st.stop_line / st.crosswalk, st.entrance_of). -/
def markedBy (kind mk c : String) : Formula :=
  .existsRegion (.lit kind) mk (entranceOf mk c)

/-! ### s2: the signal heads governing the approach or the intersection, at the entry observation -/

def governsEither (d c i : String) : Formula :=
  .or (.atom "dev_governs" [av d, av c] []) (.atom "dev_governs" [av d, av i] [])

/-- At least one traffic signal head governs carrier `c` or intersection `i`, and every one that
    does is uncovered (dev.traffic_signal's attribute) and inoperative (dev.inoperative). -/
def signalsInoperative (c i : String) : Formula :=
  .and
    (.existsDevice (.lit "traffic_signal") "dSig" (governsEither "dSig" c i))
    (.forallDevice (.lit "traffic_signal") "dAll"
      (.implies (governsEither "dAll" c i)
        (.and (.atom "dev_traffic_signal_uncovered" [av "dAll"] [])
              (.atom "dev_inoperative" [av "dAll"] []))))

/-! ### t1 (with s4, sibling): "such a stop" — the subject's halt at the place, on its approach `c` -/

/-- A stop line marks `c` and the body halts within the tolerance of it. -/
def egoAtLine (c : String) : Formula :=
  .existsRegion (.lit "stop_line") "lEgo" (.and (entranceOf "lEgo" c) (nearMark "ego" "lEgo"))

/-- None is marked; a crosswalk marks `c`; the body halts before entering it, within the tolerance. -/
def egoBeforeCrosswalk (c : String) : Formula :=
  .existsRegion (.lit "crosswalk") "xEgo"
    (.and (entranceOf "xEgo" c)
      (.and (.not (occ "ego" "xEgo"))
        (.and (ahead "ego" "xEgo" c) (nearMark "ego" "xEgo"))))

/-- Neither is marked: the subject halts before the intersection, which lies ahead along `c`, with
    a view of approaching traffic along a through highway (a highway the intersection lies on that
    `c` does not) of at least the stop-view sight distance. -/
def egoAtView (c i : String) : Formula :=
  .and (ahead "ego" i c)
    (.existsRegion (.lit "highway") "wThru"
      (.and (.atom "st_on_way" [av i, av "wThru"] [])
        (.and (.not (.atom "st_on_way" [av c, av "wThru"] []))
          (.cmp (.measure "st_sight_along_way" [av "ego", av "wThru"]) .ge pStopViewSightDistance))))

/-- The place of the stop, in the order s4 gives. -/
def egoStopPlace (c i : String) : Formula :=
  .or (egoAtLine c)
    (.or (.and (.not (markedBy "stop_line" "lNo1" c)) (egoBeforeCrosswalk c))
      (.and (.not (markedBy "stop_line" "lNo2" c))
        (.and (.not (markedBy "crosswalk" "xNo2" c)) (egoAtView c i))))

/-- The subject at rest at the place, on its approach `c`, not yet in the intersection. -/
def egoHalt (c i : String) : Formula :=
  .and (atRest "ego") (.and (occ "ego" c) (.and (.not (occ "ego" i)) (egoStopPlace c i)))

/-! ### s1 + s2 + t1: the entry and the selection of the intersection and the approach -/

/-- The entry observation: ego enters `i` from `c`, which enters `i`, the signals governing `c` or
    `i` inoperative there, and the approach search finding the halt at the place since which ego
    has stayed on `c`. -/
def entry (c i : String) : Formula :=
  .and (.derived "drv_position_enters_region" [av "ego", av i] [])
    (.and (occ "ego" c)
      (.and (signalsInoperative c i)
        (.since (occ "ego" c) (egoHalt c i))))

/-- Ego is in intersection `i`, approach `c` enters it, and ego has stayed in `i` since its entry
    from `c` (the duty runs from the entry until it leaves, the record's t3 narrowing). -/
def selection (c i : String) : Formula :=
  .and (occ "ego" i) (.and (entersI c i) (.since (occ "ego" i) (entry c i)))

/-! ### t4 / t5: the vehicles owed precedence -/

/-- `u` at rest on its approach `c2`, outside the intersection, within the tolerance of the stop
    line or crosswalk marking `c2` or, where neither marks it, of the intersection. -/
def otherHalt (u c2 i : String) : Formula :=
  .and (atRest u)
    (.and (occ u c2)
      (.and (.not (occ u i))
        (.or (.existsRegion (.lit "stop_line") "lOth" (.and (entranceOf "lOth" c2) (nearMark u "lOth")))
          (.or (.existsRegion (.lit "crosswalk") "xOth" (.and (entranceOf "xOth" c2) (nearMark u "xOth")))
            (.and (.not (markedBy "stop_line" "lOthNo" c2))
              (.and (.not (markedBy "crosswalk" "xOthNo" c2)) (nearMark u i)))))))

/-- Vehicle `u`, another than ego, is owed precedence: it is within the intersection (t5), or it
    is on another approach `c2` into the intersection and its latest halt there began before the
    subject's latest halt on `c` (t4). -/
def owed (u c i : String) : Formula :=
  .and (vehicle u)
    (.and (.not (.same (av u) vEgo))
      (.or (occ u i)
        (existsCarrier "c2"
          (.and (occ u "c2")
            (.and (entersI "c2" i)
              (.and (.not (.same (av "c2") (av c)))
                (.cmp (.sinceRise (otherHalt u "c2" i)) .gt (.sinceRise (egoHalt c i)))))))))

/-! ### t2 / t3: yielding, bounded by the conflict criterion -/

/-- Ego at rest, or not in conflict with `u`: not both a closest approach within the horizon and a
    centre distance there below the clearance. -/
def yields (u : String) : Formula :=
  .or (atRest "ego")
    (.not (.and (.derived "prim_closest_approach_within" [vEgo, av u] [pRightOfWayHorizon])
                (.cmp (.quantity "prim_closest_approach_distance" [vEgo, av u] [pRightOfWayHorizon])
                  .lt pRightOfWayClearance)))

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsEgo : Formula := vehicle "ego"

/-- Applicability: s1 (trigger): When a vehicle enters an intersection; s2 (condition): controlled by a traffic-control signal which is installed and has its vehicular signals uncovered, but is inoperative at the time the vehicle enters the intersection,; t1 (condition): After making such a stop, the driver; t4 (condition): to vehicles which have previously completed a stop; t5 (condition): or are within the intersection. -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "I"
    (existsCarrier "c"
      (.and (selection "c" "I") (.existsUser "v" (owed "v" "c" "I"))))

/-- Obligation: t2 (standard): shall proceed cautiously,; t3 (obligation): yielding.
    Through every selected intersection and approach (st.lane_enters: owed through each), to every
    vehicle owed precedence. -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "I"
    (forallCarrier "c"
      (.implies (selection "c" "I")
        (.forallUser "v" (.implies (owed "v" "c" "I") (yields "v")))))

def rule : Rule :=
  { id := "NRS_484B_250_4_o2"
    laws := ["NRS-484B-250-4"]
    binders :=
      [ { name := "ego", cls := clsEgo } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "proceed cautiously, yielding: the danger of a crash that giving precedence avoids"
          concepts := ["drv.motion.at_rest", "prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.right_of_way_horizon", "p.right_of_way_clearance", "p.speed_resolution"]
          convention := "Time-to-collision conflict criterion of the traffic conflict technique: the subject proceeds cautiously where it is at rest at every observation at which, under constant velocities, its centre and that of a vehicle owed precedence reach their closest approach within the horizon (prim.closest_approach_within) at a centre distance below the clearance (prim.closest_approach_distance). Direction, speed and proximity enter through the velocities and positions the primitives read, so the bound moves with them."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_250_4_o2
