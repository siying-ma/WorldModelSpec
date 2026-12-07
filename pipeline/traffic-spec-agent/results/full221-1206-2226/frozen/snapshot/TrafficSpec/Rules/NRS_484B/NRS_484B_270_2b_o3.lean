/-
  NRS_484B_270_2b_o3 — NRS-484B-270-2b

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    B1 (trigger): 2. When overtaking or passing
    B2 (trigger): a bicycle, an electric bicycle or an electric scooter
    B3 (trigger): proceeding in the same direction
    B4 (subject): the driver of a motor vehicle
    B5 (sibling): shall exercise due care
    B6 (boilerplate): and
    B7 (condition): (b) If there is only one lane for traffic proceeding in the same direction
    B8 (sibling): pass to the left of the bicycle, electric bicycle or electric scooter at a safe distance, which must be not less than 3 feet between any portion of the vehicle and the bicycle, electric bicycle or electric scooter
    B10 (obligation): and shall not move again to the right side of the highway
    B11 (standard): until the vehicle is safely clear of the overtaken bicycle, electric bicycle or electric scooter.
    B12 (sibling): Except as otherwise provided in NRS 484B.213 and 484B.217 [NRS-484B-213-1, NRS-484B-213-2a, NRS-484B-213-2b, NRS-484B-213-2c, NRS-484B-217-2], when passing to the left of a bicycle, electric bicycle or electric scooter at a safe distance of not less than 3 feet between any portion of the vehicle and the bicycle, electric bicycle or electric scooter, this paragraph authorizes the driver, if it is safe, to pass: (1) To the left of the center of the highway. (2) In a no-passing zone.

  Elements (span → atoms, derived):
    B1: atoms [], derived ['drv.interaction.passes_from_behind', 'drv.interaction.wholly_behind']
    B2: atoms ['ru.aggregate=DEF-NRS-484A-025::bicycle', 'ru.aggregate=DEF-NRS-484B-017::electric_bicycle', 'ru.aggregate=DEF-NRS-484B-018::electric_scooter'], derived []
    B3: atoms ['rel.same_direction'], derived ['drv.motion.at_rest']
    B4: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle'], derived []
    B7: atoms ['rel.occupies', 'st.lane', 'st.lane_adjacency'], derived []
    B10: atoms ['rel.occupies', 'st.lane'], derived ['drv.position.enters_region', 'drv.interaction.in_path_ahead']

  How each is written:
    B4: the class of s is `ru_aggregate s "DEF-NRS-484A-130::motor_vehicle"`.
    B2: a road user b, not s, of one of the three admitted aggregates (three `ru_aggregate` leaves
        joined by `or`).
    B3: `rel_same_direction s b` with p.following_heading_tolerance, and b proceeding:
        `not (drv_motion_at_rest b)` with p.halt_speed_tolerance.
    B1: s has overtaken b: `since (drv_interaction_wholly_behind b s)
        (drv_interaction_passes_from_behind s b)` with p.following_heading_tolerance — the pass
        happened at the judged or an earlier observation and b has lain wholly behind s since.
    B7: a lane L (quantifier over kind `lane`, st.lane) that b occupies (`rel_occupies b L`) whose
        count of lanes in its direction (`st_lane_adjacency L count`) equals the literal one.
    B11: not yet safely clear: `rel_surface_gap s b` (the distance, no component) below
        `kin_speed b` times p.overtaking_reentry_headway (the node's operationalization).
    B10: s does not enter L (`drv_position_enters_region s L`) and does not lie in b's path ahead
        (`drv_interaction_in_path_ahead b s`: s in front of b within b's swept width).
    Selection (rule 3c): the obligation quantifies again over every road user b and every lane L
    with the whole selection of the applicability, and requires the duty for each.

  Literals the text states (each written through its Units constructor):
    B7: 1 count — one

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
  No reading beyond the record's own narrowings was chosen.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_270_2b_o3

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"
/-- The overtaken rider and the lane it occupies (quantifier variables). -/
def vB : Arg := .var "b"
def vL : Arg := .var "L"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pOvertakingReentryHeadway : Term := .param "p.overtaking_reentry_headway"

def zeroMetres : Term := .lit Q.zero .metre

/-- B7: the literal one (count). -/
def oneLane : Term := .lit (Units.ratio 1 1) .count

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-130::motor_vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-130::motor_vehicle"] []

/-- B2: b is a bicycle, an electric bicycle or an electric scooter. -/
def riderClass : Formula :=
  .or (.atom "ru_aggregate" [vB, .lit "DEF-NRS-484A-025::bicycle"] [])
    (.or (.atom "ru_aggregate" [vB, .lit "DEF-NRS-484B-017::electric_bicycle"] [])
         (.atom "ru_aggregate" [vB, .lit "DEF-NRS-484B-018::electric_scooter"] []))

/-- B3: b proceeds in the same direction as s. -/
def proceedingSameDirection : Formula :=
  .and (.not (.derived "drv_motion_at_rest" [vB] [pHaltSpeedTolerance]))
       (.atom "rel_same_direction" [vS, vB] [pFollowingHeadingTolerance])

/-- B1: s has overtaken b — passed it from behind, b wholly behind s ever since. -/
def overtaken : Formula :=
  .since (.derived "drv_interaction_wholly_behind" [vB, vS] [])
         (.derived "drv_interaction_passes_from_behind" [vS, vB] [pFollowingHeadingTolerance])

/-- B1–B3: the selection of the overtaken rider b. -/
def selRider : Formula :=
  .and (.not (.same vB vS))
    (.and riderClass (.and proceedingSameDirection overtaken))

/-- B7: L is a lane b occupies, the only lane in its direction. -/
def selLane : Formula :=
  .and (.atom "rel_occupies" [vB, vL] [])
       (.cmp (.measure "st_lane_adjacency" [vL, .lit "count"]) .eq oneLane)

/-- B11: s is not yet safely clear of b. -/
def notSafelyClear : Formula :=
  .cmp (.measure "rel_surface_gap" [vS, vB]) .lt
       (.mul (.measure "kin_speed" [vB]) pOvertakingReentryHeadway)

/-- B10: s moves back to the rider's side: enters L or lies in b's path ahead. -/
def movesBack : Formula :=
  .or (.derived "drv_position_enters_region" [vS, vL] [])
      (.derived "drv_interaction_in_path_ahead" [vB, vS] [])

/-- Applicability: B1 (trigger): 2. When overtaking or passing; B2 (trigger): a bicycle, an electric bicycle or an electric scooter; B3 (trigger): proceeding in the same direction; B7 (condition): (b) If there is only one lane for traffic proceeding in the same direction -/
def applicability : Formula :=
  .existsUser "b" (.and selRider (.existsRegion (.lit "lane") "L" selLane))

/-- Obligation: B10 (obligation): and shall not move again to the right side of the highway; B11 (standard): until the vehicle is safely clear of the overtaken bicycle, electric bicycle or electric scooter. -/
def obligation : Formula :=
  .forallUser "b" (.implies selRider
    (.forallRegion (.lit "lane") "L" (.implies selLane
      (.implies notSafelyClear (.not movesBack)))))

def rule : Rule :=
  { id := "NRS_484B_270_2b_o3"
    laws := ["NRS-484B-270-2b"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "safely clear"
          concepts := ["kin.speed", "rel.surface_gap"]
          params := ["p.overtaking_reentry_headway"]
          convention := "re-entry headway of an overtaking manoeuvre: the overtaking vehicle is safely clear of the overtaken rider where the gap between their bodies (rel.surface_gap s b) is at least the rider's speed (kin.speed b) times the re-entry headway, the time the rider needs to cover the gap left behind the returning vehicle"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_270_2b_o3
