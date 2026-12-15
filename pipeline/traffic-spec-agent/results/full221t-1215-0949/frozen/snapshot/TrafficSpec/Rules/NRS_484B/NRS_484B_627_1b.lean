/-
  NRS_484B_627_1b — NRS-484B-627-1b

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): 1. If any driver or operator of a motor vehicle
    s2 (trigger): drives or operates a motor vehicle
    s3 (standard): at a speed so slow as to impede the forward movement
    s4 (trigger): of traffic proceeding immediately behind the driver or operator,
    s5 (subject): the driver or operator shall:
    s6 (condition): (b) If the highway has two or more clearly marked lanes for traffic traveling in the direction in which the driver or operator is traveling,
    s7 (obligation): drive in the extreme right-hand lane
    s8 (standard): except when necessary
    s9 (exception): to pass other slowly moving vehicles;
    s10 (boilerplate): or

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle'], derived []
    s2: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle'], derived ['drv.motion.at_rest']
    s4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic'], derived ['drv.interaction.follows', 'drv.motion.at_rest']
    s5: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle'], derived []
    s6: atoms ['rel.occupies', 'st.lane', 'st.highway', 'st.on_way', 'st.lane_adjacency', 'st.lane_direction', 'st.lane_marking', 'kin.heading'], derived []
    s7: atoms ['rel.occupies', 'st.lane', 'st.lane_adjacency'], derived []
    s9: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived ['drv.interaction.passes_alongside', 'drv.motion.at_rest']

  Literals the text states (each written through its Units constructor):
    s6: 2 count — two

  No magnitude below is this file's own: parameters name the reading, literals are the text's.

  HOW EACH SPAN IS WRITTEN
    s1, s5 (subject): the class of `s` is `ru_aggregate s "DEF-NRS-484A-130::motor_vehicle"`.
    s2 (trigger): `s` moving, `¬ drv_motion_at_rest(s, p.halt_speed_tolerance)`.
    s4 (trigger) with s3 (standard, follower half): some road user `t`, not `s`, of
      `DEF-NRS-484A-285::traffic`, moving (`¬ drv_motion_at_rest(t)`), with
      `drv_interaction_follows(t, s, p.following_heading_tolerance)` and
      `rel_surface_gap(t, s) ≤ kin_speed(t) · p.following_time_headway_dry`.
    s6 (condition): a highway `h` (`st_highway`) and a lane `l` (`st_lane`) that `s` occupies
      (`rel_occupies`), lying on `h` (`st_on_way`), whose `st_lane_direction` is aligned with
      `kin_heading(s)` (dot product ≥ p.following_heading_tolerance), whose count of lanes in that
      direction (`st_lane_adjacency` count) is ≥ the literal two, and which is clearly marked: on a
      side (left or right) where `st_lane_adjacency` records a neighbour lane, `st_lane_marking`
      of that side is broken, solid, double_solid, solid_broken or dotted.
    s3 (standard, speed half): in the applicability, on the lane `l` selected: some
      `dev_speed_limit_sign` `d` of kind maximum (`dev_speed_limit_sign_kind`) governing `l`
      (`dev_governs`), in effect by the beacon reading (see narrowing s3), with
      `kin_speed(s) < value(d) − p.impeding_speed_margin`. It is a condition on the subject's
      speed, the lane serving only to find the limit, so it is not restated in the obligation.
    s7 (obligation): for every highway `h` and lane `l` selected as in s6 (the whole selection
      of s6 written again: the lane `s` occupies, on `h`, of its direction, one of two or more,
      clearly marked), `s` occupies a lane `r` on `h`
      of that direction whose `st_lane_adjacency` ordinal equals its count, and every lane `o` on
      `h` of that direction that `s` occupies has ordinal equal to count (it overlaps no other
      lane of that direction). Universal over the selected lanes, so a subject on two selected
      lanes owes the duty on each.
    s8/s9 (standard; exception, meets_duty): beside the duty (`.or`), some road user `v`, not
      `s`, of `DEF-NRS-484A-320::vehicle`, moving, with
      `drv_interaction_passes_alongside(s, v, p.following_heading_tolerance,
      p.halt_speed_tolerance)` at some observation within p.pass_manoeuvre_time behind
      (`onceWithin`) or ahead (`within`) of the judged one.

  CHOICES THE RECORD LEFT OPEN
    s3 "in effect by the beacon reading": a maximum sign is read in effect unless a speed limit
      beacon (`dev_speed_limit_beacon`) governing the same lane is observed not flashing; where no
      beacon governs the lane, the posted limit is in effect (declared as a narrowing on s3).
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_627_1b

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pFollowingTimeHeadwayDry : Term := .param "p.following_time_headway_dry"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pImpedingSpeedMargin : Term := .param "p.impeding_speed_margin"
def pPassManoeuvreTime : Term := .param "p.pass_manoeuvre_time"

