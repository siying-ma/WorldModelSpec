/-
  NRS_484B_250_2 — NRS-484B-250-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (trigger): 2. When two vehicles enter an intersection from different highways
    s2 (standard): at approximately the same time,
    s3 (subject): the driver of the vehicle on the left
    s4 (obligation): shall yield the right-of-way
    s5 (condition): to the vehicle on the right.
    s6 (reference): 5. Except as otherwise provided in subsection 4 [NRS-484B-250-4],
    s7 (exception): this section does not apply at intersections controlled by official traffic-control devices
    s8 (exception): or to vehicles approaching each other from opposite directions,
    s9 (exception): when the driver of one of the vehicles
    s10 (exception): is intending to
    s11 (exception): or is making a left turn.

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.intersection', 'st.lane', 'st.lane_enters', 'st.travel_region', 'st.on_way', 'st.highway'], derived ['drv.position.enters_region']
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.bearing'], derived []
    s4: atoms ['rel.occupies', 'st.intersection', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.position.enters_region']
    s5: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.bearing'], derived []
    s7: atoms ['dev.governs', 'dev.traffic_signal', 'dev.stop_sign', 'dev.yield_sign', 'st.lane_enters', 'st.travel_region', 'st.intersection'], derived []
    s8: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'st.lane_direction', 'st.lane_enters', 'st.travel_region', 'rel.occupies'], derived []
    s9: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s11: atoms ['sig.turn_indicator', 'sig.hand_signal'], derived ['drv.motion.heading_change_since_entry']

  How each is written:
    - s (class): `ru_aggregate s DEF-NRS-484A-320::vehicle`.
    - s1, approach carrier (`approach u c x`): u occupies c, c enters x (st_lane_enters), and c is a
      lane or no lane u occupies enters x (lanes first, as st.lane_enters directs); c ranges over
      `travel_region`, x over `intersection`. Used for s's carrier c in the obligation and for o's
      carrier c2. In the applicability (an existential over c) the guard is idle and is left out:
      a lane s occupies that enters x is itself a carrier, so "s occupies some carrier entering x"
      is the same selection.
    - s1, "from different highways": some highway h on which c2 lies (st_on_way) and c does not.
    - s1/s4, the act judged: s's entry into x (drv.position.enters_region) while occupying c.
    - s2 (operationalization): o's entry into x, from c2, at some observation within
      p.simultaneous_entry_time behind (onceWithin) or ahead (within) of s's entry, in time.
    - s3/s5: o on s's right: `rel_bearing s o right` (lateral component negative), read at s's entry.
    - s4: the danger the yield avoids: closest approach of centres within p.conflict_horizon
      (prim_closest_approach_within) at a centre distance below p.conflict_clearance
      (prim_closest_approach_distance), read at s's entry.
    - s7 (lifts_duty): x is controlled where an uncovered traffic signal head, a stop sign or a yield
      sign governs x itself or a travel region entering x (dev_governs read through st_lane_enters).
      Negated in the applicability; carried again, negated, in the obligation's selection of x
      (the exception speaks of the selected intersection).
    - s8–s11 (lifts_duty): as the record's obligation places them, per vehicle o: o is excepted where
      c2's designated direction is opposed to c's (dot product of the st_lane_direction unit vectors
      below minus p.oncoming_heading_tolerance) and either s's declared intention int.left_turn at x,
      or o's left turn indicator, or o's left hand signal, or, once o has entered x (some entry of o
      into x at or before the judged observation), o's heading change since that entry
      (drv.motion.heading_change_since_entry, step p.heading_since_step_carla_scene_graph) at least
      p.turn_heading_min to the left. All read at s's entry observation (the judged observation).

  No effect (span → node, reason; no formula reads it, its witnesses evaluate it beside this rule):
    s6: NRS_484B_250_4_o1 disjoint map {'s': 's'} — witnesses no_effect_1_target, no_effect_1_node
    s6: NRS_484B_250_4_o2 disjoint map {'s': 's'} — witnesses no_effect_2_target, no_effect_2_node

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_250_2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHeadingSinceStepCarlaSceneGraph : Term := .param "p.heading_since_step_carla_scene_graph"
def pOncomingHeadingTolerance : Term := .param "p.oncoming_heading_tolerance"
def pSimultaneousEntryTime : Term := .param "p.simultaneous_entry_time"
def pTurnHeadingMin : Term := .param "p.turn_heading_min"

def zeroMetres : Term := .lit Q.zero .metre

def v (n : String) : Arg := .var n

/-- The vehicle aggregate DEF-NRS-484A-320::vehicle. -/
def vehicle (u : String) : Formula := .atom "ru_aggregate" [v u, .lit "DEF-NRS-484A-320::vehicle"] []

def occ (u r : String) : Formula := .atom "rel_occupies" [v u, v r] []
def entersTo (c x : String) : Formula := .atom "st_lane_enters" [v c, v x] []
def entersRegion (u x : String) : Formula := .derived "drv_position_enters_region" [v u, v x] []

/-- `c` is an approach carrier of road user `u` into intersection `x`, lanes first: `u` occupies
    `c`, `c` enters `x`, and `c` is a lane or no lane `u` occupies enters `x`. -/
