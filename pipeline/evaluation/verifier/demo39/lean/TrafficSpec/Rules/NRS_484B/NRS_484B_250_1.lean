/-
  NRS_484B_250_1 — NRS-484B-250-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 1.
    s2 (subject): The driver of a vehicle
    s3 (trigger): approaching an intersection
    s4 (obligation): shall yield
    s5 (standard): the right-of-way
    s6 (condition): to a vehicle which has entered the intersection from a different highway
    s7 (boilerplate): 5.
    s8 (reference): Except as otherwise provided in subsection 4 [NRS-484B-250-4]
    s9 (exception): this section does not apply at intersections controlled by official traffic-control devices
    s10 (exception): or to vehicles approaching each other from opposite directions
    s11 (exception): when the driver of one of the vehicles
    s12 (exception): is intending to
    s13 (exception): or is making a left turn

  Elements (span → atoms, derived):
    s2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s3: atoms ['rel.occupies', 'st.lane_enters', 'st.intersection', 'st.travel_region'], derived []
    s4: atoms ['rel.occupies', 'st.intersection'], derived []
    s6: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.intersection', 'st.lane_enters', 'st.on_way', 'st.highway', 'st.travel_region'], derived []
    s9: atoms ['dev.governs', 'dev.traffic_signal', 'dev.stop_sign', 'dev.yield_sign', 'dev.lane_control_signal', 'dev.pedestrian_signal', 'dev.crossing_warning_signal', 'dev.speed_limit_beacon', 'dev.speed_limit_sign', 'dev.regulatory_sign', 'dev.zone_sign', 'dev.railway_signal_or_gate', 'dev.temporary_traffic_control', 'st.lane_enters', 'st.intersection', 'st.travel_region'], derived []
    s10: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.lane_enters', 'st.travel_region'], derived ['drv.road.opposed_directions']
    s11: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s13: atoms [], derived ['drv.motion.left_turn']

  No effect (span → node, reason; no formula reads it, its witnesses evaluate it beside this rule):
    s8: NRS_484B_250_4_o1 disjoint map {'ego': 'ego'} — witnesses no_effect_1_target, no_effect_1_node
    s8: NRS_484B_250_4_o2 disjoint map {'ego': 'ego'} — witnesses no_effect_2_target, no_effect_2_node

  How each span is written:
    s2: the ego's class is `ru_aggregate ego "DEF-NRS-484A-320::vehicle"`.
    s3: some intersection x and some travel region c with `st_lane_enters c x`, where the ego occupies
        c and not x (approaching), or enters x from c at the judged observation (`entersFrom`).
    s4: the duty is judged at the observation of entry: `entersFrom ego x c` is
        `occ ego x ∧ rises (occ ego x ∨ ¬occ ego c)`, i.e. the footprint overlaps x here and at the
        observation before overlapped c and not x. At an approaching observation without entry the
        obligation's antecedent is false, so the ego complies.
    s5: `prim_closest_approach_within ego o h` and
        `prim_closest_approach_distance ego o h < p.yield_conflict_clearance`, h = p.yield_conflict_horizon.
    s6: a road user o of the aggregate, not the ego, with `since (occ o x) (entersFrom o x cp)` for a
        travel region cp entering x: o's current stay in x began by entering from cp (the carrier o
        occupied at the observation before its footprint first overlapped x); a highway h with
        `st_on_way cp h` and not `st_on_way c h`.
    s9: no device of the twelve sign/signal/temporary kinds governs x or a travel region entering x
        (`dev_governs`, `st_lane_enters`); negated in the applicability, and, as it speaks of the
        selected intersection, repeated negated in the obligation's selection of x (rule 3c).
    s10–s13: inside the quantifier over o, the pair is excepted where
        `drv_road_opposed_directions c cp` and (the ego or o declares `int.left_turn` at x, or
        `drv_motion_left_turn` holds of the ego or o). The record's obligation puts this exception on
        the pair (ego, o) — "there is no vehicle o such that ... the pair is not excepted" — so it
        lifts the duty toward that vehicle only; it is written there, not in the applicability,
        where it would lift the duty toward every other vehicle as well.
    The obligation repeats the applicability's whole selection of x and c (entry from c entering x,
    x uncontrolled) and requires the duty for every such x and c.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_250_1

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pLeftTurnMaxAngle : Term := .param "p.left_turn_max_angle"
def pLeftTurnMinAngle : Term := .param "p.left_turn_min_angle"
def pOpposedDirectionTolerance : Term := .param "p.opposed_direction_tolerance"
def pTurnWindow : Term := .param "p.turn_window"
def pYieldConflictClearance : Term := .param "p.yield_conflict_clearance"
def pYieldConflictHorizon : Term := .param "p.yield_conflict_horizon"

def zeroMetres : Term := .lit Q.zero .metre

/-- s2/s6/s10/s11: membership of the admitted aggregate `DEF-NRS-484A-320::vehicle`. -/
def isVehicle (u : String) : Formula :=
  .atom "ru_aggregate" [.var u, .lit "DEF-NRS-484A-320::vehicle"] []

/-- `rel.occupies`: road user `u`'s footprint overlaps region `r`. -/
def occ (u r : String) : Formula := .atom "rel_occupies" [.var u, .var r] []

/-- `st.lane_enters`: carrier `c` is an approach to intersection `x` (its entrance end). -/
def entersX (c x : String) : Formula := .atom "st_lane_enters" [.var c, .var x] []

/-- s3: road user `u` approaches `x` through `c` without having entered it: it occupies `c` and
    does not occupy `x`. -/
def approaching (u x c : String) : Formula := .and (occ u c) (.not (occ u x))

