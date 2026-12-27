/-
  NRS_484B_440_1_o3 — NRS-484B-440-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    g1 (boilerplate): 1.
    g2 (condition): Upon any highway
    g3 (condition): outside of a business or residence district
    g4 (sibling): no person
    g5 (sibling): shall stop, park or leave standing
    g6 (sibling): any vehicle
    g7 (sibling): whether attended or unattended
    g8 (condition): upon the paved or main-traveled part of the highway
    g9 (sibling): when it is practicable to stop, park or so leave such vehicle off such part of the highway
    g10 (boilerplate): but in every event
    g11 (sibling): an unobstructed width of the highway opposite a standing vehicle shall be left
    g12 (sibling): for the free passage of other vehicles
    g13 (obligation): and a clear view of such stopped vehicles shall be available from a distance of 200 feet in each direction upon such highway
    g14 (boilerplate): 2.
    g15 (exception): This section shall not apply to the driver of any vehicle which is disabled while on the paved or main-traveled portion of a highway in such manner and to such extent that it is impossible to avoid stopping and temporarily leaving such disabled vehicle in such position

  Elements (span → atoms, derived):
    g2: atoms ['rel.occupies', 'st.highway'], derived []
    g8: atoms ['rel.occupies', 'st.on_way', 'st.roadway'], derived []
    g13: atoms ['dev.governs', 'dev.human_direction', 'dev.railway_signal_or_gate', 'dev.stop_sign', 'dev.traffic_signal', 'prim.closest_approach_distance', 'prim.closest_approach_within', 'rel.occupies', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'st.lane_enters', 'st.region_geometry', 'st.sight_distance', 'st.stop_line', 'st.travel_region'], derived ['drv.motion.at_rest', 'drv.interaction.in_path_ahead']
    g15: atoms ['rel.occupies', 'ru.aggregate=DEF-NRS-484A-320::vehicle', 'ru.disabled', 'st.highway', 'st.on_way', 'st.roadway'], derived []

  Literals the text states (each written through its Units constructor):
    g13: 200 ft — 200 feet

  How each span is written:
    class (s): ru_aggregate s DEF-NRS-484A-320::vehicle.
    g2 + g8: some roadway r that s occupies (rel_occupies) and that lies on some highway h
      (st_on_way r h) — the paved or main-traveled part of a highway.
    g3: the declared assumption asm.in_business_or_residence_district, negated.
    g13 "such stopped vehicles": s at rest (drv_motion_at_rest, p.halt_speed_tolerance), and the
      halt not one the definition of stopping excepts, each limb negated in the applicability:
        - queue: some other road user of the traffic aggregate in s's path ahead
          (drv_interaction_in_path_ahead s u) with the body gap (rel_surface_gap) at most
          p.queue_standstill_gap;
        - conflict: some other road user of the traffic aggregate whose centre approaches s within
          p.conflict_horizon (prim_closest_approach_within) to a closest-approach centre distance
          below p.conflict_clearance;
        - police: a human direction whose role is police_officer and indication stop, governing a
          travel region s occupies;
        - device: a travel region c s occupies that enters an intersection i (st_lane_enters c i),
          with st.lane_enters's lane-first guard (c is a lane, or s occupies no lane entering i),
          governed by a stop sign, by a traffic signal showing circular_red, flashing_red or a red
          arrow of any direction, or by a railway signal or gate whose lights flash or whose gate is
          lowering or down; with s's body within p.stop_point_tolerance (st_region_geometry
          distance) of a stop line or crosswalk marking c's entrance (st_entrance_of) or of i.
    g13 duty: for every roadway s occupies that lies on a highway, its recorded sight distance
      (st_sight_distance) is at least 200 ft; the record's own narrowing reads "in each direction"
      through that one figure.
    g15 (lifts_duty): s recorded disabled (ru_disabled), negated in the applicability; the
      "while on the paved or main-traveled portion" part is the applicability's own roadway
      selection, and s's vehicle class is the binder's.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_440_1_o3

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- The text's literal: 200 feet. -/
def sightRequired : Term := .lit (Units.feet 200) .metre

def aggVehicle : String := "DEF-NRS-484A-320::vehicle"
def aggTraffic : String := "DEF-NRS-484A-285::traffic"

def conj : List Formula → Formula
  | [] => .tt
  | [φ] => φ
  | φ :: rest => .and φ (conj rest)

def disj : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (disj rest)

def occ (x r : String) : Formula := .atom "rel_occupies" [.var x, .var r] []
def governs (d r : String) : Formula := .atom "dev_governs" [.var d, .var r] []
def distWithinTol (r : String) : Formula :=
  .cmp (.measure "st_region_geometry_distance" [vS, .var r]) .le pStopPointTolerance

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit aggVehicle] []

/-- g2, g8: the roadway `r` s occupies lies on a highway. -/
def roadwayOnHighway (r : String) : Formula :=
  .and (occ "s" r) (.existsRegion (.lit "highway") "h" (.atom "st_on_way" [.var r, .var "h"] []))

