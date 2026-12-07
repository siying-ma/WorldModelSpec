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
    s6 (exception): or the directions of a police officer or a traffic control device
    s7 (boilerplate): in any of the following places:
    s8 (boilerplate): (15) In such a manner as to create
    s9 (standard): an undue obstruction to or interference with
    s10 (condition): traffic,
    s11 (standard): a hazardous condition for
    s12 (condition): pedestrians
    s13 (standard): or a visual obstruction for
    s14 (condition): motorists; or

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms [], derived ['drv.motion.at_rest', 'drv.motion.standing']
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'rel.surface_gap'], derived ['drv.interaction.in_path_ahead']
    s6: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region', 'dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate', 'st.stop_line', 'st.crosswalk', 'st.entrance_of', 'st.lane_enters', 'st.intersection', 'st.railway_crossing', 'st.region_geometry'], derived []
    s10: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic'], derived []
    s12: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    s14: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []

  How each is written.
    s1, s3 (class of s): `ru_subject s` and `ru_aggregate s DEF-NRS-484A-320::vehicle`.
    s2 (obligation): `¬ (drv.motion.at_rest s ∨ drv.motion.standing s)` with p.halt_speed_tolerance.
    s9/s10 (condition i, `condObstruct`): some road user b ≠ s of the traffic aggregate with
      `drv.interaction.in_path_ahead b s`, and either at rest with `rel.surface_gap(b, s)` (the
      distance, no component) ≤ p.queue_standstill_gap, or `prim.closest_approach_within b s`
      (p.conflict_horizon) with `prim.closest_approach_distance b s` < p.conflict_clearance.
    s11/s12 (condition ii, `condHazard`): some road user p ≠ s of the pedestrian aggregate with
      `rel.surface_gap(s, p)` < p.pedestrian_yield_clearance, and s occupies a crosswalk, or s
      occupies a sidewalk, or p occupies a roadway and no crosswalk.
    s13/s14 (condition iii, `condVisual`): some m ≠ s of the vehicle aggregate not at rest and some
      c ≠ s, m of the traffic aggregate, converging within p.conflict_horizon to a centre distance
      below p.conflict_clearance, c not visible from m, and s across the line of sight: with
      C = rel.bearing(m, c) and S = rel.bearing(m, s) (components x, y in m's frame),
      S·C > 0 (zero written as 0 m · 0 m, an area), S·C < C·C, and (2·(S×C))² ≤ width(s)²·(C·C) — the perpendicular distance of s's
      reference point from the line at most half s's width, compared without a division.
    s4 (exception, lifts_duty, `excConflict`): some e ≠ s of the traffic aggregate with
      `in_path_ahead s e` and `rel.surface_gap(s, e)` ≤ p.queue_standstill_gap.
    s5 (exception, lifts_duty, `excLaw`): `requiredBy .halt "s"`.
    s6 (exception, lifts_duty, `excDirected`): a human direction of role police_officer with
      indication stop governing a travel region s occupies; or a travel region c s occupies,
      governed by a stop sign, a signal head showing circular_red / red_arrow(any) / flashing_red,
      or a railway signal or gate with lights flashing or gate lowering or down, with s's body within
      p.stop_point_tolerance (st_region_geometry_distance) of a stop line or crosswalk marking c's
      entrance or of the intersection c enters; or, for the railway device, of a railway crossing.
      Written ((stop ∨ signal ∨ rail) ∧ mark) ∨ (rail ∧ railway crossing): the railway device's
      clause appears twice because the place it may halt at includes the railway crossing, which
      the other devices' does not.
    The three conditions and the three exceptions are placed in the applicability, as the record's
    applicability states them; an unknown exception that could lift the duty leaves it unknown.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_52_130_A15

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianYieldClearance : Term := .param "p.pedestrian_yield_clearance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- The admitted aggregates. -/
def aggVehicle : String := "DEF-NRS-484A-320::vehicle"
def aggTraffic : String := "DEF-NRS-484A-285::traffic"
def aggPedestrian : String := "DEF-NRS-484A-165::pedestrian"

def v (n : String) : Arg := .var n

def conj : List Formula → Formula
  | [] => .tt
  | [φ] => φ
  | φ :: rest => .and φ (conj rest)

def disj : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (disj rest)

def agg (x : String) (id : String) : Formula := .atom "ru_aggregate" [v x, .lit id] []
def notSame (a b : String) : Formula := .not (.same (v a) (v b))
def atRest (x : String) : Formula := .derived "drv_motion_at_rest" [v x] [pHaltSpeedTolerance]
def standing (x : String) : Formula := .derived "drv_motion_standing" [v x] [pHaltSpeedTolerance]
def inPathAhead (a b : String) : Formula := .derived "drv_interaction_in_path_ahead" [v a, v b] []
def gap (a b : String) : Term := .measure "rel_surface_gap" [v a, v b]
def occupies (x r : String) : Formula := .atom "rel_occupies" [v x, v r] []
def approachWithin (a b : String) : Formula :=
  .derived "prim_closest_approach_within" [v a, v b] [pConflictHorizon]
def approachDistance (a b : String) : Term :=
  .quantity "prim_closest_approach_distance" [v a, v b] [pConflictHorizon]
def distTo (x r : String) : Term := .measure "st_region_geometry_distance" [v x, v r]

/-- Class of `s`: ru.subject (s1), ru.aggregate=DEF-NRS-484A-320::vehicle (s3). -/
def clsS : Formula := .and (.atom "ru_subject" [vS] []) (agg "s" aggVehicle)

/-- (i) s9/s10: a road user of the traffic aggregate held behind s or brought toward it. -/
def condObstruct : Formula :=
  .existsUser "b" (conj
    [ notSame "b" "s"
    , agg "b" aggTraffic
    , inPathAhead "b" "s"
    , .or (.and (atRest "b") (.cmp (gap "b" "s") .le pQueueStandstillGap))
          (.and (approachWithin "b" "s") (.cmp (approachDistance "b" "s") .lt pConflictClearance)) ])

/-- (ii) s11/s12: a pedestrian close to s where s stands on a crosswalk or a sidewalk, or the
    pedestrian walks in the roadway on no crosswalk. -/
def condHazard : Formula :=
  .existsUser "p" (conj
    [ notSame "p" "s"
    , agg "p" aggPedestrian
    , .cmp (gap "s" "p") .lt pPedestrianYieldClearance
    , disj
        [ .existsRegion (.lit "crosswalk") "r1" (occupies "s" "r1")
        , .existsRegion (.lit "sidewalk") "r2" (occupies "s" "r2")
        , .and (.existsRegion (.lit "roadway") "r3" (occupies "p" "r3"))
               (.not (.existsRegion (.lit "crosswalk") "r4" (occupies "p" "r4"))) ] ])

/-- Bearings from m, in m's frame. -/
def cx : Term := .measure "rel_bearing" [v "m", v "c", .lit "x"]
def cy : Term := .measure "rel_bearing" [v "m", v "c", .lit "y"]
def sx : Term := .measure "rel_bearing" [v "m", vS, .lit "x"]
def sy : Term := .measure "rel_bearing" [v "m", vS, .lit "y"]
/-- S·C, C·C, S×C and s's full width. -/
def projSC : Term := .add (.mul sx cx) (.mul sy cy)
def lenSqC : Term := .add (.mul cx cx) (.mul cy cy)
def crossSC : Term := .sub (.mul sx cy) (.mul sy cx)
def widthS : Term := .measure "kin_extent" [vS, .lit "width"]

/-- (iii) s13/s14: s across the line of sight from a moving motorist m to a converging road user c
    it cannot see. -/
def condVisual : Formula :=
  .existsUser "m" (.existsUser "c" (conj
    [ notSame "m" "s"
    , notSame "c" "s"
    , notSame "c" "m"
    , agg "m" aggVehicle
    , .not (atRest "m")
    , agg "c" aggTraffic
    , approachWithin "m" "c"
    , .cmp (approachDistance "m" "c") .lt pConflictClearance
    , .not (.atom "rel_visible" [v "m", v "c"] [])
    , .cmp projSC .gt (.mul zeroMetres zeroMetres)
    , .cmp projSC .lt lenSqC
    , .cmp (.mul (.add crossSC crossSC) (.add crossSC crossSC)) .le (.mul (.mul widthS widthS) lenSqC) ]))

/-- s4: a road user of the traffic aggregate in s's path ahead within the standstill gap. -/
def excConflict : Formula :=
  .existsUser "e" (conj
    [ notSame "e" "s"
    , agg "e" aggTraffic
    , inPathAhead "s" "e"
    , .cmp (gap "s" "e") .le pQueueStandstillGap ])

/-- s5: a halt some rule of the library requires of s here. -/
def excLaw : Formula := .requiredBy .halt "s"

/-- s6, a police officer directing a stop over a travel region s occupies. -/
def excPolice : Formula :=
  .existsDevice (.lit "human_direction") "d0" (conj
    [ .atom "dev_human_direction_role" [v "d0", .lit "police_officer"] []
    , .atom "dev_human_direction_indication" [v "d0", .lit "stop"] []
    , .existsRegion (.lit "travel_region") "r0" (.and (.atom "dev_governs" [v "d0", v "r0"] []) (occupies "s" "r0")) ])

/-- A stop sign, or a signal head showing a red indication, governing travel region `c`. -/
def haltDevice (c : String) : Formula :=
  .or (.existsDevice (.lit "stop_sign") "d1" (.atom "dev_governs" [v "d1", v c] []))
      (.existsDevice (.lit "traffic_signal") "d2" (.and (.atom "dev_governs" [v "d2", v c] [])
        (disj
          [ .atom "dev_traffic_signal_shows" [v "d2", .lit "circular_red"] []
          , .atom "dev_traffic_signal_shows" [v "d2", .lit "red_arrow(left)"] []
          , .atom "dev_traffic_signal_shows" [v "d2", .lit "red_arrow(right)"] []
          , .atom "dev_traffic_signal_shows" [v "d2", .lit "red_arrow(straight)"] []
          , .atom "dev_traffic_signal_shows" [v "d2", .lit "red_arrow(u_turn)"] []
          , .atom "dev_traffic_signal_shows" [v "d2", .lit "flashing_red"] [] ])))

/-- A railway signal or gate, lights flashing or gate lowering or down, governing travel region `c`. -/
def railActive (c d : String) : Formula :=
  .existsDevice (.lit "railway_signal_or_gate") d (.and (.atom "dev_governs" [v d, v c] [])
    (disj
      [ .atom "dev_railway_signal_or_gate_lights" [v d, .lit "flashing"] []
      , .atom "dev_railway_signal_or_gate_gate" [v d, .lit "lowering"] []
      , .atom "dev_railway_signal_or_gate_gate" [v d, .lit "down"] [] ]))

/-- s's body within the stop-point tolerance of a stop line or crosswalk marking `c`'s entrance, or
    of the intersection `c` enters. -/
def nearMark (c : String) : Formula :=
  disj
    [ .existsRegion (.lit "stop_line") "x1"
        (.and (.atom "st_entrance_of" [v "x1", v c] []) (.cmp (distTo "s" "x1") .le pStopPointTolerance))
    , .existsRegion (.lit "crosswalk") "x2"
        (.and (.atom "st_entrance_of" [v "x2", v c] []) (.cmp (distTo "s" "x2") .le pStopPointTolerance))
    , .existsRegion (.lit "intersection") "x3"
        (.and (.atom "st_lane_enters" [v c, v "x3"] []) (.cmp (distTo "s" "x3") .le pStopPointTolerance)) ]

/-- s's body within the stop-point tolerance of a railway crossing. -/
def nearRail : Formula :=
  .existsRegion (.lit "railway_crossing") "x4" (.cmp (distTo "s" "x4") .le pStopPointTolerance)

/-- s6, a traffic control device directing a halt at the place s halts. -/
def excDevice : Formula :=
  .existsRegion (.lit "travel_region") "c0" (.and (occupies "s" "c0")
    (.or (.and (.or (haltDevice "c0") (railActive "c0" "d3")) (nearMark "c0"))
         (.and (railActive "c0" "d4") nearRail)))

def excDirected : Formula := .or excPolice excDevice

/-- Applicability: s4 (exception, lifts_duty: negated): except when necessary to avoid conflict with other traffic; s5 (exception, lifts_duty: negated): in compliance with law; s6 (exception, lifts_duty: negated): or the directions of a police officer or a traffic control device; s10 (condition): traffic,; s12 (condition): pedestrians; s14 (condition): motorists; or -/
def applicability : Formula :=
  conj
    [ disj [condObstruct, condHazard, condVisual]
    , .not excConflict
    , .not excLaw
    , .not excDirected ]

/-- Obligation: s2 (obligation): shall stop, stand or park; s9 (standard): an undue obstruction to or interference with; s11 (standard): a hazardous condition for; s13 (standard): or a visual obstruction for -/
def obligation : Formula := .not (.or (atRest "s") (standing "s"))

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
      [ { standard := "an undue obstruction to or interference with traffic"
          concepts := ["drv.interaction.in_path_ahead", "drv.motion.at_rest", "prim.closest_approach_distance", "prim.closest_approach_within", "rel.surface_gap"]
          params := ["p.queue_standstill_gap", "p.halt_speed_tolerance", "p.conflict_horizon", "p.conflict_clearance"]
          convention := "traffic-conflict technique and queue standstill spacing: the halted subject obstructs or interferes with traffic where some road user of the traffic aggregate, other than the subject, in whose path ahead the subject lies (drv.interaction.in_path_ahead b s), is held behind it - at rest (drv.motion.at_rest b) with the gap between their bodies (rel.surface_gap b s) at most p.queue_standstill_gap - or is brought toward it under constant velocities within p.conflict_horizon (prim.closest_approach_within b s) to a centre distance (prim.closest_approach_distance) below p.conflict_clearance, so that it must halt or swerve. The degree is read through the gap and the closest-approach distance, each compared with its bound."
          surrogate := false }
      , { standard := "a hazardous condition for pedestrians"
          concepts := ["rel.occupies", "rel.surface_gap", "st.crosswalk", "st.roadway", "st.sidewalk"]
          params := ["p.pedestrian_yield_clearance"]
          convention := "vehicle-pedestrian conflict distance: the halted subject creates a hazard for a pedestrian (DEF-NRS-484A-165::pedestrian) where the gap between their bodies (rel.surface_gap s p) is below p.pedestrian_yield_clearance and either the subject's footprint overlaps a crosswalk or a sidewalk (rel.occupies; st.crosswalk, st.sidewalk), so that it stands in the pedestrian's way, or the pedestrian's footprint overlaps a roadway (st.roadway) and no crosswalk, so that it walks in the roadway beside the vehicle. The degree is read through the gap compared with its bound."
          surrogate := false }
      , { standard := "a visual obstruction for motorists"
          concepts := ["drv.motion.at_rest", "kin.extent", "prim.closest_approach_distance", "prim.closest_approach_within", "rel.bearing", "rel.visible"]
          params := ["p.conflict_horizon", "p.conflict_clearance", "p.halt_speed_tolerance"]
          convention := "line-of-sight obstruction judged by the traffic-conflict technique: the halted subject obstructs a motorist's view where some vehicle m other than s, not at rest (drv.motion.at_rest m fails), and some road user c of the traffic aggregate, neither s nor m, are converging - c brought within p.conflict_horizon (prim.closest_approach_within m c) to a centre distance (prim.closest_approach_distance) below p.conflict_clearance - while c is not visible from m (rel.visible m c false) and s lies across the line of sight between them: from the bearings of c and of s from m (rel.bearing, in m's frame), the projection of s's offset on c's offset is positive and shorter than c's offset, and s's reference point lies within half s's width (kin.extent) of the straight line from m to c. The degree is read through the closest-approach distance compared with its bound."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_52_130_A15
