/-
  NRS_484B_250_1 — NRS-484B-250-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): 1. The driver of a vehicle
    s2 (trigger): approaching an intersection
    s3 (obligation): shall yield the right-of-way
    s4 (condition): to a vehicle which has entered the intersection from a different highway.
    s5 (reference): 5. Except as otherwise provided in subsection 4 [NRS-484B-250-4],
    s6 (exception): this section does not apply at intersections controlled by official traffic-control devices
    s7 (exception): or to vehicles approaching each other from opposite directions,
    s8 (exception): when the driver of one of the vehicles
    s9 (exception): is intending to
    s10 (exception): or is making a left turn.

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s2: atoms ['rel.occupies', 'st.intersection', 'st.lane', 'st.lane_enters', 'st.travel_region'], derived []
    s3: atoms ['rel.occupies', 'st.intersection', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.position.enters_region']
    s4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.intersection', 'st.lane_enters', 'st.travel_region', 'st.on_way', 'st.highway'], derived ['drv.position.enters_region']
    s6: atoms ['dev.governs', 'dev.traffic_signal', 'dev.stop_sign', 'dev.yield_sign', 'st.lane_enters', 'st.travel_region', 'st.intersection'], derived []
    s7: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'st.lane_direction', 'st.lane_enters', 'st.travel_region', 'rel.occupies'], derived []
    s8: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s10: atoms ['sig.turn_indicator', 'sig.hand_signal'], derived ['drv.motion.heading_change_since_entry']

  How each span is written:
    s1  `clsS`: ru_aggregate s DEF-NRS-484A-320::vehicle.
    s2  `someApproach "s" x c`: an intersection x (existsRegion intersection) and a carrier c s
        occupies (rel_occupies) that enters x (st_lane_enters), taken as the st.lane_enters contract
        directs: a lane first; a travel region of another kind only where no lane s occupies enters x.
    s6  `uncontrolled x`: no travel region g that is x itself (`same`) or a carrier entering x
        (st_lane_enters g x) is governed (dev_governs) by an uncovered traffic signal head
        (dev_traffic_signal_uncovered), a stop sign or a yield sign. Applicability: s2 ∧ ¬s6 (lifts_duty).
    s3  Obligation, judged at the observation at which s enters x (drv_position_enters_region s x):
        rule 3c — x and c are selected again in the obligation with the whole selection (intersection
        kind, lanes-first carrier, the s6 exception negated per x), and the duty is owed through every
        carrier so taken (`everyApproach`). Danger: prim_closest_approach_within s o
        p.conflict_horizon and prim_closest_approach_distance below p.conflict_clearance.
    s4  `conflict x c`: another road user o (¬ same o s) of the vehicle aggregate occupies x, did not
        enter it here (¬ drv_position_enters_region o x: entered at an earlier observation), and has
        occupied x since an observation at which it entered x while occupying a carrier c2 entering x
        (`since`); c2 is taken lanes first, as for s; c2 lies on a highway h (st_on_way, existsRegion
        highway) on which c does not lie.
    s7–s10  `excepted c c2` (lifts_duty, written per o inside the obligation as the record's obligation
        states: "the duty does not apply toward it"): the designated directions of c and c2
        (st_lane_direction, x/y components) have a dot product below −p.oncoming_heading_tolerance,
        and either s's declared intention int.left_turn at x, o's left turn indicator, o's left hand
        signal, or o's heading change since its entry into x (drv_motion_heading_change_since_entry,
        step p.heading_since_step_carla_scene_graph) at least p.turn_heading_min (left positive).
    s5  no_effect: no formula reads NRS_484B_250_4_o1/_o2.

  Choices not dictated by the record (no narrowing declared: each follows an atom's contract):
    - o's carrier c2 is taken lanes first (a non-lane carrier only where no lane o occupies at its
      entry enters x), as the st.lane_enters contract requires of any rule ranging a carrier over
      st.travel_region.
    - "governs x or any carrier that enters x" is one travel-region quantifier over g with
      `same g x ∨ (g is no intersection ∧ st_lane_enters g x)`: an intersection is a travel region
      but no carrier and carries no entrance record, so st_lane_enters is unknown on it; without the
      exclusion a device governing another intersection of the scene would leave every control test
      unknown (witness branch_10).

  No effect (span → node, reason; no formula reads it, its witnesses evaluate it beside this rule):
    s5: NRS_484B_250_4_o1 disjoint map {'s': 's'} — witnesses no_effect_1_target, no_effect_1_node
    s5: NRS_484B_250_4_o2 disjoint map {'s': 's'} — witnesses no_effect_2_target, no_effect_2_node

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_250_1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHeadingSinceStepCarlaSceneGraph : Term := .param "p.heading_since_step_carla_scene_graph"
def pOncomingHeadingTolerance : Term := .param "p.oncoming_heading_tolerance"
def pTurnHeadingMin : Term := .param "p.turn_heading_min"

def zeroMetres : Term := .lit Q.zero .metre

def vehicleAgg : String := "DEF-NRS-484A-320::vehicle"

/-- Membership of the vehicle aggregate. -/
def vehicle (u : String) : Formula := .atom "ru_aggregate" [.var u, .lit vehicleAgg] []

def occ (u r : String) : Formula := .atom "rel_occupies" [.var u, .var r] []
def entersX (c x : String) : Formula := .atom "st_lane_enters" [.var c, .var x] []
def onWay (r h : String) : Formula := .atom "st_on_way" [.var r, .var h] []
def entersRegion (u r : String) : Formula := .derived "drv_position_enters_region" [.var u, .var r] []

/-- No lane `u` occupies enters `x` (the guard under which a non-lane carrier is an approach). -/
def noLaneApproach (u x l : String) : Formula :=
  .not (.existsRegion (.lit "lane") l (.and (occ u l) (entersX l x)))

