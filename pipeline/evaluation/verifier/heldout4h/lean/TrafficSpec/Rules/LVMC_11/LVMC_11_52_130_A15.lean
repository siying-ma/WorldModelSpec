/-
  LVMC_11_52_130_A15 — LVMC-11-52-130-A15

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): (A) No person
    s2 (obligation): shall stop, stand or park
    s3 (subject): a vehicle
    s4 (exception): except when necessary to avoid conflict with other traffic
    s5 (exception): in compliance with law
    s6 (exception): or the directions of a police officer
    s7 (exception): or a traffic control device
    s8 (boilerplate): in any of the following places:
    s9 (standard): (15) In such a manner as to create an undue obstruction to or interference with
    s12 (condition): traffic
    s10 (standard): a hazardous condition for
    s13 (condition): pedestrians
    s11 (standard): or a visual obstruction for
    s14 (condition): motorists; or

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms [], derived ['drv.motion.at_rest']
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'rel.surface_gap', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.interaction.in_path_ahead']
    s6: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    s7: atoms ['dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate', 'dev.governs', 'rel.occupies', 'st.lane', 'st.travel_region', 'st.stop_line', 'st.crosswalk', 'st.entrance_of', 'st.lane_enters', 'st.intersection', 'st.railway_crossing', 'st.region_geometry'], derived []
    s12: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic'], derived []
    s13: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    s14: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'ru.aggregate=DEF-NRS-484A-285::traffic', 'drv.motion.at_rest'], derived []

  How each is written:
    s1, s3: the class of s is `ru_subject s` and `ru_aggregate s DEF-NRS-484A-320::vehicle`.
    s2: the duty is `not (drv_motion_at_rest s)` with p.halt_speed_tolerance; each exception is a
      disjunct beside it (all four are meets_duty).
    s9/s12 (applicability limb 1): some road user t, not s, of the traffic aggregate, with s in its
      path ahead (drv_interaction_in_path_ahead t s), either at rest with the body gap
      (rel_surface_gap, its distance) at most p.queue_standstill_gap, or approaching s
      (prim_closest_approach_within t s, horizon p.conflict_horizon) to a closest-approach centre
      distance below p.conflict_clearance.
    s10/s13 (limb 2): s occupies a crosswalk or a sidewalk, and some road user p of the pedestrian
      aggregate lies within p.pedestrian_vicinity_reach of s's body (rel_surface_gap).
    s11/s14 (limb 3): some road user m, not s, of the vehicle aggregate, not at rest, and some road
      user x, neither s nor m, of the traffic aggregate, not visible from m (rel_visible m x false),
      x's body within p.occlusion_reach of s's body, and m approaching x within p.conflict_horizon
      to a centre distance below p.conflict_clearance.
    s4: some road user t, not s, of the traffic aggregate in s's path ahead (in_path_ahead s t),
      the body gap at most p.queue_standstill_gap or t approaching s (closest approach t s) to below
      p.conflict_clearance within p.conflict_horizon.
    s5: `requiredBy .halt "s"` (the node's rule_sets entry).
    s6: a human_direction device, role police_officer, indication stop, governing a travel region
      s occupies.
    s7: a travel region c s occupies that is a carrier — a lane (some lane region, the kinds
      refining a lane included, is c), or, where s occupies no lane, a travel region that is no
      intersection (no intersection region is c) — with either (a) a stop
      sign, or a signal head showing circular_red, circular_yellow, flashing_red, red_arrow(dir) or
      yellow_arrow(dir) for any dir, governing c, and s's body within p.stop_point_tolerance
      (st_region_geometry_distance) of a stop line or a crosswalk recorded as marking c's entrance
      (st_entrance_of), or, where every stop line and every crosswalk of the scene is observed not
      to mark c's entrance, of the intersection c enters (st_lane_enters); or (b) a railway signal
      or gate with lights flashing or gate lowering or down governing c, and s's body within
      p.crossing_queue_reach of a railway crossing s's footprint does not overlap.
    The pedestrian p of limb 2 is not required to differ from s: s is a vehicle, which the
      pedestrian aggregate does not include.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_52_130_A15

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pCrossingQueueReach : Term := .param "p.crossing_queue_reach"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pOcclusionReach : Term := .param "p.occlusion_reach"
def pPedestrianVicinityReach : Term := .param "p.pedestrian_vicinity_reach"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- The admitted aggregates. -/
def aggVehicle : String := "DEF-NRS-484A-320::vehicle"
def aggTraffic : String := "DEF-NRS-484A-285::traffic"
def aggPedestrian : String := "DEF-NRS-484A-165::pedestrian"

-- ---------------------------------------------------------------------------------------------
-- Leaves
-- ---------------------------------------------------------------------------------------------
def member (x : String) (agg : String) : Formula := .atom "ru_aggregate" [.var x, .lit agg] []
def other (x y : String) : Formula := .not (.same (.var x) (.var y))
def atRest (x : String) : Formula := .derived "drv_motion_at_rest" [.var x] [pHaltSpeedTolerance]
def inPathAhead (a b : String) : Formula := .derived "drv_interaction_in_path_ahead" [.var a, .var b] []
def bodyGap (a b : String) : Term := .measure "rel_surface_gap" [.var a, .var b]
def occupies (x r : String) : Formula := .atom "rel_occupies" [.var x, .var r] []
def groundDistance (x r : String) : Term := .measure "st_region_geometry_distance" [.var x, .var r]
def governs (d r : String) : Formula := .atom "dev_governs" [.var d, .var r] []
def marksEntrance (l c : String) : Formula := .atom "st_entrance_of" [.var l, .var c] []

/-- a approaches b within p.conflict_horizon to a closest-approach centre distance below
    p.conflict_clearance. -/
def seriousConflict (a b : String) : Formula :=
  .and (.derived "prim_closest_approach_within" [.var a, .var b] [pConflictHorizon])
    (.cmp (.quantity "prim_closest_approach_distance" [.var a, .var b] [pConflictHorizon]) .lt pConflictClearance)

def anyOf : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (anyOf rest)

-- ---------------------------------------------------------------------------------------------
-- Class
-- ---------------------------------------------------------------------------------------------
/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle (s1: the road user judged, the ego). -/
def clsS : Formula := .and (.atom "ru_subject" [vS] []) (member "s" aggVehicle)

-- ---------------------------------------------------------------------------------------------
-- Applicability: the place of paragraph (15)
-- ---------------------------------------------------------------------------------------------
/-- s9 / s12: undue obstruction to or interference with traffic. -/
def obstructsTraffic : Formula :=
  .existsUser "t" (.and (other "t" "s") (.and (member "t" aggTraffic) (.and (inPathAhead "t" "s")
    (.or (.and (atRest "t") (.cmp (bodyGap "t" "s") .le pQueueStandstillGap))
         (seriousConflict "t" "s")))))

/-- s10 / s13: a hazardous condition for pedestrians. -/
def hazardForPedestrians : Formula :=
  .and (.or (.existsRegion (.lit "crosswalk") "cw" (occupies "s" "cw"))
            (.existsRegion (.lit "sidewalk") "sw" (occupies "s" "sw")))
    (.existsUser "p" (.and (member "p" aggPedestrian)
      (.cmp (bodyGap "s" "p") .le pPedestrianVicinityReach)))

/-- s11 / s14: a visual obstruction for motorists. -/
def visualObstruction : Formula :=
  .existsUser "m" (.and (other "m" "s") (.and (member "m" aggVehicle) (.and (.not (atRest "m"))
    (.existsUser "x" (.and (other "x" "s") (.and (other "x" "m") (.and (member "x" aggTraffic)
      (.and (.not (.atom "rel_visible" [.var "m", .var "x"] []))
        (.and (.cmp (bodyGap "s" "x") .le pOcclusionReach)
          (seriousConflict "m" "x"))))))))))

/-- Applicability: s12 (condition): traffic; s13 (condition): pedestrians; s14 (condition): motorists; or -/
def applicability : Formula :=
  .or obstructsTraffic (.or hazardForPedestrians visualObstruction)

-- ---------------------------------------------------------------------------------------------
-- Obligation and its meets_duty exceptions
-- ---------------------------------------------------------------------------------------------
/-- s4: necessary to avoid conflict with other traffic. -/
def avoidConflict : Formula :=
  .existsUser "u" (.and (other "u" "s") (.and (member "u" aggTraffic) (.and (inPathAhead "s" "u")
    (.or (.cmp (bodyGap "s" "u") .le pQueueStandstillGap)
         (seriousConflict "u" "s")))))

/-- s5: in compliance with law. -/
def inComplianceWithLaw : Formula := .requiredBy .halt "s"

/-- s6: the directions of a police officer. -/
def policeDirection : Formula :=
  .existsDevice (.lit "human_direction") "h"
    (.and (.atom "dev_human_direction_role" [.var "h", .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [.var "h", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "g" (.and (governs "h" "g") (occupies "s" "g")))))

/-- A signal head's displayed state that directs a halt. -/
def signalShowsHalt (d : String) : Formula :=
  let shows := fun (k : String) => Formula.atom "dev_traffic_signal_shows" [.var d, .lit k] []
  anyOf
    [ shows "circular_red", shows "circular_yellow", shows "flashing_red"
    , shows "red_arrow(left)", shows "red_arrow(right)", shows "red_arrow(straight)", shows "red_arrow(u_turn)"
    , shows "yellow_arrow(left)", shows "yellow_arrow(right)", shows "yellow_arrow(straight)", shows "yellow_arrow(u_turn)" ]

/-- (a) A stop sign, or a signal head showing a halting state, governs carrier c. -/
def haltDeviceGoverns (c : String) : Formula :=
  .or (.existsDevice (.lit "stop_sign") "ds" (governs "ds" c))
      (.existsDevice (.lit "traffic_signal") "dt" (.and (governs "dt" c) (signalShowsHalt "dt")))

/-- (a) s's body is at the place a halt for c's device is made. -/
def atHaltPoint (c : String) : Formula :=
  .or (.existsRegion (.lit "stop_line") "sl"
        (.and (marksEntrance "sl" c) (.cmp (groundDistance "s" "sl") .le pStopPointTolerance)))
    (.or (.existsRegion (.lit "crosswalk") "xw"
          (.and (marksEntrance "xw" c) (.cmp (groundDistance "s" "xw") .le pStopPointTolerance)))
      (.and (.forallRegion (.lit "stop_line") "sl2" (.not (marksEntrance "sl2" c)))
        (.and (.forallRegion (.lit "crosswalk") "xw2" (.not (marksEntrance "xw2" c)))
          (.existsRegion (.lit "intersection") "ix"
            (.and (.atom "st_lane_enters" [.var c, .var "ix"] [])
              (.cmp (groundDistance "s" "ix") .le pStopPointTolerance))))))

/-- (b) A railway signal or gate directing a halt governs c, and s is within reach of a level
    crossing it does not overlap. -/
def railwayHalt (c : String) : Formula :=
  .and (.existsDevice (.lit "railway_signal_or_gate") "dr"
        (.and (governs "dr" c)
          (anyOf [ .atom "dev_railway_signal_or_gate_lights" [.var "dr", .lit "flashing"] []
                 , .atom "dev_railway_signal_or_gate_gate" [.var "dr", .lit "lowering"] []
                 , .atom "dev_railway_signal_or_gate_gate" [.var "dr", .lit "down"] [] ])))
    (.existsRegion (.lit "railway_crossing") "rx"
      (.and (.not (occupies "s" "rx")) (.cmp (groundDistance "s" "rx") .le pCrossingQueueReach)))

def deviceDirectsHalt (c : String) : Formula :=
  .or (.and (haltDeviceGoverns c) (atHaltPoint c)) (railwayHalt c)

/-- The travel region c s occupies is a carrier: a lane (or a kind refining it), or, where s
    occupies no lane, a travel region that is no intersection. -/
def isCarrier (c : String) : Formula :=
  .or (.existsRegion (.lit "lane") "k" (.same (.var "k") (.var c)))
    (.and (.forallRegion (.lit "lane") "k2" (.not (occupies "s" "k2")))
      (.not (.existsRegion (.lit "intersection") "j" (.same (.var "j") (.var c)))))

/-- s7: a traffic control device, through the carrier s occupies. -/
def trafficControlDevice : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (occupies "s" "c") (.and (isCarrier "c") (deviceDirectsHalt "c")))

/-- Obligation: s2 (obligation): shall stop, stand or park; s4 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; s5 (exception, meets_duty: beside the duty): in compliance with law; s6 (exception, meets_duty: beside the duty): or the directions of a police officer; s7 (exception, meets_duty: beside the duty): or a traffic control device; s9 (standard): (15) In such a manner as to create an undue obstruction to or interference with; s10 (standard): a hazardous condition for; s11 (standard): or a visual obstruction for -/
def obligation : Formula :=
  anyOf [ .not (atRest "s"), avoidConflict, inComplianceWithLaw, policeDirection, trafficControlDevice ]

def rule : Rule :=
  { id := "LVMC_11_52_130_A15"
    laws := ["LVMC-11-52-130-A15"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "undue obstruction to or interference with traffic"
          concepts := ["drv.interaction.in_path_ahead", "drv.motion.at_rest", "prim.closest_approach_distance", "prim.closest_approach_within", "rel.surface_gap"]
          params := ["p.queue_standstill_gap", "p.conflict_horizon", "p.conflict_clearance", "p.halt_speed_tolerance"]
          convention := "Standstill spacing of queued vehicles and the time-to-collision and conflict clearance of the traffic-conflict technique: some road user t of the traffic aggregate other than s, which has s in its path ahead (drv.interaction.in_path_ahead t s), is held at rest by s (t at rest, body gap at most p.queue_standstill_gap) or is brought into a serious conflict with s (t approaches s within p.conflict_horizon to a closest-approach centre distance below p.conflict_clearance): traffic halted by, or forced to respond to, the halted vehicle is obstructed or interfered with beyond what traffic passing a halted vehicle freely meets, which makes the obstruction undue."
          surrogate := false }
      , { standard := "a hazardous condition for pedestrians"
          concepts := ["rel.occupies", "rel.surface_gap", "st.crosswalk", "st.sidewalk"]
          params := ["p.pedestrian_vicinity_reach"]
          convention := "Pedestrian vicinity of a place: s's footprint overlaps a crosswalk or a sidewalk (the pedestrians' way) and the body of some road user p of the pedestrian aggregate lies within p.pedestrian_vicinity_reach of s's body (rel.surface_gap): a pedestrian at hand must leave its way to pass the halted vehicle, among traffic, which is the hazardous condition the vehicle creates."
          surrogate := false }
      , { standard := "a visual obstruction for motorists"
          concepts := ["drv.motion.at_rest", "prim.closest_approach_distance", "prim.closest_approach_within", "rel.surface_gap", "rel.visible"]
          params := ["p.occlusion_reach", "p.conflict_horizon", "p.conflict_clearance", "p.halt_speed_tolerance"]
          convention := "Hidden-road-user conflicts of the traffic-conflict technique: some road user m of the vehicle aggregate other than s, not at rest (a motorist driving), and some road user x of the traffic aggregate other than s and m, such that x is not visible from m (rel.visible false), x's body lies within p.occlusion_reach of s's body (rel.surface_gap), and m approaches x within p.conflict_horizon to a closest-approach centre distance below p.conflict_clearance: a road user hidden close beside the halted vehicle from a motorist closing on it is the visual obstruction the vehicle creates."
          surrogate := false } ]
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_52_130_A15