def zeroMetres : Term := .lit Q.zero .metre

/-- The literal two of s6 (count). -/
def two : Term := .lit (Units.ratio 2 1) .count

/-- A conjunction of a list of formulas. -/
def allOf : List Formula → Formula
  | [] => .tt
  | [φ] => φ
  | φ :: rest => .and φ (allOf rest)

/-- A disjunction of a list of formulas. -/
def anyOf : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (anyOf rest)

/-- Road user `x` at rest (drv.motion.at_rest, p.halt_speed_tolerance). -/
def atRest (x : String) : Formula := .derived "drv_motion_at_rest" [.var x] [pHaltSpeedTolerance]

/-- Lane `r`'s designated direction aligned with the subject's heading (dot product at least
    p.following_heading_tolerance). -/
def aligned (r : String) : Formula :=
  .cmp (.add (.mul (.measure "st_lane_direction" [.var r, .lit "x"]) (.measure "kin_heading" [vS, .lit "x"]))
             (.mul (.measure "st_lane_direction" [.var r, .lit "y"]) (.measure "kin_heading" [vS, .lit "y"])))
       .ge pFollowingHeadingTolerance

/-- The marking types read as a clear marking. -/
def clearTypes : List String := ["broken", "solid", "double_solid", "solid_broken", "dotted"]

/-- Lane `r` is clearly marked on `side`, the side it shares with a neighbour `n` of its direction. -/
def markedSide (r side n : String) : Formula :=
  .existsRegion (.lit "lane") n
    (.and (.atom "st_lane_adjacency" [.var r, .lit side, .var n] [])
          (anyOf (clearTypes.map fun ty => .atom "st_lane_marking" [.var r, .lit side, .lit ty] [])))

/-- s6 "clearly marked": a clear marking on a side lane `r` shares with a neighbour. -/
def clearlyMarked (r : String) : Formula :=
  .or (markedSide r "left" "nl") (markedSide r "right" "nr")

/-- s3, beacon reading: no speed limit beacon governing lane `r` is dark. -/
def beaconInEffect (r : String) : Formula :=
  .forallDevice (.lit "speed_limit_beacon") "b"
    (.implies (.and (.atom "dev_speed_limit_beacon" [.var "b"] [])
                    (.atom "dev_governs" [.var "b", .var r] []))
              (.atom "dev_speed_limit_beacon_flashing" [.var "b"] []))

/-- s3, speed half: the subject's speed below a maximum limit in effect governing lane `r`, less
    p.impeding_speed_margin. -/
def slowOn (r : String) : Formula :=
  .existsDevice (.lit "speed_limit_sign") "d"
    (allOf
      [ .atom "dev_speed_limit_sign" [.var "d"] []
      , .atom "dev_speed_limit_sign_kind" [.var "d", .lit "maximum"] []
      , .atom "dev_governs" [.var "d", .var r] []
      , beaconInEffect r
      , .cmp (.measure "kin_speed" [vS]) .lt
             (.sub (.measure "dev_speed_limit_sign_value" [.var "d"]) pImpedingSpeedMargin) ])

/-- The selection of the lane `l` on highway `h` (s6): the lane the subject occupies on the
    highway, of its direction, one of two or more, clearly marked. -/
def laneSel (l h : String) : Formula :=
  allOf
    [ .atom "st_highway" [.var h] []
    , .atom "st_lane" [.var l] []
    , .atom "rel_occupies" [vS, .var l] []
    , .atom "st_on_way" [.var l, .var h] []
    , aligned l
    , .cmp (.measure "st_lane_adjacency" [.var l, .lit "count"]) .ge two
    , clearlyMarked l ]

/-- s4 with s3's follower half: a moving traffic road user following the subject within the headway. -/
def follower : Formula :=
  .existsUser "t"
    (allOf
      [ .not (.same (.var "t") vS)
      , .atom "ru_aggregate" [.var "t", .lit "DEF-NRS-484A-285::traffic"] []
      , .not (atRest "t")
      , .derived "drv_interaction_follows" [.var "t", vS] [pFollowingHeadingTolerance]
      , .cmp (.measure "rel_surface_gap" [.var "t", vS]) .le
             (.mul (.measure "kin_speed" [.var "t"]) pFollowingTimeHeadwayDry) ])

