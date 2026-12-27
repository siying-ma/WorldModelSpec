/-
  NRS_484B_400_4_o1 — NRS-484B-400-4

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    e1 (boilerplate): If
    e2 (subject): the driver of a vehicle
    e3 (condition): intends to turn
    e4 (condition): at an intersection
    e5 (boilerplate): and:
    e6 (boilerplate): 4.
    e7 (condition): The turn is a left turn
    e8 (condition): from a one-way highway
    e9 (condition): onto a two-directional highway
    e10 (obligation): the left turn must be made by passing to the right of the centerline of the highway being entered upon leaving the intersection
    e11 (sibling): and the approach for the left turn must be made
    e12 (sibling): as close as practicable to the left-hand curb of the one-way highway

  Elements (span → atoms, derived):
    e2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    e4: atoms ['st.intersection', 'rel.occupies', 'st.lane_enters', 'st.lane'], derived ['drv.position.enters_region', 'drv.position.leaves_region']
    e7: atoms ['kin.yaw_rate'], derived ['drv.motion.heading_change_since_entry']
    e8: atoms ['st.highway', 'st.on_way', 'st.one_way_roadway'], derived []
    e9: atoms ['st.highway', 'st.on_way', 'st.median_or_divider', 'st.one_way_roadway'], derived []
    e10: atoms ['st.centre_line', 'st.on_way', 'prim.region_lateral_offset'], derived ['drv.position.lateral_intrusion']

  How each span is written.
    e2  `ru_aggregate s "DEF-NRS-484A-320::vehicle"` as the class of `s`.
    e4  An intersection `x` (quantifier kind `intersection`) that `s` leaves here
        (`drv_position_leaves_region s x`); the entry it leaves from is the latest observation at
        which `s` entered `x` (`drv_position_enters_region s x`), read with `since`: the entry
        conditions held at an entry, and no entry has occurred since.
    e3  At that entry, the declaration `int.left_turn` of `s` at `x` (`intent`).
    e8  At that entry, `s` occupies (`rel_occupies`) a lane `c` that enters `x` (`st_lane_enters`),
        lying on (`st_on_way`) a highway `h1` on which some one-way roadway lies.
    e9  At that entry, `x` lies on a highway `h2` other than `h1`, on which no median or divider and
        no one-way roadway lies (DEF-NRS-484B-073, undivided and two-directional).
    e7  Where `s` leaves `x`, its heading change since its entry into `x`
        (`drv_motion_heading_change_since_entry s x`, step the acquisition standard's) is at least
        `p.turn_heading_min` (left positive).
    e10 For every centre line of `h2` (kind `centre_line`, `st_on_way` on `h2`) whose lateral offset
        from `s` is smallest in magnitude among the centre lines of `h2`: it lies to `s`'s left
        (`prim_region_lateral_offset` > 0) and `s`'s body reaches across it
        (`drv_position_lateral_intrusion`) by no more than `p.lane_intrusion_tolerance`.
    The obligation restates the applicability's whole selection of `x` and `h2` (`selection`) and
    holds the duty for every intersection and highway so selected.
    e11/e12 are a sibling duty, not this node's.

  No reading was chosen beyond the record's: no narrowings.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_400_4_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHeadingSinceStepCarlaSceneGraph : Term := .param "p.heading_since_step_carla_scene_graph"
def pLaneIntrusionTolerance : Term := .param "p.lane_intrusion_tolerance"
def pTurnHeadingMin : Term := .param "p.turn_heading_min"

def zeroMetres : Term := .lit Q.zero .metre

def vX : Arg := .var "x"
def vH1 : Arg := .var "h1"
def vH2 : Arg := .var "h2"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- e4: `s` enters intersection `x` at the observation. -/
def entersX : Formula := .derived "drv_position_enters_region" [vS, vX] []

/-- e4: `s` leaves intersection `x` at the observation. -/
def leavesX : Formula := .derived "drv_position_leaves_region" [vS, vX] []

/-- e8: a one-way roadway lies on highway `h`. -/
def oneWayOn (w : String) (h : Arg) : Formula :=
  .existsRegion (.lit "one_way_roadway") w (.atom "st_on_way" [.var w, h] [])

/-- e9: highway `h2` is two-directional: no median or divider and no one-way roadway lies on it. -/
def twoDirectional : Formula :=
  .and
    (.not (.existsRegion (.lit "median_or_divider") "md" (.atom "st_on_way" [.var "md", vH2] [])))
    (.not (oneWayOn "w2" vH2))

/-- e8: at the entry, `s` occupies a lane entering `x` that lies on a one-way highway `h1`,
    other than `h2`. -/
def approachFromOneWay : Formula :=
  .existsRegion (.lit "lane") "c"
    (.and (.atom "rel_occupies" [vS, .var "c"] [])
      (.and (.atom "st_lane_enters" [.var "c", vX] [])
        (.existsRegion (.lit "highway") "h1"
          (.and (.atom "st_on_way" [.var "c", vH1] [])
            (.and (.not (.same vH1 vH2))
              (oneWayOn "w1" vH1))))))

/-- The conditions read at the latest entry of `s` into `x`: e3, e8, e9. -/
def atEntry : Formula :=
  .and (.intent "int.left_turn" vS vX)
    (.and approachFromOneWay
      (.and (.atom "st_on_way" [vX, vH2] []) twoDirectional))

/-- e7: the heading change of `s` since it entered `x` is a left turn. -/
def leftTurn : Formula :=
  .cmp (.quantity "drv_motion_heading_change_since_entry" [vS, vX] [pHeadingSinceStepCarlaSceneGraph])
    .ge pTurnHeadingMin

/-- The selection of intersection `x` and entered highway `h2`: `s` leaves `x` here, at its latest
    entry into `x` the conditions held, and its heading change since is a left turn. -/
def selection : Formula :=
  .and leavesX
    (.and (.since (.not entersX) (.and entersX atEntry))
      leftTurn)

/-- Applicability: e3 (condition): intends to turn; e4 (condition): at an intersection; e7 (condition): The turn is a left turn; e8 (condition): from a one-way highway; e9 (condition): onto a two-directional highway -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.existsRegion (.lit "highway") "h2" selection)

/-- The lateral offset of region `r` from `s` (left positive). -/
def offset (r : String) : Term := .quantity "prim_region_lateral_offset" [vS, .var r] []

/-- e10: centre line `cl` of `h2` is the one nearest `s`: its offset is smallest in magnitude. -/
def nearest (cl : String) : Formula :=
  .forallRegion (.lit "centre_line") "cl2"
    (.implies (.atom "st_on_way" [.var "cl2", vH2] [])
      (.cmp (.abs (offset cl)) .le (.abs (offset "cl2"))))

/-- e10: the centre line lies to the left of `s` and its body reaches across it by no more than
    the tolerance. -/
def passesRight (cl : String) : Formula :=
  .and (.cmp (offset cl) .gt zeroMetres)
    (.cmp (.quantity "drv_position_lateral_intrusion" [vS, .var cl] []) .le pLaneIntrusionTolerance)

/-- Obligation: e10 (obligation): the left turn must be made by passing to the right of the centerline of the highway being entered upon leaving the intersection -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.forallRegion (.lit "highway") "h2"
      (.implies selection
        (.forallRegion (.lit "centre_line") "cl"
          (.implies (.and (.atom "st_on_way" [.var "cl", vH2] []) (nearest "cl"))
            (passesRight "cl")))))

def rule : Rule :=
  { id := "NRS_484B_400_4_o1"
    laws := ["NRS-484B-400-4"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := ["int.left_turn"]
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_400_4_o1
