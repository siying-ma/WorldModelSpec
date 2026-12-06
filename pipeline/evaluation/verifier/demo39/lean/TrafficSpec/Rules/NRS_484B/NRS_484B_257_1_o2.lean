/-
  NRS_484B_257_1_o2 — NRS-484B-257-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (exception): Except when traffic is being controlled by a police officer or a traffic-control signal
    s2 (boilerplate): 1. When
    s3 (trigger): proper signs have been erected
    s4 (subject): the driver of a vehicle
    s5 (sibling): shall stop or yield at a clearly marked stop line or, if there is none, before entering the crosswalk on the near side of the intersection or, if there is none, then at the point nearest the intersection
    s6 (sibling): where the driver has a view of approaching traffic on the through highway
    s7 (condition): After having stopped or, in the event of a yield sign, slowed or stopped
    s8 (subject): the driver
    s9 (obligation): shall yield
    s10 (standard): the right-of-way
    s11 (condition): to other vehicles which have entered the intersection from such through highway
    s12 (standard): or which are approaching so closely on such through highway as to constitute an immediate hazard
    s13 (condition): during the time such driver is moving across or within the intersection

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'dev.human_direction', 'dev.traffic_signal', 'dev.inoperative', 'dev.governs', 'st.lane_enters', 'st.intersection', 'st.travel_region'], derived []
    s3: atoms ['dev.stop_sign', 'dev.yield_sign', 'dev.governs', 'st.lane_enters', 'st.intersection', 'st.travel_region', 'rel.occupies'], derived []
    s4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s7: atoms ['st.stop_line', 'st.entrance_of', 'st.crosswalk', 'st.intersection', 'st.lane_enters', 'st.lane_direction', 'st.region_geometry', 'prim.region_offset_along', 'rel.occupies', 'st.travel_region', 'st.sight_along_way', 'st.highway', 'st.on_way', 'dev.yield_sign', 'dev.governs'], derived ['drv.motion.halted', 'drv.motion.decelerating']
    s8: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s9: atoms ['rel.occupies', 'st.intersection'], derived ['drv.motion.halted']
    s11: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.intersection', 'st.lane_enters', 'st.on_way', 'st.highway', 'st.travel_region', 'dev.governs', 'dev.stop_sign', 'dev.yield_sign'], derived []
    s13: atoms ['rel.occupies', 'st.intersection'], derived ['drv.motion.halted']

  How each span is written:
    s4/s8 (class): ru_aggregate(ego, DEF-NRS-484A-320::vehicle).
    Selection (`selected x c`, used by the applicability and repeated whole in the obligation):
      x an intersection, c a travel region other than x with st_lane_enters(c, x);
      s13: the ego occupies x or c, and (applicability) is not drv_motion_halted;
      s3: a stop sign or a yield sign governs c (dev_governs);
      s7: `since (occupies c ∨ occupies x) (stopEvent x c)`: since an observation at which the ego, on
        c and not in x, either was halted at the governing place, or (a yield sign governing c) was
        drv_motion_decelerating short of it, it has occupied c or x without a break. The look-back
        is bounded by that uninterrupted stay on the approach and in x (the record refers to the
        bounds of NRS_484B_257_1_o1, which this session cannot read; see node_report.json).
        The governing place (`governingPlace`): a pavement stop line marking c (st_entrance_of,
        st_stop_line_marked_by pavement); else a crosswalk marking c, the footprint not on it; else
        the point short of x where st_sight_along_way along a through highway meets
        p.stop_view_sight_distance. In every alternative the side is prim_region_offset_along ≥ 0
        along c's direction; for a halt the reach is st_region_geometry_distance ≤
        p.stop_point_tolerance (and the view, for the point); a slowing is read short of the place
        without the reach (for the point alternative: short of x).
    s1 (lifts_duty): negated. `controlledAt x c`: a human_direction device in the role
      police_officer, or a traffic_signal that is not dev_inoperative, governs c or x. In the
      applicability it is conjoined with ru_aggregate(ego, DEF-NRS-484A-285::traffic); in the
      obligation's repeated selection only the region's part is carried (the ego's membership of
      traffic is a road-user condition, implied by its class: every class included in vehicle is
      included in traffic). "Giving an indication" is not written as a separate disjunction over
      the indication values: observed, an indication is always one of them, so the disjunction
      decides nothing and no witness can exercise it (see node_report.json).
    s11 (through highway, DEF-NRS-484A-275): a highway x lies on and c does not, none of whose
      travel regions entering x is governed by a stop sign or a yield sign.
    s9/s10/s11/s12 (obligation): for every selected (x, c) not controlled, no vehicle o other than
      the ego (ru_aggregate vehicle) that, on a carrier cO of the through highway entering x, either
      occupies x having entered it from cO (`occupies x ∧ since (occupies x) (occupies cO)`), or
      occupies cO and not x at st_region_geometry_distance to x ≤ kin_speed × p.immediate_hazard_gap,
      and whose closest approach to the ego lies within p.yield_conflict_horizon at a centre
      distance below p.yield_conflict_clearance.
  No narrowing is declared: every choice above is on a condition or exception span or follows the
  record's applicability and obligation text.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_257_1_o2

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pDecelResolution : Term := .param "p.decel_resolution"
def pImmediateHazardGap : Term := .param "p.immediate_hazard_gap"
def pSpeedResolution : Term := .param "p.speed_resolution"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"
def pStopViewSightDistance : Term := .param "p.stop_view_sight_distance"
def pYieldConflictClearance : Term := .param "p.yield_conflict_clearance"
def pYieldConflictHorizon : Term := .param "p.yield_conflict_horizon"

