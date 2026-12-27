/-
  LVMC_11_12_060_o2 — LVMC-11-12-060

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    f1 (sibling): No vehicle
    f2 (sibling): in front of the driveway, entrance or approaches to a fire station
    f3 (sibling): shall be turned so as to proceed in the opposite direction.
    f4 (subject): No vehicle
    f5 (obligation): shall use the driveway entrance or approaches to a fire station for the purpose of turning so as to proceed in the opposite direction.

  Elements (span → atoms, derived):
    f4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    f5: atoms ['st.fire_station_entrance', 'rel.occupies'], derived ['drv.motion.turns_to_opposite_direction']

  How each is written:
    f4: the class of `s` is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    f5: "use the driveway entrance" is `existsRegion fire_station_entrance r (rel_occupies s r)`;
        the turn is `drv_motion_turns_to_opposite_direction s` (window p.u_turn_window,
        reversal_heading_min p.u_turn_heading_min), judged once at its recognition (`rises`);
        "for the purpose of turning" is the record's observable reading: the occasion's window
        (p.u_turn_window) behind the recognition holds an observation at which s is on the
        entrance while the turn is under way (|kin.yaw_rate| > p.yaw_rate_resolution), read
        some_moment as `onceWithin .time W s (U ∧ on-entrance)`.
    Applicability as the record states it: on an entrance now, or at the turn's recognition on
    one at some observation of the window behind.
  No choice beyond the record's was made.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_12_060_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pUTurnHeadingMin : Term := .param "p.u_turn_heading_min"
def pUTurnWindow : Term := .param "p.u_turn_window"
def pYawRateResolution : Term := .param "p.yaw_rate_resolution"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- f5: s's footprint overlaps a fire station entrance (st.fire_station_entrance, rel.occupies). -/
def onEntrance : Formula :=
  .existsRegion (.lit "fire_station_entrance") "r" (.atom "rel_occupies" [vS, .var "r"] [])

/-- f5: the turn to the opposite direction (drv.motion.turns_to_opposite_direction). -/
def turned : Formula :=
  .derived "drv_motion_turns_to_opposite_direction" [vS] [pUTurnWindow, pUTurnHeadingMin]

/-- Occasion under way: s turning, |kin.yaw_rate| above p.yaw_rate_resolution. -/
def underWay : Formula :=
  .cmp (.abs (.measure "kin_yaw_rate" [vS])) .gt pYawRateResolution

/-- Applicability: s on a fire station entrance now, or, at the recognition of the turn, on one at
    some observation of the window behind. -/
def applicability : Formula :=
  .or onEntrance (.and (.rises turned) (.onceWithin .time pUTurnWindow "s" onEntrance))

/-- Obligation: f5 — not, at the recognition of the turn, on an entrance at some observation of the
    window behind at which the turn was under way (occasion some_moment). -/
def obligation : Formula :=
  .not (.and (.rises turned) (.onceWithin .time pUTurnWindow "s" (.and underWay onEntrance)))

def rule : Rule :=
  { id := "LVMC_11_12_060_o2"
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
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_12_060_o2
