/-
  NRS_484B_223_1b — NRS-484B-223-1b

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    v0 (boilerplate): 1.
    v1 (trigger): If a highway has two or more clearly marked lanes for traffic traveling in one direction
    v2 (subject): vehicles
    v3 (obligation): must: (b) Not be moved from that lane until the driver has given the appropriate turn signal and ascertained that
    v4 (standard): such movement can be made with safety

  Elements (span → atoms, derived):
    v1: atoms ['st.lane', 'st.lane_adjacency', 'st.lane_marking', 'rel.occupies'], derived []
    v2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    v3: atoms ['st.lane', 'st.lane_adjacency', 'rel.occupies', 'sig.turn_indicator', 'sig.hand_signal'], derived ['drv.lane.lane_departure_onset']

  Literals the text states (each written through its Units constructor):
    v1: 2 count — two

  How each span is written:
    v2: the binder class `ru_aggregate(ego, DEF-NRS-484A-320::vehicle)`.
    v1: `selection` — over lanes l1, l2 (quantifier kind `lane`, st.lane and the kinds refining
        it): rel_occupies(ego, l1); st_lane_adjacency count of l1 ≥ the literal two; l2 is l1's
        left (right) neighbour (st_lane_adjacency l1 left/right l2) and l1's marking on that side
        (st_lane_marking) is broken, solid, double_solid, solid_broken or dotted. The
        applicability is ∃ l1 ∃ l2 selection.
    v3: the obligation re-binds l1, l2 with the whole `selection` and, for every such pair, at an
        observation where drv_lane_lane_departure_onset(ego, l1, l2) holds, requires (a) and (b).
        (a) `signalSide`: sig_turn_indicator or sig_hand_signal showing the side on which l2
        neighbours l1. The search: the signal at the onset itself, or at the observation before
        it, `signalSinceBound` = signalSide since (no rise of rel_occupies(ego, l1) and no
        departure onset of ego from l1 into any lane l3), unless the stay in l1 begins at the onset.
        `since` carries the unobserved past as unknown, so a stay begun before the recording
        with no recorded signal is unknown, while an observed rise or an earlier onset ends the
        search (false). The value "at the observation before" is read through `rises`: where φ
        holds here, φ held before iff φ did not rise here; where φ fails here, φ held before iff
        ¬φ rose here (unknown at the first observation). No time, distance or recording start
        ends the search.
    v4: `safe` — every road user v other than ego with rel_occupies(v, l2) has
        rel_surface_gap(ego, v) ≥ p.lane_change_min_gap + p.lane_change_headway ×
        |kin_speed(ego) − kin_speed(v)|, at the onset.
  Choice the record left open (declared as a narrowing on v3): the previous departure onset that
  ends the search is itself the search's last observation, so a signal shown there counts, as a
  signal shown at the rise of the occupancy counts.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_223_1b

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pLaneChangeHeadway : Term := .param "p.lane_change_headway"
def pLaneChangeMinGap : Term := .param "p.lane_change_min_gap"

def zeroMetres : Term := .lit Q.zero .metre

/-- v1's literal "two", in unit count. -/
def twoLanes : Term := .lit (Units.ratio 2 1) .count

/-- The lane variables: `l1` the lane ego occupies and leaves, `l2` its neighbour, `l3` the
    target of an earlier departure from `l1`; `v` another road user. -/
def vL1 : Arg := .var "l1"
def vL2 : Arg := .var "l2"
def vL3 : Arg := .var "l3"
def vV : Arg := .var "v"

/-- rel.occupies: a road user's footprint overlaps a region. -/
def occ (x r : Arg) : Formula := .atom "rel_occupies" [x, r] []

/-- st.lane_adjacency: `l2` is `l1`'s neighbouring lane of the same direction on `side`. -/
def adj (side : String) : Formula := .atom "st_lane_adjacency" [vL1, .lit side, vL2] []

/-- st.lane_marking: the marking on `side` of `l1` is a painted line (broken, solid, double_solid,
    solid_broken or dotted; neither none nor curb). -/
def painted (side : String) : Formula :=
  .or (.atom "st_lane_marking" [vL1, .lit side, .lit "broken"] [])
    (.or (.atom "st_lane_marking" [vL1, .lit side, .lit "solid"] [])
      (.or (.atom "st_lane_marking" [vL1, .lit side, .lit "double_solid"] [])
        (.or (.atom "st_lane_marking" [vL1, .lit side, .lit "solid_broken"] [])
          (.atom "st_lane_marking" [vL1, .lit side, .lit "dotted"] []))))

