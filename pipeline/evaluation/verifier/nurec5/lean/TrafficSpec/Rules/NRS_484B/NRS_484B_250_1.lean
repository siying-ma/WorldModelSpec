/-
  NRS_484B_250_1 — NRS-484B-250-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 1.
    s2 (subject): The driver of a vehicle
    s3 (trigger): approaching an intersection
    s4 (obligation): shall yield the right-of-way
    s5 (condition): to a vehicle which has entered the intersection from a different highway.
    s6 (boilerplate): 5.
    s7 (reference): Except as otherwise provided in subsection 4 [NRS-484B-250-4],
    s8 (exception): this section does not apply at intersections controlled by official traffic-control devices
    s9 (exception): or to vehicles approaching each other from opposite directions,
    s10 (exception): when the driver of one of the vehicles
    s11 (exception): is intending to
    s12 (exception): or is making a left turn.

  Elements (span → atoms, derived):
    s2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s3: atoms ['rel.occupies', 'st.intersection', 'st.lane_enters', 'st.travel_region', 'st.lane'], derived []
    s5: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.intersection', 'st.lane_enters', 'st.on_way', 'st.highway', 'st.travel_region', 'st.lane'], derived []
    s8: atoms ['dev.traffic_signal', 'dev.stop_sign', 'dev.yield_sign', 'dev.governs', 'st.lane_enters', 'st.intersection', 'st.travel_region'], derived []
    s9: atoms ['st.lane_direction', 'st.lane_enters', 'rel.occupies', 'st.travel_region'], derived []
    s10: atoms ['sig.turn_indicator', 'sig.hand_signal'], derived []
    s12: atoms ['rel.occupies', 'st.intersection'], derived ['drv.motion.yawing_left']

  No effect (span → node, reason; no formula reads it, its witnesses evaluate it beside this rule):
    s7: NRS_484B_250_4_o1 disjoint map {'x': 'x'} — witnesses no_effect_1_target, no_effect_1_node
    s7: NRS_484B_250_4_o2 disjoint map {'x': 'x'} — witnesses no_effect_2_target, no_effect_2_node

  How each span is written.
    s2  `clsX`: ru_aggregate x DEF-NRS-484A-320::vehicle.
    s3  `approach`: x's approach carrier c1 of j (`carrier`): a travel region x occupies that enters j
        (st_lane_enters), which is a lane (st_lane) or, where it is of another kind, while x
        occupies no lane entering j (the lanes-first guard of st.lane_enters). "Approaching" is
        `since (occupies x j) (carrier x c1 j)`: x occupies c1 now, or has occupied j at every
        observation since one at which it occupied c1.
    s5  `yEntered`: y occupies j now and has occupied it at every observation since one at which it
        occupied an approach carrier c2 of j (same lanes-first guard); y is a DEF-NRS-484A-320 vehicle
        other than x. "From a different highway": no st.highway region h on which both c1 and c2
        lie (st_on_way).
    s8  `controlled`: some traffic signal, stop sign or yield sign governs (dev_governs) a travel
        region k that is j itself or a carrier entering j. Negated (lifts_duty).
    s9-s12 `excepted`: the designated directions of c1 and c2 (st_lane_direction, read normalised)
        have a dot product below −p.same_direction_tolerance, and one of: x declares int.turn_left
        at j (read at the judged observation), y shows a left turn indicator or a left hand signal,
        or x or y is making a left turn (`makingLeftTurn`): `onceWithin .time
        p.turning_pause_tolerance` (the judged observation or one within the tolerance behind it)
        of the road user occupying j and drv.motion.yawing_left with p.yaw_rate_resolution, both
        read at the same observation, so a heading turning left outside j is no turn at j.
        Negated (lifts_duty).
    s4  `conflict` (the operationalization), judged at every observation the selection holds, x on
        c1 outside j or in j since entering it: x is not at rest (drv.motion.halted,
        p.speed_resolution), and either (a) rel_contact x y, whether or not x occupies j, or (b) x
        occupies j and the bodies' paths conflict (`projectedConflict`):
        prim_closest_approach_within x y (p.yield_conflict_horizon) and the centre distance there
        (prim_closest_approach_distance) is below p.yield_conflict_centre_distance or below half the
        sum of the full body lengths (kin_extent "length" of x and of y). "Below half the sum" is
        written as twice the distance below the sum, so no literal 2 enters. The projection limb
        holds only where the bodies are not held apart across either one's heading (`heldApart a b`,
        for (a, b) = (x, y) and (y, x)): with h_a, h_b the normalised headings (kin_heading "x"/"y"
        components), n_a = (−h_a.y, h_a.x) (h_a turned a quarter left), s = n_a·(p_b − p_a)
        (kin_position), the separation condition |s| ≥ half of (a's width + b's length·|h_a × h_b| +
        b's width·|h_a · h_b|) (kin_extent "width"/"length"), written as |s| + |s| ≥ the sum, and the
        non-closing condition n_a·(v_b − v_a) (kin_velocity) × s ≥ 0.
  Structure. `pair` is the whole selection of (j, y): the class of y, y ≠ x, j not controlled, and
  carriers c1, c2 with x approaching through c1, y having entered from c2, different highways and
  the pair not excepted. Applicability: some intersection j and some road user y satisfy `pair`.
  Obligation: for every intersection j and every road user y, `pair` implies no conflict — the
  selection is written again whole in the obligation (one region across formulas), so the s8
  exception (a property of j) and the s9–s12 exception (a property of the pair x, y, which the
  obligation's "every such y" ranges over) are carried per (j, y).
  No narrowing of this file's own.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_250_1

/-- The binders, as arguments (order and names are the node's). -/
def vX : Arg := .var "x"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pSameDirectionTolerance : Term := .param "p.same_direction_tolerance"
def pSpeedResolution : Term := .param "p.speed_resolution"
def pTurningPauseTolerance : Term := .param "p.turning_pause_tolerance"
def pYawRateResolution : Term := .param "p.yaw_rate_resolution"
def pYieldConflictCentreDistance : Term := .param "p.yield_conflict_centre_distance"
def pYieldConflictHorizon : Term := .param "p.yield_conflict_horizon"

def zeroMetres : Term := .lit Q.zero .metre

/-- A variable as an argument. -/
def v (n : String) : Arg := .var n

def andAll : List Formula → Formula
  | [] => .tt
  | [φ] => φ
  | φ :: rest => .and φ (andAll rest)

def orAll : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (orAll rest)

def vehicleId : String := "DEF-NRS-484A-320::vehicle"

def occ (u r : String) : Formula := .atom "rel_occupies" [v u, v r] []
def entersJ (c j : String) : Formula := .atom "st_lane_enters" [v c, v j] []
def onWay (c h : String) : Formula := .atom "st_on_way" [v c, v h] []

/-- `c` is an approach carrier of `j` for road user `u`: `u` occupies it, it enters `j`, and it is a
    lane or `u` occupies no lane entering `j` (lanes first; `l` is the guard's own variable). -/
def carrier (u c j l : String) : Formula :=
  andAll
    [ occ u c
    , entersJ c j
    , .or (.atom "st_lane" [v c] [])
        (.not (.existsRegion (.lit "lane") l (.and (occ u l) (entersJ l j)))) ]

/-- s3: x approaches j through c1: occupies it now, or has occupied j continuously since it did. -/
def approach : Formula := .since (occ "x" "j") (carrier "x" "c1" "j" "l1")

/-- s5: y has entered j from c2 and occupies j. -/
def yEntered : Formula :=
  .and (occ "y" "j") (.since (occ "y" "j") (carrier "y" "c2" "j" "l2"))

/-- s5: no highway lies under both carriers. -/
def differentHighway : Formula :=
  .not (.existsRegion (.lit "highway") "h" (.and (onWay "c1" "h") (onWay "c2" "h")))

/-- s8: a traffic signal, stop sign or yield sign governs j or a carrier entering j. -/
def governedBy (kind d r : String) : Formula :=
  .existsDevice (.lit kind) d (.atom "dev_governs" [v d, v r] [])

def controlled : Formula :=
  .existsRegion (.lit "travel_region") "k"
    (.and (.or (.same (v "k") (v "j")) (entersJ "k" "j"))
      (orAll [ governedBy "traffic_signal" "d1" "k"
             , governedBy "stop_sign" "d2" "k"
             , governedBy "yield_sign" "d3" "k" ]))

/-- s9: the carriers' designated directions are opposed. -/
def dirComp (c k : String) : Term := .measure "st_lane_direction" [v c, .lit k]

def opposed : Formula :=
  .cmp (.add (.mul (dirComp "c1" "x") (dirComp "c2" "x")) (.mul (dirComp "c1" "y") (dirComp "c2" "y")))
    .lt (.neg pSameDirectionTolerance)

/-- s12: road user `u` is making a left turn: it occupies j and its heading is turning to the left
    at the judged observation or at some observation within the pause tolerance behind it. -/
def makingLeftTurn (u : String) : Formula :=
  .onceWithin .time pTurningPauseTolerance u
    (.and (occ u "j") (.derived "drv_motion_yawing_left" [v u] [pYawRateResolution]))

/-- s10–s12: one of the vehicles intends (x, declared; y, signalled) or is making a left turn. -/
def leftTurn : Formula :=
  orAll
    [ .intent "int.turn_left" vX (v "j")
    , .atom "sig_turn_indicator" [v "y", .lit "left"] []
    , .atom "sig_hand_signal" [v "y", .lit "left"] []
    , makingLeftTurn "x"
    , makingLeftTurn "y" ]

/-- s9–s12: the pair is excepted. -/
def excepted : Formula := .and opposed leftTurn

/-- The whole selection of the intersection `j` and the other vehicle `y`. -/
def pair : Formula :=
  andAll
    [ .atom "ru_aggregate" [v "y", .lit vehicleId] []
    , .not (.same vX (v "y"))
    , .not controlled
    , .existsRegion (.lit "travel_region") "c1"
        (.and approach
          (.existsRegion (.lit "travel_region") "c2"
            (andAll [yEntered, differentHighway, .not excepted]))) ]

/-- s4: the full body length of road user `u` (kin.extent "length"). -/
def bodyLength (u : String) : Term := .measure "kin_extent" [v u, .lit "length"]

/-- s4: the centre distance of x and y at their closest approach within the horizon. -/
def closestDistance : Term :=
  .quantity "prim_closest_approach_distance" [vX, v "y"] [pYieldConflictHorizon]

/-- s4: a component ("x" or "y") of a vector measure of road user `u`. -/
def comp (atom u k : String) : Term := .measure atom [v u, .lit k]
def hdg (u k : String) : Term := comp "kin_heading" u k
def zeroMetresPerSecond : Term := .lit Q.zero .metrePerSecond
def bodyWidth (u : String) : Term := .measure "kin_extent" [v u, .lit "width"]

/-- s4: the component on a's heading normal n_a = (−h_a.y, h_a.x) of b's vector minus a's. -/
def normalDiff (atom a b : String) : Term :=
  .add (.mul (.neg (hdg a "y")) (.sub (comp atom b "x") (comp atom a "x")))
    (.mul (hdg a "x") (.sub (comp atom b "y") (comp atom a "y")))

/-- s4: the bodies of a and b held apart across a's heading: their projections on n_a disjoint
    (twice the centres' separation on n_a at least a's width plus b's length times |h_a × h_b| plus
    b's width times |h_a · h_b|) and not closing (n_a·(v_b − v_a) times n_a·(p_b − p_a) at least
    zero). -/
def heldApart (a b : String) : Formula :=
  let s := normalDiff "kin_position" a b
  let cross := .sub (.mul (hdg a "x") (hdg b "y")) (.mul (hdg a "y") (hdg b "x"))
  let dot := .add (.mul (hdg a "x") (hdg b "x")) (.mul (hdg a "y") (hdg b "y"))
  .and
    (.cmp (.add (.abs s) (.abs s)) .ge
      (.add (bodyWidth a) (.add (.mul (bodyLength b) (.abs cross)) (.mul (bodyWidth b) (.abs dot)))))
    (.cmp (.mul (normalDiff "kin_velocity" a b) s) .ge (.mul zeroMetresPerSecond zeroMetres))

/-- s4 (b): the bodies' paths conflict under constant velocities: a closest approach of the
    centres within the horizon at a distance below the conflict distance or below half the summed
    body lengths (written as twice the distance below the sum, so no literal enters), the bodies
    not held apart across either one's heading. -/
def projectedConflict : Formula :=
  andAll
    [ .derived "prim_closest_approach_within" [vX, v "y"] [pYieldConflictHorizon]
    , .or (.cmp closestDistance .lt pYieldConflictCentreDistance)
        (.cmp (.add closestDistance closestDistance) .lt (.add (bodyLength "x") (bodyLength "y")))
    , .not (.or (heldApart "x" "y") (heldApart "y" "x")) ]

/-- s4: x, not at rest, (a) touches y's body anywhere on its approach, or (b) moves within j while
    their bodies' paths conflict. -/
def conflict : Formula :=
  .and (.not (.derived "drv_motion_halted" [vX] [pSpeedResolution]))
    (.or (.atom "rel_contact" [vX, v "y"] [])
      (.and (occ "x" "j") projectedConflict))

/-- Class of `x`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsX : Formula := .atom "ru_aggregate" [vX, .lit vehicleId] []

/-- Applicability: s3 (trigger): approaching an intersection; s5 (condition): to a vehicle which has entered the intersection from a different highway.; s8 (exception, lifts_duty: negated): this section does not apply at intersections controlled by official traffic-control devices; s9 (exception, lifts_duty: negated): or to vehicles approaching each other from opposite directions,; s10 (exception, lifts_duty: negated): when the driver of one of the vehicles; s11 (exception, lifts_duty: negated): is intending to; s12 (exception, lifts_duty: negated): or is making a left turn. -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "j" (.existsUser "y" pair)

/-- Obligation: s4 (obligation): shall yield the right-of-way -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "j" (.forallUser "y" (.implies pair (.not conflict)))

def rule : Rule :=
  { id := "NRS_484B_250_1"
    laws := ["NRS-484B-250-1"]
    binders :=
      [ { name := "x", cls := clsX } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := ["int.turn_left"]
    facts := []
    operationalizations :=
      [ { standard := "shall yield the right-of-way (DEF-NRS-484A-210: 'the right of one vehicle ... to proceed in a lawful manner in preference to another vehicle ... approaching under such circumstances of direction, speed and proximity as to give rise to the danger of a crash unless one grants precedence to the other')"
          concepts := ["drv.motion.halted", "kin.extent", "kin.heading", "kin.position", "kin.velocity", "prim.closest_approach_distance", "prim.closest_approach_within", "rel.contact", "rel.occupies", "st.intersection"]
          params := ["p.speed_resolution", "p.yield_conflict_horizon", "p.yield_conflict_centre_distance"]
          convention := "The duty binds x at every observation of its approach that the applicability selects (x on its approach carrier c1 outside j, or in j since entering it from c1), not only once x has entered j. x fails to grant y precedence where x is not at rest (drv.motion.halted with p.speed_resolution false) and either (a) their bodies touch or overlap (rel.contact, 'the bodies of two road users ... touch or overlap (a collision)'), at any observation of the approach, whether or not x's footprint yet overlaps j: a moving x whose body reaches y's has not let y proceed in preference, and the contact establishes the danger of a crash outright; or (b) x moves within j (rel.occupies on the st.intersection j) while their bodies' paths conflict under constant velocities: their centres approach within p.yield_conflict_horizon (prim.closest_approach_within) to a centre distance below p.yield_conflict_centre_distance or below half the sum of the two bodies' lengths (prim.closest_approach_distance; kin.extent 'length'), and the bodies are not held apart across either one's heading. Before x's footprint overlaps j, a constant-velocity projection alone is not read as a failure: x outside j can still halt short of j and grant precedence, which a projection at its present velocity does not see, so outside j only an actual contact shows that precedence was not granted. Bodies are held apart across road user a's heading (a either of x and y, b the other) where, by the separating-axis property of two rigid footprints translating at constant velocities, their projections on the axis n_a normal to a's heading (kin.heading, rotated a quarter turn left) are disjoint and do not close: the centres' separation on that axis, |n_a·(p_b − p_a)| (kin.position), is at least half the sum of the bodies' extents on it (a's width, plus b's length times the absolute cross product and b's width times the absolute dot product of the two normalised headings; kin.extent 'width' and 'length'), and the relative velocity on it, n_a·(v_b − v_a) (kin.velocity), times n_a·(p_b − p_a), is at least zero. Such bodies cannot touch at any time under constant velocities, so no centre proximity makes their passing a danger of a crash; two vehicles on separated parallel paths beside each other are therefore not in danger, while vehicles whose paths cross, converge or share a line remain so. The prim atoms are 'not a stand-in for contact, the clearance between bodies, or the danger of a crash' alone: contact, the bodies' extents and their separation across each heading carry what centres omit. Horizon: critical headway of a minor movement crossing a major stream (HCM 6th ed., Exhibit 20-11); centre distance: passenger-car design vehicle length (AASHTO 2018, Table 2-1a)."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_250_1