/-- g13: s at rest. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- Definition of stopping, excepted halt: held in a queue by a road user in s's path ahead. -/
def queued : Formula :=
  .existsUser "u" (conj
    [ .not (.same (.var "u") vS)
    , .atom "ru_aggregate" [.var "u", .lit aggTraffic] []
    , .derived "drv_interaction_in_path_ahead" [vS, .var "u"] []
    , .cmp (.measure "rel_surface_gap" [vS, .var "u"]) .le pQueueStandstillGap ])

/-- Definition of stopping, excepted halt: to avoid conflict with a road user approaching s. -/
def conflict : Formula :=
  .existsUser "v" (conj
    [ .not (.same (.var "v") vS)
    , .atom "ru_aggregate" [.var "v", .lit aggTraffic] []
    , .derived "prim_closest_approach_within" [.var "v", vS] [pConflictHorizon]
    , .cmp (.quantity "prim_closest_approach_distance" [.var "v", vS] [pConflictHorizon]) .lt
        pConflictClearance ])

/-- Definition of stopping, excepted halt: a police officer's stop direction governing a region s occupies. -/
def policeStop : Formula :=
  .existsDevice (.lit "human_direction") "dp" (conj
    [ .atom "dev_human_direction_role" [.var "dp", .lit "police_officer"] []
    , .atom "dev_human_direction_indication" [.var "dp", .lit "stop"] []
    , .existsRegion (.lit "travel_region") "q" (.and (occ "s" "q") (governs "dp" "q")) ])

def stopSignOn (c : String) : Formula :=
  .existsDevice (.lit "stop_sign") "ds" (governs "ds" c)

def redSignalOn (c : String) : Formula :=
  .existsDevice (.lit "traffic_signal") "dt" (.and (governs "dt" c) (disj
    ([ "circular_red", "flashing_red", "red_arrow(left)", "red_arrow(right)", "red_arrow(straight)",
       "red_arrow(u_turn)" ].map fun k => .atom "dev_traffic_signal_shows" [.var "dt", .lit k] [])))

def railActiveOn (c : String) : Formula :=
  .existsDevice (.lit "railway_signal_or_gate") "dr" (.and (governs "dr" c) (disj
    [ .atom "dev_railway_signal_or_gate_lights" [.var "dr", .lit "flashing"] []
    , .atom "dev_railway_signal_or_gate_gate" [.var "dr", .lit "lowering"] []
    , .atom "dev_railway_signal_or_gate_gate" [.var "dr", .lit "down"] [] ]))

/-- s's body within the stop-point tolerance of carrier `c`'s stop line, crosswalk, or intersection `i`. -/
def atMark (c i : String) : Formula :=
  disj
    [ .existsRegion (.lit "stop_line") "l" (.and (.atom "st_entrance_of" [.var "l", .var c] []) (distWithinTol "l"))
    , .existsRegion (.lit "crosswalk") "w" (.and (.atom "st_entrance_of" [.var "w", .var c] []) (distWithinTol "w"))
    , distWithinTol i ]

/-- Definition of stopping, excepted halt: in compliance with an official traffic-control device. -/
def deviceHalt : Formula :=
  .existsRegion (.lit "travel_region") "c" (.and (occ "s" "c")
    (.existsRegion (.lit "intersection") "i" (conj
      [ .atom "st_lane_enters" [.var "c", .var "i"] []
      , .or (.atom "st_lane" [.var "c"] [])
          (.not (.existsRegion (.lit "lane") "ln"
            (.and (occ "s" "ln") (.atom "st_lane_enters" [.var "ln", .var "i"] []))))
      , disj [stopSignOn "c", redSignalOn "c", railActiveOn "c"]
      , atMark "c" "i" ])))

/-- Applicability: g2 (condition): Upon any highway; g3 (condition): outside of a business or residence district; g8 (condition): upon the paved or main-traveled part of the highway; g15 (exception, lifts_duty: negated): This section shall not apply to the driver of any vehicle which is disabled while on the paved or main-traveled portion of a highway in such manner and to such extent that it is impossible to avoid stopping and temporarily leaving such disabled vehicle in such position -/
def applicability : Formula :=
  conj
    [ atRest
    , .existsRegion (.lit "roadway") "r" (roadwayOnHighway "r")
    , .not (.asm "asm.in_business_or_residence_district")
    , .not (.atom "ru_disabled" [vS] [])
    , .not queued
    , .not conflict
    , .not policeStop
    , .not deviceHalt ]

/-- Obligation: g13 (obligation): and a clear view of such stopped vehicles shall be available from a distance of 200 feet in each direction upon such highway -/
def obligation : Formula :=
  .forallRegion (.lit "roadway") "r"
    (.implies (roadwayOnHighway "r")
      (.cmp (.measure "st_sight_distance" [.var "r"]) .ge sightRequired))

def rule : Rule :=
  { id := "NRS_484B_440_1_o3"
    laws := ["NRS-484B-440-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := ["asm.in_business_or_residence_district"]
    intentions := []
    facts := []
    operationalizations := []
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_440_1_o3
