/-
  NRS_484B_400_2c — NRS-484B-400-2c

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    c1 (boilerplate): If
    c2 (subject): the driver of a vehicle
    c3 (condition): intends to turn
    c4 (condition): at an intersection
    c5 (boilerplate): and:
    c6 (boilerplate): 2.
    c7 (condition): Both intersecting highways are two-directional:
    c8 (boilerplate): (c)
    c9 (exception): Except as otherwise directed by official traffic-control devices
    c10 (condition): simultaneous left turns by opposing traffic
    c11 (obligation): must be made in front of each other

  Elements (span → atoms, derived):
    c2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c4: atoms ['st.intersection', 'rel.occupies', 'st.lane_enters', 'st.lane'], derived []
    c7: atoms ['st.highway', 'st.on_way', 'st.median_or_divider', 'st.one_way_roadway'], derived []
    c9: atoms ['st.lane_marking', 'st.lane', 'rel.occupies', 'st.intersection'], derived []
    c10: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'rel.occupies', 'st.intersection', 'st.lane_enters', 'st.lane', 'st.lane_direction', 'sig.turn_indicator', 'sig.hand_signal'], derived ['drv.motion.heading_change_since_entry']
    c11: atoms ['rel.longitudinal_overlap', 'rel.bearing'], derived []

  How each span is written:
    c2: the class of `s` is ru_aggregate DEF-NRS-484A-320::vehicle.
    c3: `intent int.left_turn s x`, read at the judged observation, x the intersection of c4.
    c4: some intersection `x` that `s` overlaps (rel_occupies), having entered it from a lane `cs`
        that enters `x` (st_lane_enters): `s` has overlapped `x` at every observation since one at
        which it overlapped `cs` (`since`).
    c7: every highway `h` on which `x` lies (st_on_way x h) has no median_or_divider and no
        one_way_roadway lying on it (st_on_way).
    c9 (lifts_duty, negated in the applicability): while in `x`, `s` occupies a lane `l` whose left
        and right side markings are both of a painted type (broken, solid, double_solid,
        solid_broken, dotted). The exception speaks of the lane the subject follows, not of the
        selected intersection, so it stays in the applicability alone (rule 3c).
    c10: some road user `o` of DEF-NRS-484A-285::traffic, not `s`, overlaps `x`, having entered it
        from a lane `co` entering `x` whose normalised st_lane_direction has a dot product with that
        of `cs` below -p.oncoming_heading_tolerance; and `o` turns left: its
        drv.motion.heading_change_since_entry (o, x; step p.heading_since_step_carla_scene_graph)
        is at least p.turn_heading_min, or sig_turn_indicator left, or sig_hand_signal left.
    c11: for every such x and o, where rel_longitudinal_overlap (s, o) is above zero, rel_bearing
        (s, o) is on the right (lateral component negative). The obligation repeats the whole
        selection of x (c3, c4, c7) and of o (c10).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_400_2c

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHeadingSinceStepCarlaSceneGraph : Term := .param "p.heading_since_step_carla_scene_graph"
def pOncomingHeadingTolerance : Term := .param "p.oncoming_heading_tolerance"
def pTurnHeadingMin : Term := .param "p.turn_heading_min"

def zeroMetres : Term := .lit Q.zero .metre

/-- Variables: the intersection `x`, the opposing road user `o`, the approach carriers `cs` (of `s`)
    and `co` (of `o`), a highway `h` on which `x` lies, a median `d`, a one-way roadway `w`, a lane
    `l` of a painted turn path. -/
def vX : Arg := .var "x"
def vO : Arg := .var "o"

def occ (u r : String) : Formula := .atom "rel_occupies" [.var u, .var r] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- c4/c10: road user `u` entered `x` from carrier `c`: `c` is a lane entering `x` (st.lane_enters),
    and `u` has overlapped `x` at every observation since one at which it overlapped `c`. -/
def enteredFrom (u c : String) : Formula :=
  .and (.atom "st_lane_enters" [.var c, vX] [])
       (.since (occ u "x") (occ u c))

/-- c10: the designated directions of the two approach carriers are opposed: the dot product of the
    normalised st.lane_direction values is below the negative of p.oncoming_heading_tolerance. -/
