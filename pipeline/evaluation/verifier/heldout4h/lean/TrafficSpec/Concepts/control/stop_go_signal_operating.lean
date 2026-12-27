/-
  drv.control.stop_go_signal_operating — At the observation, a traffic-control signal in its stop-and-go operation is in place for the region r: a signal head "by which traffic is alternately directed to stop or proceed" is associated with r and is showing that cycle. It holds where some traffic signal head (dev.traffic_signal) that is uncovered, is not inoperative (dev.inoperative) and displays an indication of the stop-and-go cycle (circular_green, circular_yellow, circular_red, or a green_arrow, yellow_arrow, red_arrow or flashing_yellow_arrow of any direction) governs r (dev.governs), governs a carrier that enters r (st.lane_enters), or governs a carrier whose entrance r marks (st.entrance_of); or where such a traffic signal head, or a pedestrian signal head (dev.pedestrian_signal) displaying walk, dont_walk_flashing or dont_walk_steady, directs crossing on r (dev.governs_crossing). It fails where every head so associated with r shows only flashing_red, flashing_yellow or dark, or is covered or inoperative, and where no head is so associated with r, provided what each head of the scene governs and directs, each carrier's entry and each entrance mark are observed. It is unknown where such an association, or the state of an associated head, is unobserved and could change the answer. Not denoted: which indication a given road user faces or whether it complies; a stop sign, a yield sign, a lane control signal, a railway signal or gate, or a speed limit beacon; a head associated only with another region of the scene; and who installed or operates the head.

  Based on the posted definition `DEF-NRS-484A-290`: the contract above is this record's reading
  of it, not its text.

  The posted text (the definition's words; the concept denotes its contract):
    “Traffic-control signal” means any official traffic-control device, whether manually, electrically or mechanically operated, placed or erected by a public authority or railroad, by which traffic is alternately directed to stop or proceed.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    some traffic signal head (dev.traffic_signal) that is uncovered: atoms ['dev.traffic_signal'], concepts []
    is not inoperative (dev.inoperative): atoms ['dev.inoperative'], concepts []
    governs r (dev.governs): atoms ['dev.governs', 'st.travel_region'], concepts []
    governs a carrier that enters r (st.lane_enters): atoms ['st.lane_enters', 'st.intersection'], concepts []
    governs a carrier whose entrance r marks (st.entrance_of): atoms ['st.entrance_of'], concepts []
    a pedestrian signal head (dev.pedestrian_signal) displaying walk, dont_walk_flashing or dont_walk_steady: atoms ['dev.pedestrian_signal'], concepts []
    directs crossing on r (dev.governs_crossing): atoms ['dev.governs_crossing'], concepts []

  How they are written:
  - the traffic heads: a device quantifier of kind `traffic_signal` (variable d) with the kind atom
    `dev_traffic_signal d`, `dev_traffic_signal_uncovered d`, `¬ dev_inoperative d`, and the
    disjunction of `dev_traffic_signal_shows d i` over the 19 stop-and-go indications
    (circular_green, circular_yellow, circular_red, and green_arrow, yellow_arrow, red_arrow,
    flashing_yellow_arrow of each of left, right, straight, u_turn);
  - its association with r, four alternatives: `dev_governs d r`; `st_intersection r` and some
    travel region c (`st_travel_region c`) with `dev_governs d c` and `st_lane_enters c r`; some
    travel region c with `dev_governs d c` and `st_entrance_of r c` (no kind test on r: the
    relation carries it); `dev_governs_crossing d r`;
  - the pedestrian heads: a device quantifier of kind `pedestrian_signal` (variable p) with
    `dev_pedestrian_signal p`, the state walk, dont_walk_flashing or dont_walk_steady, and
    `dev_governs_crossing p r`.
  The failure and unknown conditions of the contract follow from the Kleene connectives and the
  quantifiers: an unobserved association or state of a head that could be associated leaves the
  body unknown unless some head decidedly qualifies. No choice was left open beyond these spellings.

  No magnitude below is this file's own: parameters are formals the caller fills.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.control.stop_go_signal_operating

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aR : Arg := .var "r"

/-- The indications of the stop-and-go cycle a traffic signal head may display: the three circular
    ones, and the green, yellow, red and flashing yellow arrows of every direction. -/
def arrowDirs : List String := ["left", "right", "straight", "u_turn"]
def stopGoIndications : List String :=
  ["circular_green", "circular_yellow", "circular_red"] ++
    (["green_arrow", "yellow_arrow", "red_arrow", "flashing_yellow_arrow"].flatMap fun k =>
      arrowDirs.map fun dir => k ++ "(" ++ dir ++ ")")

/-- A disjunction of formulas (`ff` for none). -/
def anyOf : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (anyOf rest)

/-- Head `d` displays some indication of the stop-and-go cycle (several may show at once). -/
def showsStopGo (d : Arg) : Formula :=
  anyOf (stopGoIndications.map fun i => .atom "dev_traffic_signal_shows" [d, .lit i] [])

/-- `d` is a traffic signal head, uncovered, not inoperative, displaying a stop-and-go indication. -/
def operatingTrafficHead (d : Arg) : Formula :=
  .and (.atom "dev_traffic_signal" [d] [])
    (.and (.atom "dev_traffic_signal_uncovered" [d] [])
      (.and (.not (.atom "dev_inoperative" [d] []))
        (showsStopGo d)))

/-- Traffic head `d` is associated with r: it governs r; or r is an intersection and `d` governs a
    carrier (a travel region) that enters r; or `d` governs a carrier whose entrance r marks; or it
    directs crossing on r. -/
def trafficHeadAssociated (d : Arg) : Formula :=
  .or (.atom "dev_governs" [d, aR] [])
    (.or (.and (.atom "st_intersection" [aR] [])
            (.existsRegion (.lit "travel_region") "c"
              (.and (.atom "st_travel_region" [.var "c"] [])
                (.and (.atom "dev_governs" [d, .var "c"] [])
                  (.atom "st_lane_enters" [.var "c", aR] [])))))
      (.or (.existsRegion (.lit "travel_region") "c2"
              (.and (.atom "st_travel_region" [.var "c2"] [])
                (.and (.atom "dev_governs" [d, .var "c2"] [])
                  (.atom "st_entrance_of" [aR, .var "c2"] []))))
        (.atom "dev_governs_crossing" [d, aR] [])))

/-- Some operating traffic signal head is associated with r. -/
def trafficBranch : Formula :=
  .existsDevice (.lit "traffic_signal") "d"
    (.and (operatingTrafficHead (.var "d")) (trafficHeadAssociated (.var "d")))

/-- Some pedestrian signal head displaying walk, dont_walk_flashing or dont_walk_steady directs
    crossing on r. -/
def pedestrianBranch : Formula :=
  .existsDevice (.lit "pedestrian_signal") "p"
    (.and (.atom "dev_pedestrian_signal" [.var "p"] [])
      (.and (anyOf (["walk", "dont_walk_flashing", "dont_walk_steady"].map fun st =>
                .atom "dev_pedestrian_signal_state" [.var "p", .lit st] []))
        (.atom "dev_governs_crossing" [.var "p", aR] [])))

def body : Formula := .or trafficBranch pedestrianBranch

def concept : Concept :=
  { id := "drv.control.stop_go_signal_operating"
    contract := "At the observation, a traffic-control signal in its stop-and-go operation is in place for the region r: a signal head \"by which traffic is alternately directed to stop or proceed\" is associated with r and is showing that cycle. It holds where some traffic signal head (dev.traffic_signal) that is uncovered, is not inoperative (dev.inoperative) and displays an indication of the stop-and-go cycle (circular_green, circular_yellow, circular_red, or a green_arrow, yellow_arrow, red_arrow or flashing_yellow_arrow of any direction) governs r (dev.governs), governs a carrier that enters r (st.lane_enters), or governs a carrier whose entrance r marks (st.entrance_of); or where such a traffic signal head, or a pedestrian signal head (dev.pedestrian_signal) displaying walk, dont_walk_flashing or dont_walk_steady, directs crossing on r (dev.governs_crossing). It fails where every head so associated with r shows only flashing_red, flashing_yellow or dark, or is covered or inoperative, and where no head is so associated with r, provided what each head of the scene governs and directs, each carrier's entry and each entrance mark are observed. It is unknown where such an association, or the state of an associated head, is unobserved and could change the answer. Not denoted: which indication a given road user faces or whether it complies; a stop sign, a yield sign, a lane control signal, a railway signal or gate, or a speed limit beacon; a head associated only with another region of the scene; and who installed or operates the head."
    definition := some "DEF-NRS-484A-290"
    args := [("r", .region)]
    params := []
    body := .formula body
    residues := ["How a head is operated changes nothing a road user is shown; that it was placed by a public authority or railroad is its legal status, read from its presence in the scene as the ontology's section on the legal status of a feature directs."]  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.control.stop_go_signal_operating
