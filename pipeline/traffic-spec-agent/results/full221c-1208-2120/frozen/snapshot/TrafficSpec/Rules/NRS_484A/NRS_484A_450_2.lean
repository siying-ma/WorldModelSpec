/-
  NRS_484A_450_2 — NRS-484A-450-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    w1 (boilerplate): 2.
    w2 (subject): Every driver of a vehicle
    w3 (trigger): approaching a stop intersection indicated by a stop sign
    w4 (obligation): shall stop before entering the crosswalk on the near side of the intersection or, if there is no crosswalk, shall stop at a clearly marked stop line, or if none, then at the point nearest the intersecting highway where the driver has a view of approaching traffic on the intersecting highway before entering the intersection

  Elements (span → atoms, derived):
    w2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    w3: atoms ['dev.stop_sign', 'dev.governs', 'rel.occupies', 'st.lane_enters', 'st.travel_region', 'st.intersection'], derived []
    w4: atoms ['prim.region_offset_along', 'rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.region_geometry', 'st.stop_line', 'st.intersection', 'st.lane_enters'], derived ['drv.motion.at_rest', 'drv.position.enters_region']

  How each span is written.
    w2: `ru_aggregate s "DEF-NRS-484A-320::vehicle"` (the binder's class).
    w3: the selection of an approach: a travel region c that s occupies (rel_occupies), whose
        entrance end is an intersection x (st_lane_enters c x), with a stop sign d governing c or x
        (dev_governs d c ∨ dev_governs d x). The applicability is that some such (c, x) exists; the
        obligation restates the whole selection and owes the duty through every such (c, x).
    w4: per (c, x), the place in the words' order:
      * crosswalk: every crosswalk k recorded as marking c (st_entrance_of k c); the event is s's
        entry into k (drv_position_enters_region s k) where the observation before shows s on a
        carrier k marks and outside k;
      * stop line: where no crosswalk marks c (every crosswalk's st_entrance_of to c decided
        false), every stop line l marking c and marked on the pavement
        (st_stop_line_marked_by l pavement); the event is s's entry into x where the observation
        before shows s on a carrier l marks and outside x;
      * edge: where neither marks c, the place is x; the event is s's entry into x where the
        observation before shows s on a carrier entering x and outside x.
      The halt H: drv_motion_at_rest (p.halt_speed_tolerance), the footprint off the crosswalk (for a
      crosswalk) and off x, the reference point upstream of the place along c's designated direction
      (prim_region_offset_along s place c > 0) and the body within p.stop_point_tolerance of the
      place (st_region_geometry_distance s place ≤ p.stop_point_tolerance).
      The history bound End: the approach start Out (s on a carrier the place marks — for the edge,
      a carrier entering x — off every mark of the kind marking c, upstream of it along c and
      farther from it than p.stop_point_tolerance) or a previous occurrence of the same event.
      The search: A = since(¬End, H), B = since(¬H, End). At the event, End holds (the event is
      one of its disjuncts) and H fails (s is on the place or in x), so A is false and B true
      there, and their values at the observation before are read as `rises (¬A)` (= A one
      observation back) and `¬ rises B` (= B one observation back): the search runs back from the
      observation before the event, so the event itself does not end it. A halt found: true; an
      end reached first: false; neither (the recording's start reached): unknown (`definedWhen`).
      Several carriers: the obligation is the conjunction over every selected (c, x).

  Choices the record left to the coding session (no narrowing declared; they are recorded as
  doubts in node_report.json):
    - "the observation before shows s on a carrier the mark marks" is read with an existential
      over the carriers s occupies there; where s occupies no carrier there, or where there is no
      earlier observation (`rises` is false at the first observation), the event is false, not
      unknown as the record says.
    - "several marks of the kind": every crosswalk (resp. every stop line, whatever marks it)
      recorded as marking c.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484A_450_2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

-- ---------------------------------------------------------------------------------------------
-- Leaves
-- ---------------------------------------------------------------------------------------------

def and3 (a b c : Formula) : Formula := .and a (.and b c)
def and4 (a b c d : Formula) : Formula := .and a (.and b (.and c d))
def and5 (a b c d e : Formula) : Formula := .and a (.and b (.and c (.and d e)))

/-- s's footprint overlaps region `r` (rel.occupies). -/
def occ (r : String) : Formula := .atom "rel_occupies" [vS, .var r] []
/-- Mark `m` is recorded as marking carrier `c`'s entrance (st.entrance_of). -/
def entr (m c : String) : Formula := .atom "st_entrance_of" [.var m, .var c] []
/-- Carrier `c`'s entrance end is intersection `x` (st.lane_enters). -/
def entersX (c x : String) : Formula := .atom "st_lane_enters" [.var c, .var x] []
/-- Stop line `l` is marked on the pavement (st.stop_line, marked_by). -/
def paved (l : String) : Formula := .atom "st_stop_line_marked_by" [.var l, .lit "pavement"] []
/-- s at rest (drv.motion.at_rest). -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]
/-- s enters region `r` (drv.position.enters_region). -/
def entersRegion (r : String) : Formula := .derived "drv_position_enters_region" [vS, .var r] []
/-- s's reference point upstream of place `m` along carrier `c`'s designated direction. -/
def upstream (m c : String) : Formula :=
  .cmp (.quantity "prim_region_offset_along" [vS, .var m, .var c] []) .gt zeroMetres
/-- s's body within the stop-point tolerance of place `m` (ground distance). -/
def nearTo (m : String) : Formula :=
  .cmp (.measure "st_region_geometry_distance" [vS, .var m]) .le pStopPointTolerance
/-- s's body farther than the stop-point tolerance from place `m`. -/
def farFrom (m : String) : Formula :=
  .cmp (.measure "st_region_geometry_distance" [vS, .var m]) .gt pStopPointTolerance

/-- The search back from the event for a halt `H`, ended by `End` (the approach start or the
    previous occurrence of the event). Read at the event, where `End` holds and `H` fails: true where
    a halt lies after the last end, false where an end lies after the last halt, unknown where the
    recording's start is reached first. -/
def found (H End : Formula) : Formula :=
  let a := Formula.since (.not End) H
  let b := Formula.since (.not H) End
  .definedWhen (.or (.rises (.not a)) (.not (.rises b))) (.rises (.not a))

-- ---------------------------------------------------------------------------------------------
-- The approach selection (w3)
-- ---------------------------------------------------------------------------------------------

/-- A stop sign governs carrier `c` or intersection `x`. -/
def governed (c x : String) : Formula :=
  .existsDevice (.lit "stop_sign") "d"
    (.or (.atom "dev_governs" [.var "d", .var c] []) (.atom "dev_governs" [.var "d", .var x] []))

/-- s occupies carrier `c`, whose entrance end is intersection `x`, a stop sign governing `c` or `x`. -/
def approach (c x : String) : Formula := and3 (occ c) (entersX c x) (governed c x)

-- ---------------------------------------------------------------------------------------------
-- The place: crosswalk
-- ---------------------------------------------------------------------------------------------

/-- s on a carrier mark `m` is recorded as marking. -/
def onMarked (m v : String) : Formula :=
  .existsRegion (.lit "travel_region") v (.and (occ v) (entr m v))

/-- The observation shows s on a carrier crosswalk `k` marks, outside `k`. -/
def preK (k : String) : Formula := .and (onMarked k "ck") (.not (occ k))
/-- The event: s enters crosswalk `k` from a carrier `k` marks. -/
def evK (k : String) : Formula := .and (entersRegion k) (.rises (.not (preK k)))
/-- The approach start: s on a carrier `k` marks, off, short of and farther than the tolerance
    from every crosswalk marking `c`. -/
def outK (k c : String) : Formula :=
  .and (onMarked k "co")
    (.forallRegion (.lit "crosswalk") "kq"
      (.implies (entr "kq" c) (and3 (.not (occ "kq")) (upstream "kq" c) (farFrom "kq"))))
/-- The halt at crosswalk `k`. -/
def haltK (k c x : String) : Formula :=
  and5 atRest (.not (occ k)) (.not (occ x)) (upstream k c) (nearTo k)

def dutyCrosswalk (c x : String) : Formula :=
  .forallRegion (.lit "crosswalk") "k"
    (.implies (.and (entr "k" c) (evK "k"))
      (found (haltK "k" c x) (.or (outK "k" c) (evK "k"))))

-- ---------------------------------------------------------------------------------------------
-- The place: a clearly marked stop line, where no crosswalk marks the carrier
-- ---------------------------------------------------------------------------------------------

/-- No crosswalk is recorded as marking carrier `c`. -/
def noCrosswalk (c : String) : Formula :=
  .forallRegion (.lit "crosswalk") "kn" (.not (entr "kn" c))

/-- The observation shows s on a carrier stop line `l` marks, outside `x`. -/
def preL (l x : String) : Formula := .and (onMarked l "cl") (.not (occ x))
/-- The event: s enters `x` from a carrier `l` marks. -/
def evL (l x : String) : Formula := .and (entersRegion x) (.rises (.not (preL l x)))
/-- The approach start: s on a carrier `l` marks, off, short of and farther than the tolerance
    from every stop line marking `c`. -/
def outL (l c : String) : Formula :=
  .and (onMarked l "cp")
    (.forallRegion (.lit "stop_line") "lq"
      (.implies (entr "lq" c) (and3 (.not (occ "lq")) (upstream "lq" c) (farFrom "lq"))))
/-- The halt at stop line `l`. -/
def haltL (l c x : String) : Formula :=
  and4 atRest (.not (occ x)) (upstream l c) (nearTo l)

def dutyStopLine (c x : String) : Formula :=
  .forallRegion (.lit "stop_line") "l"
    (.implies (and4 (noCrosswalk c) (entr "l" c) (paved "l") (evL "l" x))
      (found (haltL "l" c x) (.or (outL "l" c) (evL "l" x))))

-- ---------------------------------------------------------------------------------------------
-- The place: the point nearest the intersecting highway (the entrance end of the carrier at x)
-- ---------------------------------------------------------------------------------------------

/-- No stop line marked on the pavement is recorded as marking carrier `c`. -/
def noStopLine (c : String) : Formula :=
  .forallRegion (.lit "stop_line") "ln" (.not (.and (entr "ln" c) (paved "ln")))

/-- s on a carrier whose entrance end is `x`. -/
def onApproach (x : String) : Formula :=
  .existsRegion (.lit "travel_region") "cx" (.and (occ "cx") (entersX "cx" x))
/-- The observation shows s on a carrier entering `x`, outside `x`. -/
def preX (x : String) : Formula := .and (onApproach x) (.not (occ x))
/-- The event: s enters `x` from a carrier entering it. -/
def evX (x : String) : Formula := .and (entersRegion x) (.rises (.not (preX x)))
/-- The approach start: s on a carrier entering `x`, off `x`, short of it along `c` and farther
    than the tolerance from it. -/
def outX (c x : String) : Formula :=
  and4 (onApproach x) (.not (occ x)) (upstream x c) (farFrom x)
/-- The halt at the edge of `x`. -/
def haltX (c x : String) : Formula :=
  and4 atRest (.not (occ x)) (upstream x c) (nearTo x)

def dutyEdge (c x : String) : Formula :=
  .implies (and3 (noCrosswalk c) (noStopLine c) (evX x))
    (found (haltX c x) (.or (outX c x) (evX x)))

-- ---------------------------------------------------------------------------------------------
-- The rule
-- ---------------------------------------------------------------------------------------------

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: w3 (trigger): approaching a stop intersection indicated by a stop sign -/
def applicability : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.existsRegion (.lit "intersection") "x" (approach "c" "x"))

/-- Obligation: w4 (obligation): shall stop before entering the crosswalk on the near side of the intersection or, if there is no crosswalk, shall stop at a clearly marked stop line, or if none, then at the point nearest the intersecting highway where the driver has a view of approaching traffic on the intersecting highway before entering the intersection -/
def obligation : Formula :=
  .forallRegion (.lit "travel_region") "c"
    (.forallRegion (.lit "intersection") "x"
      (.implies (approach "c" "x")
        (and3 (dutyCrosswalk "c" "x") (dutyStopLine "c" "x") (dutyEdge "c" "x"))))

def rule : Rule :=
  { id := "NRS_484A_450_2"
    laws := ["NRS-484A-450-2"]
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

end TrafficSpec.Rules.NRS_484A_450_2
