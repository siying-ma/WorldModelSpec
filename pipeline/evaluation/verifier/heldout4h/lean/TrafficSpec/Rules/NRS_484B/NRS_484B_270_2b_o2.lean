/-
  NRS_484B_270_2b_o2 — NRS-484B-270-2b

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
    B8 (obligation): pass to the left of the bicycle, electric bicycle or electric scooter
    B9 (standard): at a safe distance, which must be not less than 3 feet between any portion of the vehicle and the bicycle, electric bicycle or electric scooter
    B10 (sibling): and shall not move again to the right side of the highway until the vehicle is safely clear of the overtaken bicycle, electric bicycle or electric scooter.
    B12 (reference): Except as otherwise provided in NRS 484B.213 and 484B.217 [NRS-484B-213-1, NRS-484B-213-2a, NRS-484B-213-2b, NRS-484B-213-2c, NRS-484B-217-2]
    B13 (condition): when passing to the left of a bicycle, electric bicycle or electric scooter
    B14 (standard): at a safe distance of not less than 3 feet between any portion of the vehicle and the bicycle, electric bicycle or electric scooter
    B15 (permission): this paragraph authorizes the driver
    B16 (standard): if it is safe
    B17 (condition): to pass: (1) To the left of the center of the highway.
    B18 (condition): (2) In a no-passing zone.

  Elements (span → atoms, derived):
    B1: atoms [], derived ['drv.interaction.passes_alongside']
    B2: atoms ['ru.aggregate=DEF-NRS-484A-025::bicycle', 'ru.aggregate=DEF-NRS-484B-017::electric_bicycle', 'ru.aggregate=DEF-NRS-484B-018::electric_scooter'], derived []
    B3: atoms ['rel.same_direction'], derived ['drv.motion.at_rest']
    B4: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle'], derived []
    B7: atoms ['rel.occupies', 'st.lane', 'st.lane_adjacency'], derived []
    B8: atoms ['rel.bearing'], derived []
    B13: atoms ['rel.bearing', 'ru.aggregate=DEF-NRS-484A-025::bicycle', 'ru.aggregate=DEF-NRS-484B-017::electric_bicycle', 'ru.aggregate=DEF-NRS-484B-018::electric_scooter'], derived []
    B15: atoms [], derived ['drv.interaction.passes_alongside']
    B17: atoms ['rel.occupies', 'st.lane'], derived ['drv.motion.moves_against_carrier']
    B18: atoms ['dev.zone_sign', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []

  Compositions (span → node, as, map):
    B12: NRS_484B_213_1 as compliance map {'s': 's'}
    B12: NRS_484B_213_2a as compliance map {'s': 's'}
    B12: NRS_484B_213_2b as compliance map {'s': 's'}
    B12: NRS_484B_213_2c as compliance map {'s': 's'}
    B12: NRS_484B_217_2 as compliance map {'s': 's'}

  Literals the text states (each written through its Units constructor):
    B7: 1 count — one
    B9: 3 ft — 3 feet
    B14: 3 ft — 3 feet

  No magnitude below is this file's own: parameters name the reading, literals are the text's.

  How each is written:
    B4: class of s, ru_aggregate s DEF-NRS-484A-130::motor_vehicle.
    B1/B2/B3/B7 (`engaged b`): some road user b, not s (`same`), of one of the three rider
      aggregates (B2), not drv_motion_at_rest b and rel_same_direction s b (B3),
      drv_interaction_passes_alongside s b (B1), and B7: a lane L (existsRegion "lane") b occupies
      with st_lane_adjacency count = 1, or, b occupying no lane, a lane s occupies with count = 1.
    B8: rel_bearing s b "right" (b on s's right, so s passes on its left).
    B9/B14: rel_surface_gap s b (the distance) ≥ cond(kin_speed s × p.bicycle_passing_clearance_per_speed
      > 3 ft, that product, 3 ft): the larger of the two.
    Obligation: for every b with `engaged b`, B8 and B9; the b of the applicability re-selected whole.
    Case pass_rider_left_of_centre_or_in_no_passing_zone (permits, B15): `when` = some engaged b on s's
      right at the safe distance (B13, B14) with no road user w other than s and b approaching s
      within p.passing_completion_time to a closest-approach distance below p.conflict_clearance
      (B16), and s complying with the five B12 rules (`rule`, s ↦ s); `shown` = s occupies a lane it
      moves against (B17, drv_motion_moves_against_carrier) or occupies a travel region governed by
      a zone_sign of kind no_passing (B18). The case relieves nothing of the obligation.
    No choice beyond the record's was needed: no narrowing declared.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_270_2b_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pBicyclePassingClearancePerSpeed : Term := .param "p.bicycle_passing_clearance_per_speed"
def pConflictClearance : Term := .param "p.conflict_clearance"
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPassingCompletionTime : Term := .param "p.passing_completion_time"

def zeroMetres : Term := .lit Q.zero .metre

/-- B7, B9, B14: the text's literals. -/
def oneLane : Term := .lit (Q.ofInt 1) .count
def threeFeet : Term := .lit (Units.feet 3) .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-130::motor_vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-130::motor_vehicle"] []

/-- B2 / B13: road user `b` is a bicycle, an electric bicycle or an electric scooter. -/
def rider (b : String) : Formula :=
  .or (.atom "ru_aggregate" [.var b, .lit "DEF-NRS-484A-025::bicycle"] [])
    (.or (.atom "ru_aggregate" [.var b, .lit "DEF-NRS-484B-017::electric_bicycle"] [])
         (.atom "ru_aggregate" [.var b, .lit "DEF-NRS-484B-018::electric_scooter"] []))

/-- B7: the lane `b` occupies has one lane in its direction; where `b` occupies no lane, a lane
    `s` occupies has. -/
def oneLaneFor (b : String) : Formula :=
  .or
    (.existsRegion (.lit "lane") "L"
      (.and (.atom "rel_occupies" [.var b, .var "L"] [])
            (.cmp (.measure "st_lane_adjacency" [.var "L", .lit "count"]) .eq oneLane)))
    (.and
      (.not (.existsRegion (.lit "lane") "L" (.atom "rel_occupies" [.var b, .var "L"] [])))
      (.existsRegion (.lit "lane") "L"
        (.and (.atom "rel_occupies" [vS, .var "L"] [])
              (.cmp (.measure "st_lane_adjacency" [.var "L", .lit "count"]) .eq oneLane))))

/-- B1, B2, B3, B7: `b`, other than `s`, a rider proceeding in the same direction (moving, headings
    aligned), whom `s` passes alongside, on a road with one lane in that direction. -/
def engaged (b : String) : Formula :=
  .and (.not (.same (.var b) vS))
    (.and (rider b)
      (.and (.not (.derived "drv_motion_at_rest" [.var b] [pHaltSpeedTolerance]))
        (.and (.atom "rel_same_direction" [vS, .var b] [pFollowingHeadingTolerance])
          (.and (.derived "drv_interaction_passes_alongside" [vS, .var b]
                  [pFollowingHeadingTolerance, pHaltSpeedTolerance])
                (oneLaneFor b)))))

/-- B8: `b` lies on `s`'s right, so that `s` passes to its left. -/
def leftOf (b : String) : Formula := .atom "rel_bearing" [vS, .var b, .lit "right"] []

/-- B9 / B14: the surface gap is at least the larger of 3 feet and kin.speed s times the clearance
    per unit speed. -/
def speedClearance : Term := .mul (.measure "kin_speed" [vS]) pBicyclePassingClearancePerSpeed
def safeDistance (b : String) : Formula :=
  .cmp (.measure "rel_surface_gap" [vS, .var b]) .ge
    (.cond (.cmp speedClearance .gt threeFeet) speedClearance threeFeet)

/-- B16: no road user other than `s` and `b` approaches `s` within the pass's completion time to
    below the conflict clearance. -/
def safePass (b : String) : Formula :=
  .forallUser "w"
    (.implies (.and (.not (.same (.var "w") vS)) (.not (.same (.var "w") (.var b))))
      (.not (.and (.derived "prim_closest_approach_within" [vS, .var "w"] [pPassingCompletionTime])
                  (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "w"] [pPassingCompletionTime])
                        .lt pConflictClearance))))

