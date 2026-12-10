/-
  NRS_484B_307_7a_o1 — NRS-484B-307-7a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    a1 (trigger): 7. Where the signal is a flashing yellow turn arrow
    a2 (condition): displayed alone or in combination with another signal
    a3 (subject): (a) Vehicular traffic
    a4 (condition): facing the signal
    a5 (trigger): is permitted to
    a6 (standard): cautiously
    a7 (trigger): enter the intersection
    a8 (obligation): only to make the movement indicated by the arrow signal
    a9 (exception): or other such movement as is permitted by other signal indications displayed at the same time
    a10 (sibling): Such vehicular traffic must yield the right-of-way to pedestrians lawfully within the intersection or an adjacent crosswalk
    a11 (sibling): and yield the right-of-way to other traffic lawfully within the intersection

  Elements (span → atoms, derived):
    a1: atoms ['dev.traffic_signal'], derived []
    a3: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    a4: atoms ['dev.governs', 'rel.occupies', 'st.lane', 'st.lane_enters', 'st.travel_region'], derived []
    a5: atoms ['rel.occupies', 'st.intersection'], derived ['drv.position.enters_region']
    a7: atoms ['rel.occupies', 'st.intersection'], derived ['drv.position.enters_region']
    a8: atoms ['dev.traffic_signal', 'rel.occupies', 'st.intersection'], derived ['drv.motion.heading_change_since_entry', 'drv.position.leaves_region']
    a9: atoms ['dev.governs', 'dev.traffic_signal'], derived ['drv.motion.heading_change_since_entry']

  How each span is written:
    a3: the binder class is `ru_aggregate s "DEF-NRS-484A-285::traffic"` and
        `ru_aggregate s "DEF-NRS-484A-320::vehicle"` (vehicular traffic).
    a7/a5: the entry is `drv_position_enters_region s x` over intersections x; the movement is
        judged where s leaves x (`drv_position_leaves_region s x`, the record's a8 narrowing).
        "having occupied x at every observation from that entry to the one before this" is
        `since (¬ occ s x) (occ s x ∧ since (occ s x) (enters s x ∧ …))`: at the leave observation the
        outer `since` can only be witnessed at the observation before it (the last one at which s
        occupies x), and the inner one at the latest entry into x, with s in x ever since.
    a4: facing the signal is read through the approach carrier at that entry: a travel region c that
        s occupies (`rel_occupies`) and that enters x (`st_lane_enters`), with the record's guard: c is
        a lane (`st_lane c`), or no lane s occupies enters x; a head g (`traffic_signal`) governs c
        (`dev_governs`).
    a1: g displays `flashing_yellow_arrow(d)` for some d (the four spellings, joined by `or`).
    a8 + a9: the movement is the heading change since entry
        (`drv_motion_heading_change_since_entry s x`, step the run's reviewed step parameter), read at
        the observation before s leaves x, classified by the record's bounds: straight |h| < turn min;
        left turn min ≤ h < U-turn min; right −U-turn min < h ≤ −turn min; u_turn |h| ≥ U-turn min.
        The four classes partition the values, so "the movement made is one permitted" is written
        per movement m: made(m) → at the entry some head governing c displays
        flashing_yellow_arrow(m) (the duty: the movement the arrow indicates) or green_arrow(m) (a9);
        and, beside that, a9's circular green: at the entry some head governing c displays
        circular_green and the movement is not a U-turn. The arrow's own indication and the other
        indications are read alike at the entry observation from every head governing c, so a second
        head's flashing_yellow_arrow(e) permits e as the record states.
    a6: cautiously is the record's operationalization: at the entry observation no road user o other
        than s (`¬ same o s`), of the traffic aggregate, approaches s within p.conflict_horizon
        (`prim_closest_approach_within s o`) to a closest-approach centre distance below
        p.conflict_clearance (`prim_closest_approach_distance s o`).
    The obligation re-states the applicability's whole selection (x, c, g with its arrow) as the
    antecedent, for every such x, c and g (rule 3c), so the duty is owed through every approach
    carrier so selected.
  No choice beyond the record's was needed; no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_7a_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHeadingSinceStepCarlaSceneGraph : Term := .param "p.heading_since_step_carla_scene_graph"
def pTurnHeadingMin : Term := .param "p.turn_heading_min"
def pUTurnHeadingMin : Term := .param "p.u_turn_heading_min"

def zeroMetres : Term := .lit Q.zero .metre

/-- Quantified variables. -/
def vX : Arg := .var "x"   -- the intersection
def vC : Arg := .var "c"   -- the approach carrier
def vG : Arg := .var "g"   -- the head displaying the flashing yellow arrow
def vH : Arg := .var "h"   -- a head governing the carrier (the indications displayed at the same time)
def vL : Arg := .var "l"   -- a lane s occupies (the carrier guard)
def vO : Arg := .var "o"   -- another road user (caution)

def occ (u r : Arg) : Formula := .atom "rel_occupies" [u, r] []
def entersX : Formula := .derived "drv_position_enters_region" [vS, vX] []
def leavesX : Formula := .derived "drv_position_leaves_region" [vS, vX] []
def laneEnters (c x : Arg) : Formula := .atom "st_lane_enters" [c, x] []
def governs (g c : Arg) : Formula := .atom "dev_governs" [g, c] []
def shows (g : Arg) (indication : String) : Formula := .atom "dev_traffic_signal_shows" [g, .lit indication] []

/-- At an observation at which s is in x: φ held at the latest entry of s into x, s in x ever since. -/
def atEntry (φ : Formula) : Formula := .since (occ vS vX) (.and entersX φ)

/-- At the observation s leaves x: φ held at the observation before (the last one s occupied x). -/
def beforeLeaving (φ : Formula) : Formula := .since (.not (occ vS vX)) (.and (occ vS vX) φ)

/-- a4: c is an approach carrier of s into x (a lane, or another carrier only where no lane s
    occupies enters x). -/
def approach : Formula :=
  .and (occ vS vC)
    (.and (laneEnters vC vX)
      (.or (.atom "st_lane" [vC] [])
        (.not (.existsRegion (.lit "lane") "l" (.and (occ vS vL) (laneEnters vL vX))))))

/-- a1/a2: g displays a flashing yellow turn arrow, alone or with other indications. -/
def showsFya (g : Arg) : Formula :=
  .or (shows g "flashing_yellow_arrow(left)")
    (.or (shows g "flashing_yellow_arrow(right)")
      (.or (shows g "flashing_yellow_arrow(straight)") (shows g "flashing_yellow_arrow(u_turn)")))

/-- The selection: s leaves x now, having entered x through carrier c governed by head g displaying a
    flashing yellow arrow at that entry, and occupied x from the entry to the observation before. -/
def selection : Formula :=
  .and leavesX
    (beforeLeaving (atEntry (.and approach (.and (governs vG vC) (showsFya vG)))))

/-- The heading change of s since it entered x. -/
def heading : Term :=
  .quantity "drv_motion_heading_change_since_entry" [vS, vX] [pHeadingSinceStepCarlaSceneGraph]

def madeStraight : Formula := .cmp (.abs heading) .lt pTurnHeadingMin
def madeLeft : Formula := .and (.cmp heading .ge pTurnHeadingMin) (.cmp heading .lt pUTurnHeadingMin)
def madeRight : Formula :=
  .and (.cmp heading .le (.neg pTurnHeadingMin)) (.cmp heading .gt (.neg pUTurnHeadingMin))
def madeUTurn : Formula := .cmp (.abs heading) .ge pUTurnHeadingMin

/-- At the entry, a head governing c displays the flashing yellow arrow for the movement (the duty,
    a8) or a green arrow for it (a9). -/
def arrowPermits (dir : String) : Formula :=
  atEntry (.existsDevice (.lit "traffic_signal") "h"
    (.and (governs vH vC)
      (.or (shows vH ("flashing_yellow_arrow(" ++ dir ++ ")")) (shows vH ("green_arrow(" ++ dir ++ ")")))))

/-- a9: at the entry, a head governing c displays a circular green, which permits straight, left and
    right. -/
def circularGreen : Formula :=
  atEntry (.existsDevice (.lit "traffic_signal") "h" (.and (governs vH vC) (shows vH "circular_green")))

/-- a8 with a9 beside it (meets_duty), read at the observation before s leaves x. -/
def movementOk : Formula :=
  .or
    (.and (.implies madeStraight (arrowPermits "straight"))
      (.and (.implies madeLeft (arrowPermits "left"))
        (.and (.implies madeRight (arrowPermits "right"))
          (.implies madeUTurn (arrowPermits "u_turn")))))
    (.and circularGreen (.not madeUTurn))

/-- a6: at the entry, no road user of the traffic aggregate other than s approaches s within the
    conflict horizon to a closest-approach centre distance below the conflict clearance. -/
def caution : Formula :=
  beforeLeaving (atEntry (.not (.existsUser "o"
    (.and (.not (.same vO vS))
      (.and (.atom "ru_aggregate" [vO, .lit "DEF-NRS-484A-285::traffic"] [])
        (.and (.derived "prim_closest_approach_within" [vS, vO] [pConflictHorizon])
          (.cmp (.quantity "prim_closest_approach_distance" [vS, vO] [pConflictHorizon]) .lt
            pConflictClearance)))))))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-285::traffic, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-285::traffic"] [])
    (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- Applicability: a1 (trigger): 7. Where the signal is a flashing yellow turn arrow; a2 (condition): displayed alone or in combination with another signal; a4 (condition): facing the signal; a5 (trigger): is permitted to; a7 (trigger): enter the intersection -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.existsRegion (.lit "travel_region") "c"
      (.existsDevice (.lit "traffic_signal") "g" selection))

/-- Obligation: a6 (standard): cautiously; a8 (obligation): only to make the movement indicated by the arrow signal; a9 (exception, meets_duty: beside the duty): or other such movement as is permitted by other signal indications displayed at the same time -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.forallRegion (.lit "travel_region") "c"
      (.forallDevice (.lit "traffic_signal") "g"
        (.implies selection (.and (beforeLeaving movementOk) caution))))

def rule : Rule :=
  { id := "NRS_484B_307_7a_o1"
    laws := ["NRS-484B-307-7a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.deviceInstruction]
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "cautiously"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.conflict_clearance", "p.conflict_horizon"]
          convention := "traffic-conflict technique: an entry is made cautiously where, at the entry observation, no road user of the traffic aggregate other than the subject approaches it within the conflict horizon to a closest-approach centre distance below the conflict clearance; prim.closest_approach_* is 'not a stand-in for contact ... or the danger of a crash' and is bounded here by the conflict clearance, not taken as a crash"
          surrogate := false } ]
    residues := ["The duty is the same whether the arrow is displayed alone or with another signal: the words cover both and exclude nothing."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_307_7a_o1