def zeroMetres : Term := .lit Q.zero .metre

/-- A conjunction of a list (`tt` for the empty list). -/
def allOf : List Formula → Formula
  | [] => .tt
  | [φ] => φ
  | φ :: rest => .and φ (allOf rest)

/-- A disjunction of a list (`ff` for the empty list). -/
def anyOf : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (anyOf rest)

-- Atoms, by the names the node claims.
def occ (u r : String) : Formula := .atom "rel_occupies" [.var u, .var r] []
def governs (d r : String) : Formula := .atom "dev_governs" [.var d, .var r] []
def enters (c x : String) : Formula := .atom "st_lane_enters" [.var c, .var x] []
def onWay (r h : String) : Formula := .atom "st_on_way" [.var r, .var h] []
def entranceOf (l c : String) : Formula := .atom "st_entrance_of" [.var l, .var c] []
def distTo (u r : String) : Term := .measure "st_region_geometry_distance" [.var u, .var r]
/-- prim.region_offset_along: the ego's signed distance to region `r` along carrier `c`'s direction. -/
def offsetAlong (r c : String) : Term := .quantity "prim_region_offset_along" [vEgo, .var r, .var c] []

/-- drv.motion.halted of the ego. -/
def halted : Formula := .derived "drv_motion_halted" [vEgo] [pSpeedResolution]
/-- drv.motion.decelerating of the ego (accel_tolerance, speed_tolerance). -/
def decelerating : Formula := .derived "drv_motion_decelerating" [vEgo] [pDecelResolution, pSpeedResolution]

/-- s3 / s11: a stop sign or a yield sign governs carrier `c`. -/
def stopOrYieldGoverns (c tag : String) : Formula :=
  .or (.existsDevice (.lit "stop_sign") ("dStop" ++ tag) (governs ("dStop" ++ tag) c))
      (.existsDevice (.lit "yield_sign") ("dYield" ++ tag) (governs ("dYield" ++ tag) c))

/-- s7: a yield sign governs carrier `c`. -/
def yieldGoverns (c : String) : Formula :=
  .existsDevice (.lit "yield_sign") "dY" (governs "dY" c)

/-- s11 (DEF-NRS-484A-275): `h` is a through highway at `x` for an approach through `c`: `x` lies on
    it, `c` does not, and no carrier of it entering `x` is governed by a stop or a yield sign. -/
