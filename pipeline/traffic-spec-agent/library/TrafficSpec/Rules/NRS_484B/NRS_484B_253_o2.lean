/-
  NRS_484B_253_o2 — NRS-484B-253

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    subj1 (sibling): The driver of a vehicle
    c1 (sibling): within an intersection
    i1 (sibling): intending to turn to the left
    ob1 (sibling): shall yield
    std1 (sibling): the right-of-way
    c2 (sibling): to any vehicle approaching from the opposite direction which is within the intersection or
    std2 (sibling): so close thereto as to constitute an immediate hazard
    sd (condition): but such driver
    y (condition): having so yielded
    sg (condition): and having given a signal
    ref (reference): when and as required
    mm (condition): may make such left turn
    subj2 (subject): and the drivers of all other vehicles
    t2 (trigger): approaching the intersection from the opposite direction
    ob2 (obligation): shall yield
    std3 (standard): the right-of-way
    c3 (condition): to the vehicle making the left turn

  Elements (span → atoms, derived):
    sd: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    y: atoms ['rel.occupies', 'st.intersection'], derived []
    sg: atoms ['sig.turn_indicator', 'sig.hand_signal'], derived []
    mm: atoms ['rel.occupies', 'st.intersection'], derived ['drv.motion.at_rest']
    subj2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    t2: atoms ['rel.occupies', 'st.intersection', 'st.lane_enters', 'st.lane_direction', 'st.travel_region'], derived ['drv.position.enters_region']
    ob2: atoms ['rel.occupies'], derived ['drv.position.enters_region']
    c3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'kin.yaw_rate', 'rel.occupies', 'st.intersection'], derived []

  Compositions (span → node, as, map):
    ref: NRS_484B_413_2 as compliance map {'s': 'v'}

  How each is written (the record's applicability and obligation texts are followed: the
  applicability is s's entry alone; the conditions on the turning vehicle sit inside the
  obligation's "no v such that"):
    t2: applicability = some intersection x and travel region c with enters_region(s, x),
        since(occ s x, occ s c ∧ ¬occ s x) and st_lane_enters(c, x). With the entry at this
        observation, the `since` is anchored at the observation before: it states "the carrier c
        s occupied at the observation before". "From the opposite direction": the dot product of
        the unit st_lane_direction of v's entry carrier cv and of c, componentwise ("x", "y"),
        below minus p.oncoming_heading_tolerance.
    ob2/std3: the obligation restates the whole selection of (x, c) and is owed through every
        selected carrier (forallRegion … implies), as st.lane_enters' contract requires where s
        occupies several carriers entering x; under each, no user v satisfies the conditions below
        together with prim_closest_approach_within(s, v, horizon) and
        prim_closest_approach_distance(s, v, horizon) < p.conflict_clearance.
    sd/subj2/c3: v ≠ s and ru_aggregate(v, DEF-NRS-484A-320::vehicle).
    y:  occ(v, x) here and not enters_region(v, x) (so v was in x at the observation before);
        v's carrier cv is since(occ v x, occ v cv ∧ ¬occ v x) — the carrier it occupied at the
        observation before its latest entry into x, x occupied at every observation since — and
        st_lane_enters(cv, x).
    sg: a left signal (sig_turn_indicator left or sig_hand_signal left) at some observation since
        v came onto cv, through this one: either within v's latest run on cv up to the
        observation before its entry (since(occ v cv, occ v cv ∧ signal) read there), or while in
        x since the entry (since(occ v x, occ v x ∧ signal)). The two stretches together are every
        observation from v's coming onto cv to now.
    ref: .rule "NRS_484B_413_2" [("s", "v")], at this observation.
    mm: not drv_motion_at_rest(v, p.halt_speed_tolerance), v in x (above).
    c3: kin_yaw_rate(v) > p.yaw_rate_resolution.
  No reading was chosen beyond the record's; no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_253_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pOncomingHeadingTolerance : Term := .param "p.oncoming_heading_tolerance"
def pYawRateResolution : Term := .param "p.yaw_rate_resolution"

def zeroMetres : Term := .lit Q.zero .metre

/-- The aggregate the node admits: a vehicle of DEF-NRS-484A-320. -/
def vehicleOf (who : String) : Formula :=
  .atom "ru_aggregate" [.var who, .lit "DEF-NRS-484A-320::vehicle"] []

/-- `who` occupies region `r` (rel.occupies). -/
def occ (who r : String) : Formula := .atom "rel_occupies" [.var who, .var r] []

/-- `who` enters region `r` at the observation (drv.position.enters_region). -/
def enters (who r : String) : Formula := .derived "drv_position_enters_region" [.var who, .var r] []

/-- Carrier `c` is an approach to intersection `x` (st.lane_enters). -/
def laneEnters (c x : String) : Formula := .atom "st_lane_enters" [.var c, .var x] []

/-- `c` is the carrier `who` occupied at the observation before its latest entry into `x`, `who`
    having occupied `x` at every observation since: `who` occupied `c` and not `x` at some
    observation, and `x` at every later one up to this one. -/
def entryCarrier (who c x : String) : Formula :=
  .since (occ who x) (.and (occ who c) (.not (occ who x)))

/-- t2: the subject's entry into `x` through carrier `c`: it enters `x` here and `c` is the carrier
    it occupied at the observation before (the `since` is anchored there, since it did not occupy
    `x` then), `c` being an approach to `x`. -/
def selection (x c : String) : Formula :=
  .and (enters "s" x) (.and (entryCarrier "s" c x) (laneEnters c x))

/-- sg: a left signal of `who` (turn indicator left, or arm signal left). -/
def leftSignal (who : String) : Formula :=
  .or (.atom "sig_turn_indicator" [.var who, .lit "left"] [])
      (.atom "sig_hand_signal" [.var who, .lit "left"] [])

/-- sg: `who` showed a left signal at some observation since it came onto carrier `cv`, through
    this one: either while on `cv` before its entry into `x` (within its latest run on `cv`), or
    while in `x` since that entry. -/
def signalled (who cv x : String) : Formula :=
  .or (.since (occ who x)
         (.and (occ who cv) (.and (.not (occ who x)) (.since (occ who cv) (.and (occ who cv) (leftSignal who))))))
      (.since (occ who x) (.and (occ who x) (leftSignal who)))

/-- t2 "from the opposite direction": the designated directions of `cv` and `c` have a dot product
    below minus p.oncoming_heading_tolerance (st.lane_direction). -/
def opposed (cv c : String) : Formula :=
  .cmp (.add (.mul (.measure "st_lane_direction" [.var cv, .lit "x"]) (.measure "st_lane_direction" [.var c, .lit "x"]))
             (.mul (.measure "st_lane_direction" [.var cv, .lit "y"]) (.measure "st_lane_direction" [.var c, .lit "y"])))
       .lt (.neg pOncomingHeadingTolerance)

/-- The vehicle `v` making the left turn to which `s`, entering `x` through `c`, owes the
    right-of-way, and the danger of a crash between them (std3). -/
def turningVehicle (v x c : String) : Formula :=
  .and (.not (.same (.var v) vS))
  (.and (vehicleOf v)                                                   -- sd, c3
  (.and (occ v x)                                                       -- y, c3: in x here
  (.and (.not (enters v x))                                             -- y: and at the observation before
  (.and (.existsRegion (.lit "travel_region") "cv"
          (.and (entryCarrier v "cv" x)                                 -- the carrier v came through
          (.and (laneEnters "cv" x)
          (.and (opposed "cv" c)                                        -- t2: s from the opposite direction
                (signalled v "cv" x)))))                                -- sg
  (.and (.rule "NRS_484B_413_2" [("s", v)])                            -- ref: when and as required
  (.and (.not (.derived "drv_motion_at_rest" [.var v] [pHaltSpeedTolerance]))   -- mm: moving
  (.and (.cmp (.measure "kin_yaw_rate" [.var v]) .gt pYawRateResolution)        -- c3: turning left
  (.and (.derived "prim_closest_approach_within" [vS, .var v] [pConflictHorizon])            -- std3
        (.cmp (.quantity "prim_closest_approach_distance" [vS, .var v] [pConflictHorizon])
              .lt pConflictClearance)))))))))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := vehicleOf "s"

/-- Applicability (t2): s enters an intersection x at the observation through a carrier c it
    occupied at the observation before, c an approach to x. -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.existsRegion (.lit "travel_region") "c" (selection "x" "c"))

/-- Obligation (ob2, std3, with the conditions sd, y, sg, ref, mm, c3 on the turning vehicle):
    through every entry selected as in the applicability, no vehicle v other than s is making its
    left turn in x such that their centres approach to below the conflict clearance within the
    conflict horizon. -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.forallRegion (.lit "travel_region") "c"
      (.implies (selection "x" "c")
        (.not (.existsUser "v" (turningVehicle "v" "x" "c")))))

def rule : Rule :=
  { id := "NRS_484B_253_o2"
    laws := ["NRS-484B-253"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "the right-of-way: precedence owed where vehicles approach 'under such circumstances of direction, speed and proximity as to give rise to the danger of a crash unless one grants precedence to the other' (DEF-NRS-484A-210)"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.conflict_horizon", "p.conflict_clearance"]
          convention := "traffic-conflict technique: the danger of a crash is a closest approach of the two centres, under constant velocities, within p.conflict_horizon (prim.closest_approach_within) to a centre distance below p.conflict_clearance (prim.closest_approach_distance)."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_253_o2
