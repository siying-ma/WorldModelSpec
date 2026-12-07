/-
  NRS_484B_257_1_o2 — NRS-484B-257-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    ex (exception): Except when traffic is being controlled by a police officer or a traffic-control signal
    b1 (boilerplate): 1. When
    t (trigger): proper signs have been erected
    subj (subject): the driver of a vehicle
    ob1 (sibling): shall stop or yield at a clearly marked stop line or, if there is none, before entering the crosswalk on the near side of the intersection or, if there is none, then at the point nearest the intersection where the driver has a view of approaching traffic on the through highway
    ca (condition): After having stopped or, in the event of a yield sign, slowed or stopped,
    ob2 (obligation): the driver shall yield
    std (standard): the right-of-way
    c1 (condition): to other vehicles which have entered the intersection from such through highway
    c2 (condition): or which are approaching
    std2 (standard): so closely on such through highway as to constitute an immediate hazard
    c3 (condition): during the time such driver is moving across or within the intersection

  Elements (span → atoms, derived):
    ex: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'dev.human_direction', 'dev.governs', 'rel.occupies', 'st.intersection', 'st.lane_enters', 'st.travel_region'], derived ['drv.control.stop_go_signal_operating']
    t: atoms ['dev.stop_sign', 'dev.yield_sign', 'dev.governs', 'rel.occupies', 'st.lane_enters', 'st.travel_region', 'st.intersection'], derived []
    subj: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    ca: atoms ['kin.accel_longitudinal', 'dev.yield_sign', 'dev.stop_sign', 'dev.governs', 'rel.occupies', 'st.lane_enters', 'st.travel_region'], derived ['drv.motion.at_rest']
    ob2: atoms ['rel.occupies'], derived ['drv.motion.at_rest']
    c1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.intersection', 'st.lane_enters', 'st.on_way', 'st.highway', 'st.travel_region'], derived ['drv.road.priority_way_at', 'drv.position.enters_region']
    c2: atoms ['rel.occupies', 'st.lane_enters', 'st.on_way', 'st.travel_region'], derived []
    c3: atoms ['rel.occupies', 'st.intersection'], derived ['drv.motion.at_rest']

  How each span is written:
    subj: the binder class ru_aggregate s DEF-NRS-484A-320::vehicle.
    c3, ob2: rel_occupies s x of an intersection x and ¬ drv_motion_at_rest s (p.halt_speed_tolerance).
    t: a stop_sign or yield_sign device governs (dev_governs) a travel region c with st_lane_enters c x.
    ca, with "the observation before its latest entry": the language has no `previous`; the
      entry observation e is drv_position_enters_region s x, and "P at e−1" is `rises (¬ P)` at e
      with P = (s on c ∧ s outside x ∧ stopped-on-c), which is false at e because s is in x there.
      `since (rel_occupies s x) (that entry)` makes e the latest entry. stopped-on-c is
      `since (occ s c) (occ s c ∧ (at_rest s ∨ (yield sign ∧ no stop sign on c ∧
      kin_accel_longitudinal s < −p.deceleration_resolution)))`: some observation of the latest stay
      on c before the entry.
    ex (lifts_duty): ru_aggregate s DEF-NRS-484A-285::traffic ∧ (a human_direction device of role
      police_officer governs x or c ∨ drv_control_stop_go_signal_operating x), negated. It names c,
      so it is part of the (x, c) selection and is carried, negated, in the obligation's re-selection.
    Obligation: for every selected (x, c) — the applicability's whole selection written again — and
      every highway h with ¬ st_on_way c h and drv_road_priority_way_at x h, no road user v ≠ s of
      DEF-NRS-484A-320::vehicle with (c1) an entry into x, still in x, whose previous observation had
      v on a travel region a entering x and lying on h (same `rises` reading, with enters_region), or
      (c2, std2) v outside x on a travel region a it occupies that enters x and lies on h, with
      st_region_geometry_distance v x ≤ kin_speed v × p.yield_critical_gap; and (std)
      prim_closest_approach_within s v p.conflict_horizon with prim_closest_approach_distance below
      p.conflict_clearance.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_257_1_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pDecelerationResolution : Term := .param "p.deceleration_resolution"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pYieldCriticalGap : Term := .param "p.yield_critical_gap"

