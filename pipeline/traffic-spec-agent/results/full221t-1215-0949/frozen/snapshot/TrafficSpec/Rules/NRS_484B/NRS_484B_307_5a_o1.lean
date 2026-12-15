/-
  NRS_484B_307_5a_o1 — NRS-484B-307-5a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    S1 (boilerplate): 5.
    S2 (condition): Where the signal is a green straight-through arrow alone
    S3 (boilerplate): (a)
    S4 (subject): Vehicular traffic
    S5 (condition): facing the signal
    S6 (trigger): may proceed straight through
    S7 (obligation): but must not turn right or left
    S8 (sibling): Such vehicular traffic
    S9 (sibling): must yield the right-of-way
    S10 (sibling): to other vehicles
    S11 (sibling): and to pedestrians
    S12 (sibling): lawfully within the intersection or an adjacent crosswalk
    S13 (sibling): at the time the signal is exhibited

  Elements (span → atoms, derived):
    S2: atoms ['dev.traffic_signal'], derived []
    S4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    S5: atoms ['dev.governs', 'st.lane_enters', 'rel.occupies', 'st.lane', 'st.travel_region'], derived []
    S6: atoms ['rel.occupies', 'st.intersection'], derived ['drv.position.enters_region']
    S7: atoms ['rel.occupies', 'st.intersection'], derived ['drv.motion.heading_change_since_entry', 'drv.position.leaves_region']

  How each span is written:
    S4: `ru_aggregate s DEF-NRS-484A-285::traffic` ∧ `ru_aggregate s DEF-NRS-484A-320::vehicle`.
    S2: a head g of kind `traffic_signal` (device quantifier) that shows `green_arrow(straight)` and
        shows none of the other spellings of the indication enumeration ("alone").
    S5: at s's entry observation, s overlaps an approach carrier c of x governed by g: either a lane
        c (region quantifier over `lane`) with `st_lane_enters c x`, or a carrier c of kind
        `travel_region` with `st_lane_enters c x` where s overlaps no lane l entering x (the guard
        st.lane_enters prescribes).
    S6: the entry is `drv_position_enters_region s x`; x is bound by a region quantifier over
        `intersection`. "Its travel within x since" is `since` with, at every later observation up to
        the judged one, s overlapping x and not entering it afresh (so the latest entry is the one
        read), or s leaving x (`drv_position_leaves_region`) — which, being an event that follows an
        observation in x, holds only at the judged observation of leaving.
    S7: for every intersection x and head g satisfying the whole selection again, the magnitude of
        `drv_motion_heading_change_since_entry s x` (step = the run's reviewed step parameter) is
        below `p.turn_heading_min`.
  No choice beyond the record's own narrowing of S7 was made; `narrowings` is empty.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_5a_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHeadingSinceStepCarlaSceneGraph : Term := .param "p.heading_since_step_carla_scene_graph"
def pTurnHeadingMin : Term := .param "p.turn_heading_min"

def zeroMetres : Term := .lit Q.zero .metre

def vX : Arg := .var "x"
def vG : Arg := .var "g"
def vC : Arg := .var "c"
def vL : Arg := .var "l"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-285::traffic, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-285::traffic"] [])
       (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

def occ (r : Arg) : Formula := .atom "rel_occupies" [vS, r] []

/-- S2: g displays green_arrow(straight) and no other state. -/
def otherStates : List String :=
  [ "circular_green", "circular_yellow", "circular_red", "flashing_red", "flashing_yellow", "dark", "unknown"
  , "green_arrow(left)", "green_arrow(right)", "green_arrow(u_turn)"
  , "yellow_arrow(left)", "yellow_arrow(right)", "yellow_arrow(straight)", "yellow_arrow(u_turn)"
  , "red_arrow(left)", "red_arrow(right)", "red_arrow(straight)", "red_arrow(u_turn)"
  , "flashing_yellow_arrow(left)", "flashing_yellow_arrow(right)", "flashing_yellow_arrow(straight)"
  , "flashing_yellow_arrow(u_turn)" ]

def showsAny : List String → Formula
  | [] => .ff
  | [i] => .atom "dev_traffic_signal_shows" [vG, .lit i] []
  | i :: rest => .or (.atom "dev_traffic_signal_shows" [vG, .lit i] []) (showsAny rest)

def straightArrowAlone : Formula :=
  .and (.atom "dev_traffic_signal_shows" [vG, .lit "green_arrow(straight)"] [])
       (.not (showsAny otherStates))

/-- S5: s overlaps an approach carrier of x governed by g (lanes first). -/
def facesSignal : Formula :=
  .or
    (.existsRegion (.lit "lane") "c"
      (.and (occ vC) (.and (.atom "st_lane_enters" [vC, vX] []) (.atom "dev_governs" [vG, vC] []))))
    (.existsRegion (.lit "travel_region") "c"
      (.and (occ vC)
        (.and (.atom "st_lane_enters" [vC, vX] [])
          (.and (.atom "dev_governs" [vG, vC] [])
            (.not (.existsRegion (.lit "lane") "l"
              (.and (occ vL) (.atom "st_lane_enters" [vL, vX] []))))))))

def entersX : Formula := .derived "drv_position_enters_region" [vS, vX] []
def leavesX : Formula := .derived "drv_position_leaves_region" [vS, vX] []

/-- S2, S5, S6: since s's latest entry into x, made overlapping an approach carrier governed by g
    while g showed the straight arrow alone, s has stayed in x, or leaves it here. -/
def selection : Formula :=
  .since (.or (.and (occ vX) (.not entersX)) leavesX)
         (.and entersX (.and straightArrowAlone facesSignal))

/-- Applicability: S2 (condition): Where the signal is a green straight-through arrow alone; S5 (condition): facing the signal; S6 (trigger): may proceed straight through -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.existsDevice (.lit "traffic_signal") "g" selection)

/-- Obligation: S7 (obligation): but must not turn right or left -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.forallDevice (.lit "traffic_signal") "g"
      (.implies selection
        (.cmp (.abs (.quantity "drv_motion_heading_change_since_entry" [vS, vX]
                      [pHeadingSinceStepCarlaSceneGraph]))
              .lt pTurnHeadingMin)))

def rule : Rule :=
  { id := "NRS_484B_307_5a_o1"
    laws := ["NRS-484B-307-5a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_307_5a_o1
