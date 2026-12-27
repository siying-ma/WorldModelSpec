/-
  NRS_484B_250_2 — NRS-484B-250-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    h1 (trigger): 2. When two vehicles enter an intersection
    h2 (condition): from different highways
    h3 (standard): at approximately the same time
    h4 (subject): the driver of the vehicle on the left
    h5 (obligation): shall yield the right-of-way
    h6 (condition): to the vehicle on the right
    h7 (reference): 5. Except as otherwise provided in subsection 4 [NRS-484B-250-4]
    h8 (exception): this section does not apply at intersections controlled by official traffic-control devices
    h9 (exception): or to vehicles approaching each other from opposite directions
    h10 (exception): when the driver of one of the vehicles
    h11 (exception): is intending to
    h12 (exception): or is making a left turn

  Elements (span → atoms, derived):
    h1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.intersection'], derived ['drv.position.enters_region']
    h2: atoms ['rel.occupies', 'st.highway', 'st.lane', 'st.lane_enters', 'st.on_way', 'st.travel_region'], derived []
    h4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.bearing'], derived []
    h5: atoms ['rel.occupies', 'st.intersection'], derived ['drv.position.enters_region']
    h6: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.bearing'], derived []
    h8: atoms ['dev.governs', 'dev.traffic_signal', 'dev.stop_sign', 'dev.yield_sign', 'st.intersection', 'st.lane_enters', 'st.travel_region'], derived []
    h9: atoms ['rel.occupies', 'st.intersection', 'st.lane', 'st.lane_direction', 'st.lane_enters', 'st.travel_region'], derived []
    h10: atoms ['sig.turn_indicator', 'sig.hand_signal'], derived []
    h12: atoms [], derived ['drv.motion.heading_change_since_entry']

  No effect (span → node, reason; no formula reads it, its witnesses evaluate it beside this rule):
    h7: NRS_484B_250_4_o1 disjoint map {'s': 's'} — witnesses no_effect_1_target, no_effect_1_node
    h7: NRS_484B_250_4_o2 disjoint map {'s': 's'} — witnesses no_effect_2_target, no_effect_2_node
    h7: NRS_484B_250_4_o3 disjoint map {'s': 's'} — witnesses no_effect_3_target, no_effect_3_node

  How each span is written:
    h1/h5: s enters an intersection x (`drv_position_enters_region s x`, x quantified over
      `intersection`), through an approach carrier c (`approachCarrier`): a travel region s occupies
      (`rel_occupies`) that enters x (`st_lane_enters`), lanes first — c is a lane (`st_lane`), or no
      lane s occupies enters x. The other vehicle v enters x the same way, through its carrier w, at
      the observation of its own entry.
    h2: some highway h (`st_highway`, quantifier kind) on which w lies (`st_on_way w h`) and c does not.
    h3: (operationalization) v's entry into x through w at some observation within
      p.simultaneous_entry_time behind the judged one (`onceWithin`) with v still occupying x, or
      within it ahead (`within`).
    h4/h6: v, of the aggregate, other than s, with its bearing from s on s's right
      (`rel_bearing s v "right"`: negative lateral component) at s's entry.
    h8: x is controlled where some travel region r that is x itself or enters x (`st_lane_enters r x`)
      is governed (`dev_governs`) by an uncovered traffic signal head, a stop sign or a yield sign
      (device quantifier kinds); negated in the applicability, and carried again, negated, in the
      obligation's re-selection of x (rule 3c: it speaks of the selected intersection).
    h9-h12: per pair (c, w): the lane directions of c and w opposed (dot product of the unit
      directions below minus p.oncoming_heading_tolerance) and either s's declared intention
      int.left_turn at x, v's left turn indicator, v's left arm signal, or v's heading change since
      entering x (`drv_motion_heading_change_since_entry`, step the reviewed acquisition parameter)
      at least p.turn_heading_min; read at the judged observation (s's entry). The exception is part
      of the conflict a carrier pair raises, so it is written inside the obligation, per v and w.
    The duty is owed through every approach carrier c of s so taken (`forallRegion`), and a
    vehicle v conflicts where some carrier w of its entry raises the conflict.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_250_2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHeadingSinceStepCarlaSceneGraph : Term := .param "p.heading_since_step_carla_scene_graph"
def pOncomingHeadingTolerance : Term := .param "p.oncoming_heading_tolerance"
def pSimultaneousEntryTime : Term := .param "p.simultaneous_entry_time"
def pTurnHeadingMin : Term := .param "p.turn_heading_min"

def zeroMetres : Term := .lit Q.zero .metre

def vehicleAggregate : String := "DEF-NRS-484A-320::vehicle"

/-- Road user `u`'s footprint overlaps region `r`. -/
def occ (u r : String) : Formula := .atom "rel_occupies" [.var u, .var r] []

/-- Carrier `c` enters intersection `x`. -/
def entersInto (c x : String) : Formula := .atom "st_lane_enters" [.var c, .var x] []

/-- Road user `u` enters region `r` here (h1, h5). -/
def entersRegion (u r : String) : Formula :=
  .derived "drv_position_enters_region" [.var u, .var r] []

/-- `c` is a carrier `u` occupies that enters `x`. -/
def approach (u x c : String) : Formula := .and (occ u c) (entersInto c x)

/-- `c` is an approach carrier of `u` into `x`, lanes first: a lane, or another travel region where
    no lane `u` occupies enters `x` (`l` the inner lane variable). -/
def approachCarrier (u x c l : String) : Formula :=
  .and (approach u x c)
    (.or (.atom "st_lane" [.var c] [])
         (.not (.existsRegion (.lit "lane") l (approach u x l))))

/-- h8: `x` is controlled by an uncovered traffic signal head, a stop sign or a yield sign governing
    `x` or a carrier entering `x`. -/
def controlled (x : String) : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (.or (.same (.var "r") (.var x)) (entersInto "r" x))
      (.or (.existsDevice (.lit "traffic_signal") "d1"
              (.and (.atom "dev_traffic_signal_uncovered" [.var "d1"] [])
                    (.atom "dev_governs" [.var "d1", .var "r"] [])))
        (.or (.existsDevice (.lit "stop_sign") "d2" (.atom "dev_governs" [.var "d2", .var "r"] []))
             (.existsDevice (.lit "yield_sign") "d3" (.atom "dev_governs" [.var "d3", .var "r"] [])))))

