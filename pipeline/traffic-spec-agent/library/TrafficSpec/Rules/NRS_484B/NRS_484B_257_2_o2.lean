/-
  NRS_484B_257_2_o2 — NRS-484B-257-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    h1 (exception): Except when traffic is being controlled by a police officer or a traffic-control signal:
    h2 (subject): 2. The driver of a vehicle
    h3 (sibling): shall stop in obedience to a stop sign or yield in compliance with a yield sign,
    h4 (sibling): in compliance with the manner prescribed in subsection 1 [NRS-484B-257-1],
    h5 (condition): prior to entering an intersection
    h6 (trigger): if a stop sign or a yield sign is erected at one or more entrances thereto
    h7 (condition): although not a part of a through highway
    i1 (standard): and shall proceed cautiously,
    i2 (obligation): yielding to vehicles
    i3 (condition): not so obligated to stop or yield
    i4 (condition): and which are within the intersection
    i5 (condition): or approaching so closely
    i6 (standard): as to constitute an immediate hazard
    i7 (condition): during the time such driver is moving across or within the intersection.

  Elements (span → atoms, derived):
    h1: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region', 'st.intersection', 'st.lane_enters'], derived ['drv.control.stop_go_signal_operating']
    h2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    h5: atoms ['rel.occupies', 'st.intersection'], derived []
    h6: atoms ['dev.stop_sign', 'dev.yield_sign', 'dev.governs', 'rel.occupies', 'st.lane_enters', 'st.travel_region', 'st.lane'], derived ['drv.position.enters_region']
    i2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'kin.accel_longitudinal', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.motion.at_rest']
    i3: atoms ['dev.stop_sign', 'dev.yield_sign', 'dev.governs', 'rel.occupies', 'st.lane_enters', 'st.travel_region'], derived ['drv.position.enters_region']
    i4: atoms ['rel.occupies', 'st.intersection'], derived []
    i5: atoms ['rel.occupies', 'st.lane_enters', 'st.travel_region'], derived []
    i7: atoms ['rel.occupies', 'st.intersection'], derived ['drv.motion.at_rest']

  How each span is written:
    h2: class of s, `ru_aggregate s DEF-NRS-484A-320::vehicle`.
    h5/i7: an intersection x (quantifier of kind `intersection`) that s occupies, continuously since
        its latest entry into x (`since (rel_occupies s x) (enters_region s x ∧ …)`).
    h6: at that entry, s occupies an approach carrier c (quantifier of kind `travel_region`) that
        enters x (`st_lane_enters c x`) and that a stop sign or a yield sign governs (`dev_governs`
        under device quantifiers of kinds `stop_sign` / `yield_sign`). The carrier is taken as the
        `st.lane_enters` contract prescribes: c is a lane (`st_lane c`), or no lane s occupies there
        enters x.
    h1 (lifts_duty): negated beside the selection of x and c: s is a member of the traffic
        aggregate and a police officer's direction (`dev_human_direction_role … police_officer`)
        governs x or c, or a traffic-control signal is in stop-and-go operation for x
        (`drv_control_stop_go_signal_operating x`). As it speaks of the selected x and c, it is
        carried again, negated, in the obligation's reselection (rule 3c).
    i2/i3/i4/i5/i6: for every road user o other than s, of the vehicle aggregate, not so obligated
        (no travel region k that o occupies now, or occupied at its latest entry into x, that
        enters x, is a lane or the carrier taken where o occupies no entering lane, and is governed
        by a stop or yield sign), that occupies x or occupies a carrier entering x with its body's
        ground distance to x (`st_region_geometry_distance`) below its speed times
        p.yield_critical_gap, and that approaches s within p.conflict_horizon to a closest-approach
        centre distance below p.conflict_clearance: s is at rest (p.halt_speed_tolerance) or its
        longitudinal acceleration is at most minus p.conflict_response_deceleration.
    i1: carried by the same yielding (the record's narrowing).
    h3/h4/h7: siblings and residue, not written here.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_257_2_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"
def vO : Arg := .var "o"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pConflictResponseDeceleration : Term := .param "p.conflict_response_deceleration"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pYieldCriticalGap : Term := .param "p.yield_critical_gap"

def zeroMetres : Term := .lit Q.zero .metre

def vehicleId : String := "DEF-NRS-484A-320::vehicle"
def trafficId : String := "DEF-NRS-484A-285::traffic"

/-- Road user `u` occupies region `r`. -/
def occ (u r : String) : Formula := .atom "rel_occupies" [.var u, .var r] []

/-- Carrier `c` enters intersection `x`. -/
def entersX (c x : String) : Formula := .atom "st_lane_enters" [.var c, .var x] []

/-- Region `c` is a lane. -/
def isLane (c : String) : Formula := .atom "st_lane" [.var c] []

/-- Road user `u` enters region `x` at the observation. -/
def entersRegion (u x : String) : Formula := .derived "drv_position_enters_region" [.var u, .var x] []

/-- A stop sign or a yield sign governs carrier `c` (`d` prefixes the device variables). -/
def signGoverns (c d : String) : Formula :=
  .or (.existsDevice (.lit "stop_sign") (d ++ "_stop") (.atom "dev_governs" [.var (d ++ "_stop"), .var c] []))
      (.existsDevice (.lit "yield_sign") (d ++ "_yield") (.atom "dev_governs" [.var (d ++ "_yield"), .var c] []))

/-- h1: a police officer's direction governs region `r`. -/
def policeGoverns (r h : String) : Formula :=
  .existsDevice (.lit "human_direction") h
    (.and (.atom "dev_human_direction_role" [.var h, .lit "police_officer"] [])
          (.atom "dev_governs" [.var h, .var r] []))

/-- h1 (lifts_duty): traffic (s a member) is controlled by a police officer at x or at the carrier
    c, or by a traffic-control signal in stop-and-go operation for x. -/
def exceptionH1 (x c : String) : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit trafficId] [])
    (.or (policeGoverns x "hx")
      (.or (policeGoverns c "hc")
        (.derived "drv_control_stop_go_signal_operating" [.var x] [])))