def throughHighway (h x c tag : String) : Formula :=
  let cT := "cT" ++ tag
  allOf [ onWay x h
        , .not (onWay c h)
        , .forallRegion (.lit "travel_region") cT
            (.implies (allOf [.not (.same (.var cT) (.var x)), enters cT x, onWay cT h])
              (.not (stopOrYieldGoverns cT tag))) ]

/-- The ego short of region `r` along `c` (the side of the place). -/
def shortOf (r c : String) : Formula := .cmp (offsetAlong r c) .ge zeroMetres
/-- The ego's body within p.stop_point_tolerance of region `r` (the reach of the place). -/
def near (r : String) : Formula := .cmp (distTo "ego" r) .le pStopPointTolerance

/-- A pavement stop line `s` marks `c`'s entrance. -/
def pavementLineMarks (s c : String) : Formula :=
  .and (entranceOf s c) (.atom "st_stop_line_marked_by" [.var s, .lit "pavement"] [])

/-- No pavement stop line marks `c`. -/
def noLine (c : String) : Formula :=
  .not (.existsRegion (.lit "stop_line") "sN" (pavementLineMarks "sN" c))
/-- No crosswalk marks `c`. -/
def noCrosswalk (c : String) : Formula :=
  .not (.existsRegion (.lit "crosswalk") "wN" (entranceOf "wN" c))

/-- s7 / s5 by reference: the governing place of the approach through `c` into `x`. The ego is short
    of it; where it is at rest (the halt) it is also within reach of it. The slowing under a yield
    sign is read before the place, without the reach. -/
def lineAlt (c : String) : Formula :=
  .existsRegion (.lit "stop_line") "s"
    (allOf [pavementLineMarks "s" c, shortOf "s" c, .or (.not halted) (near "s")])
def crosswalkAlt (c : String) : Formula :=
  .existsRegion (.lit "crosswalk") "w"
    (allOf [entranceOf "w" c, .not (occ "ego" "w"), shortOf "w" c, .or (.not halted) (near "w")])
def pointAlt (x c : String) : Formula :=
  allOf [ shortOf x c
        , .or (.not halted)
            (allOf [ near x
                   , .existsRegion (.lit "highway") "hV"
                       (.and (throughHighway "hV" x c "V")
                             (.cmp (.measure "st_sight_along_way" [vEgo, .var "hV"]) .ge pStopViewSightDistance)) ]) ]
def governingPlace (x c : String) : Formula :=
  anyOf [ lineAlt c
        , .and (noLine c) (crosswalkAlt c)
        , allOf [noLine c, noCrosswalk c, pointAlt x c] ]

/-- s7: at this observation the ego, on `c` and not in `x`, has stopped at the governing place, or,
    a yield sign governing `c`, is slowing short of it. -/
def stopEvent (x c : String) : Formula :=
  allOf [ occ "ego" c
        , .not (occ "ego" x)
        , .or halted (.and (yieldGoverns c) decelerating)
        , governingPlace x c ]

/-- s3, s7, s13: the selection of the intersection `x` and the approach carrier `c`. -/
def selected (x c : String) : Formula :=
  allOf [ .not (.same (.var c) (.var x))
        , enters c x
        , .or (occ "ego" x) (occ "ego" c)
        , stopOrYieldGoverns c "S"
        , .since (.or (occ "ego" c) (occ "ego" x)) (stopEvent x c) ]

/-- s1, the region's part: the approach `c` or the intersection `x` is controlled by a police officer
    (a person directing traffic in the role police_officer) or by a traffic-control signal that is
    not inoperative. -/
def controlledAt (x c : String) : Formula :=
  .or (.existsDevice (.lit "human_direction") "dP"
         (.and (.atom "dev_human_direction_role" [.var "dP", .lit "police_officer"] [])
               (.or (governs "dP" c) (governs "dP" x))))
      (.existsDevice (.lit "traffic_signal") "dG"
         (.and (.or (governs "dG" c) (governs "dG" x))
               (.not (.atom "dev_inoperative" [.var "dG"] []))))

