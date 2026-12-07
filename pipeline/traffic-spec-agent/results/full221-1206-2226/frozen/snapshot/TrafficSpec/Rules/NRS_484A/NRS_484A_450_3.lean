/-
  NRS_484A_450_3 — NRS-484A-450-3

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    y1 (boilerplate): 3.
    y2 (subject): The driver of a vehicle
    y3 (trigger): approaching a yield sign
    y4 (standard): if required for safety to stop
    y5 (obligation): shall stop before entering the crosswalk on the nearest side of the intersection or, if there is no crosswalk, at a clearly marked stop line, or if none, then at the point nearest the intersecting highway where the driver has a view of approaching traffic on the intersecting highway

  Elements (span → atoms, derived):
    y2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    y3: atoms ['dev.yield_sign', 'dev.governs', 'rel.occupies', 'st.lane_enters', 'st.travel_region', 'st.intersection'], derived []
    y5: atoms ['prim.region_offset_along', 'rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.region_geometry', 'st.stop_line', 'st.intersection', 'st.lane_enters'], derived ['drv.motion.at_rest', 'drv.position.enters_region']

  How each span is written.
    y2: `ru_aggregate s DEF-NRS-484A-320::vehicle` (the binder class).
    y3: an intersection x (`existsRegion intersection`), a travel region c (`existsRegion
        travel_region`) with `st_lane_enters c x`, and a yield sign d (`existsDevice yield_sign`)
        with `dev_governs d c` or `dev_governs d x` (`selection`). The vehicle's occupancy of c is
        read at the observation before the event (`eventVia`): `rises (occupies s O ∨ ¬occupies s
        c)` is, beside the entry into O, "at the previous observation s was on c and not in O" —
        the record's "the observation before shows s's place relative to the mark through its
        carrier"; a carrier s was not on there gives no event.
    y5: three branches, in the words' order, over each carrier c entering x:
        - crosswalk: a crosswalk w with `st_entrance_of w c`; event `enters_region s w`;
          place w; the halt clears w and x.
        - stop line: no crosswalk marks c (`forallRegion crosswalk`, three-valued, so an
          unobserved association leaves it unknown) and a stop line l with `st_entrance_of l c`
          and `st_stop_line_marked_by l pavement`; event `enters_region s x`; place l; the halt
          clears x.
        - edge: no crosswalk and no pavement stop line marks c; event `enters_region s x`; place
          x (c's entrance end); the halt clears x.
        The halt at a place P on c (`haltAt`): `at_rest s` (p.halt_speed_tolerance), footprint off
        the regions to clear, `prim_region_offset_along s P c > 0` (P ahead along c's designated
        direction), `st_region_geometry_distance s P ≤ p.stop_point_tolerance`.
        The approach start (`approachStart`): s on c, P ahead along c, distance to P above
        p.stop_point_tolerance (which implies off P).
        History bound: the search for the halt ends at the approach start or at an observation
        at which s occupied the region entered (a previous occurrence of the event, or a stay in
        it), `bound`. Found: `since (¬bound) halt`; an end reached without a halt: `since (¬halt)
        bound` makes it false; neither: unknown (`definedWhen … ff`). The search runs from the
        observation before the event: `rises (occupies s O ∨ ¬result)` at the event reads the
        result at the previous observation (s is in O now and was not in O then).
        Where s occupies several carriers, `forallRegion` over carriers in the obligation: met
        through every one, violated through any, unknown otherwise.
    y4: a conflict (`conflictAt`): some road user u other than s whose footprint overlaps x, a
        carrier c2 entering x that s does not occupy, or (crosswalk branch) the crosswalk w, with
        `prim_closest_approach_within s u p.conflict_horizon` and
        `prim_closest_approach_distance s u p.conflict_horizon < p.conflict_clearance`; it must
        hold at some observation from the approach start to the event (`since (¬approachStart)
        conflict`), and conditions the applicability (the duty arises only then); the obligation
        repeats the whole selection and occasion before requiring the halt.

  Choices the record left open: none taken as a narrowing. The conflict search is bounded by the
  approach start only (the record bounds the approach by it; the previous occurrence of the event
  bounds the search for the halt). Each mark of a kind is its own place and its own approach start.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484A_450_3

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Road user `x`'s footprint overlaps region `r`. -/
def occ (x r : String) : Formula := .atom "rel_occupies" [.var x, .var r] []
/-- Carrier `c`'s entrance end is intersection `x`. -/
def entersAt (c x : String) : Formula := .atom "st_lane_enters" [.var c, .var x] []
/-- Mark `l` (a crosswalk or a stop line) is recorded as marking carrier `c`'s entrance. -/
def marks (l c : String) : Formula := .atom "st_entrance_of" [.var l, .var c] []
/-- Stop line `l` is marked on the pavement. -/
def pavementLine (l : String) : Formula := .atom "st_stop_line_marked_by" [.var l, .lit "pavement"] []
/-- Signed distance from s to region `r` along carrier `c`'s designated direction. -/
def offsetAlong (r c : String) : Term := .quantity "prim_region_offset_along" [vS, .var r, .var c] []
/-- Ground distance from s's body to region `r`. -/
def distTo (r : String) : Term := .measure "st_region_geometry_distance" [vS, .var r]
/-- s at rest. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]
/-- s enters region `r`. -/
def entersRegion (r : String) : Formula := .derived "drv_position_enters_region" [vS, .var r] []

