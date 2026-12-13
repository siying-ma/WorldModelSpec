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
    s4: atoms ['rel.occupies', 'st.intersection', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.motion.halted']
    s5: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.intersection', 'st.lane_enters', 'st.on_way', 'st.highway', 'st.travel_region', 'st.lane'], derived []
    s8: atoms ['dev.traffic_signal', 'dev.stop_sign', 'dev.yield_sign', 'dev.governs', 'st.lane_enters', 'st.intersection', 'st.travel_region'], derived []
    s9: atoms ['st.lane_direction', 'st.lane_enters', 'rel.occupies', 'st.travel_region'], derived []
    s10: atoms ['sig.turn_indicator', 'sig.hand_signal'], derived []
    s12: atoms [], derived ['drv.motion.turned_left_since_entering']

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
        x or y has turned left since entering j (drv.motion.turned_left_since_entering with
        p.left_turn_min_angle and the run's step parameter). Negated (lifts_duty).
    s4  `conflict`: x occupies j, x is not at rest (drv.motion.halted, p.speed_resolution), and the
        closest approach of x and y under constant velocities lies within p.yield_conflict_horizon
        at a centre distance below p.yield_conflict_centre_distance.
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
def pHeadingSinceStepCarlaSceneGraph : Term := .param "p.heading_since_step_carla_scene_graph"
def pLeftTurnMinAngle : Term := .param "p.left_turn_min_angle"
def pSameDirectionTolerance : Term := .param "p.same_direction_tolerance"
def pSpeedResolution : Term := .param "p.speed_resolution"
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

/-- s12: road user `u` has turned left since entering j. -/
def turnedLeft (u : String) : Formula :=
  .derived "drv_motion_turned_left_since_entering" [v u, v "j"]
    [pLeftTurnMinAngle, pHeadingSinceStepCarlaSceneGraph]

/-- s10–s12: one of the vehicles intends (x, declared; y, signalled) or is making a left turn. -/
def leftTurn : Formula :=
  orAll
    [ .intent "int.turn_left" vX (v "j")
    , .atom "sig_turn_indicator" [v "y", .lit "left"] []
    , .atom "sig_hand_signal" [v "y", .lit "left"] []
    , turnedLeft "x"
    , turnedLeft "y" ]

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

/-- s4: x moves within j into a projected conflict with y. -/
def conflict : Formula :=
  andAll
    [ occ "x" "j"
    , .not (.derived "drv_motion_halted" [vX] [pSpeedResolution])
    , .derived "prim_closest_approach_within" [vX, v "y"] [pYieldConflictHorizon]
    , .cmp (.quantity "prim_closest_approach_distance" [vX, v "y"] [pYieldConflictHorizon])
        .lt pYieldConflictCentreDistance ]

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
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_250_1
