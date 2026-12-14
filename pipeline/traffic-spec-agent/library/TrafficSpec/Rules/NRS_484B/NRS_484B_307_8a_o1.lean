/-
  NRS_484B_307_8a_o1 — NRS-484B-307-8a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 8.
    s2 (trigger): Where the signal is a steady red signal alone
    s3 (boilerplate): (a)
    s4 (subject): Vehicular traffic
    s5 (condition): facing the signal
    s6 (obligation): must stop before entering the crosswalk on the nearest side of the intersection where the sign or pavement marking indicates where the stop must be made, or in the absence of any such crosswalk, sign or marking, then before entering the intersection
    s7 (boilerplate): and
    s8 (sibling): except as otherwise provided in paragraphs (c) and (d) [(c) is appended below, NRS-484B-307-8d]
    s9 (sibling): must remain stopped or standing until the green signal is shown
    s10 (sibling): (c) After complying with the requirement to stop, ... (sibling, not carried)

  Elements (span → atoms, derived):
    s2: atoms ['dev.governs', 'dev.traffic_signal', 'rel.occupies', 'st.intersection', 'st.lane', 'st.lane_enters', 'st.travel_region'], derived []
    s4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s5: atoms ['dev.governs', 'dev.traffic_signal', 'rel.occupies', 'st.lane_enters', 'st.travel_region'], derived []
    s6: atoms ['prim.region_offset_along', 'rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'st.lane_direction', 'st.lane_enters', 'st.region_geometry', 'st.stop_line'], derived ['drv.motion.at_rest', 'drv.position.enters_region']

  How each is written.
    s4: `clsS` — both admitted aggregates, `ru_aggregate s "<id>"`, conjoined (vehicular traffic).
    s2/s5: the approach carrier `carrier c x` — c a travel region s occupies (`rel_occupies`) whose
      entrance end is the intersection x (`st_lane_enters c x`), and c a lane (`existsRegion lane`
      equal to c) or no lane s occupies enters x (the st.lane_enters guard for carriers of other
      kinds). "The signal ... a steady red signal alone ... facing": `allRed c` — some traffic
      signal head governs c (`dev_governs`), and every head governing c shows circular_red and none
      of the other states of the enumeration (`dev_traffic_signal_shows`).
    s6: the governing mark of c, in order: the stop lines recorded as marking c (`st_entrance_of`);
      where no stop line marks c, the crosswalks recorded as marking c; where neither, the edge of x.
      The event is `drv_position_enters_region` of the mark (for the edge: of x, with s occupying c
      at the observation before, written `¬ drv_position_enters_region s c` beside `occupies s c`
      of the carrier selection). The act (`actAt`): `drv_motion_at_rest` (p.halt_speed_tolerance), s on c,
      `prim_region_offset_along s mark c > 0` (short of the mark along c's designated direction),
      `st_region_geometry_distance s mark ≤ p.stop_point_tolerance`, footprint off the mark and
      off x. The reset (`upstream`): s on c, short of every mark of that kind marking c and farther
      from each than p.stop_point_tolerance. The search (`searchMet`): with
        W := since (¬ occupies s mark ∧ ¬ upstream) act
      (an act at some observation, and after it neither the reset nor any overlap of the mark —
      the previous occurrence of the event is the observation at which s's footprint last entered
      the mark), the duty at the event is W at the observation just before the event. Core has no
      "previous observation" operator, so it is written `rises (occupies s mark ∨ ¬ W)`: at the
      event the mark is occupied, so this is exactly "¬ occupies s mark ∧ W" at the observation
      before. A search reaching the recording's first observation without the act is false
      (violated), as the record states.
      Several carriers, several marks: the obligation quantifies every carrier and every mark of
      the selected kind whose event occurs (met through every one).
    st.lane_direction is read through `prim_region_offset_along`, whose contract reads it.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_8a_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- A disjunction of a non-empty list. -/
def orList : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: ψs => .or φ (orList ψs)

/-- A conjunction of a non-empty list. -/
def andList : List Formula → Formula
  | [] => .tt
  | [φ] => φ
  | φ :: ψs => .and φ (andList ψs)

-- Leaves.
def occ (r : String) : Formula := .atom "rel_occupies" [vS, .var r] []
def entersR (r : String) : Formula := .derived "drv_position_enters_region" [vS, .var r] []
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]
def laneEnters (c x : String) : Formula := .atom "st_lane_enters" [.var c, .var x] []
def entranceOf (m c : String) : Formula := .atom "st_entrance_of" [.var m, .var c] []
def governs (d c : String) : Formula := .atom "dev_governs" [.var d, .var c] []
def shows (d i : String) : Formula := .atom "dev_traffic_signal_shows" [.var d, .lit i] []
def offsetAlong (m c : String) : Term := .quantity "prim_region_offset_along" [vS, .var m, .var c] []
def distTo (m : String) : Term := .measure "st_region_geometry_distance" [vS, .var m]
def shortOf (m c : String) : Formula := .cmp (offsetAlong m c) .gt zeroMetres
def withinTol (m : String) : Formula := .cmp (distTo m) .le pStopPointTolerance
def beyondTol (m : String) : Formula := .cmp (distTo m) .gt pStopPointTolerance

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-285::traffic, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-285::traffic"] [])
       (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- c is a lane (a kind refining a lane included). -/
def isLane (c : String) : Formula :=
  .existsRegion (.lit "lane") "l_kind" (.same (.var "l_kind") (.var c))

/-- Some lane s occupies enters x. -/
def laneApproachOccupied (x : String) : Formula :=
  .existsRegion (.lit "lane") "l_app" (.and (occ "l_app") (laneEnters "l_app" x))

/-- c is an approach carrier of s into x, taken as st.lane_enters states. -/
def carrier (c x : String) : Formula :=
  andList [occ c, laneEnters c x, .or (isLane c) (.not (laneApproachOccupied x))]

/-- The states of a traffic signal head other than circular_red. -/
def otherStates : List String :=
  [ "circular_green", "circular_yellow", "flashing_red", "flashing_yellow", "dark", "unknown"
  , "green_arrow(left)", "green_arrow(right)", "green_arrow(straight)", "green_arrow(u_turn)"
  , "yellow_arrow(left)", "yellow_arrow(right)", "yellow_arrow(straight)", "yellow_arrow(u_turn)"
  , "red_arrow(left)", "red_arrow(right)", "red_arrow(straight)", "red_arrow(u_turn)"
  , "flashing_yellow_arrow(left)", "flashing_yellow_arrow(right)", "flashing_yellow_arrow(straight)"
  , "flashing_yellow_arrow(u_turn)" ]

/-- Head d displays a steady circular red and no other state. -/
def redAlone (d : String) : Formula :=
  .and (shows d "circular_red") (.not (orList (otherStates.map (shows d ·))))

/-- Some traffic signal head governs c, and every head governing c shows a steady red alone. -/
def allRed (c : String) : Formula :=
  .and (.existsDevice (.lit "traffic_signal") "d_any" (governs "d_any" c))
       (.forallDevice (.lit "traffic_signal") "d_all" (.implies (governs "d_all" c) (redAlone "d_all")))

/-- Some region of kind k is recorded as marking c. -/
def marked (k v c : String) : Formula := .existsRegion (.lit k) v (entranceOf v c)

/-- The edge event: s enters x, having occupied c at the observation before (s occupies c here,
    by the carrier selection, so this is "s did not enter c here"). -/
def edgeEvent (c x : String) : Formula := .and (entersR x) (.not (entersR c))

/-- s's event of passing c's governing mark here. -/
def event (c x : String) : Formula :=
  orList
    [ .existsRegion (.lit "stop_line") "sl_ev" (.and (entranceOf "sl_ev" c) (entersR "sl_ev"))
    , .and (.not (marked "stop_line" "sl_no" c))
        (.existsRegion (.lit "crosswalk") "cw_ev" (.and (entranceOf "cw_ev" c) (entersR "cw_ev")))
    , andList [.not (marked "stop_line" "sl_no" c), .not (marked "crosswalk" "cw_no" c), edgeEvent c x] ]

/-- Applicability: s2 (trigger): Where the signal is a steady red signal alone; s5 (condition): facing the signal -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.existsRegion (.lit "travel_region") "c"
      (andList [carrier "c" "x", allRed "c", event "c" "x"]))

/-- The act at mark m (a stop line or a crosswalk marking c): at rest on c, short of m along c's
    direction and within the stop-point tolerance of it, its footprint off m and off x. -/
def actAt (m c x : String) : Formula :=
  andList [atRest, occ c, shortOf m c, withinTol m, .not (occ m), .not (occ x)]

/-- The act at the edge of x. -/
def actEdge (c x : String) : Formula :=
  andList [atRest, occ c, shortOf x c, withinTol x, .not (occ x)]

/-- s on c outside the stopping zone, upstream, of every mark of kind k marking c. -/
def upstream (k v c : String) : Formula :=
  .and (occ c) (.forallRegion (.lit k) v (.implies (entranceOf v c) (.and (shortOf v c) (beyondTol v))))

/-- s on c outside the stopping zone of the edge of x, upstream. -/
def upstreamEdge (c x : String) : Formula :=
  andList [occ c, shortOf x c, beyondTol x]

/-- At the event of entering mark m: the act was found searching back from the observation before
    the event, ended by the reset (upstream) or by an earlier overlap of m (the previous event). -/
def searchMet (m : String) (reset act : Formula) : Formula :=
  .rises (.or (occ m) (.not (.since (.and (.not (occ m)) (.not reset)) act)))

/-- The duty through carrier c into x. -/
def duty (c x : String) : Formula :=
  andList
    [ .forallRegion (.lit "stop_line") "sl"
        (.implies (.and (entranceOf "sl" c) (entersR "sl"))
          (searchMet "sl" (upstream "stop_line" "sl_up" c) (actAt "sl" c x)))
    , .implies (.not (marked "stop_line" "sl_no" c))
        (.forallRegion (.lit "crosswalk") "cw"
          (.implies (.and (entranceOf "cw" c) (entersR "cw"))
            (searchMet "cw" (upstream "crosswalk" "cw_up" c) (actAt "cw" c x))))
    , .implies (andList [.not (marked "stop_line" "sl_no" c), .not (marked "crosswalk" "cw_no" c), edgeEvent c x])
        (searchMet x (upstreamEdge c x) (actEdge c x)) ]

/-- Obligation: s6 (obligation): must stop before entering the crosswalk on the nearest side of the intersection where the sign or pavement marking indicates where the stop must be made, or in the absence of any such crosswalk, sign or marking, then before entering the intersection -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.forallRegion (.lit "travel_region") "c"
      (.implies (.and (carrier "c" "x") (allRed "c")) (duty "c" "x")))

def rule : Rule :=
  { id := "NRS_484B_307_8a_o1"
    laws := ["NRS-484B-307-8a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.deviceInstruction]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_307_8a_o1
