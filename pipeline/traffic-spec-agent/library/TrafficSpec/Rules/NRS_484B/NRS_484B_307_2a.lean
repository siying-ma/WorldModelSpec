/-
  NRS_484B_307_2a — NRS-484B-307-2a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    c0 (condition): 2. When the signal is circular green alone:
    s1 (subject): (a) Vehicular traffic
    c1 (condition): facing the signal
    c2 (condition): may proceed straight through or turn right or left
    c3 (condition): unless another device at the place prohibits either or both such turns.
    s2 (subject): Such vehicular traffic, including vehicles turning right or left,
    o1 (obligation): must yield
    st1 (standard): the right-of-way
    c4 (condition): to other vehicles
    c5 (condition): and to pedestrians
    c6 (condition): lawfully
    c7 (condition): within the intersection or an adjacent crosswalk
    c8 (condition): at the time the signal is exhibited.

  Elements (span → atoms, derived):
    c0: atoms ['dev.traffic_signal'], derived []
    s1: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c1: atoms ['dev.governs', 'rel.occupies', 'st.lane_enters', 'st.intersection', 'st.travel_region'], derived []
    s2: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    o1: atoms ['kin.accel_longitudinal'], derived ['drv.motion.at_rest']
    c4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c5: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    c7: atoms ['rel.occupies', 'st.intersection', 'st.crosswalk', 'st.entrance_of', 'st.lane_enters', 'st.travel_region'], derived []
    c8: atoms ['dev.traffic_signal'], derived []

  How each is written:
    s1/s2: clsS, both aggregates on s.
    c0/c8: `greenAlone g`: shows circular_green and none of the other states (circular yellow/red,
      flashing red/yellow, dark, every arrow of every direction); where the head's display is in part
      unread (`unknown`) the reading is undefined (`definedWhen`), not false.
    c1: `selection x c g`: st_lane_enters c x, dev_governs g c, and `since (occupies s x) (occupies s c)`,
      which holds at an observation where s occupies c, and while s has stayed in x since it did.
    c4/c5/st1: `conflict o`: o a vehicle with prim_closest_approach_within s o (p.conflict_horizon) and
      the closest-approach distance below p.conflict_clearance, or o a pedestrian with the pedestrian
      crossing horizon and clearance.
    c6: `.lawful (.purpose .deviceInstruction) "o"`, as rule_sets places it.
    c7: o occupies x, or a crosswalk k that is st_entrance_of some travel region e with st_lane_enters e x.
    o1: drv_motion_at_rest s (p.halt_speed_tolerance), or kin_accel_longitudinal s ≤ −p.conflict_response_deceleration.
    The obligation re-binds x, c, g with the whole selection of the applicability.
    c2, c3: residues. No narrowing of my own.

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

/-- A conjunction of a list (`tt` for the empty list). -/
def allOf : List Formula → Formula
  | [] => .tt
  | [φ] => φ
  | φ :: rest => .and φ (allOf rest)

