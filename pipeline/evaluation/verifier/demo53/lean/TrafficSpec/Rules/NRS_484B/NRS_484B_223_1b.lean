/-
  NRS_484B_223_1b — NRS-484B-223-1b

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s0 (boilerplate): 1.
    s1 (trigger): If a highway has two or more clearly marked lanes
    s2 (condition): for traffic traveling in one direction
    s3 (subject): vehicles
    s4 (obligation): must: (b) Not be moved from that lane until the driver has given the appropriate turn signal
    s5 (standard): and ascertained that such movement can be made with safety

  Elements (span → atoms, derived):
    s1: atoms ['st.highway', 'st.on_way', 'st.lane', 'st.lane_adjacency', 'st.lane_marking', 'rel.occupies'], derived []
    s2: atoms ['st.lane_adjacency', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived []
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['sig.turn_indicator', 'sig.hand_signal', 'st.lane_adjacency', 'st.lane', 'rel.occupies'], derived ['drv.lane.leaving_into_adjacent_lane']

  How each span is written:
    s3: the class of x is `ru_aggregate x "DEF-NRS-484A-320::vehicle"`.
    s1/s2: a highway region h (quantifier kind `highway`), a lane l (kind `lane`) on h (`st_on_way`),
      the count of lanes in l's direction (`st_lane_adjacency` count) at least the literal two, and a
      lane m (kind `lane`) that is l's left or right neighbour (`st_lane_adjacency l side m`) with l's
      marking on that side (`st_lane_marking l side type`) of a painted type: broken, solid,
      double_solid, solid_broken or dotted (colour not read). "That lane" is the lane the move is
      from, singled out by the concept below (x's footprint overlapped l at the observation before);
      no occupancy of l at the judged observation is written besides the concept's.
    s4: the move from l is `drv_lane_leaving_into_adjacent_lane x l m (p.turn_heading_cos)`, holding at
      the observation at which the overlap with m begins, x having overlapped l at the observation
      before, whether or not it still overlaps l there (it carries "travelling along the lane, outside
      any intersection"). The appropriate signal of side s is `sig_turn_indicator x s` or
      `sig_hand_signal x s`; "until ... has given" is that signal here and not risen here
      (`.not (.rises …)`), i.e. also shown at the observation before.
    s5: the operationalization, held over the whole move: `(C until (C ∧ E)) ∨ always C`, read from
      the judged observation on, where E (`moveEnded`) is x's footprint not overlapping l or not
      overlapping m (`rel_occupies`), so C holds at every observation up to and including the first
      at which E holds, or to the trace's end where E never holds. C (`safeHere`): for every road
      user y other than x, of `DEF-NRS-484A-285::traffic`, (a) where y's footprint overlaps m,
      rel_longitudinal_overlap(x, y) plus the follower's speed (x's where `rel_bearing x y ahead`,
      else y's) times p.lane_change_headway is at most zero metres; and (b) x and y are not in
      contact (`rel_contact`), whichever region y occupies.
    The obligation re-binds the applicability's whole selection (h, l, m with every relation that fixed
    them), once per side, so the signal required is the one of the side on which m neighbours l.

  Literals the text states (each written through its Units constructor):
    s1: 2 count — two (written `Units.ratio 2 1`, tagged `.count`: Units has no count constructor)

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_223_1b

/-- The binders, as arguments (order and names are the node's). -/
def vX : Arg := .var "x"

/-- Quantified variables: the highway, the lane moved from, the lane moved into, another road user. -/
def vH : Arg := .var "h"
def vL : Arg := .var "l"
def vM : Arg := .var "m"
def vY : Arg := .var "y"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pLaneChangeHeadway : Term := .param "p.lane_change_headway"
def pTurnHeadingCos : Term := .param "p.turn_heading_cos"

def zeroMetres : Term := .lit Q.zero .metre

/-- s1: "two" lanes. -/
def twoLanes : Term := .lit (Units.ratio 2 1) .count

/-- Class of `x`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsX : Formula := .atom "ru_aggregate" [vX, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s1/s2: lane l lies on highway h and has two or more lanes in its direction. -/
def laneOnHighway : Formula :=
  .and (.atom "st_on_way" [vL, vH] [])
    (.cmp (.measure "st_lane_adjacency" [vL, .lit "count"]) .ge twoLanes)

/-- s1: l's marking on `side` is a painted line ("clearly marked"). -/
def painted (side : String) : Formula :=
  .or (.atom "st_lane_marking" [vL, .lit side, .lit "broken"] [])
    (.or (.atom "st_lane_marking" [vL, .lit side, .lit "solid"] [])
      (.or (.atom "st_lane_marking" [vL, .lit side, .lit "double_solid"] [])
        (.or (.atom "st_lane_marking" [vL, .lit side, .lit "solid_broken"] [])
          (.atom "st_lane_marking" [vL, .lit side, .lit "dotted"] []))))

/-- s1/s2: m is l's same-direction neighbour on `side`, the lanes marked on that side. -/
def markedNeighbour (side : String) : Formula :=
  .and (.atom "st_lane_adjacency" [vL, .lit side, vM] []) (painted side)

/-- s4: x begins here to move from l (overlapped at the observation before) into m. -/
def entering : Formula := .derived "drv_lane_leaving_into_adjacent_lane" [vX, vL, vM] [pTurnHeadingCos]

/-- Applicability: s1 (trigger): If a highway has two or more clearly marked lanes; s2 (condition): for traffic traveling in one direction -/
def applicability : Formula :=
  .existsRegion (.lit "highway") "h"
    (.existsRegion (.lit "lane") "l"
      (.existsRegion (.lit "lane") "m"
        (.and laneOnHighway
          (.and (.or (markedNeighbour "left") (markedNeighbour "right")) entering))))

/-- s4: the turn signal of `side`, by indicator or arm. -/
def signalOf (side : String) : Formula :=
  .or (.atom "sig_turn_indicator" [vX, .lit side] []) (.atom "sig_hand_signal" [vX, .lit side] [])

/-- s4: "until the driver has given the appropriate turn signal": shown here and at the observation
    before (it did not rise here). -/
def signalGiven (side : String) : Formula :=
  .and (signalOf side) (.not (.rises (signalOf side)))

/-- s5 (C), at one observation: every road user y of traffic other than x (a) is, where it occupies m,
    clear of x along x's heading by the follower's speed times the headway, and (b) is not in contact
    with x, whichever region it occupies. -/
def safeHere : Formula :=
  .forallUser "y"
    (.implies
      (.and (.not (.same vX vY))
        (.atom "ru_aggregate" [vY, .lit "DEF-NRS-484A-285::traffic"] []))
      (.and
        (.implies (.atom "rel_occupies" [vY, vM] [])
          (.cmp
            (.add (.measure "rel_longitudinal_overlap" [vX, vY])
              (.mul
                (.cond (.atom "rel_bearing" [vX, vY, .lit "ahead"] [])
                  (.measure "kin_speed" [vX]) (.measure "kin_speed" [vY]))
                pLaneChangeHeadway))
            .le zeroMetres))
        (.not (.atom "rel_contact" [vX, vY] []))))

/-- s5 (E): the move has ended: x's footprint no longer overlaps l (completed) or m (abandoned). -/
def moveEnded : Formula :=
  .or (.not (.atom "rel_occupies" [vX, vL] [])) (.not (.atom "rel_occupies" [vX, vM] []))

/-- s5: C at every observation of the move, from here up to and including the first at which E
    holds, or to the trace's end where E never holds. -/
def safeOverMove : Formula :=
  .or (.until safeHere (.and safeHere moveEnded)) (.always safeHere)

/-- The duty for a selection whose m neighbours l on `side`. -/
def sideDuty (side : String) : Formula :=
  .implies (.and laneOnHighway (.and (markedNeighbour side) entering))
    (.and (signalGiven side) safeOverMove)

/-- Obligation: s4 (obligation): must: (b) Not be moved from that lane until the driver has given the appropriate turn signal; s5 (standard): and ascertained that such movement can be made with safety -/
def obligation : Formula :=
  .forallRegion (.lit "highway") "h"
    (.forallRegion (.lit "lane") "l"
      (.forallRegion (.lit "lane") "m"
        (.and (sideDuty "left") (sideDuty "right"))))

def rule : Rule :=
  { id := "NRS_484B_223_1b"
    laws := ["NRS-484B-223-1b"]
    binders :=
      [ { name := "x", cls := clsX } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "ascertained that such movement can be made with safety"
          concepts := ["drv.lane.leaving_into_adjacent_lane", "kin.speed", "rel.bearing", "rel.contact", "rel.longitudinal_overlap", "rel.occupies", "st.lane"]
          params := ["p.lane_change_headway"]
          convention := "Lead and lag gap acceptance of freeway lane-changing models, held over the whole lane change: 'such movement' is the move from l into m that begins at the observation at which drv.lane.leaving_into_adjacent_lane holds and lasts up to and including the first observation, from that one on, at which x's footprint no longer overlaps l (the move completed) or no longer overlaps m (the move abandoned) (rel.occupies); where the trace ends before such an observation, the move lasts to the end of the trace. At every observation of the move, (a) every road user of traffic other than the subject whose footprint overlaps m (rel.occupies) is clear of the subject along the subject's heading by at least the speed (kin.speed) of whichever of the two is behind times p.lane_change_headway: the longitudinal gap is the negative of rel.longitudinal_overlap ('negative for the gap between the projections'), so a road user abreast of the subject never leaves a safe gap, and which one is behind is read from rel.bearing's longitudinal component (positive: the other road user is ahead, the subject follows it; otherwise the other follows the subject); and (b) the subject's body is in contact (rel.contact) with no road user of traffic other than itself, whichever lane or region that road user occupies, a collision during the move being the plainest outcome of a move not made with safety. The bound grows with the follower's measured speed."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_223_1b
