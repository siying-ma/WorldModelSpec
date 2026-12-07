/-
  LVMC_11_20_040 — LVMC-11-20-040

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    t1 (trigger): When stop signs are erected as herein authorized at or near the entrance to any intersection
    s1 (subject): every driver of a vehicle
    t2 (trigger): approaching such a stop sign
    o1 (obligation): shall stop such vehicle before entering the crosswalk on the near side of the intersection or, in the event there is no crosswalk, shall stop at a clearly marked stop line, but if none, then at a point at the entrance to the intersecting street or highway

  Elements (span → atoms, derived):
    t1: atoms ['dev.stop_sign', 'dev.governs', 'st.lane_enters', 'st.intersection', 'st.travel_region'], derived []
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    t2: atoms ['rel.occupies', 'st.travel_region', 'st.lane_enters'], derived []
    o1: atoms ['st.crosswalk', 'st.stop_line', 'st.entrance_of', 'st.intersection', 'rel.occupies', 'st.region_geometry', 'prim.region_offset_along'], derived ['drv.motion.at_rest', 'drv.position.enters_region']

  How each span is written.
    s1: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    t1, t2 (applicability): some intersection x (existsRegion "intersection") that s enters here
      (drv_position_enters_region s x) while its footprint overlaps a travel region c
      (existsRegion "travel_region", rel_occupies s c) that enters x (st_lane_enters c x) and that
      some stop sign d governs (existsDevice "stop_sign", dev_governs d c). The sign's position is
      never read: "at or near the entrance" is the relation pair governs/lane_enters.
    o1 (obligation): the selection of x and c is written again in full; the duty is owed through
      every such c (forallRegion), as the record states for several carriers.
      Place, in the words' order, through c:
        (1) some crosswalk marks c (st_entrance_of w c): duty D1;
        (2) none does, and some stop line marked_by pavement marks c: duty D2;
        (3) neither: duty D3 (the entrance end of c into x).
      Written `(P1 ∧ D1) ∨ (¬P1 ∧ P2 ∧ D2) ∨ (¬P1 ∧ ¬P2 ∧ D3)`, so an unobserved association
      leaves the duty unknown where the choice of place matters.
      Halt Hk (any mark of the governing kind counts):
        H1: at rest (drv_motion_at_rest, p.halt_speed_tolerance), and some crosswalk w marking c
            is off s's footprint, ahead along c (prim_region_offset_along > 0) and within
            p.stop_point_tolerance of s's body (st_region_geometry_distance);
        H2: at rest, some pavement stop line l marking c is not behind s along c (offset ≥ 0; the
            footprint may overlap it) and within the tolerance;
        H3: at rest, s's footprint off x, x ahead along c and within the tolerance.
      Approach start Sk: s occupies a carrier c' the governing mark is recorded as marking (for
        (3), a carrier entering x) and is outside the zone of, and short of, every mark of that
        kind marking c' (footprint off it, ahead along c', farther than the tolerance).
      Previous entry Ek: s enters x through a carrier c'' entering x that the same mark marks
        (for (3), any carrier entering x).
      Search: Y = since (¬(Sk ∨ Ek)) Hk — a halt at some observation, and no approach start or
        entry after it. The search runs back from the observation before the entry (the halt
        precedes the entry, and the entry being judged is itself an entry into x, which must not
        end its own search). That observation is read at the entry as
        `rises (rel_occupies s x ∨ ¬Y)`: at the entry s occupies x, so the disjunction holds
        here; at the observation before, s did not occupy x (it entered here), so the disjunction
        failed there exactly when Y held there. Nothing else ends the search; the recording's
        start makes nothing unknown, so a search that reaches it without a halt is violated.
  No choice beyond the record's reading was made; no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_20_040

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- A conjunction of a non-empty list. -/
def conj : List Formula → Formula
  | [] => .tt
  | [φ] => φ
  | φ :: ψs => .and φ (conj ψs)

/-- s's footprint overlaps region `r` (rel.occupies). -/
def occ (r : String) : Formula := .atom "rel_occupies" [vS, .var r] []
/-- Mark `l` is recorded as marking carrier `c`'s entrance (st.entrance_of). -/
def marks (l c : String) : Formula := .atom "st_entrance_of" [.var l, .var c] []
/-- Carrier `c` enters intersection `x` (st.lane_enters). -/
def entersInto (c x : String) : Formula := .atom "st_lane_enters" [.var c, .var x] []
/-- Stop line `l` is marked on the pavement (st.stop_line marked_by). -/
def pavement (l : String) : Formula := .atom "st_stop_line_marked_by" [.var l, .lit "pavement"] []
/-- Signed distance from s's reference point to region `r` along carrier `c`'s direction. -/
def offsetAlong (r c : String) : Term := .quantity "prim_region_offset_along" [vS, .var r, .var c] []
/-- Ground distance from s's body outline to region `r` (st.region_geometry). -/
def distTo (r : String) : Term := .measure "st_region_geometry_distance" [vS, .var r]
/-- s at rest (DEF-NRS-484A-255, drv.motion.at_rest). -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]
/-- s enters region `x` here (drv.position.enters_region). -/
def entersRegion (x : String) : Formula := .derived "drv_position_enters_region" [vS, .var x] []

def crosswalk : Arg := .lit "crosswalk"
def stopLine : Arg := .lit "stop_line"
def travelRegion : Arg := .lit "travel_region"
def intersection : Arg := .lit "intersection"

/-- Carrier `c` is one a stop sign governs. -/
def stopSignGoverns (c : String) : Formula :=
  .existsDevice (.lit "stop_sign") "d" (.atom "dev_governs" [.var "d", .var c] [])