/-- B12: s complies with NRS 484B.213 and 484B.217. -/
def compliesExcepted : Formula :=
  .and (.rule "NRS_484B_213_1" [("s", "s")])
    (.and (.rule "NRS_484B_213_2a" [("s", "s")])
      (.and (.rule "NRS_484B_213_2b" [("s", "s")])
        (.and (.rule "NRS_484B_213_2c" [("s", "s")])
              (.rule "NRS_484B_217_2" [("s", "s")]))))

/-- B17 / B18: the authorized act: s travels against the direction of a lane it occupies (left of
    the centre), or occupies a travel region a no_passing zone sign governs. -/
def passLeftOfCentreOrInZone : Formula :=
  .or
    (.existsRegion (.lit "lane") "L"
      (.and (.atom "rel_occupies" [vS, .var "L"] [])
            (.derived "drv_motion_moves_against_carrier" [vS, .var "L"]
              [pHaltSpeedTolerance, pFollowingHeadingTolerance])))
    (.existsRegion (.lit "travel_region") "R"
      (.and (.atom "rel_occupies" [vS, .var "R"] [])
            (.existsDevice (.lit "zone_sign") "d"
              (.and (.atom "dev_zone_sign_kind" [.var "d", .lit "no_passing"] [])
                    (.atom "dev_governs" [.var "d", .var "R"] [])))))

