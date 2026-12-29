/-
  NRS_484A_450_2 — NRS-484A-450-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 2.
    s2 (subject): Every driver of a vehicle
    s3 (trigger): approaching a stop intersection indicated by a stop sign
    s4 (obligation): shall stop before entering the crosswalk on the near side of the intersection or, if there is no crosswalk, shall stop at a clearly marked stop line, or if none, then at the point nearest the intersecting highway where the driver has a view of approaching traffic on the intersecting highway before entering the intersection.

  Elements (span → atoms, derived):
    s2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s3: atoms ['dev.stop_sign', 'dev.governs', 'st.lane_enters', 'st.intersection', 'st.travel_region', 'st.lane', 'rel.occupies'], derived []
    s4: atoms ['st.crosswalk', 'st.stop_line', 'st.entrance_of', 'st.intersection', 'rel.occupies', 'prim.region_offset_along', 'st.region_geometry', 'st.highway', 'st.on_way', 'st.sight_along_way', 'kin.extent'], derived ['drv.position.halted_short_of_region', 'drv.position.halted_at_region', 'drv.motion.halted']

  How the spans are written.
    s2: `ru_aggregate x "DEF-NRS-484A-320::vehicle"` (the binder's class).
    s3: an event is the entry of x into a region e: `rises (rel_occupies x e)`. The approach
        carriers are read at the observation before the event. The language has no "previous"
        operator; for a state Q that is false at the event (it conjoins `¬ rel_occupies x e`),
        `rises (¬ Q)` at the event is exactly Q at the observation before. So "x on c at the
        observation before" is `rises (¬ (occupies x c ∧ ¬ occupies x e))`. Carriers are taken lanes
        first (a `lane` quantifier, covering the kinds refining a lane), and another travel region
        only where x occupied no lane entering j (`travel_region` quantifier with that guard),
        `st_lane_enters c j`. "a stop intersection indicated by a stop sign": some device of kind
        `stop_sign` with `dev_governs d c` or `dev_governs d j` (the governance of the intersection
        itself read beside the carrier reading). The applicability is the disjunction of the two
        events: (a) x enters a crosswalk e through a stop-controlled approach carrier c of an
        intersection j whose entrance e marks (`st_entrance_of e c`); (b) x enters an intersection j
        through a stop-controlled approach carrier c of j that no crosswalk marks. The obligation
        repeats the whole selection of each event and owes the duty through every such carrier.
    s4: the event and place for carrier c, in the words' order:
        (1) a crosswalk marks c: the event is x entering a crosswalk e marking c, and the act is
            `drv.position.halted_short_of_region(x, c, k)` at any crosswalk k marking c;
        (2) no crosswalk marks c, some stop line s `st_stop_line_marked_by s pavement` marks c: the
            event is x entering j, and the act is `drv.position.halted_at_region(x, s)`;
        (3) neither: the event is x entering j, and the act is
            `drv.position.halted_short_of_region(x, c, j)` at an observation at which, for every
            highway w (`highway` quantifier) on which j lies (`st_on_way j w`) and c does not
            (`¬ st_on_way c w`), `st_sight_along_way x w > 0 m`.
        Each act concept takes p.practical_stop_speed_tolerance (the operator's practical-stop
        standard) and p.stop_point_tolerance.
        Held short at the event (the ruling's position tolerance, for (1) and (3)), an alternative
        `or`-ed beside the search: read at the event observation, forward, as the strong `until`
        `shallow r c U (shallow r c ∧ drv.motion.halted(x, p.practical_stop_speed_tolerance) ∧ V)`,
        V the view of (3) and `tt` for (1), r the region entered (the crosswalk e; j). x is
        shallow in r where it occupies r and c and
        `off + off ≥ length − (tol + tol)`, off = `prim_region_offset_along x r c`, length =
        `kin_extent x "length"` (the full length), tol = p.practical_stop_overrun_tolerance: the
        record's "twice the signed distance ... at least x's length less twice the tolerance",
        written with sums so no numeric literal enters. An `until` that reaches the last
        observation without the halt is false (the recording ends first: violated).
        The search into the past is a `since`: the act held at some observation, and from it to the
        observation before the event no observation reset the search. A reset is x inside the event
        region (the previous occurrence of the same event: the crosswalk e entered, for (1); j, for
        (2) and (3)), or x on c outside the place's stopping zone upstream: the place ahead along
        c (`prim_region_offset_along x m c > 0`) and the ground distance from x's body to it
        (`st_region_geometry_distance x m`) above p.stop_point_tolerance; for several marks of the
        governing kind, outside and short of each. The footprint being off the place is implied by
        that distance (zero where they overlap), so it is not written twice. The `since` is read at
        the observation before the event by the same `rises (¬ …)` device. A search that reaches the
        first observation without the act is false: violated, as the record states.
    Case `halt_before_entry` (requires halt): a case holds only where the rule applies, which is
        the event; its `shown` is the obligation (the halt at the governing place before the
        event) and its `when` is `tt`: see the doubt reported in node_report.json.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484A_450_2

/-- The binders, as arguments (order and names are the node's). -/
def vX : Arg := .var "x"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pPracticalStopOverrunTolerance : Term := .param "p.practical_stop_overrun_tolerance"
def pPracticalStopSpeedTolerance : Term := .param "p.practical_stop_speed_tolerance"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- x's footprint overlaps region `r`. -/
def occ (r : String) : Formula := .atom "rel_occupies" [vX, .var r] []

/-- x enters region `e` here: it occupies e and did not at the observation before. -/
def entry (e : String) : Formula := .rises (occ e)

/-- At the observation before the entry into `e` (read at the entry, where x occupies `e`):
    the state `q` held there. `q` is conjoined with `¬ occupies x e`, which is false at the entry,
    so the rise of its negation is exactly `q` at the observation before. -/
def before (e : String) (q : Formula) : Formula := .rises (.not (.and q (.not (occ e))))

/-- `c` is a carrier x occupied at the observation before the entry into `e` and whose entrance
    end is `j`. -/
def approach (e c j : String) : Formula :=
  .and (before e (occ c)) (.atom "st_lane_enters" [.var c, .var j] [])

/-- No lane x occupied at the observation before the entry into `e` enters `j`. -/
def noLaneApproach (e j : String) : Formula :=
  .not (.existsRegion (.lit "lane") "g" (approach e "g" j))

/-- A stop sign governs carrier `c`, or governs intersection `j` itself. -/
def stopControlled (c j : String) : Formula :=
  .existsDevice (.lit "stop_sign") "d"
    (.or (.atom "dev_governs" [.var "d", .var c] []) (.atom "dev_governs" [.var "d", .var j] []))

/-- Mark `a` marks the entrance of carrier `c`. -/
def marks (a c : String) : Formula := .atom "st_entrance_of" [.var a, .var c] []

/-- Stop line `s` is marked on the pavement. -/
def paved (s : String) : Formula := .atom "st_stop_line_marked_by" [.var s, .lit "pavement"] []

/-- Some crosswalk marks `c`. -/
def crosswalkMarks (c : String) : Formula := .existsRegion (.lit "crosswalk") "k" (marks "k" c)

/-- Some stop line marked on the pavement marks `c`. -/
def stopLineMarks (c : String) : Formula :=
  .existsRegion (.lit "stop_line") "s" (.and (paved "s") (marks "s" c))

/-- x, on carrier `c`, is outside the stopping zone of place `m` upstream: `m` ahead along c's
    designated direction and x's body farther from it than p.stop_point_tolerance. -/
def outsideUpstream (m c : String) : Formula :=
  .and (occ c)
    (.and (.cmp (.quantity "prim_region_offset_along" [vX, .var m, .var c] []) .gt zeroMetres)
          (.cmp (.measure "st_region_geometry_distance" [vX, .var m]) .gt pStopPointTolerance))

/-- The act held at some observation of the search, read at the entry into `e`: since the last
    reset (`reset`, or x inside `e`) up to the observation before the entry, `act` held at some
    observation. -/
def searched (e : String) (reset act : Formula) : Formula :=
  before e (.since (.not (.or (occ e) reset)) act)

/-- x is shallow in event region `r` entered through carrier `c`: its footprint overlaps r and c,
    and its body lies past r's near edge along c by at most p.practical_stop_overrun_tolerance:
    twice the signed distance from its reference point to r along c is at least its length less
    twice the tolerance (written as sums, without a numeric literal). -/
def shallow (r c : String) : Formula :=
  let off : Term := .quantity "prim_region_offset_along" [vX, .var r, .var c] []
  .and (occ r)
    (.and (occ c)
      (.cmp (.add off off) .ge
        (.sub (.measure "kin_extent" [vX, .lit "length"])
              (.add pPracticalStopOverrunTolerance pPracticalStopOverrunTolerance))))

/-- Held short at the event (operator ruling r-450-2-practical-stop), read at the observation of
    the entry into `r`, forward: x stays shallow in r until it is shallow in r, at rest and
    `extra` holds there (the view, for (3)). -/
def heldShort (r c : String) (extra : Formula) : Formula :=
  .until (shallow r c)
    (.and (shallow r c)
      (.and (.derived "drv_motion_halted" [vX] [pPracticalStopSpeedTolerance]) extra))

/-- (1) A crosswalk marks c; event: entry into crosswalk `e`. x halted short of one of them, or
    is held short at the event in `e`. -/
def atCrosswalk (c e : String) : Formula :=
  .or
    (searched e
      (.forallRegion (.lit "crosswalk") "k" (.implies (marks "k" c) (outsideUpstream "k" c)))
      (.existsRegion (.lit "crosswalk") "k"
        (.and (marks "k" c)
          (.derived "drv_position_halted_short_of_region" [vX, .var c, .var "k"]
            [pPracticalStopSpeedTolerance, pStopPointTolerance]))))
    (heldShort e c .tt)

/-- (2) A pavement stop line marks c: x halted at one of them. -/
def atStopLine (c j : String) : Formula :=
  searched j
    (.forallRegion (.lit "stop_line") "s"
      (.implies (.and (paved "s") (marks "s" c)) (outsideUpstream "s" c)))
    (.existsRegion (.lit "stop_line") "s"
      (.and (.and (paved "s") (marks "s" c))
        (.derived "drv_position_halted_at_region" [vX, .var "s"]
          [pPracticalStopSpeedTolerance, pStopPointTolerance])))

/-- x has a view of approaching traffic on the intersecting highway: along every highway on which
    `j` lies and `c` does not, its sight is positive. -/
def view (c j : String) : Formula :=
  .forallRegion (.lit "highway") "w"
    (.implies (.and (.atom "st_on_way" [.var j, .var "w"] [])
                    (.not (.atom "st_on_way" [.var c, .var "w"] [])))
      (.cmp (.measure "st_sight_along_way" [vX, .var "w"]) .gt zeroMetres))

/-- (3) Neither: x halted short of the intersection's edge on c, with a view, or is held short
    at the event in `j`, with a view at that halt. -/
def atEdge (c j : String) : Formula :=
  .or
    (searched j (outsideUpstream j c)
      (.and (.derived "drv_position_halted_short_of_region" [vX, .var c, .var j]
              [pPracticalStopSpeedTolerance, pStopPointTolerance])
            (view c j)))
    (heldShort j c (view c j))

/-- The duty through carrier `c` of the entry into `j` (no crosswalk marks c). -/
def dutyAtIntersection (c j : String) : Formula :=
  .and (.implies (stopLineMarks c) (atStopLine c j))
       (.implies (.not (stopLineMarks c)) (atEdge c j))

/-- Some approach carrier of the entry into `e`, `j` the intersection, is stop-controlled and
    satisfies `guard`: lanes first, another travel region only where no lane approach exists. -/
def someThrough (e j : String) (guard : String → Formula) : Formula :=
  .or (.existsRegion (.lit "lane") "c"
        (.and (approach e "c" j) (.and (stopControlled "c" j) (guard "c"))))
      (.existsRegion (.lit "travel_region") "c"
        (.and (approach e "c" j)
          (.and (noLaneApproach e j) (.and (stopControlled "c" j) (guard "c")))))

/-- The duty owed through each stop-controlled approach carrier of the entry into `e` that
    satisfies `guard`. -/
def eachThrough (e j : String) (guard : String → Formula) (duty : String → Formula) : Formula :=
  .and (.forallRegion (.lit "lane") "c"
        (.implies (.and (approach e "c" j) (.and (stopControlled "c" j) (guard "c"))) (duty "c")))
      (.forallRegion (.lit "travel_region") "c"
        (.implies (.and (approach e "c" j)
                    (.and (noLaneApproach e j) (.and (stopControlled "c" j) (guard "c"))))
          (duty "c")))

/-- Class of `x`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsX : Formula := .atom "ru_aggregate" [vX, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: s3 (trigger): approaching a stop intersection indicated by a stop sign -/
def applicability : Formula :=
  .or (.existsRegion (.lit "crosswalk") "e"
        (.and (entry "e")
          (.existsRegion (.lit "intersection") "j" (someThrough "e" "j" (fun c => marks "e" c)))))
      (.existsRegion (.lit "intersection") "j"
        (.and (entry "j") (someThrough "j" "j" (fun c => .not (crosswalkMarks c)))))

/-- Obligation: s4 (obligation): shall stop before entering the crosswalk on the near side of the intersection or, if there is no crosswalk, shall stop at a clearly marked stop line, or if none, then at the point nearest the intersecting highway where the driver has a view of approaching traffic on the intersecting highway before entering the intersection. -/
def obligation : Formula :=
  .and (.forallRegion (.lit "crosswalk") "e"
        (.implies (entry "e")
          (.forallRegion (.lit "intersection") "j"
            (eachThrough "e" "j" (fun c => marks "e" c) (fun c => atCrosswalk c "e")))))
      (.forallRegion (.lit "intersection") "j"
        (.implies (entry "j")
          (eachThrough "j" "j" (fun c => .not (crosswalkMarks c)) (fun c => dutyAtIntersection c "j"))))

def rule : Rule :=
  { id := "NRS_484A_450_2"
    laws := ["NRS-484A-450-2"]
    binders :=
      [ { name := "x", cls := clsX } ]
    applicability := applicability
    obligation := obligation
    cases :=
      [ { name := "halt_before_entry"
          kind := .requires .halt
          shown := obligation
          when := .tt } ]
    purposes := [.deviceInstruction]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484A_450_2