/-- Outside a mark's stopping zone, upstream, along carrier `c`. -/
def outsideUpstream (w c : String) : Formula :=
  conj [.not (occ w), .cmp (offsetAlong w c) .gt zeroMetres, .cmp (distTo w) .gt pStopPointTolerance]

-- ---------------------------------------------------------------------------------------------
-- Place (1): the crosswalk on the near side.
-- ---------------------------------------------------------------------------------------------
def hasCrosswalk (c w : String) : Formula := .existsRegion crosswalk w (marks w c)

def halt1 (c : String) : Formula :=
  .and atRest (.existsRegion crosswalk "wH"
    (conj [marks "wH" c, .not (occ "wH"), .cmp (offsetAlong "wH" c) .gt zeroMetres,
           .cmp (distTo "wH") .le pStopPointTolerance]))

def start1 (c : String) : Formula :=
  .existsRegion travelRegion "cS1"
    (conj [occ "cS1",
           .existsRegion crosswalk "wS1" (.and (marks "wS1" c) (marks "wS1" "cS1")),
           .forallRegion crosswalk "wT1" (.implies (marks "wT1" "cS1") (outsideUpstream "wT1" "cS1"))])

def entry1 (c x : String) : Formula :=
  .and (entersRegion x)
    (.existsRegion travelRegion "cE1"
      (conj [occ "cE1", entersInto "cE1" x,
             .existsRegion crosswalk "wE1" (.and (marks "wE1" c) (marks "wE1" "cE1"))]))

-- ---------------------------------------------------------------------------------------------
-- Place (2): a clearly marked stop line.
-- ---------------------------------------------------------------------------------------------
def hasStopLine (c l : String) : Formula := .existsRegion stopLine l (.and (marks l c) (pavement l))

def halt2 (c : String) : Formula :=
  .and atRest (.existsRegion stopLine "lH"
    (conj [marks "lH" c, pavement "lH", .cmp (offsetAlong "lH" c) .ge zeroMetres,
           .cmp (distTo "lH") .le pStopPointTolerance]))

def start2 (c : String) : Formula :=
  .existsRegion travelRegion "cS2"
    (conj [occ "cS2",
           .existsRegion stopLine "lS2" (conj [marks "lS2" c, pavement "lS2", marks "lS2" "cS2"]),
           .forallRegion stopLine "lT2"
             (.implies (.and (marks "lT2" "cS2") (pavement "lT2")) (outsideUpstream "lT2" "cS2"))])

def entry2 (c x : String) : Formula :=
  .and (entersRegion x)
    (.existsRegion travelRegion "cE2"
      (conj [occ "cE2", entersInto "cE2" x,
             .existsRegion stopLine "lE2" (conj [marks "lE2" c, pavement "lE2", marks "lE2" "cE2"])]))

-- ---------------------------------------------------------------------------------------------
-- Place (3): the entrance to the intersecting street.
-- ---------------------------------------------------------------------------------------------
def halt3 (c x : String) : Formula :=
  conj [atRest, .not (occ x), .cmp (offsetAlong x c) .gt zeroMetres,
        .cmp (distTo x) .le pStopPointTolerance]

def start3 (x : String) : Formula :=
  .existsRegion travelRegion "cS3"
    (conj [occ "cS3", entersInto "cS3" x, .not (occ x),
           .cmp (offsetAlong x "cS3") .gt zeroMetres, .cmp (distTo x) .gt pStopPointTolerance])

def entry3 (x : String) : Formula :=
  .and (entersRegion x) (.existsRegion travelRegion "cE3" (.and (occ "cE3") (entersInto "cE3" x)))

/-- The search at the observation before the entry into `x`: a halt, with no approach start and no
    earlier entry after it, read at the entry (see the header). -/
def haltBefore (x : String) (halt start entry : Formula) : Formula :=
  .rises (.or (occ x) (.not (.since (.not (.or start entry)) halt)))

/-- The stop due through carrier `c` before the entry into `x`, at the place the words select. -/
def duty (c x : String) : Formula :=
  .or (.and (hasCrosswalk c "wP1") (haltBefore x (halt1 c) (start1 c) (entry1 c x)))
    (.or (conj [.not (hasCrosswalk c "wP2"), hasStopLine c "lP2",
                haltBefore x (halt2 c) (start2 c) (entry2 c x)])
         (conj [.not (hasCrosswalk c "wP3"), .not (hasStopLine c "lP3"),
                haltBefore x (halt3 c x) (start3 x) (entry3 x)]))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: t1 (trigger): When stop signs are erected as herein authorized at or near the entrance to any intersection; t2 (trigger): approaching such a stop sign -/
def applicability : Formula :=
  .existsRegion intersection "x"
    (.and (entersRegion "x")
      (.existsRegion travelRegion "c"
        (conj [occ "c", entersInto "c" "x", stopSignGoverns "c"])))

/-- Obligation: o1 (obligation): shall stop such vehicle before entering the crosswalk on the near side of the intersection or, in the event there is no crosswalk, shall stop at a clearly marked stop line, but if none, then at a point at the entrance to the intersecting street or highway -/
def obligation : Formula :=
  .forallRegion intersection "x"
    (.implies (entersRegion "x")
      (.forallRegion travelRegion "c"
        (.implies (conj [occ "c", entersInto "c" "x", stopSignGoverns "c"]) (duty "c" "x"))))

def rule : Rule :=
  { id := "LVMC_11_20_040"
    laws := ["LVMC-11-20-040"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_20_040