/-- B13, B14, B16, B12: the situation of the permits case. -/
def passCaseWhen : Formula :=
  .and
    (.existsUser "b"
      (.and (engaged "b") (.and (leftOf "b") (.and (safeDistance "b") (safePass "b")))))
    compliesExcepted

/-- Applicability: B1, B2, B3, B7 for some road user b. -/
def applicability : Formula := .existsUser "b" (engaged "b")

/-- Obligation: B8, B9 for every such b. -/
def obligation : Formula :=
  .forallUser "b" (.implies (engaged "b") (.and (leftOf "b") (safeDistance "b")))

def rule : Rule :=
  { id := "NRS_484B_270_2b_o2"
    laws := ["NRS-484B-270-2b"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases :=
      [ { name := "pass_rider_left_of_centre_or_in_no_passing_zone"
          kind := .permits
          shown := passLeftOfCentreOrInZone
          when := passCaseWhen } ]
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "at a safe distance, which must be not less than 3 feet"
          concepts := ["kin.speed", "rel.surface_gap"]
          params := ["p.bicycle_passing_clearance_per_speed"]
          convention := "speed-graded safe passing distance: the gap between the nearest points of the two bodies (rel.surface_gap s b, 'distance between the nearest points of two bodies', which is the distance 'between any portion of the vehicle and the bicycle') must be at least the larger of the stated 3 feet and s's speed (kin.speed s) times the clearance per unit speed, so that the distance grows with the speed at which the rider is passed"
          surrogate := false }
      , { standard := "at a safe distance of not less than 3 feet"
          concepts := ["kin.speed", "rel.surface_gap"]
          params := ["p.bicycle_passing_clearance_per_speed"]
          convention := "the same speed-graded safe passing distance as for B9: rel.surface_gap s b at least the larger of the stated 3 feet and kin.speed s times the clearance per unit speed"
          surrogate := false }
      , { standard := "if it is safe"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.passing_completion_time", "p.conflict_clearance"]
          convention := "passing sight-distance model: passing to the left of the centre or in a no-passing zone is safe where no road user other than s and b approaches s, within the time a pass needs to be completed, to below the conflict clearance (prim.closest_approach_within with horizon p.passing_completion_time and prim.closest_approach_distance below p.conflict_clearance)"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_270_2b_o2
