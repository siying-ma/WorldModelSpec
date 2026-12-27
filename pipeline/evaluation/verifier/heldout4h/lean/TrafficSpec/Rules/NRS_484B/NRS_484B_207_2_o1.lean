/-
  NRS_484B_207_2_o1 — NRS-484B-207-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 2.
    s2 (exception): Except when overtaking and passing on the right
    s3 (reference): is permitted,
    s4 (subject): the driver of an overtaken vehicle
    s5 (obligation): shall give way to the right
    s6 (trigger): in favor of the overtaking vehicle
    s7 (condition): upon observing the overtaking vehicle or hearing a signal.
    s8 (sibling): The driver of an overtaken vehicle
    s9 (sibling): shall not increase the speed of the vehicle
    s10 (sibling): until completely passed by the overtaking vehicle.

  Elements (span → atoms, derived):
    s2: atoms ['rel.bearing'], derived ['drv.interaction.passes_alongside']
    s4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s5: atoms ['rel.occupies', 'st.lane', 'st.road_edge', 'prim.region_lateral_offset'], derived ['drv.position.lateral_intrusion']
    s6: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.same_direction', 'rel.bearing', 'kin.speed'], derived ['drv.interaction.passes_alongside', 'drv.interaction.wholly_behind', 'drv.interaction.ahead_within_travel_time', 'drv.interaction.follows']
    s7: atoms ['rel.visible', 'sig.horn'], derived []

  Compositions (span → node, as, map):
    s3: NRS_484B_210_1 as compliance map {'s': 'w'}
    s3: NRS_484B_210_2 as compliance map {'s': 'w'}
    s3: NRS_484B_210_3 as compliance map {'s': 'w'}

  How each is written.
    s4: the class of `s` is `ru_aggregate s DEF-NRS-484A-320::vehicle`.
    s6: `overtakesOnLeft w` — w passes alongside s (passes_alongside w s, heading tolerance
        p.following_heading_tolerance, speed tolerance p.halt_speed_tolerance), or w closes on s
        from behind: wholly_behind w s, ahead_within_travel_time w s (p.pass_manoeuvre_time),
        rel_same_direction w s (p.following_heading_tolerance), speed of w above speed of s plus
        p.halt_speed_tolerance, and not follows w s (p.following_heading_tolerance); in both, s on
        w's right (rel_bearing w s "right": lateral component negative). w is another road user
        (not `same w s`) of the vehicle aggregate.
    s7: `perceived w` — at some observation of the window of p.pass_manoeuvre_time behind the
        judged one (the judged observation included), w overtakes s on its left and w is visible
        from s (rel_visible s w) or w's horn sounds (sig_horn w).
    s2/s3 (lifts_duty, negated in the applicability): some road user w other than s, of the
        vehicle aggregate, passes alongside s with s on w's left (rel_bearing w s "left") and w
        complies with NRS_484B_210_1, _2 and _3 (each `.rule` with its `s` mapped to w). The
        trigger requires s on w's right and the exception s on w's left, so the exception's w is
        bound by its own quantifier, apart from the trigger's (see node_report.json).
    s5: for every w selected as in the applicability (its whole selection restated):
        (i) for every lane L that w's footprint overlaps (rel_occupies w L) and in which s's
            reference point does not lie (prim_region_lateral_offset s L not zero: the primitive is
            zero exactly where the reference point lies inside L, lanes being long strips),
            lateral_intrusion s L is at most p.lane_intrusion_tolerance;
        (ii) for every lane L that w's footprint overlaps and in which s's reference point lies,
            some road edge E lies on s's right (prim_region_lateral_offset s E at most zero) with
            the magnitude of that offset at most p.pull_over_edge_offset.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_207_2_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The overtaking road user: of the trigger and duty, and (bound apart) of the exception. -/
def vW : Arg := .var "w"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pLaneIntrusionTolerance : Term := .param "p.lane_intrusion_tolerance"
def pPassManoeuvreTime : Term := .param "p.pass_manoeuvre_time"
def pPullOverEdgeOffset : Term := .param "p.pull_over_edge_offset"

def zeroMetres : Term := .lit Q.zero .metre