def zeroMetres : Term := .lit Q.zero .metre

/-- Quantified variables: `x` the intersection, `c` the subject's approach carrier, `d`/`p`
    devices, `h` the through highway, `v` the other vehicle, `a` the other vehicle's carrier. -/
def vX : Arg := .var "x"
def vC : Arg := .var "c"
def vD : Arg := .var "d"
def vP : Arg := .var "p"
def vH : Arg := .var "h"
def vV : Arg := .var "v"
def vA : Arg := .var "a"

def occ (u r : Arg) : Formula := .atom "rel_occupies" [u, r] []
def laneEnters (c x : Arg) : Formula := .atom "st_lane_enters" [c, x] []
def onWay (c h : Arg) : Formula := .atom "st_on_way" [c, h] []
def governs (d r : Arg) : Formula := .atom "dev_governs" [d, r] []
def atRest (u : Arg) : Formula := .derived "drv_motion_at_rest" [u] [pHaltSpeedTolerance]
def vehicle (u : Arg) : Formula := .atom "ru_aggregate" [u, .lit "DEF-NRS-484A-320::vehicle"] []
def entersRegion (u x : Arg) : Formula := .derived "drv_position_enters_region" [u, x] []

/-- t: a stop sign governs the carrier. -/
def stopSignGoverns (c : Arg) : Formula := .existsDevice (.lit "stop_sign") "d" (governs vD c)
/-- t: a yield sign governs the carrier. -/
def yieldSignGoverns (c : Arg) : Formula := .existsDevice (.lit "yield_sign") "d" (governs vD c)

/-- ca, at one observation: at rest, or, where a yield sign and no stop sign governs `c`, the
    longitudinal acceleration below minus its resolution. -/
def slowedOrStopped (c : Arg) : Formula :=
  .or (atRest vS)
    (.and (.and (yieldSignGoverns c) (.not (stopSignGoverns c)))
      (.cmp (.measure "kin_accel_longitudinal" [vS]) .lt (.neg pDecelerationResolution)))

/-- ca: since the subject came onto `c` (its latest continuous stay on it), at some observation it
    was on `c` and stopped (or slowed, under a yield sign only). -/
def stoppedOnApproach (c : Arg) : Formula :=
  .since (occ vS c) (.and (occ vS c) (slowedOrStopped c))

/-- The entry of road user `u` into `x` at this observation, with `pre` holding at the observation
    before it: `u` enters `x` here (drv.position.enters_region), and `pre` (which states `u` outside
    `x`) held at the previous observation and does not here (`rises (¬ pre)`). -/
def entryAfter (u x : Arg) (pre : Formula) : Formula :=
  .and (entersRegion u x) (.rises (.not pre))

/-- t, ca: the subject's latest entry into `x` came from carrier `c`, on which it had stopped (or
    slowed): it has stayed in `x` since an entry at whose previous observation it was on `c`,
    outside `x`, and had stopped on `c`. -/
def enteredFromStopped (x c : Arg) : Formula :=
  .since (occ vS x)
    (entryAfter vS x (.and (occ vS c) (.and (.not (occ vS x)) (stoppedOnApproach c))))

