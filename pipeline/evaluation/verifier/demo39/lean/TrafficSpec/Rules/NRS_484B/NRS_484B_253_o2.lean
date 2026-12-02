/-
  NRS_484B_253_o2 — NRS-484B-253

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (condition): The driver of a vehicle
    s2 (condition): within an intersection
    s3 (condition): intending to turn to the left
    s4 (sibling): shall yield
    s5 (sibling): the right-of-way
    s6 (sibling): to any vehicle approaching from the opposite direction
    s7 (sibling): which is within the intersection
    s8 (sibling): or so close thereto as to constitute an immediate hazard
    s9 (boilerplate): but such driver
    s10 (condition): having so yielded
    s11 (condition): and having given a signal
    s12 (reference): when and as required
    s13 (condition): may make such left turn
    s14 (subject): and the drivers of all other vehicles
    s15 (condition): approaching the intersection from the opposite direction
    s16 (obligation): shall yield
    s17 (standard): the right-of-way
    s18 (condition): to the vehicle making the left turn

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s2: atoms ['rel.occupies', 'st.intersection'], derived []
    s11: atoms ['sig.turn_indicator', 'sig.hand_signal'], derived []
    s13: atoms ['rel.occupies', 'st.intersection'], derived ['drv.motion.halted']
    s14: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s15: atoms ['rel.occupies', 'st.lane_enters', 'st.intersection', 'st.travel_region'], derived ['drv.road.opposed_directions']
    s16: atoms ['rel.occupies', 'st.intersection'], derived []
    s18: atoms [], derived ['drv.motion.left_turn']

  Compositions (span → node, as, map):
    s10: NRS_484B_253_o1 as compliance map {'ego': 'o'}

  How each span is written:
    s14  the subject binder `ego`, class `ru_aggregate ego DEF-NRS-484A-320::vehicle` (`clsEgo`).
    s1   the left-turning vehicle is a road user `o` quantified in the scene, `ru_aggregate o
         DEF-NRS-484A-320::vehicle`, not the ego (`.not (.same o ego)`).
    s2   `rel_occupies o x`, x bound by `existsRegion intersection` (st.intersection).
    s3   `.intent "int.left_turn" o x`, read at the judged observation.
    s10  `.rule NRS_484B_253_o1 {ego ↦ o}` (compliance) at every observation of o's current stay in
         x: `.since (rule o1) (.not (rel_occupies o x))` — the latest observation at which o was
         not in x, and o1 complied with at every observation after it up to the judged one.
    s11  o's carrier `cO` is the travel region it occupied at the last observation before it
         entered x: `.since (rel_occupies o x) (rel_occupies o cO ∧ ¬ rel_occupies o x)`. The
         signal is `sig_turn_indicator o left ∨ sig_hand_signal o left` at some observation since
         o began occupying cO: `.since (¬ rises (rel_occupies o cO)) signal` (no new start of
         occupying cO after the signal observation).
    s12  residue (the node's).
    s13 / s18  o is making the turn: `¬ drv_motion_halted o (p.speed_resolution)` (moving within x)
         or `drv_motion_left_turn o (p.turn_window, p.left_turn_min_angle, p.left_turn_max_angle)`.
    s15  the ego approaches x through a travel region c with `st_lane_enters c x`: it occupies c
         and not x, or it enters x now (`rises (rel_occupies ego x)`) having occupied c and not x
         at the observation before (`.since (rel_occupies ego x) (rel_occupies ego c ∧ ¬ rel_occupies ego x)`);
         and c is opposite to cO: `drv_road_opposed_directions c cO (p.opposed_direction_tolerance)`.
    s16 / s17  the obligation re-binds x and o with the applicability's whole selection (`selection`
         below, shared verbatim) and the ego's approach by entry (`approachEntering`): at an
         observation at which the ego enters x so selected, the centres of the ego and o do not
         approach within p.yield_conflict_horizon (prim_closest_approach_within) at a centre
         distance (prim_closest_approach_distance) below p.yield_conflict_clearance. The
         applicability's approach "occupies c and not x" cannot hold at an entry observation (the
         ego occupies x there), so the selection conjoined with entry is the selection with the
         approach by entry alone; an approaching observation without entry complies.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_253_o2

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

/-- Quantified variables: the turning vehicle, the intersection, the ego's carrier, o's carrier. -/
def vO : Arg := .var "o"
def vX : Arg := .var "x"
def vC : Arg := .var "c"
def vCO : Arg := .var "cO"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pLeftTurnMaxAngle : Term := .param "p.left_turn_max_angle"
def pLeftTurnMinAngle : Term := .param "p.left_turn_min_angle"
def pOpposedDirectionTolerance : Term := .param "p.opposed_direction_tolerance"
def pSpeedResolution : Term := .param "p.speed_resolution"
def pTurnWindow : Term := .param "p.turn_window"
def pYieldConflictClearance : Term := .param "p.yield_conflict_clearance"
def pYieldConflictHorizon : Term := .param "p.yield_conflict_horizon"

