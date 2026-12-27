/-
  NRS_484B_403_2 — NRS-484B-403-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    f1 (boilerplate): 2.
    f2 (condition): If an official traffic-control device indicates that a U-turn is prohibited
    f3 (subject): the driver
    f4 (obligation): shall obey the directions of the device

  Elements (span → atoms, derived):
    f2: atoms ['dev.governs', 'dev.regulatory_sign', 'prim.conditions_hold', 'rel.occupies', 'st.travel_region'], derived []
    f3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    f4: atoms ['rel.occupies', 'st.highway'], derived ['drv.motion.turns_to_opposite_direction']

  How each span is written:
    f3: `ru_aggregate s "DEF-NRS-484A-320::vehicle"` (the binder's class).
    f2: `signGoverns` — some regulatory sign d (device quantifier of kind `regulatory_sign`) whose
        code is `no_u_turn`, whose conditions hold for s (`prim_conditions_hold d s`), and which
        governs (`dev_governs d r`) some travel region r (region quantifier of the abstract kind
        `travel_region`) that s occupies (`rel_occupies s r`). The occasion reads f2 `some_moment`
        with a window boundary: `.onceWithin .time p.u_turn_window s (.and underWay signGoverns)`,
        `underWay` being the occasion's `under_way` element over `kin.yaw_rate`: the yaw rate's
        magnitude exceeds p.yaw_rate_resolution. This is the applicability.
    f4: obeying is not making the U-turn: the obligation is false at the observation at which
        `drv_motion_turns_to_opposite_direction s [p.u_turn_window, p.u_turn_heading_min]` rises
        (its recognition) with s's footprint on a highway (`rel_occupies s h`, h of kind
        `highway`), true at every other observation.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_403_2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pUTurnHeadingMin : Term := .param "p.u_turn_heading_min"
def pUTurnWindow : Term := .param "p.u_turn_window"
def pYawRateResolution : Term := .param "p.yaw_rate_resolution"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- f2: a no_u_turn regulatory sign whose conditions hold for s governs a travel region s occupies. -/
def signGoverns : Formula :=
  .existsDevice (.lit "regulatory_sign") "d"
    (.and (.atom "dev_regulatory_sign_code" [.var "d", .lit "no_u_turn"] [])
      (.and (.derived "prim_conditions_hold" [.var "d", vS] [])
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "dev_governs" [.var "d", .var "r"] [])
                (.atom "rel_occupies" [vS, .var "r"] [])))))

/-- The occasion's `under_way`: s's yaw rate exceeds the resolution in magnitude. -/
def underWay : Formula :=
  .cmp (.abs (.measure "kin_yaw_rate" [vS])) .gt pYawRateResolution

/-- f4: the U-turn (DEF-NRS-484B-077) recognized here. -/
def uTurn : Formula :=
  .derived "drv_motion_turns_to_opposite_direction" [vS] [pUTurnWindow, pUTurnHeadingMin]

/-- f4: 'upon a highway': s's footprint on a highway. -/
def onHighway : Formula :=
  .existsRegion (.lit "highway") "h" (.atom "rel_occupies" [vS, .var "h"] [])

/-- Applicability: f2 (condition), read at some moment while the turn is under way. -/
def applicability : Formula :=
  .onceWithin .time pUTurnWindow "s" (.and underWay signGoverns)

/-- Obligation: f4 (obligation): no U-turn upon a highway recognized here. -/
def obligation : Formula :=
  .not (.and (.rises uTurn) onHighway)

def rule : Rule :=
  { id := "NRS_484B_403_2"
    laws := ["NRS-484B-403-2"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.deviceInstruction]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_403_2
