/-
  NRS_484B_250_4_o1 — NRS-484B-250-4

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 4.
    s2 (trigger): When a vehicle enters an intersection
    s3 (trigger): controlled by a traffic-control signal which is installed and has its vehicular signals uncovered,
    s4 (trigger): but is inoperative at the time the vehicle enters the intersection,
    s5 (subject): the driver of the vehicle
    s6 (obligation): shall proceed as if a stop sign had been erected at each entrance to the intersection and shall stop at a clearly marked stop line or, if there is none, before entering the crosswalk on the near side of the intersection or, if there is none, at the point nearest the intersection where the driver has a view of approaching traffic on the through highway.
    s7 (sibling): After making such a stop,
    s8 (sibling): the driver shall proceed
    s9 (sibling): cautiously, yielding
    s10 (sibling): to vehicles which have previously completed a stop
    s11 (sibling): or are within the intersection.

  Elements (span → atoms, derived):
    s2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.intersection', 'st.lane_enters', 'st.travel_region', 'st.lane'], derived []
    s3: atoms ['dev.traffic_signal', 'dev.governs', 'st.lane_enters', 'st.travel_region', 'st.intersection'], derived []
    s4: atoms ['dev.inoperative'], derived []
    s5: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s6: atoms ['st.stop_line', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'rel.occupies', 'prim.region_offset_along', 'st.region_geometry', 'st.highway', 'st.on_way', 'st.sight_along_way', 'kin.path_length'], derived ['drv.position.halted_at_region', 'drv.position.halted_short_of_region', 'drv.motion.halted']

  How each span is written.
    s5: the class of x is `ru_aggregate x DEF-NRS-484A-320::vehicle`; "driver" is read through x's
      motion (the record's observable reading).
    s2: the entry into intersection j is `rises (rel_occupies x j)` (`entry`). The language has no
      `previous` operator; "at the observation before the entry" is written
      `since (entry j) (¬ entry j ∧ ψ)` (`atPrev`): at an observation where `entry j` holds, the
      `since` chain can only stop at the observation before (two consecutive entries are
      impossible, and the entry observation itself fails `¬ entry j`), so it is ψ there. The
      approach carrier c is read there, by one quantifier over `travel_region`: x occupies c and
      c enters j (`st_lane_enters c j`), and c is a lane (`isLane`: some region of kind `lane` x
      occupies is c) or x occupies no lane entering j (`noLaneApproach`): lanes first.
    s3, s4: at the entry observation j is controlled by some `traffic_signal` head s that is
      uncovered (`dev_traffic_signal_uncovered`) and inoperative (`dev_inoperative`): s governs
      (`dev_governs`) some travel region d (quantifier over `travel_region`) that enters j
      (`st_lane_enters d j`), x's approach carrier or another approach of j, or s governs j
      itself. A head governing only carriers that enter another intersection does not control j.
    s6: the obligation selects j and c again exactly as the applicability does, and through every
      such carrier requires, read at the observation before the entry (`atPrev`):
      - the place in the words' order: a pavement stop line marking c
        (`st_stop_line_marked_by sl pavement`, `st_entrance_of sl c`); only where none does, a
        crosswalk marking c (`st_entrance_of cw c`); only where neither does, the point nearest j
        where x has a view of approaching traffic.
        An unobserved entrance list leaves the existence of a mark unknown, so the place unknown;
        an observed list that excludes c makes the mark not govern c.
      - the act: `drv_position_halted_at_region x sl` at a stop line (any one of several),
        `drv_position_halted_short_of_region x c cw` at a crosswalk (any one of several), each
        with p.speed_resolution and p.stop_point_tolerance; where neither mark governs, a view stop
        (`viewStop`): x at rest (`drv_motion_halted`, p.speed_resolution), its footprint off j,
        j ahead along c (`prim_region_offset_along x j c` > 0), with a view (`view`): for every
        region h of kind `highway` with `st_on_way j h` and not `st_on_way c h`, the measure
        `st_sight_along_way x h` at least p.approach_view_distance.
      - the nearest test (place 3): after the view stop, at no observation up to the one before the
        entry is x on c, its footprint off j, with a view (`viewPoint`) while the path it has
        travelled since its last view stop exceeds p.stop_point_tolerance. That path is read as a
        path window of x (it reads `kin_path_length`): no view stop at any observation within the
        last p.stop_point_tolerance of x's path (`farFromViewStop`).
      - the search for place 3: `since (occ c ∧ ¬ entry j ∧ ¬ (viewPoint ∧ farFromViewStop))
        (occ c ∧ viewStop)`: the view stop at some observation of x's continuous occupation of c
        since its previous entry into j, the nearest test holding at every later one.
      - the search for places 1 and 2: `since (¬ upstream ∧ ¬ entry j) act`: the act at some observation after the
        last observation at which x, on c, was outside the place's stopping zone upstream
        (`upstreamOf`: footprint off the place, the place ahead along c by
        `prim_region_offset_along` > 0, the ground distance `st_region_geometry_distance` >
        p.stop_point_tolerance; for several marks, of each) and after x's previous entry into j.
        A search that reaches the first observation without the act is false (violated): history
        before the recording is not counted.
    Several approach carriers: the obligation is a conjunction over every selected carrier.
    The case `halt_before_entry` holds where the rule applies (Core composes a case under the
    applicability, which holds at the entry observation); `shown` is the obligation itself: x came
    to rest at the governing place within the search stretch.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_250_4_o1

/-- The binders, as arguments (order and names are the node's). -/
def vX : Arg := .var "x"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pApproachViewDistance : Term := .param "p.approach_view_distance"
def pSpeedResolution : Term := .param "p.speed_resolution"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Conjunction of a list of formulas. -/
def andAll : List Formula → Formula
  | [] => .tt
  | [φ] => φ
  | φ :: rest => .and φ (andAll rest)

/-- x's footprint overlaps region `r`. -/
def occ (r : String) : Formula := .atom "rel_occupies" [vX, .var r] []

/-- Carrier `c` enters intersection `j`. -/
def entersAt (c j : String) : Formula := .atom "st_lane_enters" [.var c, .var j] []

/-- x enters intersection `j` here: it overlaps `j` here and did not at the observation before. -/
def entry (j : String) : Formula := .rises (occ j)

/-- At an observation where `entry j` holds: ψ at the observation before it. -/
def atPrev (j : String) (ψ : Formula) : Formula :=
  .since (entry j) (.and (.not (entry j)) ψ)

/-- x occupies carrier `c` and `c` enters `j`. -/
def onApproach (c j : String) : Formula := .and (occ c) (entersAt c j)

/-- x occupies no lane that enters `j`. -/
def noLaneApproach (j : String) : Formula :=
  .not (.existsRegion (.lit "lane") "ln" (onApproach "ln" j))

/-- s3, s4: intersection `j` is controlled by an uncovered, inoperative traffic signal head: the
    head governs some travel region `d` that enters `j` (x's approach carrier or another approach
    of `j`), or governs `j` itself. -/
def signalInoperative (j : String) : Formula :=
  .existsDevice (.lit "traffic_signal") "s"
    (andAll [ .or (.existsRegion (.lit "travel_region") "d"
                    (.and (.atom "dev_governs" [.var "s", .var "d"] []) (entersAt "d" j)))
                  (.atom "dev_governs" [.var "s", .var j] [])
            , .atom "dev_traffic_signal_uncovered" [.var "s"] []
            , .atom "dev_inoperative" [.var "s"] [] ])

/-- Travel region `c` is a lane: some region of kind `lane` that x occupies is `c`. -/
def isLane (c : String) : Formula :=
  .existsRegion (.lit "lane") "lc" (.and (.same (.var "lc") (.var c)) (occ "lc"))

/-- x occupies travel region `c`, `c` enters `j`, and `c` is a lane or x occupies no lane entering
    `j`: the lanes-first guard. -/
def approachVia (c j : String) : Formula :=
  .and (onApproach c j) (.or (isLane c) (noLaneApproach j))

/-- The selection of an entry into `j` through approach carrier `c`, a travel region taken lanes
    first. -/
def sel (j c : String) : Formula :=
  andAll [ entry j, atPrev j (approachVia c j), signalInoperative j ]

/-- x, on carrier `c`, is outside the stopping zone of region `r` upstream. -/
def upstreamOf (r c : String) : Formula :=
  andAll [ .not (occ r)
         , .cmp (.quantity "prim_region_offset_along" [vX, .var r, .var c] []) .gt zeroMetres
         , .cmp (.measure "st_region_geometry_distance" [vX, .var r]) .gt pStopPointTolerance ]

/-- Stop line `sl` is marked on the pavement and marks `c`'s entrance. -/
def stopLineMarks (sl c : String) : Formula :=
  .and (.atom "st_stop_line_marked_by" [.var sl, .lit "pavement"] [])
       (.atom "st_entrance_of" [.var sl, .var c] [])

/-- Crosswalk `cw` marks `c`'s entrance. -/
def crosswalkMarks (cw c : String) : Formula := .atom "st_entrance_of" [.var cw, .var c] []

def hasStopLine (c : String) : Formula := .existsRegion (.lit "stop_line") "sl" (stopLineMarks "sl" c)
def hasCrosswalk (c : String) : Formula := .existsRegion (.lit "crosswalk") "cw" (crosswalkMarks "cw" c)

def haltedAt (r : String) : Formula :=
  .derived "drv_position_halted_at_region" [vX, .var r] [pSpeedResolution, pStopPointTolerance]
def haltedShort (c r : String) : Formula :=
  .derived "drv_position_halted_short_of_region" [vX, .var c, .var r] [pSpeedResolution, pStopPointTolerance]

/-- The act at some observation since the approach start (x on `c` outside the zone upstream) and
    since x's previous entry into `j`. -/
def searchFor (j c : String) (upstream act : Formula) : Formula :=
  .since (.and (.not (.and (occ c) upstream)) (.not (entry j))) act

/-- x has a view of approaching traffic for carrier `c` of `j`: along every highway `h` on which `j`
    lies and `c` does not, the sight distance along `h` is at least p.approach_view_distance. -/
def view (c j : String) : Formula :=
  .forallRegion (.lit "highway") "h"
    (.implies (.and (.atom "st_on_way" [.var j, .var "h"] []) (.not (.atom "st_on_way" [.var c, .var "h"] [])))
      (.cmp (.measure "st_sight_along_way" [vX, .var "h"]) .ge pApproachViewDistance))

/-- A view stop: x at rest, its footprint off `j`, `j` ahead along `c`, with a view. -/
def viewStop (c j : String) : Formula :=
  andAll [ .derived "drv_motion_halted" [vX] [pSpeedResolution]
         , .not (occ j)
         , .cmp (.quantity "prim_region_offset_along" [vX, .var j, .var c] []) .gt zeroMetres
         , view c j ]

/-- x on `c`, its footprint off `j`, with a view. -/
def viewPoint (c j : String) : Formula := andAll [ occ c, .not (occ j), view c j ]

/-- The path x has travelled since its last view stop exceeds p.stop_point_tolerance: no view stop
    at any observation within the last p.stop_point_tolerance of its path. -/
def farFromViewStop (c j : String) : Formula :=
  .not (.onceWithin .path pStopPointTolerance "x" (viewStop c j))

/-- Place 3: a view stop at some observation of x's continuous occupation of `c` since its previous
    entry into `j`, and at no later one x on `c`, off `j`, with a view, farther than
    p.stop_point_tolerance along its path from its last view stop (the nearest such point). -/
def viewSearch (j c : String) : Formula :=
  .since (andAll [ occ c, .not (entry j), .not (.and (viewPoint c j) (farFromViewStop c j)) ])
         (.and (occ c) (viewStop c j))

/-- s6 through carrier `c` of `j`, read at the observation before the entry. -/
def stopThrough (c j : String) : Formula :=
  andAll
    [ .implies (hasStopLine c)
        (searchFor j c
          (.forallRegion (.lit "stop_line") "sl" (.implies (stopLineMarks "sl" c) (upstreamOf "sl" c)))
          (.existsRegion (.lit "stop_line") "sl" (.and (stopLineMarks "sl" c) (haltedAt "sl"))))
    , .implies (.and (.not (hasStopLine c)) (hasCrosswalk c))
        (searchFor j c
          (.forallRegion (.lit "crosswalk") "cw" (.implies (crosswalkMarks "cw" c) (upstreamOf "cw" c)))
          (.existsRegion (.lit "crosswalk") "cw" (.and (crosswalkMarks "cw" c) (haltedShort c "cw"))))
    , .implies (.and (.not (hasStopLine c)) (.not (hasCrosswalk c)))
        (viewSearch j c) ]

/-- Class of `x`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsX : Formula := .atom "ru_aggregate" [vX, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: s2 (trigger): When a vehicle enters an intersection; s3 (trigger): controlled by a traffic-control signal which is installed and has its vehicular signals uncovered,; s4 (trigger): but is inoperative at the time the vehicle enters the intersection, -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "j"
    (.existsRegion (.lit "travel_region") "c" (sel "j" "c"))

/-- Obligation: s6 (obligation): shall proceed as if a stop sign had been erected at each entrance to the intersection and shall stop at a clearly marked stop line or, if there is none, before entering the crosswalk on the near side of the intersection or, if there is none, at the point nearest the intersection where the driver has a view of approaching traffic on the through highway. -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "j"
    (.forallRegion (.lit "travel_region") "c"
      (.implies (sel "j" "c") (atPrev "j" (stopThrough "c" "j"))))

def rule : Rule :=
  { id := "NRS_484B_250_4_o1"
    laws := ["NRS-484B-250-4"]
    binders :=
      [ { name := "x", cls := clsX } ]
    applicability := applicability
    obligation := obligation
    cases :=
      [ { name := "halt_before_entry"
          kind := .requires .halt
          shown := obligation
          when := .tt } ]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_250_4_o1
