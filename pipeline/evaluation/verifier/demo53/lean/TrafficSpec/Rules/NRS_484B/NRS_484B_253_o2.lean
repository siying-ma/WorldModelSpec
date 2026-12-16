/-
  NRS_484B_253_o2 — NRS-484B-253

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (condition): The driver of a vehicle
    s2 (condition): within an intersection
    s3 (condition): intending to turn to the left
    s4 (sibling): shall yield the right-of-way to any vehicle
    s5 (sibling): approaching from the opposite direction which is within the intersection
    s6 (sibling): or so close thereto as to constitute an immediate hazard,
    s7 (condition): but such driver, having so yielded
    s8 (condition): and having given a signal when and as required,
    s9 (condition): may make such left turn
    s10 (subject): and the drivers of all other vehicles approaching the intersection from the opposite direction
    s11 (obligation): shall yield the right-of-way to the vehicle making the left turn.

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s2: atoms ['rel.occupies', 'st.intersection', 'st.lane_enters', 'st.travel_region', 'st.lane'], derived []
    s3: atoms ['sig.turn_indicator', 'sig.hand_signal'], derived ['drv.motion.yawing_left']
    s7: atoms ['rel.occupies', 'st.intersection', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.motion.yawing_left']
    s10: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.lane_enters', 'st.lane_direction', 'st.travel_region', 'st.lane', 'st.intersection'], derived []
    s11: atoms ['rel.occupies', 'st.intersection', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.motion.halted', 'drv.motion.yawing_left']

  Compositions (span → node, as, map):
    s8: NRS_484B_413_2 as compliance map {'x': 'y'}

  How each span is written:
    y and j: the turner y is a road user other than x (`existsUser`/`forallUser` "y" with
      `.not (.same x y)`), j an intersection (`existsRegion`/`forallRegion` "intersection" "j").
    s1: ru_aggregate y DEF-NRS-484A-320::vehicle; the same atom is x's class (s10).
    s2: y occupies j, and has `since` it occupied a carrier c2 entering j. Carriers are taken lanes first
      (`viaCarrier`): a lane c entering j that y occupies, or a region of another travel-region kind
      entering j, at an observation at which y occupies no lane entering j (the guard is read at
      that same observation, inside the `since`).
    s3, s7, s8 (`yTurnSince`): one `since`, as the record states it:
      (yawing left ∧ complied with NRS_484B_413_2) SINCE (rises yawing left ∧ x not in j ∧ no
      projected conflict ∧ left signal ∧ complied with NRS_484B_413_2).
      Yawing left is drv_motion_yawing_left y (p.yaw_rate_resolution); its rise is the onset of
      the turn (a turn already under way at the recording's first observation has no onset in
      the recording). s3: the left signal, sig_turn_indicator y left or sig_hand_signal y left,
      is read at the onset only, so an indicator cancelling during the turn does not end the
      selection. s7: at the onset x is not within j (rel_occupies) and not in projected conflict
      with y (prim_closest_approach_within within p.yield_conflict_horizon and
      prim_closest_approach_distance below p.yield_conflict_centre_distance). s8:
      `.rule "NRS_484B_413_2" [("x", "y")]`, compliance, at the onset and at every observation
      after it (Core's `since` is `ψ ∨ (φ ∧ since')`), so a breach that rule finds for this turn
      keeps the selection false for the rest of the turn.
    s10: x occupies a carrier c1 entering j (lanes first, as for s2), or has occupied j since it
      did: one `since (occupies x j) (on c1)`, Core's `since` holding where its right side holds
      now; the directions of c1 and c2 (st_lane_direction, read normalised, by component) have a
      dot product below the negative of p.same_direction_tolerance.
    s11: obligation, for every such y and j (the applicability's whole selection repeated as the
      antecedent): not (x occupies j, x not halted (drv_motion_halted, p.speed_resolution), and
      the projected conflict above).
    s9: residue (the node's).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_253_o2

/-- The binders, as arguments (order and names are the node's). -/
def vX : Arg := .var "x"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pSameDirectionTolerance : Term := .param "p.same_direction_tolerance"
def pSpeedResolution : Term := .param "p.speed_resolution"
def pYawRateResolution : Term := .param "p.yaw_rate_resolution"
def pYieldConflictCentreDistance : Term := .param "p.yield_conflict_centre_distance"
def pYieldConflictHorizon : Term := .param "p.yield_conflict_horizon"

def zeroMetres : Term := .lit Q.zero .metre

/-- The left-turning road user, bound by the applicability's and the obligation's own quantifier. -/
def vY : Arg := .var "y"
def vJ : Arg := .var "j"

def vehicleAggregate : String := "DEF-NRS-484A-320::vehicle"

/-- s1, s10: membership of DEF-NRS-484A-320::vehicle. -/
def isVehicle (u : String) : Formula := .atom "ru_aggregate" [.var u, .lit vehicleAggregate] []

def occ (u r : String) : Formula := .atom "rel_occupies" [.var u, .var r] []
def enters (c j : String) : Formula := .atom "st_lane_enters" [.var c, .var j] []

/-- Road user `u` at an observation occupies carrier `c` entering `j`, lanes first: `c` a lane
    (`isLane`), or a carrier of another travel-region kind while `u` occupies no lane entering `j`
    (the guard of st.lane_enters; `l` is the guard's own variable). -/
def onCarrier (u c j l : String) (isLane : Bool) : Formula :=
  if isLane then .and (occ u c) (enters c j)
  else .and (.and (occ u c) (enters c j))
         (.not (.existsRegion (.lit "lane") l (.and (occ u l) (enters l j))))

/-- A carrier `c` taken lanes first: the lane branch, or the branch of any other travel region (its
    guard written by `onCarrier … false`). -/
def viaCarrier (c : String) (body : Bool → Formula) : Formula :=
  .or (.existsRegion (.lit "lane") c (body true))
      (.existsRegion (.lit "travel_region") c (body false))

/-- s10: the designated directions of carriers `c1` and `c2` are opposed: the cosine of the two
    normalised directions below the negative of p.same_direction_tolerance. -/
def dirComp (c k : String) : Term := .measure "st_lane_direction" [.var c, .lit k]
def opposed (c1 c2 : String) : Formula :=
  .cmp (.add (.mul (dirComp c1 "x") (dirComp c2 "x")) (.mul (dirComp c1 "y") (dirComp c2 "y")))
    .lt (.neg pSameDirectionTolerance)

/-- s2: y within j now, and continuously since it occupied carrier c2 entering j. -/
def yWithin (c2 : String) (isLane : Bool) : Formula :=
  .and (occ "y" "j") (.since (occ "y" "j") (onCarrier "y" c2 "j" "ly" isLane))

/-- s10: x occupies an approach carrier c1 of j, or has occupied j continuously since it did: one
    `since`, which holds where its right side holds at the judged observation (Core's `since` is
    `ψ ∨ (φ ∧ since')`). -/
def xApproaching (c1 : String) (isLane : Bool) : Formula :=
  .since (occ "x" "j") (onCarrier "x" c1 "j" "lx" isLane)

/-- s2 and s10 together: y's entry carrier c2 and x's approach carrier c1, directions opposed. -/
def geometry : Formula :=
  viaCarrier "c2" fun l2 =>
    .and (yWithin "c2" l2)
      (viaCarrier "c1" fun l1 => .and (xApproaching "c1" l1) (opposed "c1" "c2"))

/-- s3: y shows a left turn indicator or a left hand signal. -/
def ySignalsLeft : Formula :=
  .or (.atom "sig_turn_indicator" [vY, .lit "left"] [])
      (.atom "sig_hand_signal" [vY, .lit "left"] [])

/-- Projected conflict of x and y: the closest approach under constant velocities within the
    horizon, at a centre distance below the conflict distance. -/
def conflict : Formula :=
  .and (.derived "prim_closest_approach_within" [vX, vY] [pYieldConflictHorizon])
       (.cmp (.quantity "prim_closest_approach_distance" [vX, vY] [pYieldConflictHorizon])
          .lt pYieldConflictCentreDistance)

def yYawingLeft : Formula := .derived "drv_motion_yawing_left" [vY] [pYawRateResolution]

/-- s8: y complies with NRS_484B_413_2, its `x` bound to y. -/
def ySignalledAsRequired : Formula := .rule "NRS_484B_413_2" [("x", "y")]

/-- s3, s7, s8: one `since`. y yawing left and complying with NRS_484B_413_2 at every observation
    since the onset of its turn (the rise of yawing left), at which onset x was neither within j
    nor in projected conflict with y, y showed a left signal and complied with NRS_484B_413_2. -/
def yTurnSince : Formula :=
  .since (.and yYawingLeft ySignalledAsRequired)
    (.and (.and (.rises yYawingLeft) (.and (.not (occ "x" "j")) (.not conflict)))
      (.and ySignalsLeft ySignalledAsRequired))

/-- The whole selection of the turner y and the intersection j (applicability and obligation). -/
def selection : Formula :=
  .and (.and (.not (.same vX vY)) (isVehicle "y"))
    (.and geometry yTurnSince)

/-- s11: x fails to grant precedence: it moves within j while in projected conflict with y. -/
def notYielding : Formula :=
  .and (.and (occ "x" "j") (.not (.derived "drv_motion_halted" [vX] [pSpeedResolution]))) conflict

/-- Class of `x`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsX : Formula := isVehicle "x"

/-- Applicability: s1 (condition): The driver of a vehicle; s2 (condition): within an intersection; s3 (condition): intending to turn to the left; s7 (condition): but such driver, having so yielded; s8 (condition): and having given a signal when and as required,; s9 (condition): may make such left turn -/
def applicability : Formula :=
  .existsUser "y" (.existsRegion (.lit "intersection") "j" selection)

/-- Obligation: s11 (obligation): shall yield the right-of-way to the vehicle making the left turn. -/
def obligation : Formula :=
  .forallUser "y" (.forallRegion (.lit "intersection") "j" (.implies selection (.not notYielding)))

def rule : Rule :=
  { id := "NRS_484B_253_o2"
    laws := ["NRS-484B-253"]
    binders :=
      [ { name := "x", cls := clsX } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := ["the words grant the turner the permission whose exercise the obligation's 'the vehicle making the left turn' reads; they add no condition beyond it, so the duty is the same whether or not they are read."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_253_o2