def occ (who region : String) : Formula := .atom "rel_occupies" [.var who, .var region] []
def shows (g : String) (i : String) : Formula := .atom "dev_traffic_signal_shows" [.var g, .lit i] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-285::traffic, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-285::traffic"] [])
       (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- c0/c8: every state of a head other than circular green. -/
def otherStates : List String :=
  ["circular_yellow", "circular_red", "flashing_red", "flashing_yellow", "dark"] ++
  (["left", "right", "straight", "u_turn"].flatMap fun d =>
    [s!"green_arrow({d})", s!"yellow_arrow({d})", s!"red_arrow({d})", s!"flashing_yellow_arrow({d})"])

/-- c0/c8: head `g` displays circular_green and no other state; where the head's display is in part
    unread (`unknown`), whether green is shown alone is undecided. -/
def greenAlone (g : String) : Formula :=
  .definedWhen (.not (shows g "unknown"))
    (allOf (shows g "circular_green" :: otherStates.map fun i => .not (shows g i)))

/-- c0, c1: the carrier `c` enters intersection `x`, head `g` governs `c` and shows circular green
    alone, and `s` faces `g`: it overlaps `c`, or it overlaps `x` and has at every observation since
    one at which it overlapped `c` (`since` holds at an observation where `s` overlaps `c`). -/
def selection (x c g : String) : Formula :=
  allOf
    [ .atom "st_lane_enters" [.var c, .var x] []
    , .atom "dev_governs" [.var g, .var c] []
    , greenAlone g
    , .since (occ "s" x) (occ "s" c) ]

/-- c4, c5, st1: `o` is a vehicle in conflict with `s` (vehicle conflict parameters), or a
    pedestrian in conflict with `s` (pedestrian crossing conflict parameters). -/
def conflict (o : String) : Formula :=
  .or
    (allOf
      [ .atom "ru_aggregate" [.var o, .lit "DEF-NRS-484A-320::vehicle"] []
      , .derived "prim_closest_approach_within" [vS, .var o] [pConflictHorizon]
      , .cmp (.quantity "prim_closest_approach_distance" [vS, .var o] [pConflictHorizon]) .lt pConflictClearance ])
    (allOf
      [ .atom "ru_aggregate" [.var o, .lit "DEF-NRS-484A-165::pedestrian"] []
      , .derived "prim_closest_approach_within" [vS, .var o] [pPedestrianCrossingConflictHorizon]
      , .cmp (.quantity "prim_closest_approach_distance" [vS, .var o] [pPedestrianCrossingConflictHorizon])
          .lt pPedestrianCrossingConflictClearance ])

/-- c7: `o` overlaps `x`, or a crosswalk `k` marking the entrance of some carrier entering `x`. -/
def withinPlace (o x : String) : Formula :=
  .or (occ o x)
    (.existsRegion (.lit "crosswalk") "k"
      (.and (occ o "k")
        (.existsRegion (.lit "travel_region") "e"
          (.and (.atom "st_entrance_of" [.var "k", .var "e"] [])
                (.atom "st_lane_enters" [.var "e", .var x] [])))))

/-- o1: s yields: at rest, or slowing at least at the conflict-response deceleration. -/
def yields : Formula :=
  .or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
      (.cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pConflictResponseDeceleration))

/-- Applicability: c0, c1, c8. -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.existsRegion (.lit "travel_region") "c"
      (.existsDevice (.lit "traffic_signal") "g" (selection "x" "c" "g")))

/-- Obligation: o1, st1, c4–c8 under the applicability's whole selection, re-bound. -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.forallRegion (.lit "travel_region") "c"
      (.forallDevice (.lit "traffic_signal") "g"
        (.implies (selection "x" "c" "g")
          (.forallUser "o"
            (.implies
              (allOf
                [ .not (.same (.var "o") vS)
                , withinPlace "o" "x"
                , .lawful (.purpose .deviceInstruction) "o"
                , conflict "o" ])
              yields)))))

def rule : Rule :=
  { id := "NRS_484B_307_2a"
    laws := ["NRS-484B-307-2a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.deviceInstruction]
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "the right-of-way: DEF-NRS-484A-210 'the right of one vehicle or pedestrian to proceed in a lawful manner in preference to another vehicle or pedestrian approaching under such circumstances of direction, speed and proximity as to give rise to the danger of a crash unless one grants precedence to the other'"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.conflict_horizon", "p.conflict_clearance", "p.pedestrian_crossing_conflict_horizon", "p.pedestrian_crossing_conflict_clearance"]
          convention := "traffic-conflict technique: the subject and the other road user are under circumstances of direction, speed and proximity that give rise to the danger of a crash where, under constant velocities, their centres approach within the time-to-collision horizon (prim.closest_approach_within) to a closest-approach centre distance below the conflict clearance (prim.closest_approach_distance): p.conflict_horizon and p.conflict_clearance for another vehicle, p.pedestrian_crossing_conflict_horizon and p.pedestrian_crossing_conflict_clearance for a pedestrian; direction, speed and proximity enter the computation through the two road users' positions and velocities"
          surrogate := false } ]
    residues := ["the leave to proceed straight through or turn grants passage; the yield duty that follows binds such vehicular traffic whichever movement it makes, so the duty is the same whether or not the words hold", "a device prohibiting a turn limits the leave to turn, which the device's own rule enforces; the yield duty binds vehicles turning right or left whether or not a device prohibits the turn, so the duty is the same whether or not the words hold"]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_307_2a
