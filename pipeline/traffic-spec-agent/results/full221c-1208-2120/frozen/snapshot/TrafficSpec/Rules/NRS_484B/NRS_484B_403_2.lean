/-
  NRS_484B_403_2 — NRS-484B-403-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    b0 (boilerplate): 2.
    c1 (condition): If an official traffic-control device indicates that a U-turn is prohibited
    s1 (subject): the driver
    o1 (obligation): shall obey the directions of the device

  Elements (span → atoms, derived):
    c1: atoms ['dev.regulatory_sign', 'dev.governs', 'prim.conditions_hold', 'rel.occupies', 'st.travel_region', 'st.intersection', 'st.lane_enters'], derived ['drv.position.enters_region']
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    o1: atoms [], derived ['drv.motion.turns_to_opposite_direction']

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

/- How each span is written.
   s1: `ru_aggregate s DEF-NRS-484A-320::vehicle` (the record's observable reading of 'driver').
   c1: `underDevice` — some regulatory sign d (`existsDevice regulatory_sign`) of code no_u_turn
       (`dev_regulatory_sign_code`) whose conditions hold for s (`prim_conditions_hold`) and some
       travel region r (`existsRegion travel_region`, every kind refining it) that d governs
       (`dev_governs`), with s's footprint overlapping r (`rel_occupies`), or overlapping an
       intersection x (`existsRegion intersection`) that r enters (`st_lane_enters r x`) ever since
       an observation at which s entered x (`drv_position_enters_region`) while overlapping r:
       `since (occupies s x) (enters_region s x ∧ occupies s r)`.
   Occasion (boundary window, c1 read some_moment): under way U is |kin_yaw_rate s| above
       p.yaw_rate_resolution; the applicability is `underDevice ∨ onceWithin time W s (U ∧ underDevice)`.
   o1: violated at the recognition of the turn, `rises (drv_motion_turns_to_opposite_direction s
       [W, p.u_turn_heading_min])`, where `onceWithin time W s (U ∧ underDevice)` holds, the device
       selection written again whole (no region or device is shared across formulas).
   No choice beyond the record's was needed: no narrowing of my own. -/

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Under way: s's heading is changing, |yaw rate| above the yaw-rate resolution. -/
def underWay : Formula :=
  .cmp (.abs (.measure "kin_yaw_rate" [vS])) .gt pYawRateResolution

/-- s entered intersection x at an observation where it overlapped r, and has overlapped x since. -/
def enteredThrough : Formula :=
  .since (.atom "rel_occupies" [vS, .var "x"] [])
    (.and (.derived "drv_position_enters_region" [vS, .var "x"] [])
          (.atom "rel_occupies" [vS, .var "r"] []))

/-- s is under a no_u_turn regulatory sign whose conditions hold for it, through a travel region the
    sign governs that s overlaps, or through which s entered the intersection it overlaps. -/
def underDevice : Formula :=
  .existsDevice (.lit "regulatory_sign") "d"
    (.and (.atom "dev_regulatory_sign_code" [.var "d", .lit "no_u_turn"] [])
      (.and (.derived "prim_conditions_hold" [.var "d", vS] [])
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "dev_governs" [.var "d", .var "r"] [])
            (.or (.atom "rel_occupies" [vS, .var "r"] [])
              (.existsRegion (.lit "intersection") "x"
                (.and (.atom "st_lane_enters" [.var "r", .var "x"] [])
                  (.and (.atom "rel_occupies" [vS, .var "x"] [])
                        enteredThrough))))))))

/-- Under the device at some under-way observation of the window behind (c1, some_moment). -/
def underDeviceDuringTurn : Formula :=
  .onceWithin .time pUTurnWindow "s" (.and underWay underDevice)

/-- The turn to the opposite direction (DEF-NRS-484B-077). -/
def uTurn : Formula :=
  .derived "drv_motion_turns_to_opposite_direction" [vS] [pUTurnWindow, pUTurnHeadingMin]

/-- Applicability: c1 (condition): If an official traffic-control device indicates that a U-turn is prohibited -/
def applicability : Formula := .or underDevice underDeviceDuringTurn

/-- Obligation: o1 (obligation): shall obey the directions of the device -/
def obligation : Formula := .not (.and (.rises uTurn) underDeviceDuringTurn)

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
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_403_2
