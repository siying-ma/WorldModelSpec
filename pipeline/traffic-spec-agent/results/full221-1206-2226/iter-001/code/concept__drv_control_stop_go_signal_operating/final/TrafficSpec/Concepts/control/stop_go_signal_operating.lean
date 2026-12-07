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
    governs a carrier whose entrance r marks (st.entrance_of): atoms ['st.entrance_of', 'st.crosswalk', 'st.stop_line'], concepts []
    a pedestrian signal head (dev.pedestrian_signal) displaying walk, dont_walk_flashing or dont_walk_steady: atoms ['dev.pedestrian_signal'], concepts []
    directs crossing on r (dev.governs_crossing): atoms ['dev.governs_crossing'], concepts []

  No magnitude below is this file's own: parameters are formals the caller fills.

  How the elements are written:
    - a traffic signal head `d` ranges over the scene's devices of kind traffic_signal, and reads
      `dev_traffic_signal d`, `dev_traffic_signal_uncovered d`, not `dev_inoperative d`, and one of
      the cycle's indications through `dev_traffic_signal_shows` (circular_green, circular_yellow,
      circular_red, and each of green_arrow, yellow_arrow, red_arrow, flashing_yellow_arrow with
      every direction left, right, straight, u_turn);
    - its association with r: `dev_governs d r`; or r an intersection (`st_intersection r`) and a
      travel region c (`st_travel_region c`) with `dev_governs d c` and `st_lane_enters c r`; or r a
      crosswalk or stop line (`st_crosswalk r`, `st_stop_line r`) and a travel region c with
      `dev_governs d c` and `st_entrance_of r c`; or `dev_governs_crossing d r`;
    - a pedestrian signal head p (the devices of kind pedestrian_signal, `dev.pedestrian_signal`,
      read through its state attribute) with state walk, dont_walk_flashing or dont_walk_steady and
      `dev_governs_crossing p r`.
  The kind guards on r (intersection; crosswalk or stop line) state only what the relations they
  guard already presuppose of their second argument; they choose no reading the contract leaves
  open. Failure and unknown follow from the three-valued connectives: a head not associated, or
  showing only flashing or dark, or covered or inoperative, makes its disjunct false, and an
  unobserved association or state leaves it unknown.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.control.stop_go_signal_operating

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aR : Arg := .var "r"

/-- A disjunction of formulas (`ff` for none). -/
def anyOf : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (anyOf rest)

def aD : Arg := .var "d"
def aP : Arg := .var "p"
def aC : Arg := .var "c"

/-- The indications of the stop-and-go cycle a traffic signal head can display. -/
def cycleIndications : List String :=
  ["circular_green", "circular_yellow", "circular_red"] ++
  (["green_arrow", "yellow_arrow", "red_arrow", "flashing_yellow_arrow"].flatMap fun a =>
    ["left", "right", "straight", "u_turn"].map fun dir => a ++ "(" ++ dir ++ ")")

/-- Traffic signal head `d` is a head of the cycle at work: a traffic signal head, uncovered, not
    inoperative, displaying an indication of the stop-and-go cycle. -/
def headOperating : Formula :=
  .and (.atom "dev_traffic_signal" [aD] [])
    (.and (.atom "dev_traffic_signal_uncovered" [aD] [])
      (.and (.not (.atom "dev_inoperative" [aD] []))
        (anyOf (cycleIndications.map fun i => .atom "dev_traffic_signal_shows" [aD, .lit i] []))))

/-- Traffic signal head `d` is associated with `r`: it governs `r`; or `r` is an intersection and
    `d` governs a carrier that enters it; or `r` is a crosswalk or stop line and `d` governs a
    carrier whose entrance `r` marks; or `d` directs crossing on `r`. -/
def headAssociated : Formula :=
  anyOf
    [ .atom "dev_governs" [aD, aR] []
    , .and (.atom "st_intersection" [aR] [])
        (.existsRegion (.lit "travel_region") "c"
          (.and (.atom "st_travel_region" [aC] [])
            (.and (.atom "dev_governs" [aD, aC] []) (.atom "st_lane_enters" [aC, aR] []))))
    , .and (.or (.atom "st_crosswalk" [aR] []) (.atom "st_stop_line" [aR] []))
        (.existsRegion (.lit "travel_region") "c"
          (.and (.atom "st_travel_region" [aC] [])
            (.and (.atom "dev_governs" [aD, aC] []) (.atom "st_entrance_of" [aR, aC] []))))
    , .atom "dev_governs_crossing" [aD, aR] [] ]

/-- A pedestrian signal head `p` displaying walk or don't walk directs crossing on `r`. -/
def pedestrianHead : Formula :=
  .and (anyOf (["walk", "dont_walk_flashing", "dont_walk_steady"].map fun st =>
          .atom "dev_pedestrian_signal_state" [aP, .lit st] []))
    (.atom "dev_governs_crossing" [aP, aR] [])

def body : Formula :=
  .or (.existsDevice (.lit "traffic_signal") "d" (.and headOperating headAssociated))
      (.existsDevice (.lit "pedestrian_signal") "p" pedestrianHead)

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