/-- Membership of the vehicle aggregate (s4, s6). -/
def vehicle (a : Arg) : Formula := .atom "ru_aggregate" [a, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Road user `a` passes alongside road user `b` (s2, s6). -/
def passesAlongside (a b : Arg) : Formula :=
  .derived "drv_interaction_passes_alongside" [a, b] [pFollowingHeadingTolerance, pHaltSpeedTolerance]

/-- s6: w closes on s from behind to pass it. -/
def closesFromBehind : Formula :=
  .and (.derived "drv_interaction_wholly_behind" [vW, vS] [])
    (.and (.derived "drv_interaction_ahead_within_travel_time" [vW, vS] [pPassManoeuvreTime])
      (.and (.atom "rel_same_direction" [vW, vS] [pFollowingHeadingTolerance])
        (.and (.cmp (.measure "kin_speed" [vW]) .gt (.add (.measure "kin_speed" [vS]) pHaltSpeedTolerance))
          (.not (.derived "drv_interaction_follows" [vW, vS] [pFollowingHeadingTolerance])))))

/-- s6: w overtakes s with s on w's right. -/
def overtakesOnLeft : Formula :=
  .and (.or (passesAlongside vW vS) closesFromBehind) (.atom "rel_bearing" [vW, vS, .lit "right"] [])

/-- s7: while w overtakes s, w visible from s or w's horn sounding, here or within the window behind. -/
def perceived : Formula :=
  .onceWithin .time pPassManoeuvreTime "s"
    (.and overtakesOnLeft (.or (.atom "rel_visible" [vS, vW] []) (.atom "sig_horn" [vW] [])))

/-- The selection of w (s6, s7): another vehicle overtaking s on its left, perceived. -/
def selected : Formula :=
  .and (.not (.same vW vS)) (.and (vehicle vW) (.and overtakesOnLeft perceived))

/-- s2/s3: some other vehicle v passes s on s's right, complying with NRS 484B.210. -/
def passingOnRightPermitted : Formula :=
  .existsUser "w"
    (.and (.not (.same vW vS))
      (.and (vehicle vW)
        (.and (passesAlongside vW vS)
          (.and (.atom "rel_bearing" [vW, vS, .lit "left"] [])
            (.and (.rule "NRS_484B_210_1" [("s", "w")])
              (.and (.rule "NRS_484B_210_2" [("s", "w")])
                (.rule "NRS_484B_210_3" [("s", "w")])))))))

/-- The signed lateral offset of region `r` from s. -/
def offsetOf (r : Arg) : Term := .quantity "prim_region_lateral_offset" [vS, r] []

/-- s's reference point lies in region `r`. -/
def refIn (r : Arg) : Formula := .cmp (offsetOf r) .eq zeroMetres

/-- s5 for one selected w. -/
def givesWay : Formula :=
  .and
    (.forallRegion (.lit "lane") "L"
      (.implies (.and (.atom "rel_occupies" [vW, .var "L"] []) (.not (refIn (.var "L"))))
        (.cmp (.quantity "drv_position_lateral_intrusion" [vS, .var "L"] []) .le pLaneIntrusionTolerance)))
    (.forallRegion (.lit "lane") "L"
      (.implies (.and (refIn (.var "L")) (.atom "rel_occupies" [vW, .var "L"] []))
        (.existsRegion (.lit "road_edge") "E"
          (.and (.cmp (offsetOf (.var "E")) .le zeroMetres)
            (.cmp (.abs (offsetOf (.var "E"))) .le pPullOverEdgeOffset)))))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := vehicle vS

/-- Applicability: s2 (exception, lifts_duty: negated): Except when overtaking and passing on the right; s6 (trigger): in favor of the overtaking vehicle; s7 (condition): upon observing the overtaking vehicle or hearing a signal. -/
def applicability : Formula :=
  .and (.existsUser "w" selected) (.not passingOnRightPermitted)

/-- Obligation: s5 (obligation): shall give way to the right -/
def obligation : Formula :=
  .forallUser "w" (.implies selected givesWay)

def rule : Rule :=
  { id := "NRS_484B_207_2_o1"
    laws := ["NRS-484B-207-2"]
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

end TrafficSpec.Rules.NRS_484B_207_2_o1
