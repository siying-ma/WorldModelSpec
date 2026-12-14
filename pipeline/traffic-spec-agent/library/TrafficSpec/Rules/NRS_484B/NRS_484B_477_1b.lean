/-
  NRS_484B_477_1b — NRS-484B-477-1b

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    b1 (boilerplate): 1.
    e0 (exception): Unless otherwise provided by ordinance of the local authority having jurisdiction
    s1 (subject): a person
    o1 (obligation): shall not: (b) Stop, stand or park
    s2 (subject): a vehicle
    c0 (condition): in any other
    t1 (trigger): alley
    c1 (condition): in such a manner, or under such conditions as to leave available less than 10 feet of the width of the alley for the free movement of vehicular traffic

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    o1: atoms ['prim.closest_approach_distance', 'prim.closest_approach_within', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic', 'dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region', 'dev.stop_sign', 'dev.traffic_signal', 'st.lane_enters', 'st.entrance_of', 'st.stop_line', 'st.crosswalk', 'st.intersection', 'st.region_geometry'], derived ['drv.motion.at_rest', 'drv.interaction.in_path_ahead']
    s2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    t1: atoms ['rel.occupies', 'st.alley'], derived []
    c1: atoms ['st.road_edge', 'st.region_geometry', 'prim.region_lateral_offset', 'kin.extent', 'rel.bearing', 'rel.longitudinal_overlap', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic', 'st.obstruction'], derived ['drv.motion.at_rest']

  Literals the text states (each written through its Units constructor):
    c1: 10 ft — 10 feet

  How each span is written:
    s2: the class of `s` is `ru_aggregate s DEF-NRS-484A-320::vehicle`.
    s1: `ru_subject s` in the applicability (the agency reading is the plan's).
    e0 (lifts_duty): `not (asm asm.local_alley_ordinance)` in the applicability.
    c0: `not (asm asm.in_business_district)` in the applicability.
    t1: some region of kind alley that `s` occupies (`rel_occupies`).
    c1: the width left is below the literal on BOTH sides (the larger of the two sides below it is
        each side below it). A side is below it where one of:
        - a road edge on that side (prim_region_lateral_offset of that sign) lies within the
          literal of `s`'s body side: offset less half `s`'s width (kin_extent "width") below the
          literal, written doubled (2·offset − width < 2·literal) so no figure but the literal enters;
          a nearest edge below it is some edge below it;
        - another road user of the traffic aggregate at rest (drv.motion.at_rest), abreast
          (rel_longitudinal_overlap > 0), on that side (rel_bearing "y" of that sign), at a lateral
          surface gap (rel_surface_gap "lateral") below the literal;
        - an obstruction on that side (prim_region_lateral_offset of that sign) at a ground distance
          from `s`'s body (st_region_geometry_distance) below the literal, abreast of `s`. The
          record's abreast relations (rel_longitudinal_overlap, rel_bearing, rel_surface_gap) take
          two road users and cannot take a region; for an obstruction, abreast is read through the
          claimed region atoms: its nearest ground distance to `s`'s body is no more than its lateral
          offset less half `s`'s width (2·distance + width ≤ 2·|offset|), which holds exactly where
          the nearest point is reached straight across `s`'s heading (see node_report.json).
        A side with no edge and no abreast body is not below the literal.
    o1: `not (at_rest s)` or an exception of DEF-NRS-484A-260:
        - some other road user of the traffic aggregate in `s`'s path ahead with the surface gap
          (rel_surface_gap, distance) at most p.queue_standstill_gap, or whose centre approaches
          within p.conflict_horizon to a closest-approach distance below p.conflict_clearance;
        - a human_direction device of role police_officer, indication stop, governing a
          travel_region `s` occupies;
        - a travel_region carrier `s` occupies entering (st_lane_enters) an intersection `s` does
          not occupy, governed (the carrier or the intersection itself, dev.governs) by a stop sign
          or by a traffic signal showing circular_red, red_arrow(any), flashing_red or
          circular_yellow, with `s`'s body within p.stop_point_tolerance (st_region_geometry_distance)
          of a stop line or crosswalk recorded as marking that carrier (st_entrance_of), or, where
          no stop line and no crosswalk is recorded as marking it, of the intersection.
        The carrier carries the lane-first guard of the st.lane_enters contract: it is a lane, or
        no lane `s` occupies enters that intersection (the gate requires this guard; it reads
        st.lane, which the node does not list among o1's atoms — see node_report.json).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_477_1b

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- The literal of span c1: 10 feet. -/
def tenFeet : Term := .lit (Units.feet 10) .metre

def vehicleAgg : Arg := .lit "DEF-NRS-484A-320::vehicle"
def trafficAgg : Arg := .lit "DEF-NRS-484A-285::traffic"

def allOf : List Formula → Formula
  | [] => .tt
  | [φ] => φ
  | φ :: rest => .and φ (allOf rest)

def anyOf : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (anyOf rest)

def twice (t : Term) : Term := .add t t

/-- `s`'s full width. -/
def widthS : Term := .measure "kin_extent" [vS, .lit "width"]

/-- The signed lateral offset of region `r` from `s` (left positive). -/
def offset (r : String) : Term := .quantity "prim_region_lateral_offset" [vS, .var r] []

/-- The ground distance from `s`'s body to region `r`. -/
def groundDist (r : String) : Term := .measure "st_region_geometry_distance" [vS, .var r]

/-- A signed lateral quantity lies on the side (`left` true: left, positive). -/
def onSide (left : Bool) (t : Term) : Formula :=
  if left then .cmp t .gt zeroMetres else .cmp t .lt zeroMetres

/-- The magnitude of a signed lateral quantity on the side. -/
def outward (left : Bool) (t : Term) : Term := if left then t else .neg t

def sideName (left : Bool) (base : String) : String := if left then base ++ "L" else base ++ "R"

def atRest (v : Arg) : Formula := .derived "drv_motion_at_rest" [v] [pHaltSpeedTolerance]

/-- c1, road edge: an edge on the side whose lateral offset less half `s`'s width is below the
    literal (doubled: 2·offset − width < 2·literal). -/
def edgeShort (left : Bool) : Formula :=
  let e := sideName left "edge"
  .existsRegion (.lit "road_edge") e
    (.and (onSide left (offset e))
      (.cmp (.sub (twice (outward left (offset e))) widthS) .lt (twice tenFeet)))

/-- c1, another road user of the traffic aggregate at rest, abreast on the side, at a lateral
    surface gap below the literal. -/
def userShort (left : Bool) : Formula :=
  let u := sideName left "abreast"
  let vU : Arg := .var u
  .existsUser u (allOf
    [ .not (.same vU vS)
    , .atom "ru_aggregate" [vU, trafficAgg] []
    , atRest vU
    , .cmp (.measure "rel_longitudinal_overlap" [vS, vU]) .gt zeroMetres
    , onSide left (.measure "rel_bearing" [vS, vU, .lit "y"])
    , .cmp (.measure "rel_surface_gap" [vS, vU, .lit "lateral"]) .lt tenFeet ])

/-- c1, an obstruction on the side, abreast of `s` (its ground distance to `s`'s body no more than
    its lateral offset less half `s`'s width), at a ground distance below the literal. -/
def obstructionShort (left : Bool) : Formula :=
  let b := sideName left "obstruction"
  .existsRegion (.lit "obstruction") b (allOf
    [ onSide left (offset b)
    , .cmp (.add (twice (groundDist b)) widthS) .le (twice (outward left (offset b)))
    , .cmp (groundDist b) .lt tenFeet ])

/-- c1, one side: the width left on it is below the literal. -/
def sideShort (left : Bool) : Formula :=
  anyOf [edgeShort left, userShort left, obstructionShort left]

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, vehicleAgg] []

/-- Applicability: e0 (exception, lifts_duty: negated): Unless otherwise provided by ordinance of the local authority having jurisdiction; c0 (condition): in any other; t1 (trigger): alley; c1 (condition): in such a manner, or under such conditions as to leave available less than 10 feet of the width of the alley for the free movement of vehicular traffic -/
def applicability : Formula := allOf
  [ .atom "ru_subject" [vS] []
  , .existsRegion (.lit "alley") "alley" (.atom "rel_occupies" [vS, .var "alley"] [])
  , .not (.asm "asm.in_business_district")
  , .not (.asm "asm.local_alley_ordinance")
  , sideShort true
  , sideShort false ]

/-- Exception of DEF-NRS-484A-260: conflict with other traffic. -/
def conflictException : Formula :=
  let vO : Arg := .var "other"
  .existsUser "other" (allOf
    [ .not (.same vO vS)
    , .atom "ru_aggregate" [vO, trafficAgg] []
    , .or
        (.and (.derived "drv_interaction_in_path_ahead" [vS, vO] [])
              (.cmp (.measure "rel_surface_gap" [vS, vO]) .le pQueueStandstillGap))
        (.and (.derived "prim_closest_approach_within" [vS, vO] [pConflictHorizon])
              (.cmp (.quantity "prim_closest_approach_distance" [vS, vO] [pConflictHorizon]) .lt
                pConflictClearance)) ])

/-- Exception of DEF-NRS-484A-260: the directions of a police officer. -/
def officerException : Formula :=
  .existsDevice (.lit "human_direction") "officer" (allOf
    [ .atom "dev_human_direction_role" [.var "officer", .lit "police_officer"] []
    , .atom "dev_human_direction_indication" [.var "officer", .lit "stop"] []
    , .existsRegion (.lit "travel_region") "directed"
        (.and (.atom "rel_occupies" [vS, .var "directed"] [])
              (.atom "dev_governs" [.var "officer", .var "directed"] [])) ])

/-- A device governs the carrier or the intersection it enters. -/
def governsApproach (d : String) : Formula :=
  .or (.atom "dev_governs" [.var d, .var "carrier"] [])
      (.atom "dev_governs" [.var d, .var "junction"] [])

/-- The carrier's entrance is controlled by a stop sign or a signal showing a halt indication. -/
def haltDevice : Formula :=
  .or
    (.existsDevice (.lit "stop_sign") "stopSign" (governsApproach "stopSign"))
    (.existsDevice (.lit "traffic_signal") "signal"
      (.and (governsApproach "signal")
        (anyOf ([ "circular_red", "red_arrow(left)", "red_arrow(right)", "red_arrow(straight)"
                , "red_arrow(u_turn)", "flashing_red", "circular_yellow" ].map fun i =>
          .atom "dev_traffic_signal_shows" [.var "signal", .lit i] []))))

/-- `s`'s body within the stop-point tolerance of a mark recorded for the carrier's entrance, or of
    the intersection where none is recorded. -/
def atMark : Formula := anyOf
  [ .existsRegion (.lit "stop_line") "line"
      (.and (.atom "st_entrance_of" [.var "line", .var "carrier"] [])
            (.cmp (groundDist "line") .le pStopPointTolerance))
  , .existsRegion (.lit "crosswalk") "crossing"
      (.and (.atom "st_entrance_of" [.var "crossing", .var "carrier"] [])
            (.cmp (groundDist "crossing") .le pStopPointTolerance))
  , allOf
      [ .forallRegion (.lit "stop_line") "noLine"
          (.not (.atom "st_entrance_of" [.var "noLine", .var "carrier"] []))
      , .forallRegion (.lit "crosswalk") "noCrossing"
          (.not (.atom "st_entrance_of" [.var "noCrossing", .var "carrier"] []))
      , .cmp (groundDist "junction") .le pStopPointTolerance ] ]

/-- Exception of DEF-NRS-484A-260: compliance with an official traffic-control device. -/
def deviceException : Formula :=
  .existsRegion (.lit "travel_region") "carrier"
    (.and (.atom "rel_occupies" [vS, .var "carrier"] [])
      (.existsRegion (.lit "intersection") "junction" (allOf
        [ .atom "st_lane_enters" [.var "carrier", .var "junction"] []
        , .or (.atom "st_lane" [.var "carrier"] [])
            (.not (.existsRegion (.lit "lane") "occupiedLane"
              (.and (.atom "rel_occupies" [vS, .var "occupiedLane"] [])
                    (.atom "st_lane_enters" [.var "occupiedLane", .var "junction"] []))))
        , .not (.atom "rel_occupies" [vS, .var "junction"] [])
        , haltDevice
        , atMark ])))

/-- Obligation: o1 (obligation): shall not: (b) Stop, stand or park -/
def obligation : Formula := anyOf
  [ .not (atRest vS)
  , conflictException
  , officerException
  , deviceException ]

def rule : Rule :=
  { id := "NRS_484B_477_1b"
    laws := ["NRS-484B-477-1b"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := ["asm.local_alley_ordinance", "asm.in_business_district"]
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_477_1b
