/-
  NRS_484B_270_2b_o3 — NRS-484B-270-2b

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    g1 (trigger): 2. When overtaking or passing
    g2 (trigger): a bicycle, an electric bicycle or an electric scooter
    g3 (trigger): proceeding in the same direction
    g4 (subject): the driver of a motor vehicle
    g5 (sibling): shall exercise
    g6 (sibling): due care
    g7 (boilerplate): and:
    g8 (condition): (b) If there is only one lane for traffic proceeding in the same direction
    g9 (sibling): pass to the left of the bicycle, electric bicycle or electric scooter
    g10 (sibling): at a safe distance, which must be not less than 3 feet between any portion of the vehicle and the bicycle, electric bicycle or electric scooter
    g11 (obligation): and shall not move again to the right side of the highway
    g12 (standard): until the vehicle is safely clear of the overtaken bicycle, electric bicycle or electric scooter
    g13 (sibling): Except as otherwise provided in NRS 484B.213 and 484B.217 [NRS-484B-213-1, NRS-484B-213-2a, NRS-484B-213-2b, NRS-484B-213-2c, NRS-484B-217-2]
    g14 (sibling): when passing to the left of a bicycle, electric bicycle or electric scooter
    g15 (sibling): at a safe distance of not less than 3 feet between any portion of the vehicle and the bicycle, electric bicycle or electric scooter
    g16 (sibling): this paragraph authorizes the driver
    g17 (sibling): if it is safe
    g18 (sibling): to pass: (1) To the left of the center of the highway
    g19 (sibling): (2) In a no-passing zone

  Elements (span → atoms, derived):
    g1: atoms [], derived ['drv.interaction.passes_alongside']
    g2: atoms ['ru.aggregate=DEF-NRS-484A-025::bicycle', 'ru.aggregate=DEF-NRS-484B-017::electric_bicycle', 'ru.aggregate=DEF-NRS-484B-018::electric_scooter'], derived []
    g3: atoms ['rel.same_direction'], derived ['drv.motion.at_rest']
    g4: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle'], derived []
    g8: atoms ['rel.occupies', 'st.lane', 'st.lane_adjacency'], derived []
    g11: atoms ['rel.occupies', 'st.lane'], derived ['drv.position.enters_region', 'drv.interaction.in_path_ahead']

  How each is written:
    g4: the class of s, ru_aggregate s "DEF-NRS-484A-130::motor_vehicle".
    g2: b (a road user bound by existsUser in the applicability, by forallUser in the obligation,
        b ≠ s) carries one of the three admitted aggregates (ru_aggregate, three literals, `or`).
    g3: b is not at rest (drv_motion_at_rest b, p.halt_speed_tolerance, negated) and
        rel_same_direction b s (p.following_heading_tolerance).
    g8: some lane l (st_lane l) that b's footprint overlaps (rel_occupies b l) has, for every lane
        l2, no left and no right neighbour of the same direction (st_lane_adjacency l left/right l2,
        both negated). "Count of lanes in its direction is one" is written as "no neighbour of
        the same direction on either side", because the count field could be compared with one
        only through a literal the node does not declare; Core decides the neighbour relation
        false on the left of ordinal 1 and on the right of ordinal = count, so a lane recorded as
        ordinal 1 of 1 reads as the only lane.
    g1: since(¬ wholly_behind(s, b), passes_alongside(s, b; p.following_heading_tolerance,
        p.halt_speed_tolerance)): the history runs back to the latest observation at which s
        passed alongside b, and is cut where s lay wholly behind b; before the recording is not
        counted.
    g11: the event: some lane r (st_lane r) that b's footprint overlaps (rel_occupies b r) that s
        enters here (drv_position_enters_region s r), or rises(drv_interaction_in_path_ahead b s).
    g12: the obligation, for every b selected as above (the whole selection is repeated):
        drv_interaction_wholly_behind b s and rel_surface_gap(s, b) (the distance, read without a
        component) ≥ kin_speed(b) × p.overtaking_reentry_headway.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_270_2b_o3

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pOvertakingReentryHeadway : Term := .param "p.overtaking_reentry_headway"

def zeroMetres : Term := .lit Q.zero .metre

/-- The overtaken road user, a quantifier variable (applicability and obligation each bind it). -/
def vB : Arg := .var "b"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-130::motor_vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-130::motor_vehicle"] []

