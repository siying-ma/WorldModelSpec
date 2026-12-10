/-
  NRS_484B_307_5a_o2 — NRS-484B-307-5a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    t1 (trigger): 5. Where the signal is a green straight-through arrow alone:
    s1 (subject): (a) Vehicular traffic
    c1 (condition): facing the signal
    p1 (permission): may proceed straight through,
    x1 (sibling): but must not turn right or left.
    s2 (subject): Such vehicular traffic
    o1 (obligation): must yield the right-of-way
    c2 (condition): to other vehicles
    c3 (condition): and to pedestrians
    l1 (condition): lawfully
    c4 (condition): within the intersection or an adjacent crosswalk
    c5 (condition): at the time the signal is exhibited.

  Elements (span → atoms, derived):
    t1: atoms ['dev.traffic_signal'], derived []
    s1: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c1: atoms ['dev.governs', 'rel.occupies', 'st.intersection', 'st.lane_enters', 'st.travel_region'], derived ['drv.position.enters_region']
    p1: atoms ['rel.occupies', 'st.intersection'], derived ['drv.position.enters_region']
    s2: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    o1: atoms ['kin.accel_longitudinal', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.motion.at_rest']
    c2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c3: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    c4: atoms ['rel.occupies', 'st.intersection', 'st.crosswalk', 'st.entrance_of', 'st.lane_enters', 'st.travel_region'], derived []
    c5: atoms ['dev.traffic_signal', 'dev.governs'], derived []

  How each span is written:
    s1/s2: the subject's class is both admitted aggregates, conjoined ("vehicular traffic").
    t1: `alone h` — the head shows green_arrow(straight) and none of the other spellings of
        SignalIndication (every other state, `dark` and `unknown` included), read through
        dev_traffic_signal_shows; the device quantifier's kind is traffic_signal.
    c1/p1: `selection x c h` — a travel region c (quantifier kind travel_region), not an
        intersection (st_intersection), entering intersection x (st_lane_enters), and a head h,
        such that `since (s occupies x) (s occupies c ∧ h governs c ∧ alone h ∧
        (s does not occupy x ∨ s enters x))`. The `since` with the observation itself as its
        anchor is the approach limb (s on c, not in x, now); anchored earlier it is the within
        limb: s has occupied x continuously since an observation that is either its latest entry
        into x (drv.position.enters_region) or the observation before it (s not yet in x), at
        which s overlapped c, h governed c and showed the arrow alone. The two limbs are the
        record's, written as one `since`.
    c5: the latest rise of `alone h`: `since (not (rises (alone h))) (rises (alone h) ∧ …)`.
    l1: carried by the declared assumption, read beside the presence at that onset.
    c4: the road user u occupies x, or occupies a crosswalk k that marks (st_entrance_of) the
        entrance of a travel region c2 entering x (st_lane_enters).
    c2/c3: u other than s (`same`), of the vehicle aggregate with a closest approach within
        p.conflict_horizon below p.conflict_clearance, or of the pedestrian aggregate with the
        pedestrian horizon and clearance.
    o1: s at rest (drv.motion.at_rest, p.halt_speed_tolerance) or its longitudinal acceleration at
        most minus p.conflict_response_deceleration.
    The obligation rebinds x, c, h by the whole selection of the applicability (rule 3c), for
    every such selection and every such road user u.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_5a_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pConflictResponseDeceleration : Term := .param "p.conflict_response_deceleration"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianCrossingConflictClearance : Term := .param "p.pedestrian_crossing_conflict_clearance"
def pPedestrianCrossingConflictHorizon : Term := .param "p.pedestrian_crossing_conflict_horizon"

def zeroMetres : Term := .lit Q.zero .metre

def asmLawful : String := "asm.lawful_presence_in_intersection_or_adjacent_crosswalk"

/-- A disjunction of a list of formulas (no constant leaf). -/
def anyOf : List Formula → Formula
  | [] => .ff
  | [a] => a
  | a :: rest => .or a (anyOf rest)

/-- Road user `who` occupies region `r`. -/
def occ (who r : String) : Formula := .atom "rel_occupies" [.var who, .var r] []

/-- Every state of a signal head other than the green straight-through arrow. -/
def otherStates : List String :=
  [ "circular_green", "circular_yellow", "circular_red", "flashing_red", "flashing_yellow",
    "dark", "unknown",
    "green_arrow(left)", "green_arrow(right)", "green_arrow(u_turn)",
    "yellow_arrow(left)", "yellow_arrow(right)", "yellow_arrow(straight)", "yellow_arrow(u_turn)",
    "red_arrow(left)", "red_arrow(right)", "red_arrow(straight)", "red_arrow(u_turn)",
    "flashing_yellow_arrow(left)", "flashing_yellow_arrow(right)",
    "flashing_yellow_arrow(straight)", "flashing_yellow_arrow(u_turn)" ]

/-- t1: head `h` displays a green straight-through arrow and no other state. -/
def alone (h : String) : Formula :=
  .and (.atom "dev_traffic_signal_shows" [.var h, .lit "green_arrow(straight)"] [])
    (.not (anyOf (otherStates.map fun i => .atom "dev_traffic_signal_shows" [.var h, .lit i] [])))

/-- c1/p1: the selection of intersection `x`, carrier `c` and head `h` that `s` faces: either s is
    on c and not in x now (approach), or s has been in x continuously since its latest entry or the
    observation before it, at which it was on c (within); c is a travel region other than an
    intersection that enters x, h governs c and shows the green straight-through arrow alone. -/
def selection (x c h : String) : Formula :=
  .and (.not (.atom "st_intersection" [.var c] []))
    (.and (.atom "st_lane_enters" [.var c, .var x] [])
      (.since (occ "s" x)
        (.and (occ "s" c)
          (.and (.atom "dev_governs" [.var h, .var c] [])
            (.and (alone h)
              (.or (.not (occ "s" x))
                (.derived "drv_position_enters_region" [vS, .var x] [])))))))

/-- c4/c5/l1: road user `u` was, at the latest onset of `h`'s green straight-through arrow alone,
    lawfully within intersection `x` or within a crosswalk marking the entrance of a travel region
    entering `x`. -/
def protectedAtOnset (u x h : String) : Formula :=
  .since (.not (.rises (alone h)))
    (.and (.rises (alone h))
      (.and (.asm asmLawful)
        (.or (occ u x)
          (.existsRegion (.lit "crosswalk") "k"
            (.and (occ u "k")
              (.existsRegion (.lit "travel_region") "c2"
                (.and (.atom "st_entrance_of" [.var "k", .var "c2"] [])
                  (.atom "st_lane_enters" [.var "c2", .var x] []))))))))

/-- c2/c3 with the danger of DEF-NRS-484A-210: `u` is a vehicle or a pedestrian whose centre
    approaches s's within the horizon to below the clearance. -/
def conflict (u : String) : Formula :=
  .or
    (.and (.atom "ru_aggregate" [.var u, .lit "DEF-NRS-484A-320::vehicle"] [])
      (.and (.derived "prim_closest_approach_within" [vS, .var u] [pConflictHorizon])
        (.cmp (.quantity "prim_closest_approach_distance" [vS, .var u] [pConflictHorizon])
          .lt pConflictClearance)))
    (.and (.atom "ru_aggregate" [.var u, .lit "DEF-NRS-484A-165::pedestrian"] [])
      (.and (.derived "prim_closest_approach_within" [vS, .var u] [pPedestrianCrossingConflictHorizon])
        (.cmp (.quantity "prim_closest_approach_distance" [vS, .var u] [pPedestrianCrossingConflictHorizon])
          .lt pPedestrianCrossingConflictClearance)))

/-- o1: precedence granted — s at rest, or decelerating at least at the response deceleration. -/
def yields : Formula :=
  .or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
    (.cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pConflictResponseDeceleration))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-285::traffic, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-285::traffic"] [])
    (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- Applicability: t1, c1, p1 — s faces a head showing the green straight-through arrow alone. -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.existsRegion (.lit "travel_region") "c"
      (.existsDevice (.lit "traffic_signal") "h" (selection "x" "c" "h")))

/-- Obligation: o1 with c2–c5, l1 — for every selection and every protected road user in conflict
    with s, s yields. -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.forallRegion (.lit "travel_region") "c"
      (.forallDevice (.lit "traffic_signal") "h"
        (.implies (selection "x" "c" "h")
          (.forallUser "u"
            (.implies
              (.and (.not (.same (.var "u") vS))
                (.and (protectedAtOnset "u" "x" "h") (conflict "u")))
              yields)))))

def rule : Rule :=
  { id := "NRS_484B_307_5a_o2"
    laws := ["NRS-484B-307-5a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := ["asm.lawful_presence_in_intersection_or_adjacent_crosswalk"]
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_307_5a_o2
