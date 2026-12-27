/-
  NRS_484B_270_2a_o2 — NRS-484B-270-2a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    A1 (trigger): 2. When overtaking or passing
    A2 (trigger): a bicycle, an electric bicycle or an electric scooter
    A3 (trigger): proceeding in the same direction
    A4 (subject): the driver of a motor vehicle
    A5 (sibling): shall exercise due care
    A6 (boilerplate): and
    A7 (condition): (a) If there is more than one lane for traffic proceeding in the same direction
    A8 (obligation): move the vehicle to the lane to the immediate left
    A9 (condition): if the lane is available
    A10 (standard): and moving into the lane is reasonably safe
    A11 (boilerplate): or

  Elements (span → atoms, derived):
    A1: atoms [], derived ['drv.interaction.passes_alongside']
    A2: atoms ['ru.aggregate=DEF-NRS-484A-025::bicycle', 'ru.aggregate=DEF-NRS-484B-017::electric_bicycle', 'ru.aggregate=DEF-NRS-484B-018::electric_scooter'], derived []
    A3: atoms ['rel.same_direction'], derived ['drv.motion.at_rest']
    A4: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle'], derived []
    A7: atoms ['rel.occupies', 'st.lane', 'st.lane_adjacency'], derived []
    A8: atoms ['rel.occupies', 'st.lane', 'st.lane_adjacency'], derived []
    A9: atoms ['st.lane_adjacency', 'rel.occupies', 'st.lane', 'rel.longitudinal_overlap'], derived []

  Literals the text states (each written through its Units constructor):
    A7: 1 count — one

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_270_2a_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pLaneChangeCriticalGap : Term := .param "p.lane_change_critical_gap"

def zeroMetres : Term := .lit Q.zero .metre

/-- The literal of A7: "more than one" lane, the count compared with it. -/
def oneLane : Term := .lit (Q.ofInt 1) .count

/-
  How each span is written.
    A4: the class of `s` is `ru_aggregate s DEF-NRS-484A-130::motor_vehicle`.
    A2: the road user `b` overtaken carries one of the three admitted aggregates (a disjunction).
    A3: `b` proceeding: `not drv_motion_at_rest b` (p.halt_speed_tolerance); in the same direction:
        `rel_same_direction s b` (p.following_heading_tolerance).
    A1: `drv_interaction_passes_alongside s b` (p.following_heading_tolerance, p.halt_speed_tolerance).
    A7: `b` occupies a lane `L` (`rel_occupies b L`, a region of kind `lane`) whose count of lanes
        in its direction (`st_lane_adjacency L count`) is greater than the literal one.
    A9: `L` has a left neighbour `Ll` (`st_lane_adjacency L left Ll`, `Ll` a lane), and no road user
        `o` other than `s` occupying `Ll` has `rel_longitudinal_overlap s o` above zero.
    A10: no road user `o` other than `s` occupying `Ll` has `rel_surface_gap s o` (the distance)
        below `kin_speed s * p.lane_change_critical_gap`.
    A8: for every such `b` and `L`, `s` does not occupy `L` (the record's reading).
  The obligation restates the whole selection of `b`, `L` and `Ll` (rule 3c), so the lane it
  forbids is the lane the applicability selected.
-/

/-- `b` is one of the aggregates of A2. -/
def riderClass (b : Arg) : Formula :=
  .or (.atom "ru_aggregate" [b, .lit "DEF-NRS-484A-025::bicycle"] [])
    (.or (.atom "ru_aggregate" [b, .lit "DEF-NRS-484B-017::electric_bicycle"] [])
         (.atom "ru_aggregate" [b, .lit "DEF-NRS-484B-018::electric_scooter"] []))

/-- A9: no road user other than `s` occupying `Ll` lies side by side with `s`. -/
def available (ll : Arg) : Formula :=
  .forallUser "o"
    (.implies (.and (.not (.same (.var "o") vS)) (.atom "rel_occupies" [.var "o", ll] []))
      (.cmp (.measure "rel_longitudinal_overlap" [vS, .var "o"]) .le zeroMetres))

/-- A10: no road user other than `s` occupying `Ll` is nearer `s` than `s` covers in the critical gap. -/
def reasonablySafe (ll : Arg) : Formula :=
  .forallUser "o"
    (.implies (.and (.not (.same (.var "o") vS)) (.atom "rel_occupies" [.var "o", ll] []))
      (.cmp (.measure "rel_surface_gap" [vS, .var "o"]) .ge
        (.mul (.measure "kin_speed" [vS]) pLaneChangeCriticalGap)))

/-- A1, A2, A3: `s` passes the rider `b`, moving the same way. -/
def passingRider (b : Arg) : Formula :=
  .and (.not (.same b vS))
    (.and (riderClass b)
      (.and (.not (.derived "drv_motion_at_rest" [b] [pHaltSpeedTolerance]))
        (.and (.atom "rel_same_direction" [vS, b] [pFollowingHeadingTolerance])
          (.derived "drv_interaction_passes_alongside" [vS, b]
            [pFollowingHeadingTolerance, pHaltSpeedTolerance]))))

/-- A7, A9, A10: the rider's lane `L`, of more than one lane in its direction, whose left
    neighbour `Ll` is available and safe to move into. -/
def riderLane (b l : Arg) : Formula :=
  .and (.atom "rel_occupies" [b, l] [])
    (.and (.cmp (.measure "st_lane_adjacency" [l, .lit "count"]) .gt oneLane)
      (.existsRegion (.lit "lane") "Ll"
        (.and (.atom "st_lane_adjacency" [l, .lit "left", .var "Ll"] [])
          (.and (available (.var "Ll")) (reasonablySafe (.var "Ll"))))))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-130::motor_vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-130::motor_vehicle"] []

/-- Applicability: A1 (trigger): 2. When overtaking or passing; A2 (trigger): a bicycle, an electric bicycle or an electric scooter; A3 (trigger): proceeding in the same direction; A7 (condition): (a) If there is more than one lane for traffic proceeding in the same direction; A9 (condition): if the lane is available -/
def applicability : Formula :=
  .existsUser "b"
    (.and (passingRider (.var "b"))
      (.existsRegion (.lit "lane") "L" (riderLane (.var "b") (.var "L"))))

/-- Obligation: A8 (obligation): move the vehicle to the lane to the immediate left; A10 (standard): and moving into the lane is reasonably safe -/
def obligation : Formula :=
  .forallUser "b"
    (.forallRegion (.lit "lane") "L"
      (.implies (.and (passingRider (.var "b")) (riderLane (.var "b") (.var "L")))
        (.not (.atom "rel_occupies" [vS, .var "L"] []))))

def rule : Rule :=
  { id := "NRS_484B_270_2a_o2"
    laws := ["NRS-484B-270-2a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "reasonably safe"
          concepts := ["kin.speed", "rel.occupies", "rel.surface_gap", "st.lane"]
          params := ["p.lane_change_critical_gap"]
          convention := "lane-change gap acceptance: moving into Ll is reasonably safe where no road user whose footprint overlaps Ll has a surface gap to s (rel.surface_gap) shorter than s's speed (kin.speed) times the critical time gap"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_270_2a_o2