/-- The whole selection of v1: ego occupies `l1`, `l1` counts at least two lanes in its
    direction, and `l2` is its left or right neighbour across a painted marking on that side. -/
def selection : Formula :=
  .and (occ vEgo vL1)
    (.and (.cmp (.measure "st_lane_adjacency" [vL1, .lit "count"]) .ge twoLanes)
      (.or (.and (adj "left") (painted "left"))
           (.and (adj "right") (painted "right"))))

/-- v3 "the appropriate turn signal": the indicator or the arm signal shows the side of `l2`. -/
def signalSide : Formula :=
  .or (.and (adj "left")
        (.or (.atom "sig_turn_indicator" [vEgo, .lit "left"] [])
             (.atom "sig_hand_signal" [vEgo, .lit "left"] [])))
      (.and (adj "right")
        (.or (.atom "sig_turn_indicator" [vEgo, .lit "right"] [])
             (.atom "sig_hand_signal" [vEgo, .lit "right"] [])))

/-- v3 "moved from that lane": the departure onset of ego from `l1` into `l2`. -/
def onset : Formula := .derived "drv_lane_lane_departure_onset" [vEgo, vL1, vL2] []

/-- The latest rise of ego's occupancy of `l1`: the start of its stay there. -/
def riseL1 : Formula := .rises (occ vEgo vL1)

/-- A departure onset of ego from `l1` into any neighbouring lane `l3`. -/
def anyOnset : Formula :=
  .existsRegion (.lit "lane") "l3"
    (.and (occ vEgo vL3) (.derived "drv_lane_lane_departure_onset" [vEgo, vL1, vL3] []))

/-- A signal at some observation up to here, no rise of the occupancy of `l1` and no departure
    onset from `l1` after it: the search that ends at either. -/
def signalSinceBound : Formula :=
  .since (.and (.not riseL1) (.not anyOnset)) signalSide

/-- `signalSinceBound` at the observation before: φ at the previous observation is, where φ holds
    here, that φ did not rise here, and where it fails here, that its negation rose here. -/
def signalSinceBoundBefore : Formula :=
  .or (.and signalSinceBound (.not (.rises signalSinceBound)))
      (.and (.not signalSinceBound) (.rises (.not signalSinceBound)))

/-- (a) Signal: at the onset itself, or at an observation before it back to the start of ego's
    stay in `l1` (unless that stay begins here) or to its previous departure onset from `l1`. -/
def signalGiven : Formula :=
  .or signalSide (.and (.not riseL1) signalSinceBoundBefore)

/-- (b) Safety (v4's operationalization): every other road user overlapping `l2` is separated
    from ego by a surface gap at least the standstill clearance plus the headway times the
    absolute difference of their speeds. -/
def safe : Formula :=
  .forallUser "v"
    (.implies (.and (.not (.same vV vEgo)) (occ vV vL2))
      (.cmp (.measure "rel_surface_gap" [vEgo, vV]) .ge
        (.add pLaneChangeMinGap
          (.mul pLaneChangeHeadway
            (.abs (.sub (.measure "kin_speed" [vEgo]) (.measure "kin_speed" [vV])))))))

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsEgo : Formula := .atom "ru_aggregate" [vEgo, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: v1 (trigger): If a highway has two or more clearly marked lanes for traffic traveling in one direction -/
def applicability : Formula :=
  .existsRegion (.lit "lane") "l1" (.existsRegion (.lit "lane") "l2" selection)

/-- Obligation: v3 (obligation): must: (b) Not be moved from that lane until the driver has given the appropriate turn signal and ascertained that; v4 (standard): such movement can be made with safety -/
def obligation : Formula :=
  .forallRegion (.lit "lane") "l1"
    (.forallRegion (.lit "lane") "l2"
      (.implies (.and selection onset) (.and signalGiven safe)))

def rule : Rule :=
  { id := "NRS_484B_223_1b"
    laws := ["NRS-484B-223-1b"]
    binders :=
      [ { name := "ego", cls := clsEgo } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "such movement can be made with safety"
          concepts := ["kin.speed", "rel.occupies", "rel.surface_gap", "st.lane"]
          params := ["p.lane_change_min_gap", "p.lane_change_headway"]
          convention := "Gap-acceptance convention for a lane change: at the onset, every other road user whose footprint overlaps the target lane is separated from the subject by a surface gap at least the standstill clearance plus the accepted time headway times the absolute difference of their speeds."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings :=
      [ { span := "v3"
          why := "The search for the signal that ends at ego's previous departure onset from the lane takes that onset's observation as its last one: a signal shown there counts, as one shown at the rise of ego's occupancy of the lane counts."
          kind := "reading" } ]
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_223_1b
