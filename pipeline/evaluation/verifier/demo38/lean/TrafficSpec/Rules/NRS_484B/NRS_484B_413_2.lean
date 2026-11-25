/-
  NRS_484B_413_2 — NRS-484B-413-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (obligation): A signal of intention to turn right or left, or otherwise turn a vehicle from a direct course, shall be given continuously
    s2 (condition): during not less than the last 100 feet traveled
    s3 (condition): in a business or residential district
    s4 (condition): and not less than the last 300 feet traveled
    s5 (condition): in any other area
    s6 (trigger): prior to changing the course of a vehicle.
    s7 (condition): This rule shall be observed, regardless of the weather.

  Elements (span → atoms, derived):
    s1: atoms ['sig.turn_indicator', 'sig.hand_signal'], derived []
    s2: atoms ['kin.path_length'], derived []
    s4: atoms ['kin.path_length'], derived []
    s6: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'st.lane', 'st.lane_adjacency', 'rel.occupies'], derived ['drv.motion.left_turn', 'drv.motion.right_turn', 'drv.lane.enters_adjacent_lane', 'drv.motion.yawing_left', 'drv.motion.yawing_right']

  Literals the text states (each written through its Units constructor):
    s2: 100 ft — 100 feet
    s4: 300 ft — 300 feet

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_413_2

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pCourseChangeOnsetWindow : Term := .param "p.course_change_onset_window"
def pLeftTurnMinAngle : Term := .param "p.left_turn_min_angle"
def pRightTurnMinAngle : Term := .param "p.right_turn_min_angle"
def pTurnWindow : Term := .param "p.turn_window"
def pYawRateResolution : Term := .param "p.yaw_rate_resolution"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written.
    s6 (subject): `ru_aggregate ego "DEF-NRS-484A-320::vehicle"`, the binder's class.
    s6 (trigger), per side S ∈ {left, right}: `changeOf S` is the recognition of a course change of
      side S at the judged observation: `rises (drv_motion_<S>_turn ego)` (window p.turn_window,
      min angle p.<S>_turn_min_angle, yaw tolerance p.yaw_rate_resolution), or some lane `from_lane`
      and some lane `to_lane` (quantifiers over kind `lane`, i.e. st.lane) with ego occupying
      `to_lane` (rel.occupies), `to_lane` the neighbour on side S of `from_lane` (st.lane_adjacency)
      and `drv_lane_enters_adjacent_lane ego from_lane to_lane S`. The two explicit atoms restate what
      the concept's contract already requires at the observation of entry; they tie both lane
      variables to ego. The applicability is `changeOf left ∨ changeOf right`.
    s1: `signalOf S` is `sig_turn_indicator ego S ∨ sig_hand_signal ego S`; "given continuously" is
      `holdsFor .path d ego (signalOf S)`: the signal at every observation of the last d travelled.
    s6 ("prior to"): the stretch ends at the onset, the last observation within
      p.course_change_onset_window behind (judged one included) at which `drv_motion_yawing_S ego`
      (tolerance p.yaw_rate_resolution) rose: `atLast .time W ego (rises yawing_S) (holdsFor …)`; where
      it rose at no observation of that window (`holdsFor .time W ego (not (rises yawing_S))`), the
      stretch ends at the judged observation itself. This is `heldOf S d`.
    s2/s3/s4/s5: `dutyOf S` is `heldOf S 300 ft ∨ (asm.business_or_residential_district ∧ heldOf S 100 ft)`,
      as the record writes it (the longer stretch complies whether or not the district is declared).
    s7: residue, nothing read.
  The obligation judges each side recognized on its own: `(changeOf left → dutyOf left) ∧
  (changeOf right → dutyOf right)`. No choice beyond the record's was made: no narrowing.
-/

/-- 100 feet and 300 feet, the text's literals (s2, s4). -/
def ft100 : Term := .lit (Units.feet 100) .metre
def ft300 : Term := .lit (Units.feet 300) .metre

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsEgo : Formula := .atom "ru_aggregate" [vEgo, .lit "DEF-NRS-484A-320::vehicle"] []

/-- A turn of side `side` (drv.motion.left_turn / drv.motion.right_turn). -/
def turnOf (side : String) : Formula :=
  if side = "left" then
    .derived "drv_motion_left_turn" [vEgo] [pTurnWindow, pLeftTurnMinAngle, pYawRateResolution]
  else
    .derived "drv_motion_right_turn" [vEgo] [pTurnWindow, pRightTurnMinAngle, pYawRateResolution]

/-- Ego's heading turning to side `side` faster than the bend (drv.motion.yawing_left / _right). -/
def yawingOf (side : String) : Formula :=
  if side = "left" then .derived "drv_motion_yawing_left" [vEgo] [pYawRateResolution]
  else .derived "drv_motion_yawing_right" [vEgo] [pYawRateResolution]

/-- Ego enters the adjacent lane of the same direction on side `side`. -/
def entersAdjacentOf (side : String) : Formula :=
  .existsRegion (.lit "lane") "from_lane"
    (.existsRegion (.lit "lane") "to_lane"
      (.and (.atom "rel_occupies" [vEgo, .var "to_lane"] [])
        (.and (.atom "st_lane_adjacency" [.var "from_lane", .lit side, .var "to_lane"] [])
          (.derived "drv_lane_enters_adjacent_lane"
            [vEgo, .var "from_lane", .var "to_lane", .lit side] []))))

/-- s6: a change of course of side `side` recognized at the judged observation. -/
def changeOf (side : String) : Formula :=
  .or (.rises (turnOf side)) (entersAdjacentOf side)

/-- s1: the signal of side `side`: indicator state or hand-signal meaning of that side. -/
def signalOf (side : String) : Formula :=
  .or (.atom "sig_turn_indicator" [vEgo, .lit side] [])
      (.atom "sig_hand_signal" [vEgo, .lit side] [])

/-- s1 + s6: the signal shown at every observation of the last `d` travelled up to the onset. -/
def heldOf (side : String) (d : Term) : Formula :=
  .or (.atLast .time pCourseChangeOnsetWindow "ego" (.rises (yawingOf side))
        (.holdsFor .path d "ego" (signalOf side)))
      (.and (.holdsFor .time pCourseChangeOnsetWindow "ego" (.not (.rises (yawingOf side))))
        (.holdsFor .path d "ego" (signalOf side)))

/-- s2–s5: 300 ft, or 100 ft in a business or residence district. -/
def dutyOf (side : String) : Formula :=
  .or (heldOf side ft300)
      (.and (.asm "asm.business_or_residential_district") (heldOf side ft100))

/-- Applicability: s6 (trigger): a change of course, to the left or to the right, recognized here. -/
def applicability : Formula := .or (changeOf "left") (changeOf "right")

/-- Obligation: s1 (obligation): A signal of intention to turn right or left, or otherwise turn a vehicle from a direct course, shall be given continuously -/
def obligation : Formula :=
  .and (.implies (changeOf "left") (dutyOf "left"))
       (.implies (changeOf "right") (dutyOf "right"))

def rule : Rule :=
  { id := "NRS_484B_413_2"
    laws := ["NRS-484B-413-2"]
    binders :=
      [ { name := "ego", cls := clsEgo } ]
    applicability := applicability
    obligation := obligation
    assumptions := ["asm.business_or_residential_district", "asm.business_or_residential_district"]
    intentions := []
    facts := []
    operationalizations := []
    residues := ["The words state that weather neither lifts nor changes the duty; the duty is the same whatever the weather, and the rule reads no weather atom."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_413_2
