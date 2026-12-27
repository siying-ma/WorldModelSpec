/-
  LVMC_11_12_050_o1 — LVMC-11-12-050

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): The driver of any vehicle
    s2 (obligation): shall not turn such vehicle so as to proceed in the opposite direction
    s3a (condition): upon any
    s3b (condition): street
    s4 (condition): in a business district
    s5 (boilerplate): and
    s6a (sibling): shall not upon any
    s6b (sibling): other
    s6c (sibling): street
    s6d (sibling): so turn a vehicle
    s7 (sibling): unless such movement can be made
    s8 (sibling): in safety
    s9a (sibling): and without interfering with
    s9b (sibling): other traffic.

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s2: atoms [], derived ['drv.motion.turns_to_opposite_direction']
    s3a: atoms ['st.highway', 'rel.occupies'], derived []

  How each is written:
    s1: the binder class `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    s2: `drv_motion_turns_to_opposite_direction(s; p.u_turn_window, p.u_turn_heading_min)`; the duty
        is judged once, at the turn's recognition: obligation `not (rises turn)`.
    s3a: `existsRegion highway h. rel_occupies(s, h)`; per the occasion (boundary window, s3a read
        some_moment) the applicability also holds at the recognition when, at some observation of
        the window p.u_turn_window behind, the turn was under way (|kin_yaw_rate s| >
        p.yaw_rate_resolution) and s was upon a highway region: `onceWithin .time W s (U ∧ street)`.
    s3b, s4: the declared assumptions asm.within_city_limits and asm.in_business_district.
    Siblings s6a–s9b belong to another node. No choice was left open; no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_12_050_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pUTurnHeadingMin : Term := .param "p.u_turn_heading_min"
def pUTurnWindow : Term := .param "p.u_turn_window"
def pYawRateResolution : Term := .param "p.yaw_rate_resolution"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle (s1; 'driver' read through the vehicle's
    controlled motion, the record's own observable reading). -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s2: the act, the accepted concept called with the node's window and reversal parameters. -/
def turnsOpposite : Formula :=
  .derived "drv_motion_turns_to_opposite_direction" [vS] [pUTurnWindow, pUTurnHeadingMin]

/-- The occasion's `under_way` element: the vehicle is turning, |kin.yaw_rate| above the resolution. -/
def underWay : Formula :=
  .cmp (.abs (.measure "kin_yaw_rate" [vS])) .gt pYawRateResolution

/-- s3a: upon a street — s's footprint overlaps (rel.occupies) a highway region (st.highway). -/
def onStreet : Formula :=
  .existsRegion (.lit "highway") "h" (.atom "rel_occupies" [vS, .var "h"] [])

/-- s3a read `some_moment` over the act's window boundary: at the observation at which the turn is
    recognized, some observation of the window behind at which the turn was under way and s was
    upon a street. -/
def streetDuringTurn : Formula :=
  .and (.rises turnsOpposite) (.onceWithin .time pUTurnWindow "s" (.and underWay onStreet))

/-- Applicability: s3b (asm.within_city_limits), s4 (asm.in_business_district), and s3a: s upon a
    street at the observation, or, at the turn's recognition, upon one at some moment of the turn. -/
def applicability : Formula :=
  .and (.asm "asm.within_city_limits")
    (.and (.asm "asm.in_business_district")
      (.or onStreet streetDuringTurn))

/-- Obligation: s2 — the turn to the opposite direction is not recognized at the observation. -/
def obligation : Formula := .not (.rises turnsOpposite)

def rule : Rule :=
  { id := "LVMC_11_12_050_o1"
    laws := ["LVMC-11-12-050"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := ["asm.within_city_limits", "asm.in_business_district"]
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_12_050_o1