def zeroMetres : Term := .lit Q.zero .metre

def vehicleAggregate : String := "DEF-NRS-484A-320::vehicle"

def occ (who region : Arg) : Formula := .atom "rel_occupies" [who, region] []

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsEgo : Formula := .atom "ru_aggregate" [vEgo, .lit vehicleAggregate] []

/-- s11: o showed a left signal (turn indicator or arm signal). -/
def leftSignal : Formula :=
  .or (.atom "sig_turn_indicator" [vO, .lit "left"] [])
      (.atom "sig_hand_signal" [vO, .lit "left"] [])

/-- s13 / s18: o is making the turn — moving within x, or its left turn recognized. -/
def makingTurn : Formula :=
  .or (.not (.derived "drv_motion_halted" [vO] [pSpeedResolution]))
      (.derived "drv_motion_left_turn" [vO] [pTurnWindow, pLeftTurnMinAngle, pLeftTurnMaxAngle])

/-- s15: the ego occupies carrier c and not x. -/
def approachOnCarrier : Formula :=
  .and (occ vEgo vC) (.not (occ vEgo vX))

/-- s15: the ego enters x now, having occupied c and not x at the observation before. -/
def approachEntering : Formula :=
  .and (.rises (occ vEgo vX))
       (.since (occ vEgo vX) (.and (occ vEgo vC) (.not (occ vEgo vX))))

/-- The selection of x and o, with the ego's approach through c given as `approach`. -/
def selection (approach : Formula) : Formula :=
  .and (.atom "ru_aggregate" [vO, .lit vehicleAggregate] [])
  (.and (.not (.same vO vEgo))
  (.and (occ vO vX)
  (.and (.intent "int.left_turn" vO vX)
  (.and (.since (.rule "NRS_484B_253_o1" [("ego", "o")]) (.not (occ vO vX)))
  (.and makingTurn
    (.existsRegion (.lit "travel_region") "cO"
      (.and (.since (occ vO vX) (.and (occ vO vCO) (.not (occ vO vX))))
      (.and (.since (.not (.rises (occ vO vCO))) leftSignal)
        (.existsRegion (.lit "travel_region") "c"
          (.and (.atom "st_lane_enters" [vC, vX] [])
          (.and approach
                (.derived "drv_road_opposed_directions" [vC, vCO] [pOpposedDirectionTolerance]))))))))))))

/-- Applicability: s1 (condition): The driver of a vehicle; s2 (condition): within an intersection; s3 (condition): intending to turn to the left; s10 (condition): having so yielded; s11 (condition): and having given a signal; s13 (condition): may make such left turn; s15 (condition): approaching the intersection from the opposite direction; s18 (condition): to the vehicle making the left turn -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.existsUser "o" (selection (.or approachOnCarrier approachEntering)))

/-- s17: the traffic-conflict standard between the ego and o. -/
def conflict : Formula :=
  .and (.derived "prim_closest_approach_within" [vEgo, vO] [pYieldConflictHorizon])
       (.cmp (.quantity "prim_closest_approach_distance" [vEgo, vO] [pYieldConflictHorizon])
             .lt pYieldConflictClearance)

/-- Obligation: s16 (obligation): shall yield; s17 (standard): the right-of-way -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.forallUser "o"
      (.implies (selection approachEntering) (.not conflict)))

def rule : Rule :=
  { id := "NRS_484B_253_o2"
    laws := ["NRS-484B-253"]
    binders :=
      [ { name := "ego", cls := clsEgo } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := ["int.left_turn"]
    facts := []
    operationalizations :=
      [ { standard := "the right-of-way"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.yield_conflict_horizon", "p.yield_conflict_clearance"]
          convention := "traffic-conflict technique: the right-of-way (DEF-NRS-484A-210) is owed where the vehicles approach 'under such circumstances of direction, speed and proximity as to give rise to the danger of a crash unless one grants precedence to the other', read as a predicted closest approach of the two centres under constant velocities within the time-to-collision horizon at a centre distance below the near-contact clearance of passenger-car design vehicles"
          surrogate := false } ]
    residues := ["'When and as required' refers to the signalling requirements of a law outside the corpus (the turn-signal provisions of NRS chapter 484B, which no node of this corpus states); the timing and manner of the signal are not checked, only that o gave a left signal (s11)."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_253_o2
