/-
  NRS_484B_307_8a_o2 — NRS-484B-307-8a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    e1 (trigger): 8. Where the signal is a steady red signal alone
    e2 (subject): (a) Vehicular traffic
    e3 (condition): facing the signal
    e4 (sibling): must stop before entering the crosswalk on the nearest side of the intersection where the sign or pavement marking indicates where the stop must be made, or in the absence of any such crosswalk, sign or marking, then before entering the intersection, and
    e5 (reference): except as otherwise provided in paragraphs (c) and (d) [(c) is appended below, NRS-484B-307-8d]
    e6 (obligation): must remain stopped or standing
    e7 (condition): until the green signal is shown
    e8 (reference): (c) After complying with the requirement to stop, vehicular traffic facing such a signal and situated on the extreme right of the highway may proceed into the intersection for a right turn only when the intersecting highway is two-directional or one-way to the right, or vehicular traffic facing such a signal and situated on the extreme left of a one-way highway may proceed into the intersection for a left turn only when the intersecting highway is one-way to the left, but must yield the right-of-way to pedestrians and other traffic proceeding as directed by the signal at the intersection

  Elements (span → atoms, derived):
    e1: atoms ['dev.traffic_signal'], derived []
    e2: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    e3: atoms ['dev.governs', 'rel.occupies', 'st.lane', 'st.lane_enters', 'st.travel_region', 'st.intersection'], derived []
    e6: atoms ['drv.motion.at_rest'], derived []
    e7: atoms ['dev.governs', 'dev.traffic_signal'], derived []

  Compositions (span → node, as, map):
    e5: NRS_484B_307_8d as exception map {'s': 's'}
    e8: NRS_484B_307_8c as exception map {'s': 's'}

  How each is written:
    e2: both aggregate atoms on `s`, conjoined (the record's class elements).
    e1/e7 (steady red alone governing carrier c, so no green shown): some traffic-signal device
        governing c (dev_governs) shows circular_red, and every traffic-signal device governing c
        shows none of the other states of dev.traffic_signal (each spelled, arrows in every
        direction). Once a green (or any other state) is shown, it fails and the duty ends.
    e3 (facing: the approach carrier): an intersection x and a carrier c s occupies with
        st_lane_enters c x; c is a lane, or a travel region of another kind only where no lane s
        occupies enters x (the contract's guard), written as two quantifier branches.
        The halt and its continuation: `since (s occupies c ∧ red alone governs c)
        (s at rest ∧ s occupies c ∧ s does not occupy x ∧ red alone governs c)`, plus red alone
        governing c at the observation.
    e6: drv_motion_at_rest s with p.halt_speed_tolerance.
    e5/e8: `.not (.ruleCase …)` of the named cases, in the applicability.
    Case remain_stopped_on_red: requires halt, shown = the obligation; its situation is the
    applicability itself (exceptions included), so `when` is `.tt`.
  No choice beyond the record's mapping was made: no narrowings.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_8a_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

def vC : Arg := .var "c"
def vX : Arg := .var "x"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-285::traffic, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-285::traffic"] [])
       (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- The states of dev.traffic_signal other than circular_red. -/
def otherStates : List String :=
  [ "circular_green", "circular_yellow", "flashing_red", "flashing_yellow", "dark", "unknown" ] ++
  (["green_arrow", "yellow_arrow", "red_arrow", "flashing_yellow_arrow"].foldr
    (fun k acc => ["left", "right", "straight", "u_turn"].map (fun d => k ++ "(" ++ d ++ ")") ++ acc) [])

def showsAny (d : String) : List String → Formula
  | [] => .ff
  | [i] => .atom "dev_traffic_signal_shows" [.var d, .lit i] []
  | i :: is => .or (.atom "dev_traffic_signal_shows" [.var d, .lit i] []) (showsAny d is)

/-- e1/e7: steady red alone governs the carrier `c`: a head governing it displays circular_red
    and no head governing it displays any other state. -/
def redAlone (c : String) : Formula :=
  .and
    (.existsDevice (.lit "traffic_signal") "d"
      (.and (.atom "dev_governs" [.var "d", .var c] [])
            (.atom "dev_traffic_signal_shows" [.var "d", .lit "circular_red"] [])))
    (.forallDevice (.lit "traffic_signal") "e"
      (.implies (.atom "dev_governs" [.var "e", .var c] [])
                (.not (showsAny "e" otherStates))))

def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- e3 with e1/e7: s on carrier `c` entering `x`, red alone governing `c` now, and s halted on `c`
    short of `x` under red alone at this or an earlier observation, having occupied `c` under red
    alone at every observation since. -/
def onApproach (c : String) : Formula :=
  .and (.atom "rel_occupies" [vS, .var c] [])
  (.and (.atom "st_lane_enters" [.var c, vX] [])
  (.and (redAlone c)
        (.since (.and (.atom "rel_occupies" [vS, .var c] []) (redAlone c))
                (.and atRest
                (.and (.atom "rel_occupies" [vS, .var c] [])
                (.and (.not (.atom "rel_occupies" [vS, vX] []))
                      (redAlone c)))))))

/-- Applicability: e1 (trigger): 8. Where the signal is a steady red signal alone; e3 (condition): facing the signal; e7 (condition): until the green signal is shown -/
def applicability : Formula :=
  .and
    (.existsRegion (.lit "intersection") "x"
      (.or
        (.existsRegion (.lit "lane") "c" (onApproach "c"))
        (.existsRegion (.lit "travel_region") "c"
          (.and (onApproach "c")
                (.not (.existsRegion (.lit "lane") "l"
                  (.and (.atom "rel_occupies" [vS, .var "l"] [])
                        (.atom "st_lane_enters" [.var "l", vX] []))))))))
    (.and (.not (.ruleCase "NRS_484B_307_8c" "turn_on_red" [("s", "s")]))
          (.not (.ruleCase "NRS_484B_307_8d" "proceed_after_two_cycles" [("s", "s")])))

/-- Obligation: e6 (obligation): must remain stopped or standing -/
def obligation : Formula := atRest

def rule : Rule :=
  { id := "NRS_484B_307_8a_o2"
    laws := ["NRS-484B-307-8a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases :=
      [ { name := "remain_stopped_on_red"
          kind := .requires .halt
          shown := atRest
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
