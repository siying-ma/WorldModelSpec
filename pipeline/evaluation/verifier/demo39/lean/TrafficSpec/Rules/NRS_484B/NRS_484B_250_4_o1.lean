/-
  NRS_484B_250_4_o1 — NRS-484B-250-4

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 4. When
    s2 (subject): a vehicle
    s3 (trigger): enters an intersection
    s4 (condition): controlled by a traffic-control signal which is installed and has its vehicular signals uncovered, but is inoperative at the time the vehicle enters the intersection
    s5 (subject): the driver of the vehicle
    s6 (obligation): shall proceed as if a stop sign had been erected at each entrance to the intersection and shall stop at a clearly marked stop line or, if there is none, before entering the crosswalk on the near side of the intersection or, if there is none, at the point nearest the intersection
    s8 (standard): where the driver has a view of approaching traffic on the through highway
    s9..s14 (sibling): the yield duty of NRS_484B_250_4_o2; not written here.

  How each element is written:
    s2/s5: the class of `ego` is `ru_aggregate ego "DEF-NRS-484A-320::vehicle"`.
    s3: `entrySelection` — for an intersection x (quantifier over `intersection`) and a carrier c
      (quantifier over `travel_region`): the ego occupies x now (`rel_occupies`), c enters x
      (`st_lane_enters c x`), and `rises (occ x ∨ ¬occ c)` — together with `occ x` now this is
      exactly "at the observation before, the ego occupied c and not x" (no `next`/`prev` operator
      exists; the rising edge of that disjunction states it).
    s4: some `traffic_signal` device h governs c or x (`dev_governs`) and is inoperative
      (`dev_inoperative`), read at the entry observation itself.
    Applicability: ∃x ∃c entrySelection. Obligation: ∀x ∀c (entrySelection → duty c x), the whole
      selection repeated, so the duty is owed through every carrier entering x the ego came from
      (met through every one, violated through any).
    s6: `duty` = place (1) ∨ (no place (1) ∧ (place (2) ∨ (no place (2) ∧ place (3)))):
      (1) a stop line s with `st_entrance_of s c` and `st_stop_line_marked_by s pavement`; halt
          `H1`: `drv_motion_halted ego p.speed_resolution`, `prim_region_offset_along ego s c ≥ 0`
          (reference point short of s or on it along c's designated direction) and
          `st_region_geometry_distance ego s ≤ p.stop_point_tolerance`;
      (2) a crosswalk w with `st_entrance_of w c`; halt `H2`: halted, `¬rel_occupies ego w`,
          offset to w `> 0`, distance to w `≤ p.stop_point_tolerance`;
      (3) halt `H3`: halted, `¬rel_occupies ego x`, offset to x `> 0`, and the view (s8).
      "If there is none" is the negated existence of the previous place's mark; an unobserved
      entrance list leaves `st_entrance_of` unknown and so which place governs unknown.
    s8 (operationalization): for every `highway` hw that x lies on (`st_on_way x hw`) and c does
      not (`¬st_on_way c hw`), `st_sight_along_way ego hw ≥ p.stop_view_sight_distance`.
    History bound (`search`): `since (occ x) (since (¬(start ∨ prevEntry)) H)`. The inner `since`
      runs back from the judged observation and is true at the first halt found, false where it
      reaches an end first, and unknown (`windowTruncated since`) where it reaches the start of the
      recording first. Its ends: `start` = the ego on c, short of the place (offset `> 0`) and
      farther than p.stop_point_tolerance from it (for place (3) the place is x); `prevEntry` =
      the ego occupies x in a run of occupancy that began with an entry through c
      (`since (occ x) (entry through c)`). The outer `since (occ x)` steps over the judged entry
      observation itself (where `prevEntry` is the current entry) so the search starts at the
      observation before it. Nothing else ends the search.

  Choices the record left open (declared as narrowings on s6):
    - the approach start is read on c, the carrier through which the duty is judged;
    - the previous entry ends the search at the latest observation of that occupancy of x (which
      began with an entry through c), and an observation that is both the end and a halt counts as
      the halt found;
    - where several stop lines (or crosswalks) are recorded as marking c, a halt at any of them meets
      place (1) (or (2)).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_250_4_o1

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pSpeedResolution : Term := .param "p.speed_resolution"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"
def pStopViewSightDistance : Term := .param "p.stop_view_sight_distance"

def zeroMetres : Term := .lit Q.zero .metre

/-- The ego's footprint overlaps region `r` (rel.occupies). -/
def occ (r : String) : Formula := .atom "rel_occupies" [vEgo, .var r] []

/-- The ego at rest (drv.motion.halted, DEF-NRS-484A-255). -/
def halted : Formula := .derived "drv_motion_halted" [vEgo] [pSpeedResolution]

/-- Signed distance from the ego's reference point to region `r` along carrier c's designated
    direction (prim.region_offset_along with st.lane_direction of c). -/
def offsetAlong (r : String) : Term := .quantity "prim_region_offset_along" [vEgo, .var r, .var "c"] []

/-- Ground distance from the ego's body outline to region `r` (st.region_geometry). -/
def distTo (r : String) : Term := .measure "st_region_geometry_distance" [vEgo, .var r]

/-- The ego entered x from c at this observation: in x now, and at the observation before on c and
    not in x. -/
def entryThrough : Formula :=
  .and (occ "x") (.rises (.or (occ "x") (.not (occ "c"))))

/-- s4: a traffic-signal head governing c or x, inoperative at this observation. -/
def governingSignal : Formula :=
  .existsDevice (.lit "traffic_signal") "h"
    (.and (.or (.atom "dev_governs" [.var "h", .var "c"] []) (.atom "dev_governs" [.var "h", .var "x"] []))
          (.atom "dev_inoperative" [.var "h"] []))

/-- s3 + s4 for the intersection x and the approach carrier c. -/
def entrySelection : Formula :=
  .and (occ "x")
    (.and (.atom "st_lane_enters" [.var "c", .var "x"] [])
      (.and (.rises (.or (occ "x") (.not (occ "c")))) governingSignal))

/-- The ego in a run of occupancy of x that began with an entry through c. -/
def prevEntry : Formula := .since (occ "x") entryThrough

/-- The approach start for place `r`: the ego on c, short of r and farther than the tolerance from it. -/
def approachStart (r : String) : Formula :=
  .and (occ "c")
    (.and (.cmp (offsetAlong r) .gt zeroMetres) (.cmp (distTo r) .gt pStopPointTolerance))

/-- The history-bounded search for halt `h` at place `r`, from the observation before the entry back
    to the approach start or the previous entry through c. -/
def search (r : String) (h : Formula) : Formula :=
  .since (occ "x") (.since (.not (.or (approachStart r) prevEntry)) h)

/-- (1) halt at a clearly marked stop line s. -/
def haltAtStopLine : Formula :=
  .and halted
    (.and (.cmp (offsetAlong "s") .ge zeroMetres) (.cmp (distTo "s") .le pStopPointTolerance))

/-- (2) halt before entering the crosswalk w. -/
def haltAtCrosswalk : Formula :=
  .and halted
    (.and (.not (occ "w"))
      (.and (.cmp (offsetAlong "w") .gt zeroMetres) (.cmp (distTo "w") .le pStopPointTolerance)))

/-- s8: the view of approaching traffic along every highway x lies on other than c's. -/
def view : Formula :=
  .forallRegion (.lit "highway") "hw"
    (.implies (.and (.atom "st_on_way" [.var "x", .var "hw"] []) (.not (.atom "st_on_way" [.var "c", .var "hw"] [])))
      (.cmp (.measure "st_sight_along_way" [vEgo, .var "hw"]) .ge pStopViewSightDistance))

/-- (3) halt short of x, outside it, with the view. -/
def haltNearIntersection : Formula :=
  .and halted (.and (.not (occ "x")) (.and (.cmp (offsetAlong "x") .gt zeroMetres) view))

/-- A clearly marked stop line marks c's entrance. -/
def hasStopLine : Formula :=
  .existsRegion (.lit "stop_line") "s2"
    (.and (.atom "st_entrance_of" [.var "s2", .var "c"] []) (.atom "st_stop_line_marked_by" [.var "s2", .lit "pavement"] []))

/-- A crosswalk marks c's entrance. -/
def hasCrosswalk : Formula :=
  .existsRegion (.lit "crosswalk") "w2" (.atom "st_entrance_of" [.var "w2", .var "c"] [])

/-- s6 for the approach c into x: the stop at the governing place, in the order the words give. -/
def duty : Formula :=
  .or
    (.existsRegion (.lit "stop_line") "s"
      (.and (.atom "st_entrance_of" [.var "s", .var "c"] [])
        (.and (.atom "st_stop_line_marked_by" [.var "s", .lit "pavement"] []) (search "s" haltAtStopLine))))
    (.and (.not hasStopLine)
      (.or
        (.existsRegion (.lit "crosswalk") "w"
          (.and (.atom "st_entrance_of" [.var "w", .var "c"] []) (search "w" haltAtCrosswalk)))
        (.and (.not hasCrosswalk) (search "x" haltNearIntersection))))

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsEgo : Formula := .atom "ru_aggregate" [vEgo, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: s3 (trigger): enters an intersection; s4 (condition): controlled by a traffic-control signal which is installed and has its vehicular signals uncovered, but is inoperative at the time the vehicle enters the intersection -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x" (.existsRegion (.lit "travel_region") "c" entrySelection)

/-- Obligation: s6 (obligation): shall proceed as if a stop sign had been erected at each entrance to the intersection and shall stop at a clearly marked stop line or, if there is none, before entering the crosswalk on the near side of the intersection or, if there is none, at the point nearest the intersection; s8 (standard): where the driver has a view of approaching traffic on the through highway -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.forallRegion (.lit "travel_region") "c" (.implies entrySelection duty))

def rule : Rule :=
  { id := "NRS_484B_250_4_o1"
    laws := ["NRS-484B-250-4"]
    binders :=
      [ { name := "ego", cls := clsEgo } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "where the driver has a view of approaching traffic on the through highway"
          concepts := ["st.highway", "st.on_way", "st.sight_along_way"]
          params := ["p.stop_view_sight_distance"]
          convention := "intersection sight distance model (departure sight triangle of a stop-controlled approach): a point gives a view of approaching traffic where st.sight_along_way, 'the distance along a way ... within which another vehicle on that way ... could be seen from the road user's eye', along the intersecting highway (st.highway, the way x lies on by st.on_way 'an intersection lies on every way that meets there') is at least the design sight distance"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings :=
      [ { span := "s6"
          why := "The approach start that ends the search for the halt is read on c, the carrier through which the duty is judged: the last observation at which the ego occupies c short of the place and farther than p.stop_point_tolerance from it; an observation on another carrier the same place marks does not end the search."
          kind := "reading" }
      , { span := "s6"
          why := "The ego's previous entry into x through c ends the search at the latest observation of the occupancy of x that began with that entry (the halt cannot lie inside x); an observation that is both an end of the search and a halt at the place counts as the halt found."
          kind := "reading" }
      , { span := "s6"
          why := "Where several pavement stop lines (or, at the second place, several crosswalks) are recorded as marking c, a halt at any one of them meets the duty at that place."
          kind := "reading" } ]
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_250_4_o1
