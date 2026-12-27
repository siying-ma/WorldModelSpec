/-
  NRS_484B_153_2 — NRS-484B-153-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 2.
    s2 (subject): A person
    s3 (obligation): shall not open the door of or board or alight from the side
    s4 (subject): of a vehicle
    s5 (condition): which is closest to passing traffic
    s6 (standard): in such a manner as to interfere with
    s7 (condition): moving vehicular traffic

  Elements (span → atoms, derived):
    s2: atoms ['ru.subject'], derived []
    s3: atoms ['sig.door_open'], derived []
    s4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s5: atoms ['sig.door_open'], derived []
    s7: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.highway'], derived ['drv.motion.at_rest']

  How each is written:
    s4: binder class `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    s3, s5: applicability `sig_door_open s "traffic"`: a door of s open on the traffic side, at
      the observation (boarding/alighting read through that open door, per the record).
    s2: `ru_subject s` in the applicability: s is the road user judged (agency reading, the
      record's: the person is read through the vehicle whose door is open).
    s7: in the obligation, a road user t other than s (`not (same t s)`), member of
      DEF-NRS-484A-285::traffic and DEF-NRS-484A-320::vehicle, whose footprint overlaps some
      region of kind highway (`existsRegion highway h, rel_occupies t h`), and not at rest
      (`not drv_motion_at_rest(t; p.halt_speed_tolerance)`).
    s6: the operationalization: prim_closest_approach_within(s, t; p.door_opening_horizon) and
      prim_closest_approach_distance(s, t; p.door_opening_horizon) < p.door_opening_clearance.
    Violated where some such t exists; compliant where none does (s alone included).
  No choice beyond the record's was needed; no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_153_2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pDoorOpeningClearance : Term := .param "p.door_opening_clearance"
def pDoorOpeningHorizon : Term := .param "p.door_opening_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

def vT : Arg := .var "t"
def vH : Arg := .var "h"

/-- Class of `s` (s4): ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability (s2, s3, s5): `s` is the road user judged (ru.subject), and a door of `s` is
    open on the side closest to passing traffic (sig.door_open of s, side `traffic`), at the
    observation. -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] []) (.atom "sig_door_open" [vS, .lit "traffic"] [])

/-- s7: `t` is moving vehicular traffic — traffic and a vehicle, using a highway (its footprint
    overlaps a region of kind highway), not at rest. -/
def movingVehicularTraffic : Formula :=
  .and (.atom "ru_aggregate" [vT, .lit "DEF-NRS-484A-285::traffic"] [])
    (.and (.atom "ru_aggregate" [vT, .lit "DEF-NRS-484A-320::vehicle"] [])
      (.and (.existsRegion (.lit "highway") "h" (.atom "rel_occupies" [vT, vH] []))
        (.not (.derived "drv_motion_at_rest" [vT] [pHaltSpeedTolerance]))))

/-- s6: the door-zone conflict — the centres of `s` and `t` approach within the door-opening
    horizon, to a centre distance at closest approach below the door-opening clearance. -/
def doorZoneConflict : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, vT] [pDoorOpeningHorizon])
    (.cmp (.quantity "prim_closest_approach_distance" [vS, vT] [pDoorOpeningHorizon])
      .lt pDoorOpeningClearance)

/-- Obligation (s3, s6, s7): no road user other than `s` that is moving vehicular traffic
    approaches `s` in door-zone conflict. -/
def obligation : Formula :=
  .not (.existsUser "t"
    (.and (.not (.same vT vS)) (.and movingVehicularTraffic doorZoneConflict)))

def rule : Rule :=
  { id := "NRS_484B_153_2"
    laws := ["NRS-484B-153-2"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "in such a manner as to interfere with moving vehicular traffic"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.door_opening_horizon", "p.door_opening_clearance"]
          convention := "door-zone conflict: an open traffic-side door interferes with a moving vehicle that, under constant velocities, comes within the door-opening horizon to a centre distance from the vehicle below the door-opening clearance (a car's half-width plus a door's swing plus the passing road user's half-width and a margin), so that it would pass through the swept door zone."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_153_2
