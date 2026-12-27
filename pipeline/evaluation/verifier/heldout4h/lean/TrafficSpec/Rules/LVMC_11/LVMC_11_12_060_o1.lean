/-
  LVMC_11_12_060_o1 — LVMC-11-12-060

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    f1 (subject): No vehicle
    f2 (condition): in front of the driveway, entrance or approaches to a fire station
    f3 (obligation): shall be turned so as to proceed in the opposite direction.
    f4 (sibling): No vehicle
    f5 (sibling): shall use the driveway entrance or approaches to a fire station
    f6 (sibling): for the purpose of turning so as to proceed in the opposite direction.

  Elements (span → atoms, derived):
    f1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    f2: atoms ['st.fire_station_entrance', 'st.highway', 'st.on_way', 'st.lane', 'rel.occupies', 'prim.region_gap_along'], derived []
    f3: atoms [], derived ['drv.motion.turns_to_opposite_direction']

  How each span is written:
    f1: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`, the binder's class.
    f2: `inFront`: some fire-station entrance e, some lane c whose region s's footprint overlaps
        (`rel_occupies s c`), some highway h on which both c and e lie (`st_on_way c h`,
        `st_on_way e h`), and the gap along c's direction between s's body and e
        (`prim_region_gap_along s e c`) is not positive (`≤ 0`). No bound across the direction,
        as the record states. The occasion reads f2 `some_moment` over the window boundary:
        the applicability is `inFront` at the observation, or, at the observation where the turn
        rises, `onceWithin .time p.u_turn_window s (underWay ∧ inFront)`, with `underWay` the
        record's `under_way` element: |kin.yaw_rate s| > p.yaw_rate_resolution.
    f3: `drv_motion_turns_to_opposite_direction s` with window p.u_turn_window and
        reversal_heading_min p.u_turn_heading_min; the obligation is that it does not rise at the
        observation (violated at the turn's recognition).
  No choice beyond the record's was needed; no narrowing of this file's own.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_12_060_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pUTurnHeadingMin : Term := .param "p.u_turn_heading_min"
def pUTurnWindow : Term := .param "p.u_turn_window"
def pYawRateResolution : Term := .param "p.yaw_rate_resolution"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- f2: s is in front of a fire station entrance e: s's footprint overlaps a lane c lying on a
    highway h on which e lies, and s's body is abreast of e along c's direction. -/
def inFront : Formula :=
  .existsRegion (.lit "fire_station_entrance") "e"
    (.existsRegion (.lit "lane") "c"
      (.and (.atom "rel_occupies" [vS, .var "c"] [])
        (.and
          (.existsRegion (.lit "highway") "h"
            (.and (.atom "st_on_way" [.var "c", .var "h"] [])
                  (.atom "st_on_way" [.var "e", .var "h"] [])))
          (.cmp (.quantity "prim_region_gap_along" [vS, .var "e", .var "c"] []) .le zeroMetres))))

/-- f3: the turn so as to proceed in the opposite direction. -/
def turns : Formula :=
  .derived "drv_motion_turns_to_opposite_direction" [vS] [pUTurnWindow, pUTurnHeadingMin]

/-- The occasion's under-way element: the vehicle is turning (|yaw rate| above the resolution). -/
def underWay : Formula :=
  .cmp (.abs (.measure "kin_yaw_rate" [vS])) .gt pYawRateResolution

/-- Applicability: f2 (condition): in front of the driveway, entrance or approaches to a fire
    station — at the observation, or, at the turn's recognition, at some observation of the window
    behind at which the turn was under way. -/
def applicability : Formula :=
  .or inFront
    (.and (.rises turns) (.onceWithin .time pUTurnWindow "s" (.and underWay inFront)))

/-- Obligation: f3 (obligation): shall be turned so as to proceed in the opposite direction. -/
def obligation : Formula := .not (.rises turns)

def rule : Rule :=
  { id := "LVMC_11_12_060_o1"
    laws := ["LVMC-11-12-060"]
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

end TrafficSpec.Rules.LVMC_11_12_060_o1
