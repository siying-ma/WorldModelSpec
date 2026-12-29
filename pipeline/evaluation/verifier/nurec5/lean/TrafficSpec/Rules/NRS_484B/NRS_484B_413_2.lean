/-
  NRS_484B_413_2 — NRS-484B-413-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 2.
    s3 (obligation): A signal of intention to turn right or left, or otherwise turn a vehicle from a direct course, shall be given continuously during
    s3b (condition): not less than the last 100 feet traveled
    s4 (condition): in a business or residential district
    s5 (condition): and not less than the last 300 feet traveled
    s6 (condition): in any other area
    s7 (trigger): prior to changing the course of a vehicle.
    s8 (condition): This rule shall be observed, regardless of the weather.

  Elements (span → atoms, derived):
    s3: atoms ['sig.turn_indicator', 'sig.hand_signal', 'st.lane_adjacency', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s3b: atoms ['kin.path_length'], derived []
    s5: atoms ['kin.path_length'], derived []
    s7: atoms ['rel.occupies', 'st.lane', 'st.intersection', 'st.driveway_or_alley_entrance', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived ['drv.lane.entering_adjacent_lane', 'drv.motion.turned_left_since_entering', 'drv.motion.turned_right_since_entering', 'drv.motion.turning']

  Literals the text states (each written through its Units constructor):
    s3b: 100 ft — 100 feet
    s5: 300 ft — 300 feet

  No magnitude below is this file's own: parameters name the reading, literals are the text's.

  How each span is written:
    s7: the course change is recognized at the judged observation. (a) A lane change: for lanes
        l, m (st.lane) occupied by x, drv_lane_entering_adjacent_lane(x, l, m; p.turn_heading_cos),
        which holds only at the observation where x's footprint first overlaps m (its
        recognition). (b) A turn at a region r of kind intersection or driveway_or_alley_entrance:
        x entered r at some observation so far (`since (not rises occ) (rises occ)`, through
        rel.occupies, which anchors r), x's footprint overlaps r here, and turned_left /
        turned_right_since_entering(x, r) rises here: the turn is recognized during x's current
        traversal of r, so a heading change made after x left r (at another region) is no turn at r. The entry conjunct also keeps the rule decided (not applicable) before x
        enters r, where the turn concepts are undefined.
    s3: the signal for side S is sig.turn_indicator = S or sig.hand_signal = S. The side of a lane
        change is st.lane_adjacency(l, left/right, m); of a turn, the hand of the concept that rises.
    s3b/s4, s5/s6: the signal over the last 100 ft in every area (the last 300 ft contain them), and
        over the last 300 ft where asm.inside_business_or_residential_district is declared false;
        each `not onceWithin(.path, d, x, not signal S)` with d the literal 100 ft / 300 ft (a .path
        window reads kin.path_length).
    Onset (s7, the same for a lane change and a turn): with TURN = drv_motion_turning(x;
        p.yaw_rate_resolution) and BEGIN = rises(onceWithin(.time, p.turning_pause_tolerance, x,
        TURN)) (x turning here after it turned at no observation of the last
        p.turning_pause_tolerance behind the observation before; a shorter pause of the yaw rate
        within the movement keeps the onceWithin true and starts no new movement), the signal
        windows W are read at the latest observation at or before the recognition at which BEGIN
        holds, `(not BEGIN) since (BEGIN and W)`, or, where BEGIN has held at no observation so
        far (`not (tt since BEGIN)`), at the recognition itself.
    The obligation restates each selection (lanes l, m with the lane-change concept; regions r with
    the entry and the turn's rise) so it speaks of the same course change.
  No choice beyond the record's reading was made: no narrowing of my own.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_413_2

/-- The binders, as arguments (order and names are the node's). -/
def vX : Arg := .var "x"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHeadingSinceStepCarlaSceneGraph : Term := .param "p.heading_since_step_carla_scene_graph"
def pLeftTurnMinAngle : Term := .param "p.left_turn_min_angle"
def pRightTurnMinAngle : Term := .param "p.right_turn_min_angle"
def pTurnHeadingCos : Term := .param "p.turn_heading_cos"
def pTurningPauseTolerance : Term := .param "p.turning_pause_tolerance"
def pYawRateResolution : Term := .param "p.yaw_rate_resolution"

def zeroMetres : Term := .lit Q.zero .metre

/-- The text's literals (s3b, s5). -/
def ft100 : Term := .lit (Units.feet 100) .metre
def ft300 : Term := .lit (Units.feet 300) .metre

def vL : Arg := .var "l"
def vM : Arg := .var "m"
def vR : Arg := .var "r"

/-- Class of `x`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsX : Formula := .atom "ru_aggregate" [vX, .lit "DEF-NRS-484A-320::vehicle"] []

def occ (r : Arg) : Formula := .atom "rel_occupies" [vX, r] []

/-- s7 (a): a lane change from lane l into its neighbour m, recognized here. -/
def laneChange : Formula :=
  .and (occ vL) (.and (occ vM)
    (.derived "drv_lane_entering_adjacent_lane" [vX, vL, vM] [pTurnHeadingCos]))

/-- s7 (b): x entered r at some observation so far (the onset exists). -/
def entered : Formula := .since (.not (.rises (occ vR))) (.rises (occ vR))

def turnedLeft : Formula :=
  .derived "drv_motion_turned_left_since_entering" [vX, vR] [pLeftTurnMinAngle, pHeadingSinceStepCarlaSceneGraph]
def turnedRight : Formula :=
  .derived "drv_motion_turned_right_since_entering" [vX, vR] [pRightTurnMinAngle, pHeadingSinceStepCarlaSceneGraph]

/-- s7 (b): a turn left (right) at r recognized here, while x's footprint overlaps r: the turn is
    made at r during the traversal whose entry is its onset, not after x has left r. -/
def turnLeftAt : Formula := .and entered (.and (occ vR) (.rises turnedLeft))
def turnRightAt : Formula := .and entered (.and (occ vR) (.rises turnedRight))

/-- Applicability: s7, the course change recognized at the judged observation: a lane change, or a
    turn at an intersection or at a driveway or alley entrance. s4/s6 select the window and live in
    the obligation; s8 is a residue. -/
def applicability : Formula :=
  .or (.existsRegion (.lit "lane") "l" (.existsRegion (.lit "lane") "m" laneChange))
    (.or (.existsRegion (.lit "intersection") "r" (.or turnLeftAt turnRightAt))
         (.existsRegion (.lit "driveway_or_alley_entrance") "r" (.or turnLeftAt turnRightAt)))

/-- s3: the signal for side `side` (indicator or arm signal). -/
def signalFor (side : String) : Formula :=
  .or (.atom "sig_turn_indicator" [vX, .lit side] []) (.atom "sig_hand_signal" [vX, .lit side] [])

/-- s3 with s3b/s4 and s5/s6: the signal given at every observation of the last 100 ft travelled, in
    every area (in any other area the last 300 ft contain them), and of the last 300 ft travelled
    where the reading declares the scene outside a business or residential district; each window
    cut at the recording's first observation. -/
def givenContinuously (side : String) : Formula :=
  .and (.not (.onceWithin .path ft100 "x" (.not (signalFor side))))
       (.implies (.not (.asm "asm.inside_business_or_residential_district"))
          (.not (.onceWithin .path ft300 "x" (.not (signalFor side)))))

/-- s7: x's heading is changing (its yaw rate above the resolution). -/
def turning : Formula := .derived "drv_motion_turning" [vX] [pYawRateResolution]

/-- s7: x begins turning here: turning here after it turned at no observation of the last
    p.turning_pause_tolerance behind the observation before (that window cut at the recording's
    first observation); a shorter pause within the movement is no new beginning. -/
def begins : Formula := .rises (.onceWithin .time pTurningPauseTolerance "x" turning)

/-- The signal judged at the onset of the course change recognized here: the latest observation at
    which x began turning, or, where it began turning at no observation so far, here. -/
def atOnset (side : String) : Formula :=
  .or (.since (.not begins) (.and begins (givenContinuously side)))
      (.and (.not (.since .tt begins)) (givenContinuously side))

def turnDuty : Formula :=
  .and (.implies turnLeftAt (atOnset "left")) (.implies turnRightAt (atOnset "right"))

/-- Obligation: s3, for each course change recognized here, judged at its onset with its side. -/
def obligation : Formula :=
  .and
    (.forallRegion (.lit "lane") "l" (.forallRegion (.lit "lane") "m"
      (.implies laneChange
        (.and (.implies (.atom "st_lane_adjacency" [vL, .lit "left", vM] []) (atOnset "left"))
              (.implies (.atom "st_lane_adjacency" [vL, .lit "right", vM] []) (atOnset "right"))))))
    (.and (.forallRegion (.lit "intersection") "r" turnDuty)
          (.forallRegion (.lit "driveway_or_alley_entrance") "r" turnDuty))

def rule : Rule :=
  { id := "NRS_484B_413_2"
    laws := ["NRS-484B-413-2"]
    binders :=
      [ { name := "x", cls := clsX } ]
    applicability := applicability
    obligation := obligation
    assumptions := ["asm.inside_business_or_residential_district", "asm.inside_business_or_residential_district"]
    intentions := []
    facts := []
    operationalizations := []
    residues := ["'regardless of the weather' removes no situation from the duty and adds none: the duty is the same in every weather, so no weather atom is read."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_413_2
