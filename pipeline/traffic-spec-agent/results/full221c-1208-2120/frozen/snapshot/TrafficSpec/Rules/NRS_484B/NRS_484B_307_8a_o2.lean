/-
  NRS_484B_307_8a_o2 — NRS-484B-307-8a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    h1 (trigger): 8. Where the signal is a steady red signal alone:
    h2 (subject): (a) Vehicular traffic
    h3 (condition): facing the signal
    h4 (sibling): must stop before entering the crosswalk on the nearest side of the intersection where the sign or pavement marking indicates where the stop must be made, or in the absence of any such crosswalk, sign or marking, then before entering the intersection,
    h5 (boilerplate): and,
    h6 (reference): except as otherwise provided in paragraphs (c) and (d) [(c) is appended below, NRS-484B-307-8d],
    h7 (obligation): must remain stopped or standing
    h8 (condition): until the green signal is shown.
    h9 (reference): (c) After complying with the requirement to stop, vehicular traffic facing such a signal and situated on the extreme right of the highway may proceed into the intersection for a right turn only when the intersecting highway is two-directional or one-way to the right, or vehicular traffic facing such a signal and situated on the extreme left of a one-way highway may proceed into the intersection for a left turn only when the intersecting highway is one-way to the left, but must yield the right-of-way to pedestrians and other traffic proceeding as directed by the signal at the intersection.

  Elements (span → atoms, derived):
    h1: atoms ['dev.traffic_signal'], derived []
    h2: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    h3: atoms ['dev.governs', 'rel.occupies', 'st.lane_enters', 'st.travel_region', 'st.intersection'], derived []
    h7: atoms [], derived ['drv.motion.at_rest', 'drv.motion.standing', 'drv.position.halted_short_of_entrance_mark']
    h8: atoms ['dev.traffic_signal', 'dev.governs'], derived []

  Compositions (span → node, as, map):
    h6: NRS_484B_307_8d as exception map {'s': 's'}
    h9: NRS_484B_307_8c as exception map {'s': 's'}

  How each is written:
    h2: `clsS` — `ru_aggregate s "DEF-NRS-484A-285::traffic"` and `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    h3: some travel region c (`existsRegion "travel_region"`) and some intersection x
        (`existsRegion "intersection"`) with `rel_occupies s c`, `st_lane_enters c x`,
        `not (rel_occupies s x)`; some traffic signal head h (`existsDevice "traffic_signal"`) with
        `dev_governs h c`.
    h1: "a steady red signal alone" is `redAlone h`: `dev_traffic_signal_shows h circular_red` and
        no other state of the head's enumeration shown (every other spelling, the arrows in each
        direction included, in one disjunction under `not`), at the observation.
    h7/h8 (the halt and "until the green signal is shown"): `since (not (shows h circular_green))
        (halted_short_of_entrance_mark s c x ∧ redAlone h)` — at some observation the subject was
        at rest at the stopping place of its approach through c while h showed red alone, and h has
        shown no circular_green at any observation after it, up to and including this one.
    h6/h9: `not (ruleCase NRS_484B_307_8d proceed_on_unchanging_red {s ↦ s})` and
        `not (ruleCase NRS_484B_307_8c turn_on_red_after_stop {s ↦ s})` in the applicability.
    h7 (duty): `drv_motion_at_rest s` or `drv_motion_standing s` ("stopped or standing"), both with
        p.halt_speed_tolerance; standing implies at rest, so the duty is met exactly where the
        subject is at rest, as the record states.
    Case remain_at_rest_on_red (requires halt): `shown` is the obligation; `when` is `tt`, the
        situation being the node's applicability, its exceptions included.

  Choices the record left open: none beyond the above; "unknown" among the head's displayed states
  is counted with the other states (a head reported as also showing an unreadable state does not
  show red alone).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_8a_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

def vC : Arg := .var "c"
def vX : Arg := .var "x"
def vH : Arg := .var "h"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-285::traffic, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-285::traffic"] [])
       (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- Head `h` displays indication `i`. -/
def shows (i : String) : Formula := .atom "dev_traffic_signal_shows" [vH, .lit i] []

/-- Every state of a traffic signal head other than circular_red. -/
def otherStates : List String :=
  [ "circular_green", "circular_yellow", "flashing_red", "flashing_yellow", "dark", "unknown"
  , "green_arrow(left)", "green_arrow(right)", "green_arrow(straight)", "green_arrow(u_turn)"
  , "yellow_arrow(left)", "yellow_arrow(right)", "yellow_arrow(straight)", "yellow_arrow(u_turn)"
  , "red_arrow(left)", "red_arrow(right)", "red_arrow(straight)", "red_arrow(u_turn)"
  , "flashing_yellow_arrow(left)", "flashing_yellow_arrow(right)", "flashing_yellow_arrow(straight)"
  , "flashing_yellow_arrow(u_turn)" ]

def anyOf : List String → Formula
  | [] => .ff
  | [i] => shows i
  | i :: is => .or (shows i) (anyOf is)

/-- h1: the head shows a steady red signal alone: circular_red and no other state. -/
def redAlone : Formula := .and (shows "circular_red") (.not (anyOf otherStates))

/-- h7: the subject at rest at the stopping place of its approach through c into x. -/
def haltedAtPlace : Formula :=
  .derived "drv_position_halted_short_of_entrance_mark" [vS, vC, vX] [pHaltSpeedTolerance, pStopPointTolerance]

/-- h1, h3, h7, h8: facing a head showing red alone, halted at the stopping place under it, and no
    green shown since. -/
def facingRedAfterHalt : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.existsRegion (.lit "intersection") "x"
      (.and (.atom "rel_occupies" [vS, vC] [])
        (.and (.atom "st_lane_enters" [vC, vX] [])
          (.and (.not (.atom "rel_occupies" [vS, vX] []))
            (.existsDevice (.lit "traffic_signal") "h"
              (.and (.atom "dev_governs" [vH, vC] [])
                (.and redAlone
                  (.since (.not (shows "circular_green")) (.and haltedAtPlace redAlone)))))))))

/-- Applicability: h1 (trigger): 8. Where the signal is a steady red signal alone:; h3 (condition): facing the signal; h8 (condition): until the green signal is shown. -/
def applicability : Formula :=
  .and facingRedAfterHalt
    (.and (.not (.ruleCase "NRS_484B_307_8d" "proceed_on_unchanging_red" [("s", "s")]))
          (.not (.ruleCase "NRS_484B_307_8c" "turn_on_red_after_stop" [("s", "s")])))

/-- Obligation: h7 (obligation): must remain stopped or standing -/
def obligation : Formula :=
  .or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
      (.derived "drv_motion_standing" [vS] [pHaltSpeedTolerance])

def rule : Rule :=
  { id := "NRS_484B_307_8a_o2"
    laws := ["NRS-484B-307-8a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases :=
      [ { name := "remain_at_rest_on_red"
          kind := .requires .halt
          shown := obligation
          when := .tt } ]
    purposes := [.deviceInstruction]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_307_8a_o2