/-- s1, whole: the ego, as traffic (DEF-NRS-484A-285), is being controlled there. -/
def trafficControlled (x c : String) : Formula :=
  .and (.atom "ru_aggregate" [vEgo, .lit "DEF-NRS-484A-285::traffic"] []) (controlledAt x c)

/-- s11, s12, s10: vehicle `o` is owed precedence at `x` for the approach through `c`. -/
def owed (x c : String) : Formula :=
  allOf [ .atom "ru_aggregate" [.var "o", .lit "DEF-NRS-484A-320::vehicle"] []
        , .not (.same (.var "o") vEgo)
        , .existsRegion (.lit "highway") "hT"
            (.and (throughHighway "hT" x c "T")
              (.existsRegion (.lit "travel_region") "cO"
                (allOf [ .not (.same (.var "cO") (.var x))
                       , enters "cO" x
                       , onWay "cO" "hT"
                       , .or (.and (occ "o" x) (.since (occ "o" x) (occ "o" "cO")))
                             (allOf [ occ "o" "cO"
                                    , .not (occ "o" x)
                                    , .cmp (distTo "o" x) .le
                                        (.mul (.measure "kin_speed" [.var "o"]) pImmediateHazardGap) ]) ])))
        , .derived "prim_closest_approach_within" [vEgo, .var "o"] [pYieldConflictHorizon]
        , .cmp (.quantity "prim_closest_approach_distance" [vEgo, .var "o"] [pYieldConflictHorizon])
            .lt pYieldConflictClearance ]

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsEgo : Formula := .atom "ru_aggregate" [vEgo, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: s1 (exception, lifts_duty: negated): Except when traffic is being controlled by a police officer or a traffic-control signal; s3 (trigger): proper signs have been erected; s7 (condition): After having stopped or, in the event of a yield sign, slowed or stopped; s11 (condition): to other vehicles which have entered the intersection from such through highway; s13 (condition): during the time such driver is moving across or within the intersection -/
def applicability : Formula :=
  .and (.not halted)
    (.existsRegion (.lit "intersection") "x"
      (.existsRegion (.lit "travel_region") "c"
        (.and (selected "x" "c") (.not (trafficControlled "x" "c")))))

/-- Obligation: s9 (obligation): shall yield; s10 (standard): the right-of-way; s12 (standard): or which are approaching so closely on such through highway as to constitute an immediate hazard -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.forallRegion (.lit "travel_region") "c"
      (.implies (.and (selected "x" "c") (.not (controlledAt "x" "c")))
        (.not (.existsUser "o" (owed "x" "c")))))

def rule : Rule :=
  { id := "NRS_484B_257_1_o2"
    laws := ["NRS-484B-257-1"]
    binders :=
      [ { name := "ego", cls := clsEgo } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "the right-of-way"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.yield_conflict_horizon", "p.yield_conflict_clearance"]
          convention := "traffic-conflict technique: the right-of-way (DEF-NRS-484A-210) is owed where the vehicles approach 'under such circumstances of direction, speed and proximity as to give rise to the danger of a crash unless one grants precedence to the other', read as a predicted closest approach of the two centres under constant velocities within the time-to-collision horizon at a centre distance below the near-contact clearance of passenger-car design vehicles"
          surrogate := false }
      , { standard := "or which are approaching so closely on such through highway as to constitute an immediate hazard"
          concepts := ["kin.speed", "rel.occupies", "st.lane_enters", "st.on_way", "st.region_geometry"]
          params := ["p.immediate_hazard_gap"]
          convention := "critical headway (gap acceptance): a vehicle on a carrier of the through highway entering x (rel.occupies, st.lane_enters, st.on_way) is approaching so closely as to constitute an immediate hazard where its ground distance to x (st.region_geometry) is at most its speed (kin.speed) times the critical headway; the bound moves with its speed and distance"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_257_1_o2