def approach (u c x : String) : Formula :=
  .and (occ u c) (.and (entersTo c x)
    (.or (.atom "st_lane" [v c] [])
      (.not (.existsRegion (.lit "lane") (c ++ "_ln") (.and (occ u (c ++ "_ln")) (entersTo (c ++ "_ln") x))))))

/-- Device `d` governs `x` itself or a travel region entering `x`. -/
def controls (d g x : String) : Formula :=
  .existsRegion (.lit "travel_region") g
    (.and (.or (.same (v g) (v x)) (entersTo g x)) (.atom "dev_governs" [v d, v g] []))

/-- s7: `x` is controlled by an official traffic-control device. -/
def controlled (x : String) : Formula :=
  .or (.existsDevice (.lit "traffic_signal") "dSig"
        (.and (.atom "dev_traffic_signal_uncovered" [v "dSig"] []) (controls "dSig" "gSig" x)))
    (.or (.existsDevice (.lit "stop_sign") "dStop" (controls "dStop" "gStop" x))
         (.existsDevice (.lit "yield_sign") "dYield" (controls "dYield" "gYield" x)))

/-- s2: φ at some observation within p.simultaneous_entry_time behind or ahead. -/
def nearInTime (φ : Formula) : Formula :=
  .or (.onceWithin .time pSimultaneousEntryTime "s" φ) (.within .time pSimultaneousEntryTime "s" φ)

/-- s1: carrier `c2` lies on a highway on which `c` does not lie. -/
def otherHighway (c2 c : String) : Formula :=
  .existsRegion (.lit "highway") "h"
    (.and (.atom "st_on_way" [v c2, v "h"] []) (.not (.atom "st_on_way" [v c, v "h"] [])))

def dirComp (c k : String) : Term := .measure "st_lane_direction" [v c, .lit k]

/-- s8: the designated directions of `c` and `c2` are opposed. -/
def opposed (c c2 : String) : Formula :=
  .cmp (.add (.mul (dirComp c "x") (dirComp c2 "x")) (.mul (dirComp c "y") (dirComp c2 "y")))
    .lt (.neg pOncomingHeadingTolerance)

/-- s9–s11: one of the vehicles intends, or is making, a left turn. -/
def leftTurn (o x : String) : Formula :=
  .or (.intent "int.left_turn" vS (v x))
    (.or (.atom "sig_turn_indicator" [v o, .lit "left"] [])
      (.or (.atom "sig_hand_signal" [v o, .lit "left"] [])
        (.and (.since .tt (entersRegion o x))
          (.cmp (.quantity "drv_motion_heading_change_since_entry" [v o, v x] [pHeadingSinceStepCarlaSceneGraph])
            .ge pTurnHeadingMin))))

/-- s1/s2/s8–s11: `o` enters `x`, at approximately the time of s's entry, from a carrier `c2` on a
    highway on which `c` does not lie, and is not excepted as an opposed vehicle with a left turn. -/
def fromOtherHighway (o x c : String) : Formula :=
  .existsRegion (.lit "travel_region") "c2"
    (.and (nearInTime (.and (entersRegion o x) (approach o "c2" x)))
      (.and (otherHighway "c2" c)
        (.not (.and (opposed c "c2") (leftTurn o x)))))

/-- s4: under constant velocities, `o` comes within p.conflict_clearance of s within p.conflict_horizon. -/
def conflict (o : String) : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, v o] [pConflictHorizon])
    (.cmp (.quantity "prim_closest_approach_distance" [vS, v o] [pConflictHorizon]) .lt pConflictClearance)

/-- s3/s5: a vehicle `o` on s's right owed the right-of-way at s's entry into `x` through `c`. -/
def owedVehicle (x c : String) : Formula :=
  .existsUser "o"
    (.and (.not (.same (v "o") vS))
      (.and (vehicle "o")
        (.and (.atom "rel_bearing" [vS, v "o", .lit "right"] [])
          (.and (conflict "o") (fromOtherHighway "o" x c)))))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := vehicle "s"

/-- Applicability: s occupies an approach carrier c into an intersection x and x is not controlled
    by an official traffic-control device (s7, negated). Under the existential the lanes-first guard
    is idle (a lane s occupies that enters x is itself such a carrier), so it is written in the
    obligation only, where the carrier is quantified universally. -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.and (.existsRegion (.lit "travel_region") "c" (.and (occ "s" "c") (entersTo "c" "x")))
      (.not (controlled "x")))

/-- Obligation: at s's entry into an uncontrolled x through an approach carrier c, no vehicle on
    s's right entering x at approximately the same time from another highway is in conflict with s. -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.forallRegion (.lit "travel_region") "c"
      (.implies
        (.and (approach "s" "c" "x") (.and (.not (controlled "x")) (entersRegion "s" "x")))
        (.not (owedVehicle "x" "c"))))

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
          concepts := ["drv.position.enters_region", "kin.time"]
          params := ["p.simultaneous_entry_time"]
          convention := "The largest difference between two vehicles' entries into an intersection at which they enter at approximately the same time (catalogue p.simultaneous_entry_time): o's entry lies within that time before or after s's entry."
          surrogate := false } ]
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_250_2