/-- h5/h6/i7: s occupies x continuously since its latest entry into x, at which it occupied the
    approach carrier c entering x that a stop or yield sign governs (c a lane, or no lane s
    occupied there enters x). -/
def sEnteredVia (x c : String) : Formula :=
  .since (occ "s" x)
    (.and (entersRegion "s" x)
      (.and (occ "s" c)
        (.and (entersX c x)
          (.and (signGoverns c "ds")
            (.or (isLane c) (.not (.existsRegion (.lit "lane") "ls" (.and (occ "s" "ls") (entersX "ls" x)))))))))

/-- The selection of the intersection x: s is the driver so obligated there, and h1 does not lift
    the duty. -/
def selected (x : String) : Formula :=
  .existsRegion (.lit "travel_region") "c" (.and (sEnteredVia x "c") (.not (exceptionH1 x "c")))

/-- Road user `u` occupies carrier `k` now, or occupied it at its latest entry into `x`. -/
def heldAt (u x k : String) : Formula :=
  .or (occ u k) (.since (occ u x) (.and (entersRegion u x) (occ u k)))

/-- i3 (negated): o is obligated to stop or yield at x: a stop or yield sign governs its approach
    carrier into x, the one it occupies or occupied at its latest entry into x. -/
def oObligated (x : String) : Formula :=
  .existsRegion (.lit "travel_region") "k"
    (.and (heldAt "o" x "k")
      (.and (entersX "k" x)
        (.and (signGoverns "k" "do")
          (.or (isLane "k")
               (.not (.existsRegion (.lit "lane") "lo" (.and (heldAt "o" x "lo") (entersX "lo" x))))))))

/-- i4/i5/i6: o is within x, or occupies a carrier entering x with its body's ground distance to x
    below its speed times the critical gap. -/
def oWithinOrClose (x : String) : Formula :=
  .or (occ "o" x)
    (.and (.existsRegion (.lit "travel_region") "a" (.and (occ "o" "a") (entersX "a" x)))
          (.cmp (.measure "st_region_geometry_distance" [vO, .var x]) .lt
                (.mul (.measure "kin_speed" [vO]) pYieldCriticalGap)))

/-- i2/i1: o approaches s within the conflict horizon to below the conflict clearance. -/
def oApproachesS : Formula :=
  .and (.derived "prim_closest_approach_within" [vO, vS] [pConflictHorizon])
       (.cmp (.quantity "prim_closest_approach_distance" [vO, vS] [pConflictHorizon]) .lt pConflictClearance)

/-- A vehicle o other than s to which s must yield at x. -/
def conflict (x : String) : Formula :=
  .and (.atom "ru_aggregate" [vO, .lit vehicleId] [])
    (.and (.not (.same vO vS))
      (.and (.not (oObligated x))
        (.and (oWithinOrClose x) oApproachesS)))

/-- i2/i1/i7: s yields: at rest, or decelerating at least the response deceleration. -/
def response : Formula :=
  .or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
      (.cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pConflictResponseDeceleration))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit vehicleId] []

/-- Applicability: h5/h6/i7 (s in an intersection it entered from a carrier a stop or yield sign
    governs), h1 negated. -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x" (selected "x")

/-- Obligation: at every intersection so selected, wherever a vehicle not so obligated is within x
    or approaching so closely as to be an immediate hazard, and would come within the conflict
    clearance within the conflict horizon, s is at rest or decelerating. -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.implies (selected "x")
      (.forallUser "o" (.implies (conflict "x") response)))

def rule : Rule :=
  { id := "NRS_484B_257_2_o2"
    laws := ["NRS-484B-257-2"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "proceed cautiously"
          concepts := ["drv.motion.at_rest", "kin.accel_longitudinal", "prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.conflict_clearance", "p.conflict_horizon", "p.conflict_response_deceleration"]
          convention := "Traffic-conflict technique: proceeding cautiously is read through the yielding the words join to it: no movement across or within the intersection at undiminished speed while a vehicle not obligated to stop or yield would come within p.conflict_clearance within p.conflict_horizon; a response is a deceleration above p.conflict_response_deceleration or a halt."
          surrogate := false }
      , { standard := "approaching so closely as to constitute an immediate hazard"
          concepts := ["kin.speed", "st.region_geometry"]
          params := ["p.yield_critical_gap"]
          convention := "Gap acceptance: a vehicle whose body's ground distance to x (st.region_geometry) is below its speed (kin.speed) times the critical headway p.yield_critical_gap is an immediate hazard."
          surrogate := false } ]
    residues := ["'although' concedes rather than restricts: the duty to proceed yielding to vehicles not obligated to stop or yield is the same whether or not the intersection is part of a through highway."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_257_2_o2
