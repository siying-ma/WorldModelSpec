/-
  NRS_484B_307_2a — NRS-484B-307-2a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    t1 (trigger): 2. When the signal is circular green alone:
    s1 (subject): (a) Vehicular traffic
    c1 (condition): facing the signal
    p1 (permission): may proceed straight through or turn right or left
    c2 (condition): unless another device at the place prohibits either or both such turns.
    s2 (subject): Such vehicular traffic, including vehicles turning right or left,
    o1 (obligation): must yield the right-of-way
    c3 (condition): to other vehicles
    c4 (condition): and to pedestrians
    l1 (condition): lawfully
    c5 (condition): within the intersection or an adjacent crosswalk
    c6 (condition): at the time the signal is exhibited.

  Elements (span → atoms, derived):
    t1: atoms ['dev.traffic_signal'], derived []
    s1: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c1: atoms ['dev.governs', 'rel.occupies', 'st.intersection', 'st.lane_enters', 'st.travel_region'], derived ['drv.position.enters_region']
    p1: atoms ['rel.occupies', 'st.intersection'], derived ['drv.position.enters_region']
    s2: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    o1: atoms ['kin.accel_longitudinal', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.motion.at_rest']
    c3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c4: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    c5: atoms ['rel.occupies', 'st.intersection', 'st.crosswalk', 'st.entrance_of', 'st.lane_enters', 'st.travel_region'], derived []
    c6: atoms ['dev.traffic_signal', 'dev.governs'], derived []

  How each span is written:
    s1/s2: class of `s` is both admitted aggregates (ru_aggregate), never expanded.
    t1: `greenAlone h` — dev_traffic_signal_shows h circular_green, and none of the other states
        of dev.traffic_signal (every spelling, arrows in every direction).
    c1/p1: `faces x c h` — a `since`: s has overlapped x (rel.occupies) at every observation after
        the latest one at which s overlapped a travel region c (not an intersection) entering x
        (st.lane_enters) governed by h (dev.governs) showing green alone, and at which s either was
        not in x (the approach; the observation before its entry) or entered x there
        (drv.position.enters_region). At that observation itself it is the approach branch.
    c3/c4: other road user u (not `same` as s) of the vehicle or the pedestrian aggregate.
    c5/l1: u overlaps x, or a crosswalk k marking the entrance (st.entrance_of) of a travel region
        e entering x (st.lane_enters); lawfulness is the declared assumption, conjoined.
    c6: `since (not rises G) (rises G ∧ present)`: u was present at the latest rise of h's
        display of circular green alone.
    o1: danger by prim.closest_approach_within / _distance with the vehicle or pedestrian
        horizon and clearance; precedence granted by drv.motion.at_rest or kin_accel_longitudinal
        at most minus p.conflict_response_deceleration.
    The obligation re-binds x, c, h with the applicability's whole selection (`faces`), for every
    such selection.
    c2: residue (the node's).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_2a

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pConflictResponseDeceleration : Term := .param "p.conflict_response_deceleration"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianCrossingConflictClearance : Term := .param "p.pedestrian_crossing_conflict_clearance"
def pPedestrianCrossingConflictHorizon : Term := .param "p.pedestrian_crossing_conflict_horizon"

def zeroMetres : Term := .lit Q.zero .metre

def asmLawful : String := "asm.lawful_presence_in_intersection_or_adjacent_crosswalk"

/-- Footprint of road user `a` overlaps region `r` (rel.occupies). -/
def occ (a r : String) : Formula := .atom "rel_occupies" [.var a, .var r] []

/-- Membership of an admitted aggregate (ru.aggregate), by its id. -/
def agg (a : String) (id : String) : Formula := .atom "ru_aggregate" [.var a, .lit id] []

def orAll : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (orAll rest)

def andAll : List Formula → Formula
  | [] => .tt
  | [φ] => φ
  | φ :: rest => .and φ (andAll rest)

/-- Every state of dev.traffic_signal other than circular green. -/
def otherStates : List String :=
  ["circular_yellow", "circular_red", "flashing_red", "flashing_yellow", "dark", "unknown"] ++
  (["left", "right", "straight", "u_turn"].flatMap fun d =>
    [s!"green_arrow({d})", s!"yellow_arrow({d})", s!"red_arrow({d})", s!"flashing_yellow_arrow({d})"])

def shows (h : String) (state : String) : Formula :=
  .atom "dev_traffic_signal_shows" [.var h, .lit state] []

/-- t1: head `h` displays circular green and no other state. -/
def greenAlone (h : String) : Formula :=
  .and (shows h "circular_green") (.not (orAll (otherStates.map (shows h))))

/-- c1: `s` overlaps a travel region `c`, other than an intersection, that enters intersection `x`,
    and head `h` governing `c` displays circular green alone. -/
def carrierGreen (x c h : String) : Formula :=
  andAll
    [ .not (.atom "st_intersection" [.var c] [])
    , occ "s" c
    , .atom "st_lane_enters" [.var c, .var x] []
    , .atom "dev_governs" [.var h, .var c] []
    , greenAlone h ]

/-- c1 / p1: `s` faces head `h` at intersection `x` through carrier `c`: either (approach) here, or
    (within) `s` has overlapped `x` at every observation since the latest one at which it overlapped
    such a carrier and either was not yet in `x` (the observation before its entry) or entered `x`
    there (drv.position.enters_region). -/
def faces (x c h : String) : Formula :=
  .since (occ "s" x)
    (.and (carrierGreen x c h)
      (.or (.derived "drv_position_enters_region" [vS, .var x] []) (.not (occ "s" x))))

/-- c5 / l1: road user `u` is (lawfully, by the assumption) within intersection `x` or within a
    crosswalk `k` marking the entrance (st.entrance_of) of a travel region `e` that enters `x`. -/
def presentAt (u x : String) : Formula :=
  .and
    (.or (occ u x)
      (.existsRegion (.lit "crosswalk") "k"
        (.and (occ u "k")
          (.existsRegion (.lit "travel_region") "e"
            (.and (.atom "st_entrance_of" [.var "k", .var "e"] [])
                  (.atom "st_lane_enters" [.var "e", .var x] []))))))
    (.asm asmLawful)

/-- c6: at the latest rise of head `h`'s display of circular green alone (no later rise), `u` was
    present within `x` or an adjacent crosswalk. -/
def protectedAt (u x h : String) : Formula :=
  .since (.not (.rises (greenAlone h))) (.and (.rises (greenAlone h)) (presentAt u x))

/-- o1 / c3 / c4: danger of a crash with `u` by the traffic-conflict primitives, by its aggregate. -/
def conflict (u : String) : Formula :=
  .or
    (andAll
      [ agg u "DEF-NRS-484A-320::vehicle"
      , .derived "prim_closest_approach_within" [vS, .var u] [pConflictHorizon]
      , .cmp (.quantity "prim_closest_approach_distance" [vS, .var u] [pConflictHorizon]) .lt
          pConflictClearance ])
    (andAll
      [ agg u "DEF-NRS-484A-165::pedestrian"
      , .derived "prim_closest_approach_within" [vS, .var u] [pPedestrianCrossingConflictHorizon]
      , .cmp (.quantity "prim_closest_approach_distance" [vS, .var u] [pPedestrianCrossingConflictHorizon]) .lt
          pPedestrianCrossingConflictClearance ])

/-- o1: granting precedence — at rest, or decelerating at least at the response deceleration. -/
def yields : Formula :=
  .or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
      (.cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pConflictResponseDeceleration))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-285::traffic, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (agg "s" "DEF-NRS-484A-285::traffic") (agg "s" "DEF-NRS-484A-320::vehicle")

/-- Applicability: t1, c1 (with p1 marking the traffic that proceeds into the intersection). -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.existsRegion (.lit "travel_region") "c"
      (.existsDevice (.lit "traffic_signal") "h" (faces "x" "c" "h")))

/-- Obligation: o1 to c3/c4 users protected by c5/l1/c6, over the applicability's whole selection. -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.forallRegion (.lit "travel_region") "c"
      (.forallDevice (.lit "traffic_signal") "h"
        (.implies (faces "x" "c" "h")
          (.forallUser "u"
            (.implies
              (andAll [.not (.same (.var "u") vS), protectedAt "u" "x" "h", conflict "u"])
              yields)))))

def rule : Rule :=
  { id := "NRS_484B_307_2a"
    laws := ["NRS-484B-307-2a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := ["asm.lawful_presence_in_intersection_or_adjacent_crosswalk"]
    intentions := []
    facts := []
    operationalizations := []
    residues := ["A device prohibiting a turn limits only the permission to turn; the duty to yield binds such traffic whether or not a turn is prohibited, so the duty is the same either way."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_307_2a