/-- h2: carrier `w` lies on a highway carrier `c` does not lie on. -/
def differentHighways (c w : String) : Formula :=
  .existsRegion (.lit "highway") "h"
    (.and (.atom "st_on_way" [.var w, .var "h"] [])
          (.not (.atom "st_on_way" [.var c, .var "h"] [])))

/-- A component of a carrier's designated direction (unit vector). -/
def dir (c k : String) : Term := .measure "st_lane_direction" [.var c, .lit k]

/-- h9-h12: the carriers' directions opposed and one of the drivers intending or making a left turn. -/
def leftTurnException (x c w v : String) : Formula :=
  .and (.cmp (.add (.mul (dir c "x") (dir w "x")) (.mul (dir c "y") (dir w "y"))) .lt
              (.neg pOncomingHeadingTolerance))
    (.or (.intent "int.left_turn" vS (.var x))
      (.or (.atom "sig_turn_indicator" [.var v, .lit "left"] [])
        (.or (.atom "sig_hand_signal" [.var v, .lit "left"] [])
          (.cmp (.quantity "drv_motion_heading_change_since_entry" [.var v, .var x]
                   [pHeadingSinceStepCarlaSceneGraph]) .ge pTurnHeadingMin))))

/-- h3: `v` entered `x` through `w` within the simultaneous-entry time behind and still occupies
    `x`, or enters it through `w` within that time ahead. -/
def entersAboutNow (v x w : String) : Formula :=
  .or (.and (.onceWithin .time pSimultaneousEntryTime "s"
              (.and (entersRegion v x) (approachCarrier v x w "l2")))
            (occ v x))
      (.within .time pSimultaneousEntryTime "s"
        (.and (entersRegion v x) (approachCarrier v x w "l3")))

/-- h4/h6 with h2, h3 and h9-h12: vehicle `v` on s's right, entering `x` at about the same time from
    a different highway, the exception not holding for its carrier. -/
def conflict (x c v : String) : Formula :=
  .and (.not (.same (.var v) vS))
    (.and (.atom "ru_aggregate" [.var v, .lit vehicleAggregate] [])
      (.and (.atom "rel_bearing" [vS, .var v, .lit "right"] [])
        (.existsRegion (.lit "travel_region") "w"
          (.and (entersAboutNow v x "w")
            (.and (differentHighways c "w")
                  (.not (leftTurnException x c "w" v)))))))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit vehicleAggregate] []

/-- Applicability: s enters an uncontrolled intersection x through an approach carrier into x. -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.and (entersRegion "s" "x")
      (.and (.existsRegion (.lit "travel_region") "c" (approachCarrier "s" "x" "c" "l"))
            (.not (controlled "x"))))

/-- Obligation: through every approach carrier c of s into every uncontrolled intersection x it
    enters, no vehicle on s's right enters x at about the same time from a different highway. -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.implies (.and (entersRegion "s" "x") (.not (controlled "x")))
      (.forallRegion (.lit "travel_region") "c"
        (.implies (approachCarrier "s" "x" "c" "l")
          (.not (.existsUser "v" (conflict "x" "c" "v"))))))

def rule : Rule :=
  { id := "NRS_484B_250_2"
    laws := ["NRS-484B-250-2"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := ["int.left_turn"]
    facts := []
    operationalizations :=
      [ { standard := "at approximately the same time"
          concepts := ["drv.position.enters_region"]
          params := ["p.simultaneous_entry_time"]
          convention := "arrival-order convention of right of way at an uncontrolled junction: two entries whose times differ by no more than p.simultaneous_entry_time are approximately simultaneous; read as v's entry into x (drv.position.enters_region) at some observation within p.simultaneous_entry_time behind or ahead of s's entry."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_250_2
