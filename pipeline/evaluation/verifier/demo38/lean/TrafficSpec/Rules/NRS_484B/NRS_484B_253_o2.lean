/-
  NRS_484B_253_o2 — NRS-484B-253

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    c1 (condition): The driver of a vehicle
    c2 (condition): within an intersection
    c3 (condition): intending to turn to the left
    c4 (sibling): shall yield
    c5 (sibling): the right-of-way
    c6 (sibling): to any vehicle approaching from the opposite direction
    c7 (sibling): which is within the intersection
    c8 (sibling): or so close thereto as to constitute an immediate hazard,
    k1 (condition): but such driver, having so yielded
    k2 (condition): and having given a signal
    k3 (reference): when and as required,
    k4 (condition): may make such left turn
    k5 (subject): and the drivers of all other vehicles
    k6 (condition): approaching the intersection from the opposite direction
    k7 (obligation): shall yield
    k8 (standard): the right-of-way
    k9 (condition): to the vehicle making the left turn.

  Elements (span → atoms, derived):
    c1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c2: atoms ['rel.occupies', 'st.intersection'], derived []
    k2: atoms ['sig.turn_indicator', 'sig.hand_signal', 'rel.occupies', 'st.lane_enters', 'st.lane', 'st.roadway'], derived []
    k4: atoms ['rel.occupies', 'st.intersection'], derived ['drv.motion.at_rest', 'drv.position.enters_region']
    k5: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    k6: atoms ['rel.occupies', 'st.lane_enters', 'st.lane_direction', 'st.intersection', 'st.lane', 'st.roadway'], derived ['drv.position.enters_region']
    k7: atoms [], derived ['drv.motion.at_rest']
    k9: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.intersection'], derived ['drv.motion.left_turn']

  Compositions (span → node, as, map):
    k1: NRS_484B_253_o1 as compliance map {'ego': 't'}

  How each span is written.
    k5 (subject): binder `ego`, class `ru_aggregate ego DEF-NRS-484A-320::vehicle`.
    c1/k9 (the turning vehicle t): a road user `t` of the scene, `ru_aggregate t …vehicle`, not the
      subject (`.not (.same ego t)`).
    c2/k9 (the intersection I): `existsRegion intersection i`, with `rel_occupies t i` in the turn
      start and in the continuity of the turn (below).
    c3/k4 (turn start, `turnStart`): `intent int.left_turn t i` and either t entered I not at rest
      (`drv_position_enters_region t i` and not `drv_motion_at_rest t`) or, occupying I, left rest
      (`rel_occupies t i` and `rises (not at_rest t)`: not at rest here, at rest at the observation
      before).
    k9 (the turn under way): `since φ ψ` with ψ the turn start and φ "t occupies I and no later turn
      start": `rel_occupies t i ∧ ¬(intent t i ∧ rises ¬at_rest t)`. While t occupies I at
      consecutive observations, `enters_region t i` is false, so a later turn start can only be the
      leaving-rest one: φ is "occupies I and not a turn start" on the stretch since ψ, so ψ is the
      latest turn start. At the judged observation `intent t i ∨ drv_motion_left_turn t` (window
      p.turn_window, angle p.left_turn_min_angle, yaw tolerance p.yaw_rate_resolution).
    k1 (composition, compliance): `.rule "NRS_484B_253_o1" [("ego","t")]`, inside ψ, so it is read at
      the latest turn start.
    k2 (signal): inside ψ, for a carrier d of kind lane or roadway that t entered I from
      (`enteredFrom`: `st_lane_enters d i` and `since (rel_occupies t i) (rel_occupies t d ∧
      ¬rel_occupies t i)`: d occupied at the last observation before t's present stay in I), the
      signal at the turn start or at some observation since t last began to occupy d:
      `since (¬rises (rel_occupies t d)) (sig_turn_indicator t left ∨ sig_hand_signal t left)`.
    k6 (approach): for a carrier c of kind lane or roadway, `st_lane_enters c i` and either the
      subject occupies c, or it enters I here (`drv_position_enters_region ego i`) having occupied c
      at the observation before and not now (`rises ¬rel_occupies ego c`; where it still occupies c
      the first limb holds). "From the opposite direction": for a carrier e t entered I from
      (`enteredFrom`, read at the judged observation, where t has occupied I continuously since it
      entered), the scalar product of the `st_lane_direction` of c and e below minus
      p.opposite_direction_tolerance.
    Carrier kinds: "lane or roadway" is written as a disjunction of two region quantifiers over the
      same body (`carrier`).
    Choice: the carrier t entered I from is bound twice, once for the signal (inside the turn start)
      and once for the direction (at the judged observation); where t entered from one carrier
      (a carrier is the one occupied at the observation before entry) both bind the same region.
    k7/k8 (obligation): for every intersection i and road user t satisfying the whole selection above
      (repeated), `drv_motion_at_rest ego ∨ ¬(prim_closest_approach_within ego t h ∧
      prim_closest_approach_distance ego t h < clearance)`, h = p.right_of_way_horizon,
      clearance = p.right_of_way_clearance.
    k3: the node's residue.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_253_o2

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pLeftTurnMinAngle : Term := .param "p.left_turn_min_angle"
def pOppositeDirectionTolerance : Term := .param "p.opposite_direction_tolerance"
def pRightOfWayClearance : Term := .param "p.right_of_way_clearance"
def pRightOfWayHorizon : Term := .param "p.right_of_way_horizon"
def pSpeedResolution : Term := .param "p.speed_resolution"
def pTurnWindow : Term := .param "p.turn_window"
def pYawRateResolution : Term := .param "p.yaw_rate_resolution"

def zeroMetres : Term := .lit Q.zero .metre

/-- The admitted aggregate of c1, k5, k9. -/
def vehicle (u : String) : Formula :=
  .atom "ru_aggregate" [.var u, .lit "DEF-NRS-484A-320::vehicle"] []

/-- rel.occupies: road user `u`'s footprint overlaps region `r`. -/
def occ (u r : String) : Formula := .atom "rel_occupies" [.var u, .var r] []

/-- st.lane_enters: carrier `c` is an approach to intersection `i`. -/
def entersI (c i : String) : Formula := .atom "st_lane_enters" [.var c, .var i] []

/-- drv.motion.at_rest. -/
def atRest (u : String) : Formula := .derived "drv_motion_at_rest" [.var u] [pSpeedResolution]

/-- drv.position.enters_region. -/
def entersRegion (u r : String) : Formula := .derived "drv_position_enters_region" [.var u, .var r] []

/-- c3: the declared left-turn intention of `u` at `i`. -/
def leftIntent (u i : String) : Formula := .intent "int.left_turn" (.var u) (.var i)

/-- A carrier of the node: a region of kind lane or of kind roadway. -/
def carrier (v : String) (body : Formula) : Formula :=
  .or (.existsRegion (.lit "lane") v body) (.existsRegion (.lit "roadway") v body)

/-- k2: a left signal given, by the indicator or by the arm. -/
def leftSignal (u : String) : Formula :=
  .or (.atom "sig_turn_indicator" [.var u, .lit "left"] [])
      (.atom "sig_hand_signal" [.var u, .lit "left"] [])

/-- c3/k4: a turn start of `t` at `i`. -/
def turnStart (t i : String) : Formula :=
  .and (leftIntent t i)
    (.or (.and (entersRegion t i) (.not (atRest t)))
         (.and (occ t i) (.rises (.not (atRest t)))))

/-- k9: `t` occupies `i` and makes no later turn start (on a stretch of continuous occupancy, only
    the leaving-rest turn start can recur). -/
def noLaterTurnStart (t i : String) : Formula :=
  .and (occ t i) (.not (.and (leftIntent t i) (.rises (.not (atRest t)))))

/-- The carrier `d` that `t` entered `i` from: an approach to `i` that `t` occupied at the last
    observation before its present stay in `i`. -/
def enteredFrom (t i d : String) : Formula :=
  .and (entersI d i) (.since (occ t i) (.and (occ t d) (.not (occ t i))))

/-- k2: the signal at this observation or at some observation since `t` last began to occupy `d`. -/
def signalSince (t d : String) : Formula :=
  .since (.not (.rises (occ t d))) (leftSignal t)

def dirComp (c k : String) : Term := .measure "st_lane_direction" [.var c, .lit k]

/-- k6: the designated directions of carriers `c` and `e` opposed. -/
def opposite (c e : String) : Formula :=
  .cmp (.add (.mul (dirComp c "x") (dirComp e "x")) (.mul (dirComp c "y") (dirComp e "y")))
    .lt (.neg pOppositeDirectionTolerance)

/-- k6: road user `u` approaches `i` through carrier `c`. -/
def approaches (u c i : String) : Formula :=
  .and (entersI c i)
    (.or (occ u c) (.and (entersRegion u i) (.rises (.not (occ u c)))))

/-- k9: the turn still under way at the judged observation. -/
def underWay (t i : String) : Formula :=
  .or (leftIntent t i)
    (.derived "drv_motion_left_turn" [.var t] [pTurnWindow, pLeftTurnMinAngle, pYawRateResolution])

/-- The selection: road user `t`, making the left turn at intersection `i`, having yielded (k1)
    and signalled (k2) at its latest turn start, with the subject approaching `i` from the
    opposite direction (k6). -/
def turning (i t : String) : Formula :=
  .and (vehicle t)
  (.and (.not (.same vEgo (.var t)))
  (.and (underWay t i)
  (.and (.since (noLaterTurnStart t i)
          (.and (turnStart t i)
          (.and (.rule "NRS_484B_253_o1" [("ego", t)])
                (carrier "d" (.and (enteredFrom t i "d") (signalSince t "d"))))))
        (carrier "c" (.and (approaches "ego" "c" i)
          (carrier "e" (.and (enteredFrom t i "e") (opposite "c" "e"))))))))

/-- k7/k8: at rest, or not in conflict with `t`. -/
def yields (t : String) : Formula :=
  .or (atRest "ego")
    (.not (.and (.derived "prim_closest_approach_within" [vEgo, .var t] [pRightOfWayHorizon])
                (.cmp (.quantity "prim_closest_approach_distance" [vEgo, .var t] [pRightOfWayHorizon])
                  .lt pRightOfWayClearance)))

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsEgo : Formula := vehicle "ego"

/-- Applicability: c1 (condition): The driver of a vehicle; c2 (condition): within an intersection; c3 (condition): intending to turn to the left; k1 (condition): but such driver, having so yielded; k2 (condition): and having given a signal; k4 (condition): may make such left turn; k6 (condition): approaching the intersection from the opposite direction; k9 (condition): to the vehicle making the left turn. -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "i" (.existsUser "t" (turning "i" "t"))

/-- Obligation: k7 (obligation): shall yield; k8 (standard): the right-of-way -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "i" (.forallUser "t" (.implies (turning "i" "t") (yields "t")))

def rule : Rule :=
  { id := "NRS_484B_253_o2"
    laws := ["NRS-484B-253"]
    binders :=
      [ { name := "ego", cls := clsEgo } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := ["int.left_turn"]
    facts := []
    operationalizations :=
      [ { standard := "the right-of-way: precedence where the two approach \"under such circumstances of direction, speed and proximity as to give rise to the danger of a crash\" (DEF-NRS-484A-210)"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.right_of_way_horizon", "p.right_of_way_clearance"]
          convention := "Time-to-collision conflict criterion of the traffic conflict technique: conflict where, under constant velocities, the centres of the subject and the turning vehicle reach their closest approach within the horizon (prim.closest_approach_within) at a centre distance below the clearance (prim.closest_approach_distance); direction, speed and proximity enter through the velocities and positions read."
          surrogate := false } ]
    residues := ["\"when and as required\" refers to the signalling requirements of NRS 484B.413, a law outside this corpus; the condition reads the signal given (k2) and omits that law's timing and manner requirements."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_253_o2
