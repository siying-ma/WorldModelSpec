/-
  NRS_484B_250_4_o1 — NRS-484B-250-4

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    f1 (trigger): 4. When a vehicle enters an intersection
    f2 (condition): controlled by a traffic-control signal
    f3 (condition): which is installed and has its vehicular signals uncovered
    f4 (condition): but is inoperative at the time the vehicle enters the intersection
    f5 (subject): the driver of the vehicle
    f6 (obligation): shall proceed
    f7 (reference): as if a stop sign had been erected at each entrance to the intersection
    f8 (boilerplate): and
    f9 (sibling): shall stop at a clearly marked stop line or, if there is none, before entering the crosswalk on the near side of the intersection or, if there is none, at the point nearest the intersection where the driver has a view of approaching traffic on the through highway
    f10 (sibling): After making such a stop
    f11 (sibling): the driver
    f12 (sibling): shall proceed
    f13 (sibling): cautiously
    f14 (sibling): yielding to vehicles which have previously completed a stop
    f15 (sibling): or are within the intersection

  Elements (span → atoms, derived):
    f1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.intersection'], derived ['drv.position.enters_region']
    f2: atoms ['dev.traffic_signal', 'dev.governs', 'rel.occupies', 'st.lane', 'st.lane_enters', 'st.travel_region'], derived []
    f3: atoms ['dev.traffic_signal'], derived []
    f4: atoms ['dev.inoperative'], derived []
    f5: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    f6: atoms ['rel.occupies', 'st.intersection'], derived ['drv.position.enters_region']

  Compositions (span → node, as, map):
    f7: NRS_484B_250_4_o2 as compliance map {'s': 's'}
    f7: NRS_484B_250_4_o3 as compliance map {'s': 's'}

  How each is written:
    f1/f5: class `ru_aggregate s DEF-NRS-484A-320::vehicle`; the entry is
      `drv_position_enters_region s x` over regions x of kind intersection.
    f2: the approach carrier c, lanes first: a lane s occupies (rel_occupies) that enters x
      (st_lane_enters); else a travel region s occupies that enters x, where no lane s occupies
      enters x. A traffic_signal device d controls it where it governs c (dev_governs), or governs
      x itself beside that reading.
    f3: `dev_traffic_signal_uncovered d`. f4: `dev_inoperative d`, at the judged (entry) observation.
    f6/f7: the obligation is the conjunction of the compliance compositions NRS_484B_250_4_o2 and
      NRS_484B_250_4_o3 (s ↦ s), judged at the entry; nothing of theirs is inlined.
  No choice beyond the record's.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_250_4_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

def zeroMetres : Term := .lit Q.zero .metre

def vX : Arg := .var "x"
def vC : Arg := .var "c"
def vL : Arg := .var "l"
def vD : Arg := .var "d"

/-- Class of `s` (f1, f5): ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- f2–f4: carrier `c` (entering `x`) is governed by a traffic signal head `d` (dev.governs of `c`,
    or of `x` itself beside that reading) whose faces are uncovered (f3) and which is inoperative
    (f4), read at the judged observation (the entry). -/
def controlledInoperative : Formula :=
  .existsDevice (.lit "traffic_signal") "d"
    (.and (.or (.atom "dev_governs" [vD, vC] []) (.atom "dev_governs" [vD, vX] []))
      (.and (.atom "dev_traffic_signal_uncovered" [vD] [])
        (.atom "dev_inoperative" [vD] [])))

/-- f2: `c` is an approach carrier of `s` into `x`: occupied by `s` and entering `x`. -/
def approach (c : Arg) : Formula :=
  .and (.atom "rel_occupies" [vS, c] []) (.atom "st_lane_enters" [c, vX] [])

/-- f2: the approach carriers, lanes first: a lane `s` occupies that enters `x`; or another travel
    region entering `x` where no lane `s` occupies enters `x`. Either is governed as above. -/
def controlledApproach : Formula :=
  .or
    (.existsRegion (.lit "lane") "c" (.and (approach vC) controlledInoperative))
    (.and (.not (.existsRegion (.lit "lane") "l" (approach vL)))
      (.existsRegion (.lit "travel_region") "c" (.and (approach vC) controlledInoperative)))

/-- Applicability: f1 (trigger): s enters an intersection x (drv.position.enters_region);
    f2–f4: through an approach carrier governed by an uncovered, inoperative signal head. -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.and (.derived "drv_position_enters_region" [vS, vX] []) controlledApproach)

/-- Obligation: f6 (shall proceed) as f7 (as if a stop sign had been erected at each entrance):
    NRS_484B_250_4_o2 (the stop) and NRS_484B_250_4_o3 (the cautious, yielding proceeding) are both
    complied with for s, judged at the entry. -/
def obligation : Formula :=
  .and (.rule "NRS_484B_250_4_o2" [("s", "s")]) (.rule "NRS_484B_250_4_o3" [("s", "s")])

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