/-- y3: a yield sign governs carrier `c` or intersection `x`. -/
def governed (c x : String) : Formula :=
  .existsDevice (.lit "yield_sign") "d"
    (.or (.atom "dev_governs" [.var "d", .var c] []) (.atom "dev_governs" [.var "d", .var x] []))

/-- y3: `c` is an approach to `x`, governed by a yield sign. -/
def selection (c x : String) : Formula := .and (entersAt c x) (governed c x)

/-- The event through carrier `c`: s enters region `o`, and at the observation before it was on `c`
    (and not in `o`). -/
def eventVia (c o : String) : Formula :=
  .and (entersRegion o) (.rises (.or (occ "s" o) (.not (occ "s" c))))

/-- Place `p` lies ahead of s along carrier `c`'s designated direction. -/
def upstream (p c : String) : Formula := .cmp (offsetAlong p c) .gt zeroMetres

/-- The approach start: s on `c`, outside place `p`'s stopping zone upstream. -/
def approachStart (p c : String) : Formula :=
  .and (occ "s" c) (.and (upstream p c) (.cmp (distTo p) .gt pStopPointTolerance))

/-- y5: s at rest at place `p` on carrier `c`, its footprint off every region of `clear`. -/
def haltAt (p c : String) (clear : List String) : Formula :=
  .and atRest (clear.foldr (fun r acc => .and (.not (occ "s" r)) acc)
    (.and (upstream p c) (.cmp (distTo p) .le pStopPointTolerance)))

/-- Where the search for the halt ends: the approach start, or s in the region entered `o`. -/
def bound (p c o : String) : Formula := .or (approachStart p c) (occ "s" o)

/-- The search's result at an observation: a halt since the last end (true), an end reached
    without a halt (false), neither (unknown). -/
def searchResult (p c o : String) (clear : List String) : Formula :=
  .or (.since (.not (bound p c o)) (haltAt p c clear))
      (.definedWhen (.since (.not (haltAt p c clear)) (bound p c o)) .ff)

/-- At the event (s in `o` now, not at the observation before): the search's result at the
    observation before. -/
def halted (p c o : String) (clear : List String) : Formula :=
  .rises (.or (occ "s" o) (.not (searchResult p c o clear)))

/-- y4: a road user other than s, in `x`, on a carrier entering `x` that s does not occupy, or in
    the crosswalk `w` marking s's carrier, in conflict with s. -/
