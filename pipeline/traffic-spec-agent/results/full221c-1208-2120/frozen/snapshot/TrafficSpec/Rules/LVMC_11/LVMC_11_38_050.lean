/-
  LVMC_11_38_050 — LVMC-11-38-050

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    g1 (subject): No driver of a motorcycle
    g2 (subject): or motor scooter
    g3 (obligation): shall pass other vehicles
    g4 (condition): in between lanes of traffic traveling in the same direction
    g5 (exception): authorized emergency vehicles excepted

  Elements (span → atoms, derived):
    g1: atoms ['ru.aggregate=DEF-NRS-484A-135::motorcycle'], derived []
    g2: atoms ['ru.moped'], derived []
    g3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived ['drv.interaction.passes_alongside']
    g4: atoms ['rel.occupies', 'st.lane', 'st.lane_adjacency', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived []
    g5: atoms ['ru.aggregate=DEF-NRS-484A-020::authorized_emergency_vehicle'], derived []

  How each span is written:
    g1, g2 — the class of `s`: `ru_aggregate s DEF-NRS-484A-135::motorcycle` or `ru_moped s`.
    g5 (lifts_duty) — the applicability: `s` is not of DEF-NRS-484A-020::authorized_emergency_vehicle.
    g3, g4 — the obligation, as the record states it: there is no road user `b` other than `s`, of
      DEF-NRS-484A-320::vehicle and DEF-NRS-484A-285::traffic, and no two lanes `l1`, `l2`
      (quantified over kind `lane`, st.lane) with `l2` the same-direction neighbour of `l1`
      (`st_lane_adjacency l1 left l2`), such that `s` occupies both, `b` occupies `l1` or `l2`, and
      `s` passes alongside `b` (drv.interaction.passes_alongside with p.following_heading_tolerance
      and p.halt_speed_tolerance). Both lane variables range over every lane, so the one side named
      in the adjacency leaf covers either order of the pair: the pair "neighbours of the same
      direction" is unordered, and naming the left side of `l1` is no narrowing.
  No choice beyond the record's own narrowings was made.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_38_050

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The quantified road user passed and the two lanes. -/
def vB : Arg := .var "b"
def vL1 : Arg := .var "l1"
def vL2 : Arg := .var "l2"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-135::motorcycle, ru.moped -/
def clsS : Formula :=
  .or (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-135::motorcycle"] [])
      (.atom "ru_moped" [vS] [])

/-- Applicability: g5 (exception, lifts_duty: negated): authorized emergency vehicles excepted. -/
def applicability : Formula :=
  .not (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-020::authorized_emergency_vehicle"] [])

/-- g4: `s` rides in between two same-direction neighbouring lanes, its footprint over both, and
    `b` is traffic in one of them. -/
def betweenLanes : Formula :=
  .existsRegion (.lit "lane") "l1"
    (.existsRegion (.lit "lane") "l2"
      (.and (.atom "st_lane_adjacency" [vL1, .lit "left", vL2] [])
        (.and (.atom "rel_occupies" [vS, vL1] [])
          (.and (.atom "rel_occupies" [vS, vL2] [])
            (.or (.atom "rel_occupies" [vB, vL1] [])
                 (.atom "rel_occupies" [vB, vL2] []))))))

/-- Obligation: g3 (obligation): shall pass other vehicles; g4 (condition): in between lanes of
    traffic traveling in the same direction. -/
def obligation : Formula :=
  .not (.existsUser "b"
    (.and (.not (.same vS vB))
      (.and (.atom "ru_aggregate" [vB, .lit "DEF-NRS-484A-320::vehicle"] [])
        (.and (.atom "ru_aggregate" [vB, .lit "DEF-NRS-484A-285::traffic"] [])
          (.and betweenLanes
            (.derived "drv_interaction_passes_alongside" [vS, vB]
              [pFollowingHeadingTolerance, pHaltSpeedTolerance]))))))

def rule : Rule :=
  { id := "LVMC_11_38_050"
    laws := ["LVMC-11-38-050"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_38_050