/-- g2: b is of the bicycle, electric bicycle or electric scooter aggregate. -/
def riderClass : Formula :=
  .or (.atom "ru_aggregate" [vB, .lit "DEF-NRS-484A-025::bicycle"] [])
    (.or (.atom "ru_aggregate" [vB, .lit "DEF-NRS-484B-017::electric_bicycle"] [])
         (.atom "ru_aggregate" [vB, .lit "DEF-NRS-484B-018::electric_scooter"] []))

/-- g3: b proceeds (not at rest) in the same direction as s. -/
def proceedingSameWay : Formula :=
  .and (.not (.derived "drv_motion_at_rest" [vB] [pHaltSpeedTolerance]))
       (.atom "rel_same_direction" [vB, vS] [pFollowingHeadingTolerance])

/-- g8: b's footprint is on a lane that has no neighbouring lane of the same direction on either
    side (st.lane_adjacency): the only lane for traffic proceeding in its direction. -/
def onlyLane : Formula :=
  .existsRegion (.lit "lane") "l"
    (.and (.atom "st_lane" [.var "l"] [])
      (.and (.atom "rel_occupies" [vB, .var "l"] [])
        (.forallRegion (.lit "lane") "l2"
          (.and (.not (.atom "st_lane_adjacency" [.var "l", .lit "left", .var "l2"] []))
                (.not (.atom "st_lane_adjacency" [.var "l", .lit "right", .var "l2"] []))))))

/-- g1: s passed alongside b at some observation since which s has at no observation lain
    wholly behind b (the latest such passing bounds the history). -/
def overtook : Formula :=
  .since (.not (.derived "drv_interaction_wholly_behind" [vS, vB] []))
         (.derived "drv_interaction_passes_alongside" [vS, vB]
            [pFollowingHeadingTolerance, pHaltSpeedTolerance])

/-- g11: s moves again to the right side here: its footprint enters a lane b's footprint
    overlaps, or b's path ahead comes to hold s. -/
def movesBackRight : Formula :=
  .or (.existsRegion (.lit "lane") "r"
         (.and (.atom "st_lane" [.var "r"] [])
           (.and (.atom "rel_occupies" [vB, .var "r"] [])
                 (.derived "drv_position_enters_region" [vS, .var "r"] []))))
      (.rises (.derived "drv_interaction_in_path_ahead" [vB, vS] []))

/-- The whole selection of the overtaken rider b at the judged event. -/
def overtakenRider : Formula :=
  .and (.not (.same vB vS))
    (.and riderClass
      (.and proceedingSameWay
        (.and onlyLane
          (.and overtook movesBackRight))))

/-- g12 (operationalization): s is safely clear of b: b lies wholly behind s along s's heading
    and the surface gap is at least b's speed times the re-entry headway. -/
def safelyClear : Formula :=
  .and (.derived "drv_interaction_wholly_behind" [vB, vS] [])
       (.cmp (.measure "rel_surface_gap" [vS, vB]) .ge
             (.mul (.measure "kin_speed" [vB]) pOvertakingReentryHeadway))

/-- Applicability: g1 (trigger): 2. When overtaking or passing; g2 (trigger): a bicycle, an electric bicycle or an electric scooter; g3 (trigger): proceeding in the same direction; g8 (condition): (b) If there is only one lane for traffic proceeding in the same direction -/
def applicability : Formula := .existsUser "b" overtakenRider

/-- Obligation: g11 (obligation): and shall not move again to the right side of the highway; g12 (standard): until the vehicle is safely clear of the overtaken bicycle, electric bicycle or electric scooter -/
def obligation : Formula := .forallUser "b" (.implies overtakenRider safelyClear)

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
      [ { standard := "until the vehicle is safely clear of the overtaken"
          concepts := ["drv.interaction.wholly_behind", "kin.speed", "rel.surface_gap"]
          params := ["p.overtaking_reentry_headway"]
          convention := "overtaking re-entry headway: s is safely clear of the rider where b lies wholly behind s along s's heading (drv.interaction.wholly_behind of b and s) and the surface gap between them is at least b's speed times p.overtaking_reentry_headway, the gap a re-entering vehicle leaves behind it"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_270_2b_o3
