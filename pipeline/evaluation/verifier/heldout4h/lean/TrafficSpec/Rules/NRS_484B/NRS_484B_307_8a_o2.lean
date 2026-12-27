/-
  NRS_484B_307_8a_o2 — NRS-484B-307-8a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 8.
    s2 (trigger): Where the signal is a steady red signal alone
    s3 (boilerplate): (a)
    s4 (subject): Vehicular traffic
    s5 (condition): facing the signal
    s6 (sibling): must stop before entering the crosswalk on the nearest side of the intersection where the sign or pavement marking indicates where the stop must be made, or in the absence of any such crosswalk, sign or marking, then before entering the intersection
    s7 (boilerplate): and
    s8 (reference): except as otherwise provided in paragraphs (c) and (d) [(c) is appended below, NRS-484B-307-8d]
    s9 (obligation): must remain stopped or standing until the green signal is shown
    s10 (reference): (c) After complying with the requirement to stop, vehicular traffic facing such a signal and situated on the extreme right of the highway may proceed into the intersection for a right turn only when the intersecting highway is two-directional or one-way to the right, or vehicular traffic facing such a signal and situated on the extreme left of a one-way highway may proceed into the intersection for a left turn only when the intersecting highway is one-way to the left, but must yield the right-of-way to pedestrians and other traffic proceeding as directed by the signal at the intersection

  Elements (span → atoms, derived):
    s2: atoms ['dev.governs', 'dev.traffic_signal', 'rel.occupies', 'st.intersection', 'st.lane', 'st.lane_enters', 'st.travel_region'], derived []
    s4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s5: atoms ['dev.governs', 'dev.traffic_signal', 'rel.occupies', 'st.lane_enters', 'st.travel_region'], derived []
    s9: atoms ['dev.governs', 'dev.traffic_signal', 'rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'st.lane_enters', 'st.stop_line', 'st.travel_region'], derived ['drv.position.enters_region']

  Compositions (span → node, as, map):
    s8: NRS_484B_307_8d as exception map {'s': 's'}
    s10: NRS_484B_307_8c as exception map {'s': 's'}

  How each is written:
    s4: `clsS`, the two admitted aggregates as `ru_aggregate` with their ids.
    s2/s5: `sel c x` — s occupies carrier c (rel_occupies), c enters intersection x (st_lane_enters,
        x bound by a quantifier of kind `intersection`), and `redAlone c`: some traffic signal head
        governs c (the signal the words presuppose) and every head governing c shows circular_red and
        none of the other states of the head's enumeration (every other spelling, arrows of every
        direction, `dark` and `unknown` included: "no other state"). Carriers are taken as
        st.lane_enters states: lanes first (quantifier of kind `lane`); a travel region of another
        kind only under `noLane x` (no lane s occupies enters x).
    s8/s10: `.not (.ruleCase …)` for NRS_484B_307_8d `proceed_after_two_cycles` and
        NRS_484B_307_8c `turn_on_red`, in the applicability (exceptions about the road user).
    s9: the obligation restates the whole carrier selection (lanes, then other carriers under the
        same guard) and, for every selected carrier, forbids `passes c x`: s's footprint enters
        (drv_position_enters_region) a stop line recorded as marking c (st_entrance_of); where no
        stop line marks c, a crosswalk recorded as marking c; where neither, x itself entered while
        s does not enter c at that observation. Since the selection holds s on c at the judged
        observation, "not entering c here" is exactly "s occupied c at the observation before"
        (entering is the rise of that occupancy), so the record's "having occupied c at the
        observation before" is written through the claimed concept rather than a raw edge. A
        `forall` over the selected carriers makes the duty owed through each: violated where any is,
        met where every one is, unknown otherwise.
  No choice beyond the record's own narrowings (s9 reading, s5 observable reading) was made.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_8a_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-285::traffic, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-285::traffic"] [])
       (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

def occ (r : String) : Formula := .atom "rel_occupies" [vS, .var r] []
def entersX (c x : String) : Formula := .atom "st_lane_enters" [.var c, .var x] []
def governs (d c : String) : Formula := .atom "dev_governs" [.var d, .var c] []
def shows (d i : String) : Formula := .atom "dev_traffic_signal_shows" [.var d, .lit i] []
def entersRegion (r : String) : Formula := .derived "drv_position_enters_region" [vS, .var r] []
def markOf (l c : String) : Formula := .atom "st_entrance_of" [.var l, .var c] []

/-- Every state of a signal head other than circular_red. -/
def otherStates : List String :=
  ["circular_green", "circular_yellow", "flashing_red", "flashing_yellow", "dark", "unknown"] ++
  (["green_arrow", "yellow_arrow", "red_arrow", "flashing_yellow_arrow"].flatMap fun a =>
    ["left", "right", "straight", "u_turn"].map fun dir => a ++ "(" ++ dir ++ ")")

def showsOther (d : String) : Formula :=
  otherStates.foldr (fun i acc => .or (shows d i) acc) .ff

/-- s2: some head governs carrier c, and every head governing c shows the steady red alone. -/
def redAlone (c : String) : Formula :=
  .and (.existsDevice (.lit "traffic_signal") "d" (governs "d" c))
       (.forallDevice (.lit "traffic_signal") "e"
          (.implies (governs "e" c) (.and (shows "e" "circular_red") (.not (showsOther "e")))))

/-- s2/s5: s occupies carrier c, c enters intersection x, and c's heads show the red alone. -/
def sel (c x : String) : Formula := .and (occ c) (.and (entersX c x) (redAlone c))

/-- st.lane_enters' guard: no lane s occupies enters x. -/
def noLane (x : String) : Formula :=
  .not (.existsRegion (.lit "lane") "k" (.and (occ "k") (entersX "k" x)))

/-- s9: s passes c's stopping place: the stop line marking c; where none, the crosswalk marking c;
    where neither, x entered from c. -/
def passes (c x : String) : Formula :=
  let lineMarks : Formula := .existsRegion (.lit "stop_line") "l" (markOf "l" c)
  let lineEntered : Formula :=
    .existsRegion (.lit "stop_line") "l" (.and (markOf "l" c) (entersRegion "l"))
  let cwMarks : Formula := .existsRegion (.lit "crosswalk") "w" (markOf "w" c)
  let cwEntered : Formula :=
    .existsRegion (.lit "crosswalk") "w" (.and (markOf "w" c) (entersRegion "w"))
  let xEntered : Formula := .and (entersRegion x) (.not (entersRegion c))
  .or lineEntered (.and (.not lineMarks) (.or cwEntered (.and (.not cwMarks) xEntered)))

/-- Applicability: s2 (trigger): Where the signal is a steady red signal alone; s5 (condition): facing the signal -/
def applicability : Formula :=
  .and
    (.or (.existsRegion (.lit "lane") "c" (.existsRegion (.lit "intersection") "x" (sel "c" "x")))
         (.existsRegion (.lit "travel_region") "c" (.existsRegion (.lit "intersection") "x"
            (.and (sel "c" "x") (noLane "x")))))
    (.and (.not (.ruleCase "NRS_484B_307_8c" "turn_on_red" [("s", "s")]))
          (.not (.ruleCase "NRS_484B_307_8d" "proceed_after_two_cycles" [("s", "s")])))

/-- Obligation: s9 (obligation): must remain stopped or standing until the green signal is shown -/
def obligation : Formula :=
  .and
    (.forallRegion (.lit "lane") "c" (.forallRegion (.lit "intersection") "x"
       (.implies (sel "c" "x") (.not (passes "c" "x")))))
    (.forallRegion (.lit "travel_region") "c" (.forallRegion (.lit "intersection") "x"
       (.implies (.and (sel "c" "x") (noLane "x")) (.not (passes "c" "x")))))

def rule : Rule :=
  { id := "NRS_484B_307_8a_o2"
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
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_307_8a_o2
