/-
  NRS_484B_307_4a_o2 — NRS-484B-307-4a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    t1 (trigger): 4. Where the signal is a green turn arrow alone:
    s1 (subject): (a) Vehicular traffic
    c1 (condition): facing the signal
    x1 (sibling): may proceed only in the direction indicated by the arrow signal so long as the arrow is illuminated,
    s2 (subject): but the traffic
    o1 (obligation): must yield the right-of-way
    c2 (condition): to pedestrians
    l1 (condition): lawfully
    c3 (condition): within the adjacent crosswalk
    c4 (condition): and to other traffic
    l2 (condition): lawfully
    c5 (condition): using the intersection.

  Elements (span → atoms, derived):
    t1: atoms ['dev.traffic_signal'], derived []
    s1: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c1: atoms ['dev.governs', 'rel.occupies', 'st.intersection', 'st.lane_enters', 'st.travel_region'], derived ['drv.position.enters_region']
    s2: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    o1: atoms ['kin.accel_longitudinal', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.motion.at_rest']
    c2: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    c3: atoms ['rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.lane_enters', 'st.travel_region', 'st.intersection'], derived []
    c4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic'], derived []
    c5: atoms ['rel.occupies', 'st.intersection'], derived []

  How each span is written:
    s1/s2: the subject's class is both admitted aggregates, conjoined (`clsS`).
    t1: `arrowAlone h`: the head h (a `traffic_signal` device) shows a green_arrow of direction
        left, right or u_turn, shows no state that is not a green turn arrow, and shows no two
        green turn arrows at once — "a green_arrow of direction left, right or u_turn and no other
        state", as the record states it.
    c1: `approach x`: s overlaps a travel region c that enters x (`st_lane_enters c x`; an
        intersection enters none, so c is no intersection), does not overlap x, and a traffic
        signal head h governing c shows the arrow alone (`facing c x`). `within x`: s's
        latest entry into x (`drv_position_enters_region`) is followed by continuous occupancy of
        x without a further entry (`since`), and at that entry, or at the observation before it
        (`since (enters) facing`, an entry being an event that never holds twice in a row), s
        faced such a head through such a carrier. `selection x` is their disjunction, over the
        intersections x (`existsRegion "intersection"`).
    Obligation: the selection is written again whole (`forallRegion "intersection" x`, the
        duty for every intersection selected).
    c2/l1/c3: a road user u other than s of the pedestrian aggregate, the assumption
        asm.lawful_presence_in_adjacent_crosswalk, whose footprint overlaps a crosswalk k that
        marks the entrance (`st_entrance_of k c2`) of a travel region c2 entering x.
    c4/l2/c5: a road user u other than s of the traffic aggregate, the assumption
        asm.lawful_use_of_intersection, whose footprint overlaps x.
    o1: danger by the closest-approach primitives (pedestrian horizon and clearance where u is of
        the pedestrian aggregate, the general ones otherwise); precedence by s at rest
        (`drv_motion_at_rest`, p.halt_speed_tolerance) or its longitudinal acceleration at most
        minus p.conflict_response_deceleration.
    No choice beyond the record's own was made; no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_4a_o2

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

def vX : Arg := .var "x"
def vC : Arg := .var "c"
def vH : Arg := .var "h"
def vU : Arg := .var "u"
def vK : Arg := .var "k"
def vE : Arg := .var "e"

def allOf : List Formula → Formula
  | [] => .tt
  | [φ] => φ
  | φ :: rest => .and φ (allOf rest)

def anyOf : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (anyOf rest)

/-- Head `h` displays the indication spelled `i`. -/
def shows (i : String) : Formula := .atom "dev_traffic_signal_shows" [vH, .lit i] []

/-- The green turn arrows: a green_arrow of direction left, right or u_turn. -/
def turnArrows : List String := ["green_arrow(left)", "green_arrow(right)", "green_arrow(u_turn)"]

/-- Every other state a traffic signal head may display. -/
def otherStates : List String :=
  ["circular_green", "circular_yellow", "circular_red", "flashing_red", "flashing_yellow", "dark",
   "unknown", "green_arrow(straight)",
   "yellow_arrow(left)", "yellow_arrow(right)", "yellow_arrow(straight)", "yellow_arrow(u_turn)",
   "red_arrow(left)", "red_arrow(right)", "red_arrow(straight)", "red_arrow(u_turn)",
   "flashing_yellow_arrow(left)", "flashing_yellow_arrow(right)", "flashing_yellow_arrow(straight)",
   "flashing_yellow_arrow(u_turn)"]

/-- t1: head `h` displays a green turn arrow and no other state. -/
def arrowAlone : Formula :=
  allOf
    ([anyOf (turnArrows.map shows)] ++
     otherStates.map (fun i => .not (shows i)) ++
     [ .not (.and (shows "green_arrow(left)") (shows "green_arrow(right)"))
     , .not (.and (shows "green_arrow(left)") (shows "green_arrow(u_turn)"))
     , .not (.and (shows "green_arrow(right)") (shows "green_arrow(u_turn)")) ])

def occ (who r : Arg) : Formula := .atom "rel_occupies" [who, r] []

/-- c1 at one observation: s overlaps a travel region c entering x whose governing traffic signal
    head displays a green turn arrow alone. -/
def facing : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (allOf
      [ .atom "st_lane_enters" [vC, vX] []
      , occ vS vC
      , .existsDevice (.lit "traffic_signal") "h"
          (.and (.atom "dev_governs" [vH, vC] []) arrowAlone) ])

/-- s enters x at the observation. -/
def entersX : Formula := .derived "drv_position_enters_region" [vS, vX] []

/-- c1, approach: s faces the head from a carrier entering x and does not overlap x. -/
def approach : Formula := .and facing (.not (occ vS vX))

/-- c1, within: s overlaps x since its latest entry into x, at which entry, or at the observation
    before it, it faced such a head through such a carrier. -/
def withinX : Formula :=
  .since (.and (occ vS vX) (.not entersX))
    (.and entersX (.since entersX facing))

/-- The applicability's selection of x. -/
def selection : Formula := .or approach withinX

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-285::traffic, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-285::traffic"] [])
       (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- Applicability: t1 (trigger): 4. Where the signal is a green turn arrow alone:; c1 (condition): facing the signal; c2 (condition): to pedestrians; l1 (condition): lawfully; c3 (condition): within the adjacent crosswalk; c4 (condition): and to other traffic; l2 (condition): lawfully; c5 (condition): using the intersection. -/
def applicability : Formula := .existsRegion (.lit "intersection") "x" selection

def isPedestrian : Formula := .atom "ru_aggregate" [vU, .lit "DEF-NRS-484A-165::pedestrian"] []
def isTraffic : Formula := .atom "ru_aggregate" [vU, .lit "DEF-NRS-484A-285::traffic"] []

/-- c3: u's footprint overlaps a crosswalk k marking the entrance of a travel region entering x. -/
def inAdjacentCrosswalk : Formula :=
  .existsRegion (.lit "crosswalk") "k"
    (.and (occ vU vK)
      (.existsRegion (.lit "travel_region") "e"
        (.and (.atom "st_entrance_of" [vK, vE] []) (.atom "st_lane_enters" [vE, vX] []))))

/-- c2–c5: u is a pedestrian lawfully within the adjacent crosswalk, or other traffic lawfully
    using the intersection. -/
def owedTo : Formula :=
  .or (allOf [isPedestrian, .asm "asm.lawful_presence_in_adjacent_crosswalk", inAdjacentCrosswalk])
      (allOf [isTraffic, .asm "asm.lawful_use_of_intersection", occ vU vX])

/-- o1, danger: u approaches s within the horizon to a closest-approach distance below the
    clearance, the pedestrian figures where u is of the pedestrian aggregate. -/
def conflict : Formula :=
  .or (allOf [ isPedestrian
             , .derived "prim_closest_approach_within" [vS, vU] [pPedestrianCrossingConflictHorizon]
             , .cmp (.quantity "prim_closest_approach_distance" [vS, vU] [pPedestrianCrossingConflictHorizon])
                 .lt pPedestrianCrossingConflictClearance ])
      (allOf [ .not isPedestrian
             , .derived "prim_closest_approach_within" [vS, vU] [pConflictHorizon]
             , .cmp (.quantity "prim_closest_approach_distance" [vS, vU] [pConflictHorizon])
                 .lt pConflictClearance ])

/-- o1, precedence: s at rest, or decelerating at least at the response deceleration. -/
def yields : Formula :=
  .or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
      (.cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pConflictResponseDeceleration))

/-- Obligation: o1 (obligation): must yield the right-of-way -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.implies selection
      (.forallUser "u"
        (.implies (allOf [.not (.same vU vS), owedTo, conflict]) yields)))

def rule : Rule :=
  { id := "NRS_484B_307_4a_o2"
    laws := ["NRS-484B-307-4a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := ["asm.lawful_presence_in_adjacent_crosswalk", "asm.lawful_use_of_intersection"]
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_307_4a_o2
