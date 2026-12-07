/-
  NRS_484B_250_4_o1 — NRS-484B-250-4

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    b0 (boilerplate): 4. When
    subj (subject): a vehicle
    t (trigger): enters an intersection
    c1 (condition): controlled by a traffic-control signal which is installed and has its vehicular signals uncovered, but is inoperative at the time the vehicle enters the intersection
    subj2 (subject): the driver of the vehicle
    ob1 (obligation): shall proceed as if a stop sign had been erected at each entrance to the intersection and shall stop at a clearly marked stop line or, if there is none, before entering the crosswalk on the near side of the intersection or, if there is none, at the point nearest the intersection where the driver has a view of approaching traffic on the through highway
    ca (sibling): After making such a stop,
    ob2 (sibling): the driver shall proceed
    std (sibling): cautiously, yielding to vehicles which have previously completed a stop or are within the intersection

  Elements (span → atoms, derived):
    subj: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    t: atoms ['rel.occupies', 'st.intersection', 'st.lane_enters', 'st.travel_region'], derived ['drv.position.enters_region']
    c1: atoms ['dev.traffic_signal', 'dev.inoperative', 'dev.governs', 'st.lane_enters', 'st.travel_region', 'st.intersection'], derived []
    subj2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    ob1: atoms ['rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'st.lane_enters', 'st.region_geometry', 'st.stop_line', 'prim.region_offset_along'], derived ['drv.motion.at_rest', 'drv.position.enters_region']

  How each span is written:
    subj / subj2: `ru_aggregate s "DEF-NRS-484A-320::vehicle"` (the binder's class).
    t: an intersection `x` (region quantifier over `intersection`) that `s` enters here
      (`drv_position_enters_region s x`), through a carrier `a` (quantifier over `travel_region`)
      that `s` occupied at the observation before the entry (`rel_occupies`) and that enters `x`
      (`st_lane_enters a x`).
      "At the observation before the entry" has no operator of its own (the language has no `next`
      or `previous`); it is written `atPrevEntry φ := since (enters s x) (φ ∧ ¬enters s x)`, read
      at the entry observation i: there the left operand holds, the right one does not, and at
      i − 1 the entry does not hold (s was outside x), so the value is φ at i − 1, three-valued.
    c1: at least one traffic signal head (`existsDevice traffic_signal`) governs x or a
      (`dev_governs`), and every traffic signal head governing x or a is inoperative
      (`forallDevice … implies … dev_inoperative`), read at the entry observation.
    ob1: the obligation re-states the whole selection of x (entry, approach carrier, dark heads)
      and is owed through every carrier c entering x that s occupied at the observation before
      the entry (`forallRegion travel_region c (selection ∧ approach c → duty c)`).
      The place, on c: a stop line marked by pavement (`st_stop_line_marked_by l pavement`)
      recorded as marking c (`st_entrance_of l c`); where every stop line is decidedly not such
      a line, a crosswalk recorded as marking c; where every crosswalk is decidedly not one, the
      entrance end of c at x. An unobserved entrance list leaves the corresponding "none"
      unknown.
      The act at place P: `drv_motion_at_rest s` (p.halt_speed_tolerance), `rel_occupies s c`,
      `prim_region_offset_along s P c ≥ 0`, for a crosswalk or x `¬ rel_occupies s P`, and
      `st_region_geometry_distance s P ≤ p.stop_point_tolerance`.
      The approach start at P: s occupies a carrier b the place is recorded as marking
      (`st_entrance_of P b`; for x, `st_lane_enters b x`), lies short of P along b
      (`prim_region_offset_along s P b > 0`) and farther than p.stop_point_tolerance from it
      (which also places it off P: a ground distance above the tolerance is no overlap).
      The search: `since (¬start ∧ ¬enters s x) act` — the act at some observation, with neither
      an approach start nor an entry of s into x after it — read at the observation before the
      entry (`atPrevEntry`), so the current entry does not end its own search and the previous
      one does. The recording's start ends nothing: a search that reaches it without the act is
      false (the recording alone shows the entry without the act).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_250_4_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

def vX : Arg := .var "x"

/-- `s` occupies region `r`. -/
def occ (r : String) : Formula := .atom "rel_occupies" [vS, .var r] []

/-- `s` enters the intersection `x` here. -/
def entersX : Formula := .derived "drv_position_enters_region" [vS, vX] []

/-- `s` at rest. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- φ at the observation before the entry of `s` into `x`, read at the entry observation. -/
def atPrevEntry (φ : Formula) : Formula := .since entersX (.and φ (.not entersX))

/-- Carrier `c` enters the intersection `x`. -/
def laneEnters (c : String) : Formula := .atom "st_lane_enters" [.var c, vX] []

/-- Line or crosswalk `p` is recorded as marking carrier `c`'s entrance. -/
def entranceOf (p c : String) : Formula := .atom "st_entrance_of" [.var p, .var c] []

/-- Stop line `l` is marked on the pavement. -/
def pavement (l : String) : Formula := .atom "st_stop_line_marked_by" [.var l, .lit "pavement"] []

def governs (d r : String) : Formula := .atom "dev_governs" [.var d, .var r] []

/-- The approach: `s` occupied carrier `c` at the observation before the entry, and `c` enters `x`. -/
def approach (c : String) : Formula := .and (atPrevEntry (occ c)) (laneEnters c)

/-- c1: some traffic signal head governs `x` or carrier `c`, and every one that does is inoperative. -/
def signalDark (c : String) : Formula :=
  .and
    (.existsDevice (.lit "traffic_signal") "d" (.or (governs "d" "x") (governs "d" c)))
    (.forallDevice (.lit "traffic_signal") "d"
      (.implies (.or (governs "d" "x") (governs "d" c)) (.atom "dev_inoperative" [.var "d"] [])))

/-- The selection of `x` (t, c1): `s` enters it here through an approach carrier under dark heads. -/
def selection : Formula :=
  .and entersX (.existsRegion (.lit "travel_region") "a" (.and (approach "a") (signalDark "a")))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: t (trigger): enters an intersection; c1 (condition): controlled by a traffic-control signal which is installed and has its vehicular signals uncovered, but is inoperative at the time the vehicle enters the intersection -/
def applicability : Formula := .existsRegion (.lit "intersection") "x" selection

def offsetAlong (p c : String) : Term := .quantity "prim_region_offset_along" [vS, .var p, .var c] []
def distTo (p : String) : Term := .measure "st_region_geometry_distance" [vS, .var p]

/-- The act at place `p` on carrier `c`: at rest on `c`, short of `p`, (off `p` where `clear`),
    within the stop-point tolerance of it. -/
def act (p : String) (clear : Bool) : Formula :=
  let short := Formula.and atRest (.and (occ "c") (.cmp (offsetAlong p "c") .ge zeroMetres))
  let near := Formula.cmp (distTo p) .le pStopPointTolerance
  if clear then .and short (.and (.not (occ p)) near) else .and short near

/-- The approach start for place `p`: on a carrier `b` that `marks b` admits, short of `p` along
    `b`, farther from `p` than the stop-point tolerance. -/
def start (p : String) (marks : String → Formula) : Formula :=
  .and
    (.existsRegion (.lit "travel_region") "b"
      (.and (occ "b") (.and (marks "b") (.cmp (offsetAlong p "b") .gt zeroMetres))))
    (.cmp (distTo p) .gt pStopPointTolerance)

/-- The search back from the entry: the act found with neither an approach start nor an entry of
    `s` into `x` after it, read at the observation before the entry. -/
def search (p : String) (clear : Bool) (marks : String → Formula) : Formula :=
  atPrevEntry (.since (.and (.not (start p marks)) (.not entersX)) (act p clear))

/-- No stop line marked on the pavement marks `c`'s entrance. -/
def noStopLine : Formula :=
  .forallRegion (.lit "stop_line") "l" (.not (.and (pavement "l") (entranceOf "l" "c")))

/-- No crosswalk marks `c`'s entrance. -/
def noCrosswalk : Formula :=
  .forallRegion (.lit "crosswalk") "w" (.not (entranceOf "w" "c"))

/-- The duty through carrier `c`: the halt at the stop line, else the crosswalk, else the
    entrance end of `c` at `x`. -/
def duty : Formula :=
  .or
    (.existsRegion (.lit "stop_line") "l"
      (.and (pavement "l") (.and (entranceOf "l" "c") (search "l" false (entranceOf "l")))))
    (.and noStopLine
      (.or
        (.existsRegion (.lit "crosswalk") "w"
          (.and (entranceOf "w" "c") (search "w" true (entranceOf "w"))))
        (.and noCrosswalk (search "x" true laneEnters))))

/-- Obligation: ob1 (obligation): shall proceed as if a stop sign had been erected at each entrance to the intersection and shall stop at a clearly marked stop line or, if there is none, before entering the crosswalk on the near side of the intersection or, if there is none, at the point nearest the intersection where the driver has a view of approaching traffic on the through highway -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.forallRegion (.lit "travel_region") "c"
      (.implies (.and selection (approach "c")) duty))

def rule : Rule :=
  { id := "NRS_484B_250_4_o1"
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
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_250_4_o1