/-- Some approach carrier `c` of `u` into `x` (lanes first) satisfies `P`. -/
def someApproach (u x c : String) (P : Formula) : Formula :=
  .or (.existsRegion (.lit "lane") c (.and (.and (occ u c) (entersX c x)) P))
      (.and (noLaneApproach u x (c ++ "Lane"))
            (.existsRegion (.lit "travel_region") c (.and (.and (occ u c) (entersX c x)) P)))

/-- Every approach carrier `c` of `u` into `x` (lanes first) satisfies `P`. -/
def everyApproach (u x c : String) (P : Formula) : Formula :=
  .and (.forallRegion (.lit "lane") c (.implies (.and (occ u c) (entersX c x)) P))
       (.implies (noLaneApproach u x (c ++ "Lane"))
            (.forallRegion (.lit "travel_region") c (.implies (.and (occ u c) (entersX c x)) P)))

/-- s6: an uncovered traffic signal head, a stop sign or a yield sign governs region `g`. -/
def controls (g : String) : Formula :=
  .or (.existsDevice (.lit "traffic_signal") "dSig"
        (.and (.atom "dev_traffic_signal_uncovered" [.var "dSig"] [])
              (.atom "dev_governs" [.var "dSig", .var g] [])))
   (.or (.existsDevice (.lit "stop_sign") "dStop" (.atom "dev_governs" [.var "dStop", .var g] []))
        (.existsDevice (.lit "yield_sign") "dYield" (.atom "dev_governs" [.var "dYield", .var g] [])))

/-- `g` is a carrier entering `x`: no intersection (an intersection carries no entrance record, so
    st_lane_enters is unknown on it, never false) that enters `x`. -/
def carrierInto (g x : String) : Formula :=
  .and (.not (.existsRegion (.lit "intersection") "gi" (.same (.var "gi") (.var g)))) (entersX g x)

/-- s6 negated: no such device governs `x` or a carrier entering `x`. -/
def uncontrolled (x : String) : Formula :=
  .not (.existsRegion (.lit "travel_region") "g"
    (.and (.or (.same (.var "g") (.var x)) (carrierInto "g" x)) (controls "g")))

/-- A component of a carrier's designated direction. -/
def dir (c k : String) : Term := .measure "st_lane_direction" [.var c, .lit k]

/-- s7: the designated directions of the two approach carriers are opposed. -/
def opposed (c c2 : String) : Formula :=
  .cmp (.add (.mul (dir c "x") (dir c2 "x")) (.mul (dir c "y") (dir c2 "y")))
    .lt (.neg pOncomingHeadingTolerance)

/-- s8–s10: one of the two vehicles intends or is making a left turn. -/
def leftTurn (x : String) : Formula :=
  .or (.intent "int.left_turn" vS (.var x))
   (.or (.atom "sig_turn_indicator" [.var "o", .lit "left"] [])
    (.or (.atom "sig_hand_signal" [.var "o", .lit "left"] [])
         (.cmp (.quantity "drv_motion_heading_change_since_entry" [.var "o", .var x]
                  [pHeadingSinceStepCarlaSceneGraph])
               .ge pTurnHeadingMin)))

/-- s7–s10: the exception toward `o`. -/
def excepted (x c c2 : String) : Formula := .and (opposed c c2) (leftTurn x)

/-- s4: `o` has occupied `x` since it entered `x` while occupying `c2`, under `guard` at that entry. -/
def enteredFrom (x c2 : String) (guard : Formula) : Formula :=
  .since (occ "o" x) (.and (.and (entersRegion "o" x) (occ "o" c2)) guard)

/-- s4 (from a different highway) and s7–s10 (the exception, negated) on o's carrier `c2`. -/
def protectedVia (x c c2 : String) : Formula :=
  .and (entersX c2 x)
   (.and (.existsRegion (.lit "highway") "h" (.and (onWay c2 "h") (.not (onWay c "h"))))
         (.not (excepted x c c2)))

/-- s4: o's approach carrier `c2` into `x`, lanes first. -/
def fromDifferentHighway (x c : String) : Formula :=
  .or (.existsRegion (.lit "lane") "c2"
        (.and (enteredFrom x "c2" .tt) (protectedVia x c "c2")))
      (.existsRegion (.lit "travel_region") "c2"
        (.and (enteredFrom x "c2" (noLaneApproach "o" x "c2Lane")) (protectedVia x c "c2")))

/-- s3/s4: a protected vehicle `o` in `x` that s's entry endangers. -/
def conflict (x c : String) : Formula :=
  .and (.not (.same (.var "o") vS))
   (.and (vehicle "o")
    (.and (occ "o" x)
     (.and (.not (entersRegion "o" x))
      (.and (fromDifferentHighway x c)
       (.and (.derived "prim_closest_approach_within" [vS, .var "o"] [pConflictHorizon])
             (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "o"] [pConflictHorizon])
                .lt pConflictClearance))))))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := vehicle "s"

/-- Applicability: s2 (trigger): approaching an intersection; s6 (exception, lifts_duty: negated).
    s4 and s7–s10 speak of the protected vehicle o and are written per o in the obligation, as the
    record's obligation places them. -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.and (someApproach "s" "x" "c" .tt) (uncontrolled "x"))

/-- Obligation: s3 (obligation): shall yield the right-of-way — at s's entry into x, through every
    approach carrier, no protected vehicle o is endangered. -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.implies (.and (entersRegion "s" "x") (uncontrolled "x"))
      (everyApproach "s" "x" "c" (.not (.existsUser "o" (conflict "x" "c")))))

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
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_250_1