/-- ex: traffic (the subject's) is being controlled by a police officer governing `x` or `c`, or
    by a traffic-control signal operating for `x`. -/
def controlled (x c : Arg) : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-285::traffic"] [])
    (.or (.existsDevice (.lit "human_direction") "p"
            (.and (.atom "dev_human_direction_role" [vP, .lit "police_officer"] [])
              (.or (governs vP x) (governs vP c))))
      (.derived "drv_control_stop_go_signal_operating" [x] []))

/-- The selection of intersection `x` and approach carrier `c`: c3 (the subject occupies `x` and
    is moving), t (a stop or yield sign governs `c`, which enters `x`), ca (the latest entry into
    `x` from `c`, after a stop, or a slowing under a yield sign only), and the lifts_duty exception
    ex negated. -/
def selection (x c : Arg) : Formula :=
  .and (occ vS x)
    (.and (.not (atRest vS))
      (.and (laneEnters c x)
        (.and (.or (stopSignGoverns c) (yieldSignGoverns c))
          (.and (enteredFromStopped x c)
            (.not (controlled x c))))))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := vehicle vS

/-- Applicability: ex (exception, lifts_duty: negated): Except when traffic is being controlled by a police officer or a traffic-control signal; t (trigger): proper signs have been erected; ca (condition): After having stopped or, in the event of a yield sign, slowed or stopped,; c1 (condition): to other vehicles which have entered the intersection from such through highway; c2 (condition): or which are approaching; c3 (condition): during the time such driver is moving across or within the intersection -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.existsRegion (.lit "travel_region") "c" (selection vX vC))

/-- c1: `v` has entered `x` from a carrier `a` that enters `x` and lies on `h`: it has stayed in
    `x` since an entry at whose previous observation it was on `a`, outside `x`. -/
def enteredFrom (h : Arg) : Formula :=
  .existsRegion (.lit "travel_region") "a"
    (.and (laneEnters vA vX)
      (.and (onWay vA h)
        (.since (occ vV vX) (entryAfter vV vX (.and (occ vV vA) (.not (occ vV vX)))))))

/-- c2, std2: `v` outside `x`, on a carrier entering `x` on `h`, its body's ground distance to `x`
    at most its speed times the critical headway. -/
def approaching (h : Arg) : Formula :=
  .and (.not (occ vV vX))
    (.and (.existsRegion (.lit "travel_region") "a"
            (.and (occ vV vA) (.and (laneEnters vA vX) (onWay vA h))))
      (.cmp (.measure "st_region_geometry_distance" [vV, vX]) .le
        (.mul (.measure "kin_speed" [vV]) pYieldCriticalGap)))

/-- std: the danger of a crash — the centres approach within the horizon to below the clearance. -/
def conflict : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, vV] [pConflictHorizon])
    (.cmp (.quantity "prim_closest_approach_distance" [vS, vV] [pConflictHorizon]) .lt
      pConflictClearance)

/-- Obligation: ob2 (obligation): the driver shall yield; std (standard): the right-of-way; std2 (standard): so closely on such through highway as to constitute an immediate hazard -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.forallRegion (.lit "travel_region") "c"
      (.implies (selection vX vC)
        (.forallRegion (.lit "highway") "h"
          (.implies (.and (.not (onWay vC vH)) (.derived "drv_road_priority_way_at" [vX, vH] []))
            (.not (.existsUser "v"
              (.and (.not (.same vS vV))
                (.and (vehicle vV)
                  (.and (.or (enteredFrom vH) (approaching vH)) conflict)))))))))

def rule : Rule :=
  { id := "NRS_484B_257_1_o2"
    laws := ["NRS-484B-257-1"]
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
          surrogate := false }
      , { standard := "so closely on such through highway as to constitute an immediate hazard"
          concepts := ["kin.speed", "rel.occupies", "st.lane_enters", "st.region_geometry"]
          params := ["p.yield_critical_gap"]
          convention := "gap acceptance at two-way stop control: a vehicle outside the intersection on a through-highway carrier entering it (rel.occupies, st.lane_enters) is an immediate hazard where its body's ground distance to the intersection (st.region_geometry) is at most its speed (kin.speed) times the critical headway p.yield_critical_gap."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_257_1_o2