/-- A lane `r` on highway `h` of the subject's direction that the subject occupies. -/
def ownLaneOn (r h : String) : Formula :=
  allOf
    [ .atom "st_lane" [.var r] []
    , .atom "rel_occupies" [vS, .var r] []
    , .atom "st_on_way" [.var r, .var h] []
    , aligned r ]

/-- Lane `r` is the extreme right-hand lane: its ordinal equals its count. -/
def extremeRight (r : String) : Formula :=
  .cmp (.measure "st_lane_adjacency" [.var r, .lit "ordinal"]) .eq
       (.measure "st_lane_adjacency" [.var r, .lit "count"])

/-- s7: the subject in the extreme right-hand lane of that direction on `h`, and in no other. -/
def inRightLane (h : String) : Formula :=
  .and (.existsRegion (.lit "lane") "r" (.and (ownLaneOn "r" h) (extremeRight "r")))
       (.forallRegion (.lit "lane") "o" (.implies (ownLaneOn "o" h) (extremeRight "o")))

/-- s9: the subject passes alongside a moving vehicle `v`. -/
def passing : Formula :=
  .existsUser "v"
    (allOf
      [ .not (.same (.var "v") vS)
      , .atom "ru_aggregate" [.var "v", .lit "DEF-NRS-484A-320::vehicle"] []
      , .not (atRest "v")
      , .derived "drv_interaction_passes_alongside" [vS, .var "v"]
          [pFollowingHeadingTolerance, pHaltSpeedTolerance] ])

/-- s8: passing at some observation within p.pass_manoeuvre_time behind or ahead. -/
def necessaryToPass : Formula :=
  .or (.onceWithin .time pPassManoeuvreTime "s" passing)
      (.within .time pPassManoeuvreTime "s" passing)

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-130::motor_vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-130::motor_vehicle"] []

/-- Applicability: s2 (trigger): drives or operates a motor vehicle; s4 (trigger): of traffic proceeding immediately behind the driver or operator,; s6 (condition): (b) If the highway has two or more clearly marked lanes for traffic traveling in the direction in which the driver or operator is traveling, -/
def applicability : Formula :=
  allOf
    [ .not (atRest "s")
    , follower
    , .existsRegion (.lit "highway") "h"
        (.existsRegion (.lit "lane") "l" (.and (laneSel "l" "h") (slowOn "l"))) ]

/-- Obligation: s3 (standard): at a speed so slow as to impede the forward movement; s7 (obligation): drive in the extreme right-hand lane; s8 (standard): except when necessary; s9 (exception, meets_duty: beside the duty): to pass other slowly moving vehicles; -/
def obligation : Formula :=
  .or (.forallRegion (.lit "highway") "h"
        (.forallRegion (.lit "lane") "l"
          (.implies (laneSel "l" "h") (inRightLane "h"))))
      necessaryToPass

def rule : Rule :=
  { id := "NRS_484B_627_1b"
    laws := ["NRS-484B-627-1b"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "at a speed so slow as to impede the forward movement"
          concepts := ["dev.governs", "dev.speed_limit_beacon", "dev.speed_limit_sign", "drv.interaction.follows", "kin.speed", "rel.surface_gap"]
          params := ["p.impeding_speed_margin", "p.following_time_headway_dry", "p.following_heading_tolerance"]
          convention := "Same reading as NRS_484B_627_1a. The subject's speed (kin.speed) is below the value of a maximum speed limit sign (dev.speed_limit_sign kind maximum) governing the lane it occupies (dev.governs), in effect by the beacon reading (dev.speed_limit_beacon), less p.impeding_speed_margin (the speed differential at which platoons form behind a slow vehicle); and the traffic road user t that follows it closely enough to be held back: the surface gap (rel.surface_gap) between them is at most t's speed times p.following_time_headway_dry (two-second rule). The bound moves with the posted limit and with the follower's speed."
          surrogate := false }
      , { standard := "necessary to pass"
          concepts := ["drv.interaction.passes_alongside"]
          params := ["p.pass_manoeuvre_time", "p.following_heading_tolerance", "p.halt_speed_tolerance"]
          convention := "Leaving the extreme right lane is necessary to pass where the subject passes alongside a slower moving vehicle at the observation or at some observation within p.pass_manoeuvre_time behind or ahead of it: the window covers the closing on the vehicle before drawing alongside and the move back after drawing clear, the initial and final manoeuvres of a pass on a multilane highway."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings :=
      [ { span := "s3"
          why := "The maximum limit is read in effect by the beacon reading as follows: it is in effect unless a speed limit beacon governing the same lane is observed not flashing; where no beacon governs the lane, the posted limit is in effect."
          kind := "reading" } ]
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_627_1b