/-- s3/s4/s6: road user `u` enters `x` from `c` at this observation: its footprint overlaps `x`
    here, and at the observation before it did not overlap `x` and overlapped `c`. Written as
    `occ x ∧ rises (occ x ∨ ¬occ c)`: the disjunction is false at the observation before exactly
    where `u` was then in `c` and not in `x`. -/
def entersFrom (u x c : String) : Formula :=
  .and (occ u x) (.rises (.or (occ u x) (.not (occ u c))))

/-- s9: the device kinds of the ontology that are signs, signals or temporary devices placed by a
    public authority (`dev.human_direction` is not one). -/
def deviceKinds : List String :=
  [ "traffic_signal", "stop_sign", "yield_sign", "lane_control_signal", "pedestrian_signal"
  , "crossing_warning_signal", "speed_limit_beacon", "speed_limit_sign", "regulatory_sign"
  , "zone_sign", "railway_signal_or_gate", "temporary_traffic_control" ]

/-- s9: a device of kind `k` controls intersection `x`: it governs `x` itself, or a carrier that
    enters `x`. The carriers range over the travel regions other than `x` itself: `x` is no
    carrier entering `x` (an intersection carries no entrance end), and its own governance is
    the first disjunct. -/
def controlledByKind (k x : String) : Formula :=
  .existsDevice (.lit k) "d"
    (.or (.atom "dev_governs" [.var "d", .var x] [])
         (.existsRegion (.lit "travel_region") "ca"
            (.and (.not (.same (.var "ca") (.var x)))
              (.and (entersX "ca" x) (.atom "dev_governs" [.var "d", .var "ca"] [])))))

def anyOf : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (anyOf rest)

/-- s9: intersection `x` is controlled by an official traffic-control device. -/
def controlled (x : String) : Formula := anyOf (deviceKinds.map (controlledByKind · x))

/-- s10–s13: the pair is excepted: the carriers `c` (the ego's) and `cp` (o's) have opposite
    designated directions, and the ego or o declares a left turn at `x` or is making one. -/
def excepted (x c cp : String) : Formula :=
  .and (.derived "drv_road_opposed_directions" [.var c, .var cp] [pOpposedDirectionTolerance])
       (anyOf
         [ .intent "int.left_turn" vEgo (.var x)
         , .intent "int.left_turn" (.var "o") (.var x)
         , .derived "drv_motion_left_turn" [vEgo] [pTurnWindow, pLeftTurnMinAngle, pLeftTurnMaxAngle]
         , .derived "drv_motion_left_turn" [.var "o"] [pTurnWindow, pLeftTurnMinAngle, pLeftTurnMaxAngle] ])

/-- s5: the right-of-way is owed (traffic-conflict technique): under constant velocities the
    centres of the ego and o approach within the horizon at a centre distance below the clearance. -/
def conflict : Formula :=
  .and (.derived "prim_closest_approach_within" [vEgo, .var "o"] [pYieldConflictHorizon])
       (.cmp (.quantity "prim_closest_approach_distance" [vEgo, .var "o"] [pYieldConflictHorizon])
             .lt pYieldConflictClearance)

/-- s6 with s5 and s10–s13: a vehicle o, not the ego, occupies `x` in a stay it began by entering
    `x` from a carrier `cp` that enters `x` and lies on a highway on which the ego's carrier `c`
    does not lie; the pair is not excepted; and the right-of-way is owed to it. -/
def owed (x c : String) : Formula :=
  .and (isVehicle "o")
    (.and (.not (.same (.var "o") vEgo))
      (.and
        (.existsRegion (.lit "travel_region") "cp"
          (.and (entersX "cp" x)
            (.and (.since (occ "o" x) (entersFrom "o" x "cp"))
              (.and (.existsRegion (.lit "highway") "h"
                       (.and (.atom "st_on_way" [.var "cp", .var "h"] [])
                             (.not (.atom "st_on_way" [.var c, .var "h"] []))))
                    (.not (excepted x c "cp"))))))
        conflict))

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsEgo : Formula := isVehicle "ego"

/-- Applicability: s3 (trigger): the ego approaches an intersection x through a carrier c that
    enters x — it occupies c and not x, or enters x from c at this observation; s9 (exception,
    lifts_duty, negated): x is controlled by no official traffic-control device. The pair-level
    exceptions s10–s13 and the condition s6 select the vehicle the duty is owed to, and are written
    in the obligation, as the record's obligation places them. -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.and (.not (controlled "x"))
      (.existsRegion (.lit "travel_region") "c"
        (.and (entersX "c" "x")
          (.or (approaching "ego" "x" "c") (entersFrom "ego" "x" "c")))))

/-- Obligation: s4 (shall yield), s5 (the right-of-way): at every observation at which the ego
    enters an uncontrolled intersection x from a carrier c entering x, no vehicle is owed the
    right-of-way there. -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.forallRegion (.lit "travel_region") "c"
      (.implies
        (.and (entersX "c" "x") (.and (entersFrom "ego" "x" "c") (.not (controlled "x"))))
        (.not (.existsUser "o" (owed "x" "c")))))

def rule : Rule :=
  { id := "NRS_484B_250_1"
    laws := ["NRS-484B-250-1"]
    binders :=
      [ { name := "ego", cls := clsEgo } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := ["int.left_turn"]
    facts := []
    operationalizations :=
      [ { standard := "the right-of-way"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.yield_conflict_horizon", "p.yield_conflict_clearance"]
          convention := "traffic-conflict technique: the right-of-way (DEF-NRS-484A-210) is owed where the vehicles approach 'under such circumstances of direction, speed and proximity as to give rise to the danger of a crash unless one grants precedence to the other', read as a predicted closest approach of the two centres under constant velocities (prim.closest_approach_within) within the time-to-collision horizon at a centre distance (prim.closest_approach_distance) below the near-contact clearance of passenger-car design vehicles"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_250_1