def conflictAt (x : String) (w : Option String) : Formula :=
  let onCarrier : Formula := .existsRegion (.lit "travel_region") "c2"
    (.and (entersAt "c2" x) (.and (.not (occ "s" "c2")) (occ "u" "c2")))
  let near : Formula := match w with
    | some w => .or (occ "u" x) (.or onCarrier (occ "u" w))
    | none => .or (occ "u" x) onCarrier
  .existsUser "u" (.and (.not (.same (.var "u") vS))
    (.and near
      (.and (.derived "prim_closest_approach_within" [vS, .var "u"] [pConflictHorizon])
            (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "u"] [pConflictHorizon]) .lt pConflictClearance))))

/-- y4: a conflict at some observation since the approach start. -/
def conflictFound (p c x : String) (w : Option String) : Formula :=
  .since (.not (approachStart p c)) (conflictAt x w)

/-- No crosswalk marks `c`. -/
def noCrosswalk (c : String) : Formula :=
  .forallRegion (.lit "crosswalk") "w" (.not (marks "w" c))
/-- No stop line marked on the pavement marks `c`. -/
def noPavementLine (c : String) : Formula :=
  .forallRegion (.lit "stop_line") "l" (.not (.and (marks "l" c) (pavementLine "l")))

/-- Crosswalk branch: the duty's occasion through `c`, `x`, crosswalk `w`. -/
def crosswalkOccasion (c x w : String) : Formula :=
  .and (marks w c) (.and (eventVia c w) (conflictFound w c x (some w)))
/-- Stop-line branch: the occasion through `c`, `x`, line `l`. -/
def lineOccasion (c x l : String) : Formula :=
  .and (noCrosswalk c) (.and (marks l c) (.and (pavementLine l)
    (.and (eventVia c x) (conflictFound l c x none))))
/-- Edge branch: the occasion through `c`, `x`. -/
def edgeOccasion (c x : String) : Formula :=
  .and (noCrosswalk c) (.and (noPavementLine c) (.and (eventVia c x) (conflictFound x c x none)))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: y3 (trigger) with the event of y5 and the standard of y4. -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x" (.existsRegion (.lit "travel_region") "c"
    (.and (selection "c" "x")
      (.or (.existsRegion (.lit "crosswalk") "w" (crosswalkOccasion "c" "x" "w"))
        (.or (.existsRegion (.lit "stop_line") "l" (lineOccasion "c" "x" "l"))
             (edgeOccasion "c" "x")))))

/-- Obligation: y4 (standard): if required for safety to stop; y5 (obligation): shall stop before entering the crosswalk on the nearest side of the intersection or, if there is no crosswalk, at a clearly marked stop line, or if none, then at the point nearest the intersecting highway where the driver has a view of approaching traffic on the intersecting highway -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x" (.forallRegion (.lit "travel_region") "c"
    (.implies (selection "c" "x")
      (.and (.forallRegion (.lit "crosswalk") "w"
              (.implies (crosswalkOccasion "c" "x" "w") (halted "w" "c" "w" ["w", "x"])))
        (.and (.forallRegion (.lit "stop_line") "l"
                (.implies (lineOccasion "c" "x" "l") (halted "l" "c" "x" ["x"])))
              (.implies (edgeOccasion "c" "x") (halted "x" "c" "x" ["x"]))))))

def rule : Rule :=
  { id := "NRS_484A_450_3"
    laws := ["NRS-484A-450-3"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.deviceInstruction]
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "required for safety to stop"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within", "rel.occupies", "st.crosswalk", "st.intersection", "st.lane_enters"]
          params := ["p.conflict_horizon", "p.conflict_clearance"]
          convention := "Traffic-conflict technique: a stop is required for safety on the approach where, at some observation of the approach (from the approach start to the event), another road user whose footprint overlaps the intersection, a carrier entering it that the vehicle does not occupy, or the crosswalk marking the vehicle's carrier would come, under constant velocities, to a closest approach with the vehicle within the conflict horizon at a centre distance below the conflict clearance."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484A_450_3
