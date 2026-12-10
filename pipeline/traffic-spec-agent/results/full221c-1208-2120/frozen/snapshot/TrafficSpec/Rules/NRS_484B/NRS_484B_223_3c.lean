/-
  NRS_484B_223_3c — NRS-484B-223-3c

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    g1 (condition): 3. If a highway has been designed to provide a single center lane to be used only for turning by traffic moving in both directions
    g2 (boilerplate): the following rules apply:
    g3 (subject): (c) A vehicle
    g4 (obligation): must not travel more than 50 feet in a center turn lane
    g5 (trigger): after making a left-hand turn onto the highway
    g6 (condition): before merging with traffic.

  Elements (span → atoms, derived):
    g1: atoms ['st.centre_turn_lane', 'rel.occupies'], derived []
    g3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    g4: atoms ['kin.path_length', 'rel.occupies', 'st.centre_turn_lane'], derived []
    g5: atoms ['rel.occupies', 'st.lane', 'st.centre_turn_lane'], derived ['drv.motion.heading_change_since_entry_into_kind', 'drv.motion.moves_along_carrier']
    g6: atoms ['rel.occupies', 'st.lane', 'st.centre_turn_lane'], derived []

  Literals the text states (each written through its Units constructor):
    g4: 50 ft — 50 feet

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_223_3c

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pHeadingSinceStepCarlaSceneGraph : Term := .param "p.heading_since_step_carla_scene_graph"
def pTurnHeadingMin : Term := .param "p.turn_heading_min"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written.

  g3 (subject): `ru_aggregate s "DEF-NRS-484A-320::vehicle"`, the admitted aggregate.
  g1 (condition): the subject's footprint overlaps some centre turn lane at the observation
    (`existsRegion centre_turn_lane c, rel_occupies s c`): the highway designed with a single
    centre lane for turning in both directions is the one whose centre turn lane the subject is on.
  g5 (trigger): the left-hand turn onto the highway, made into the centre turn lane:
    (i) the heading change since the subject last came onto the centre turn lanes
        (`drv_motion_heading_change_since_entry_into_kind s centre_turn_lane`, step the run's
        reviewed `p.heading_since_step_carla_scene_graph`) is at least `p.turn_heading_min`;
    (ii) it came onto them across the highway: at the latest observation at which its occupancy of
        the centre turn lanes rose, for every lane `l` (kind `lane`, which the centre turn lanes
        refine) it occupied that is no centre turn lane, it did not move along `l`
        (`drv_motion_moves_along_carrier s l`, `p.halt_speed_tolerance`,
        `p.following_heading_tolerance`), written `since (not rise) (rise and that)`.
  g6 (condition) and g4 (obligation): the path travelled (`Term.distanceWhile s φ`, read from
    kin.path_length) over which φ has held continuously — φ: the subject occupies a centre turn
    lane, its heading change since coming onto them is at least `p.turn_heading_min`, and it
    occupies no lane that is no centre turn lane (the merge with traffic ends the count) — is at
    most 50 ft (the law's figure, `Units.feet 50`). Violated where it exceeds 50 ft.

  No choice beyond the record's own reading (its g4 narrowing) was made here.
-/

/-- The subject occupies some centre turn lane (g1, g4). -/
def onCentreTurnLane : Formula :=
  .existsRegion (.lit "centre_turn_lane") "c" (.atom "rel_occupies" [vS, .var "c"] [])

/-- The heading change since the subject last came onto the centre turn lanes reaches the turn
    threshold (g5, and the count of g4). -/
def turnMade : Formula :=
  .cmp (.quantity "drv_motion_heading_change_since_entry_into_kind" [vS, .lit "centre_turn_lane"]
          [pHeadingSinceStepCarlaSceneGraph])
       .ge pTurnHeadingMin

/-- It moves along no lane it occupies that is no centre turn lane (g5: onto the highway across
    it, not along it). -/
def alongNoOtherLane : Formula :=
  .forallRegion (.lit "lane") "l"
    (.implies
      (.and (.atom "rel_occupies" [vS, .var "l"] []) (.not (.atom "st_centre_turn_lane" [.var "l"] [])))
      (.not (.derived "drv_motion_moves_along_carrier" [vS, .var "l"]
              [pHaltSpeedTolerance, pFollowingHeadingTolerance])))

/-- At the latest rise of its occupancy of the centre turn lanes, it came onto them across the
    highway (g5). -/
def cameAcross : Formula :=
  .since (.not (.rises onCentreTurnLane)) (.and (.rises onCentreTurnLane) alongNoOtherLane)

/-- It occupies no lane that is no centre turn lane: not yet merged with traffic (g6). -/
def notMerged : Formula :=
  .not (.existsRegion (.lit "lane") "l"
    (.and (.atom "rel_occupies" [vS, .var "l"] []) (.not (.atom "st_centre_turn_lane" [.var "l"] []))))

/-- The limit the law states (g4): 50 feet. -/
def fiftyFeet : Term := .lit (Units.feet 50) .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: g1 (condition): 3. If a highway has been designed to provide a single center lane to be used only for turning by traffic moving in both directions; g5 (trigger): after making a left-hand turn onto the highway; g6 (condition): before merging with traffic. -/
def applicability : Formula :=
  .and onCentreTurnLane (.and turnMade cameAcross)

/-- Obligation: g4 (obligation): must not travel more than 50 feet in a center turn lane -/
def obligation : Formula :=
  .cmp (.distanceWhile "s" (.and onCentreTurnLane (.and turnMade notMerged))) .le fiftyFeet

def rule : Rule :=
  { id := "NRS_484B_223_3c"
    laws := ["NRS-484B-223-3c"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_223_3c
