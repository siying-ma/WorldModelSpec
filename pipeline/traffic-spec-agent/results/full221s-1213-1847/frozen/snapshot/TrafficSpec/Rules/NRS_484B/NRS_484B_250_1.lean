/-
  NRS_484B_250_1 — NRS-484B-250-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    g1 (subject): 1. The driver of a vehicle
    g2 (trigger): approaching an intersection
    g3 (obligation): shall yield the right-of-way
    g4 (condition): to a vehicle which has entered the intersection from a different highway
    g5 (reference): 5. Except as otherwise provided in subsection 4 [NRS-484B-250-4]
    g6 (exception): this section does not apply at intersections controlled by official traffic-control devices
    g7 (exception): or to vehicles approaching each other from opposite directions
    g8 (exception): when the driver of one of the vehicles
    g9 (exception): is intending to
    g10 (exception): or is making a left turn

  Elements (span → atoms, derived):
    g1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    g2: atoms ['rel.occupies', 'st.intersection', 'st.lane', 'st.lane_enters', 'st.travel_region'], derived []
    g3: atoms ['rel.occupies', 'st.intersection'], derived ['drv.position.enters_region']
    g4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.highway', 'st.intersection', 'st.lane', 'st.lane_enters', 'st.on_way', 'st.travel_region'], derived []
    g6: atoms ['dev.governs', 'dev.traffic_signal', 'dev.stop_sign', 'dev.yield_sign', 'st.intersection', 'st.lane_enters', 'st.travel_region'], derived []
    g7: atoms ['rel.occupies', 'st.intersection', 'st.lane', 'st.lane_direction', 'st.lane_enters', 'st.travel_region'], derived []
    g8: atoms ['sig.turn_indicator', 'sig.hand_signal'], derived []
    g10: atoms [], derived ['drv.motion.heading_change_since_entry']

  No effect (span → node, reason; no formula reads it, its witnesses evaluate it beside this rule):
    g5: NRS_484B_250_4_o1 disjoint map {'s': 's'} — witnesses no_effect_1_target, no_effect_1_node
    g5: NRS_484B_250_4_o2 disjoint map {'s': 's'} — witnesses no_effect_2_target, no_effect_2_node
    g5: NRS_484B_250_4_o3 disjoint map {'s': 's'} — witnesses no_effect_3_target, no_effect_3_node

  How each element is written:
    g1: `ru_aggregate s "DEF-NRS-484A-320::vehicle"` (the binder's class); the other vehicle v of g4
        carries the same aggregate atom.
    g2: `approach s c x`: x ranges over the intersections, c over the travel regions; s occupies c,
        c enters x (`st_lane_enters`), lanes first: c is a lane (`st_lane`), or no lane s occupies
        enters x. A carrier is never the intersection itself (st.lane_enters: "a carrier is a lane
        or a kind refining it, or a roadway, one-way roadway, shoulder or bicycle lane or path"),
        so `¬ st_intersection c` keeps x, which records no entrance, out of the carriers; without it
        the carrier quantifier would read x's absent entrance record as unknown wherever a vehicle
        stands wholly in x. The observation at which s enters x while still on c is included,
        since s still occupies c there.
    g6: `controlled x`: some uncovered traffic signal head (`dev_traffic_signal_uncovered`), stop
        sign or yield sign (device quantifier kinds) governs x itself or a travel region entering x
        (`dev_governs`, `st_lane_enters`). The applicability is `∃ x c, approach s c x ∧ ¬ controlled x`.
    g3: in the obligation, for every x and c of the same selection (approach and no control),
        `drv_position_enters_region s x` implies that no vehicle v the words name is in x.
    g4: v is a road user other than s, of the vehicle aggregate, occupying x, and for some travel
        region c' it has occupied x at every observation since one at which it occupied x and c'
        was its approach carrier into x (`since`, the same lanes-first carrier reading), c' lying
        on a highway h (`st_on_way`, highway quantifier) that c does not lie on.
    g7: c and c' opposed: the dot product of their designated directions (`st_lane_direction`,
        normalised components x and y) below minus p.oncoming_heading_tolerance.
    g8/g9/g10: for that v, the exception holds where g7 holds and either s's declared intention
        `int.left_turn` at x holds at the judged observation, or v shows a left turn indicator or
        a left arm signal there (the record's observable reading), or v's heading change since its
        entry into x (`drv_motion_heading_change_since_entry`, step
        p.heading_since_step_carla_scene_graph) is at least p.turn_heading_min. The exception is
        per v and per c' (it speaks of the vehicle the duty is owed to), so, as the record states,
        it stands negated beside g4 inside the obligation; the applicability does not depend on v.
    g5: no formula; the three rules of subsection 4 are evaluated beside this one by the
        no_effect witnesses.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_250_1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHeadingSinceStepCarlaSceneGraph : Term := .param "p.heading_since_step_carla_scene_graph"
def pOncomingHeadingTolerance : Term := .param "p.oncoming_heading_tolerance"
def pTurnHeadingMin : Term := .param "p.turn_heading_min"

def zeroMetres : Term := .lit Q.zero .metre

/-- Membership of the vehicle aggregate (g1, g4). -/
def vehicle (u : String) : Formula := .atom "ru_aggregate" [.var u, .lit "DEF-NRS-484A-320::vehicle"] []

def occ (u r : String) : Formula := .atom "rel_occupies" [.var u, .var r] []
def entersInto (c x : String) : Formula := .atom "st_lane_enters" [.var c, .var x] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := vehicle "s"

/-- g2/g4: `c` is road user `u`'s approach carrier into intersection `x`, lanes first: `u` occupies
    `c`, `c` is no intersection and enters `x`, and `c` is a lane or no lane `u` occupies enters `x`
    (`l` is the guard's lane variable). -/
def approach (u c x l : String) : Formula :=
  .and (occ u c)
    (.and (.not (.atom "st_intersection" [.var c] []))
      (.and (entersInto c x)
        (.or (.atom "st_lane" [.var c] [])
          (.not (.existsRegion (.lit "lane") l (.and (occ u l) (entersInto l x)))))))

/-- g6: device `d` governs `x` itself or a carrier (a travel region that is no intersection)
    entering `x`. -/
def governsX (d x : String) : Formula :=
  .or (.atom "dev_governs" [.var d, .var x] [])
    (.existsRegion (.lit "travel_region") "e"
      (.and (.not (.atom "st_intersection" [.var "e"] []))
        (.and (entersInto "e" x) (.atom "dev_governs" [.var d, .var "e"] []))))

/-- g6: `x` is controlled by an official traffic-control device: an uncovered signal head, a stop
    sign or a yield sign governing it or a carrier entering it. -/
def controlled (x : String) : Formula :=
  .or (.existsDevice (.lit "traffic_signal") "d"
        (.and (.atom "dev_traffic_signal_uncovered" [.var "d"] []) (governsX "d" x)))
    (.or (.existsDevice (.lit "stop_sign") "d" (governsX "d" x))
      (.existsDevice (.lit "yield_sign") "d" (governsX "d" x)))

/-- g2 + g6: the selection of `x` and `c`. -/
def selection (x c : String) : Formula :=
  .and (approach "s" c x "l") (.not (controlled x))

/-- g7: the designated directions of `c` and `c'` are opposed. -/
def dirC (c k : String) : Term := .measure "st_lane_direction" [.var c, .lit k]
def opposed (c c2 : String) : Formula :=
  .cmp (.add (.mul (dirC c "x") (dirC c2 "x")) (.mul (dirC c "y") (dirC c2 "y")))
    .lt (.neg pOncomingHeadingTolerance)

/-- g8/g9/g10: s intends a left turn at x, or v signals a left turn, or v is making one. -/
def leftTurn (u x : String) : Formula :=
  .or (.intent "int.left_turn" vS (.var x))
    (.or (.atom "sig_turn_indicator" [.var u, .lit "left"] [])
      (.or (.atom "sig_hand_signal" [.var u, .lit "left"] [])
        (.cmp (.quantity "drv_motion_heading_change_since_entry" [.var u, .var x]
                [pHeadingSinceStepCarlaSceneGraph])
          .ge pTurnHeadingMin)))

/-- g4: `c2` lies on a highway that `c` does not lie on. -/
def otherHighway (c c2 : String) : Formula :=
  .existsRegion (.lit "highway") "h"
    (.and (.atom "st_on_way" [.var c2, .var "h"] []) (.not (.atom "st_on_way" [.var c, .var "h"] [])))

/-- g4: `u` has occupied `x` at every observation since one at which it occupied `x` with `c2` its
    approach carrier into `x`. -/
def enteredThrough (u x c2 : String) : Formula :=
  .since (occ u x) (.and (occ u x) (approach u c2 x "l2"))

/-- g4 with g7–g10 negated: a vehicle v other than s is in `x`, having entered it from a highway
    other than `c`'s, and the exception does not hold for it. -/
def owedTo (c x : String) : Formula :=
  .existsUser "v"
    (.and (.not (.same (.var "v") vS))
      (.and (vehicle "v")
        (.and (occ "v" x)
          (.existsRegion (.lit "travel_region") "c2"
            (.and (enteredThrough "v" x "c2")
              (.and (otherHighway c "c2")
                (.not (.and (opposed c "c2") (leftTurn "v" x)))))))))

/-- Applicability: g2 (trigger) and g6 (exception, lifts_duty: negated): s occupies an approach
    carrier c into an intersection x that no official traffic-control device controls. -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.existsRegion (.lit "travel_region") "c" (selection "x" "c"))

/-- Obligation: g3 (obligation), owed to the vehicle of g4 unless g7–g10 hold for it: for every
    selected x and c, s does not enter x while such a vehicle is in it. -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.forallRegion (.lit "travel_region") "c"
      (.implies (selection "x" "c")
        (.implies (.derived "drv_position_enters_region" [vS, .var "x"] [])
          (.not (owedTo "c" "x")))))

def rule : Rule :=
  { id := "NRS_484B_250_1"
    laws := ["NRS-484B-250-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := ["int.left_turn"]
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_250_1