def opposed (c c' : String) : Formula :=
  .cmp (.add (.mul (.measure "st_lane_direction" [.var c, .lit "x"]) (.measure "st_lane_direction" [.var c', .lit "x"]))
             (.mul (.measure "st_lane_direction" [.var c, .lit "y"]) (.measure "st_lane_direction" [.var c', .lit "y"])))
       .lt (.neg pOncomingHeadingTolerance)

/-- c7: every highway on which `x` lies is two-directional: no median or divider and no one-way
    roadway lies on it. -/
def twoDirectional : Formula :=
  .forallRegion (.lit "highway") "h"
    (.implies (.atom "st_on_way" [vX, .var "h"] [])
      (.and (.not (.existsRegion (.lit "median_or_divider") "d" (.atom "st_on_way" [.var "d", .var "h"] [])))
            (.not (.existsRegion (.lit "one_way_roadway") "w" (.atom "st_on_way" [.var "w", .var "h"] [])))))

/-- One side of lane `l` carries a painted marking (broken, solid, double solid, solid-broken or dotted). -/
def painted (side : String) : Formula :=
  .or (.atom "st_lane_marking" [.var "l", .lit side, .lit "broken"] [])
    (.or (.atom "st_lane_marking" [.var "l", .lit side, .lit "solid"] [])
      (.or (.atom "st_lane_marking" [.var "l", .lit side, .lit "double_solid"] [])
        (.or (.atom "st_lane_marking" [.var "l", .lit side, .lit "solid_broken"] [])
             (.atom "st_lane_marking" [.var "l", .lit side, .lit "dotted"] []))))

/-- c9 (observable reading): within `x`, `s` occupies a lane whose side markings are painted,
    marking its turn path. -/
def turnPathMarked : Formula :=
  .and (occ "s" "x")
    (.existsRegion (.lit "lane") "l" (.and (occ "s" "l") (.and (painted "left") (painted "right"))))

/-- c3, c4, c7: the selection of the intersection `x`. -/
def selX : Formula :=
  .and (occ "s" "x")
    (.and (.intent "int.left_turn" vS vX) twoDirectional)

/-- c10: `o` is making a left turn: its heading change since entering `x` is at least
    p.turn_heading_min to the left, or it shows a left turn indicator or a left hand signal. -/
def oLeftTurn : Formula :=
  .or (.cmp (.quantity "drv_motion_heading_change_since_entry" [vO, vX] [pHeadingSinceStepCarlaSceneGraph])
            .ge pTurnHeadingMin)
    (.or (.atom "sig_turn_indicator" [vO, .lit "left"] [])
         (.atom "sig_hand_signal" [vO, .lit "left"] []))

/-- c4, c10: `o`, a road user of the traffic aggregate other than `s`, overlaps `x` having entered it
    from an approach carrier opposed to the one `s` entered from, and is making a left turn. -/
def opposingLeftTurner : Formula :=
  .and (.not (.same vO vS))
    (.and (.atom "ru_aggregate" [vO, .lit "DEF-NRS-484A-285::traffic"] [])
      (.and (occ "o" "x")
        (.and (.existsRegion (.lit "lane") "cs"
                (.and (enteredFrom "s" "cs")
                      (.existsRegion (.lit "lane") "co" (.and (enteredFrom "o" "co") (opposed "cs" "co")))))
              oLeftTurn)))

/-- Applicability: c3 (condition): intends to turn; c4 (condition): at an intersection; c7 (condition): Both intersecting highways are two-directional:; c9 (exception, lifts_duty: negated): Except as otherwise directed by official traffic-control devices; c10 (condition): simultaneous left turns by opposing traffic -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.and selX (.and (.not turnPathMarked) (.existsUser "o" opposingLeftTurner)))

/-- c11: where the bodies of `s` and `o` are abreast along `s`'s heading, `o` lies on `s`'s right. -/
def inFrontOfEachOther : Formula :=
  .implies (.cmp (.measure "rel_longitudinal_overlap" [vS, vO]) .gt zeroMetres)
           (.atom "rel_bearing" [vS, vO, .lit "right"] [])

/-- Obligation: c11 (obligation): must be made in front of each other — for every intersection the
    applicability selects and every opposing left-turning road user there. -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.implies selX
      (.forallUser "o" (.implies opposingLeftTurner inFrontOfEachOther)))

def rule : Rule :=
  { id := "NRS_484B_400_2c"
    laws := ["NRS-484B-400-2c"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := ["int.left_turn"]
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_400_2c
