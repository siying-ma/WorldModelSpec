/-
  NRS_484B_250_4_o2 — NRS-484B-250-4

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 4. When
    s2 (subject): a vehicle
    s3 (trigger): enters an intersection
    s4 (condition): controlled by a traffic-control signal which is installed and has its vehicular signals uncovered, but is inoperative at the time the vehicle enters the intersection
    s5 (subject): the driver of the vehicle
    s6 (sibling): shall proceed as if a stop sign had been erected at each entrance to the intersection and shall stop at a clearly marked stop line or, if there is none, before entering the crosswalk on the near side of the intersection or, if there is none, at the point nearest the intersection
    s8 (sibling): where the driver has a view of approaching traffic on the through highway
    s9 (condition): After making such a stop
    s10 (subject): the driver
    s11 (standard): shall proceed cautiously
    s12 (obligation): yielding to
    s13 (condition): vehicles which have previously completed a stop
    s14 (condition): or are within the intersection

  Elements (span → atoms, derived):
    s2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s3: atoms ['rel.occupies', 'st.intersection', 'st.lane_enters', 'st.travel_region'], derived []
    s4: atoms ['dev.traffic_signal', 'dev.inoperative', 'dev.governs', 'st.lane_enters', 'st.intersection', 'st.travel_region', 'rel.occupies'], derived []
    s5: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s9: atoms ['st.stop_line', 'st.entrance_of', 'st.crosswalk', 'st.intersection', 'st.lane_enters', 'st.lane_direction', 'st.region_geometry', 'prim.region_offset_along', 'rel.occupies', 'st.travel_region', 'st.sight_along_way', 'st.highway', 'st.on_way'], derived ['drv.motion.halted']
    s10: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s12: atoms ['rel.occupies', 'st.intersection'], derived ['drv.motion.halted']
    s13: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.lane_enters', 'st.intersection', 'st.travel_region'], derived ['drv.motion.halted']
    s14: atoms ['rel.occupies', 'st.intersection'], derived []

  How each is written.
    s2/s5/s10: the ego's class, `ru_aggregate ego DEF-NRS-484A-320::vehicle`.
    s3: the entry into intersection x is the observation at which `rel_occupies ego x` rises; the
        carrier c it came from is a travel region with `st_lane_enters c x` that the ego occupied,
        outside x, at the observation before (`since (occupies ego x) (… on c …)` read at the entry
        reaches exactly that observation).
    s4: at the entry observation, some `traffic_signal` head h governs c or x (`dev_governs`, the
        carrier reading first, the intersection beside it) and is `dev_inoperative` (installed,
        uncovered, no valid indication).
    s9: "such a stop" — on that approach (the run of observations, back from the entry, at which the
        ego occupies c and not x; it ends at the approach start or at a previous stay in x), the ego
        was at rest (`drv_motion_halted`, p.speed_resolution) at the governing place of c:
          a pavement stop line marking c (`st_entrance_of`, `st_stop_line_marked_by` pavement); else
          (no pavement line marks c) a crosswalk marking c, the ego not occupying it; else (no
          crosswalk marks c) intersection x itself, with `st_sight_along_way` at least
          p.stop_view_sight_distance along every highway x lies on (`st_on_way`) that c does not lie
          on (the other, through, highway).
        "At" the place: the place lies ahead along c's designated direction
        (`prim_region_offset_along ego place c` > 0, which reads `st_lane_direction`) and the body
        is within p.stop_point_tolerance of it (`st_region_geometry_distance`).
        The duty applies at every observation of the stay in x that began with that entry.
    s11/s12 (obligation): at each such observation, for every intersection x and carrier c the
        applicability selects (the selection written again, whole), the ego is at rest, or there is
        no vehicle o other than the ego that is owed precedence (s13 or s14) with which the
        predicted closest approach of the centres under constant velocities lies within
        p.yield_conflict_horizon (`prim_closest_approach_within`) at a centre distance below
        p.yield_conflict_clearance (`prim_closest_approach_distance`).
    s14: o occupies x.
    s13: o is not in x now, and back from now: through the ego's stay in x and its approach on c
        back to an observation at which the ego was at rest at the governing place, o did not occupy
        x; and before that rest, at an observation at which the ego was not at rest, o was at rest
        occupying a carrier c' entering x (`st_lane_enters c' x`) and not x, and has not occupied x
        since. (With s14 beside it, "has not since entered and left x" is "has not occupied x
        since" for a vehicle not in x now.) Where o's halt history reaches back past the recording
        it is unknown, decided only where the closest approach decides it.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_250_4_o2

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pSpeedResolution : Term := .param "p.speed_resolution"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"
def pStopViewSightDistance : Term := .param "p.stop_view_sight_distance"
def pYieldConflictClearance : Term := .param "p.yield_conflict_clearance"
def pYieldConflictHorizon : Term := .param "p.yield_conflict_horizon"

def zeroMetres : Term := .lit Q.zero .metre

def vehicleAggregate : String := "DEF-NRS-484A-320::vehicle"

/-- A conjunction of a non-empty list, right-nested. -/
def conj : List Formula → Formula
  | [] => .tt
  | [φ] => φ
  | φ :: rest => .and φ (conj rest)

-- ---------------------------------------------------------------------------------------------
-- Leaves
-- ---------------------------------------------------------------------------------------------
def occ (u r : String) : Formula := .atom "rel_occupies" [.var u, .var r] []
def halted (u : String) : Formula := .derived "drv_motion_halted" [.var u] [pSpeedResolution]
def vehicle (u : String) : Formula := .atom "ru_aggregate" [.var u, .lit vehicleAggregate] []
def entersX (c x : String) : Formula := .atom "st_lane_enters" [.var c, .var x] []
def entranceOf (l c : String) : Formula := .atom "st_entrance_of" [.var l, .var c] []
def pavementLine (l : String) : Formula := .atom "st_stop_line_marked_by" [.var l, .lit "pavement"] []
def onWay (r w : String) : Formula := .atom "st_on_way" [.var r, .var w] []
def governs (h r : String) : Formula := .atom "dev_governs" [.var h, .var r] []
def inoperative (h : String) : Formula := .atom "dev_inoperative" [.var h] []

/-- The place lies ahead of the ego's reference point along c's designated direction, and the
    ego's body is within p.stop_point_tolerance of it. -/
def shortOf (place c : String) : Formula :=
  .and (.cmp (.quantity "prim_region_offset_along" [vEgo, .var place, .var c] []) .gt zeroMetres)
       (.cmp (.measure "st_region_geometry_distance" [vEgo, .var place]) .le pStopPointTolerance)

-- ---------------------------------------------------------------------------------------------
-- s9: the governing place of carrier c entering x, and the ego at it
-- ---------------------------------------------------------------------------------------------
/-- The ego is at the governing place of c: a pavement stop line marking c; else a crosswalk
    marking c, not occupied; else the point short of x with the view along each other highway. -/
def atPlace (x c : String) : Formula :=
  .or
    (.existsRegion (.lit "stop_line") "sl" (conj [entranceOf "sl" c, pavementLine "sl", shortOf "sl" c]))
    (.and
      (.forallRegion (.lit "stop_line") "sl" (.implies (entranceOf "sl" c) (.not (pavementLine "sl"))))
      (.or
        (.existsRegion (.lit "crosswalk") "cw" (conj [entranceOf "cw" c, .not (occ "ego" "cw"), shortOf "cw" c]))
        (conj
          [ .forallRegion (.lit "crosswalk") "cw" (.not (entranceOf "cw" c))
          , shortOf x c
          , .forallRegion (.lit "highway") "hw"
              (.implies (.and (onWay x "hw") (.not (onWay c "hw")))
                (.cmp (.measure "st_sight_along_way" [vEgo, .var "hw"]) .ge pStopViewSightDistance)) ])))

/-- The ego on its approach through c: occupying c and not x. -/
def approach (x c : String) : Formula := .and (occ "ego" c) (.not (occ "ego" x))

/-- The ego at rest at the governing place of c, on its approach. -/
def stopAtPlace (x c : String) : Formula := conj [approach x c, halted "ego", atPlace x c]

/-- s9: on the current approach run through c (back to its start), the ego made such a stop. -/
def stopMade (x c : String) : Formula := .since (approach x c) (stopAtPlace x c)

/-- s4: at the observation it is read, an inoperative signal head governs c or x. -/
def inoperativeSignal (x c : String) : Formula :=
  .existsDevice (.lit "traffic_signal") "h" (.and (.or (governs "h" c) (governs "h" x)) (inoperative "h"))

/-- s3, s4, s9: the ego is in x, in a stay that began with an entry from c, made at an observation
    at which an inoperative head governed c or x, after such a stop on that approach. -/
def selection (x c : String) : Formula :=
  .and (entersX c x)
    (.since (occ "ego" x)
      (conj [.rises (occ "ego" x), inoperativeSignal x c, .since (occ "ego" x) (stopMade x c)]))

-- ---------------------------------------------------------------------------------------------
-- s12, s13, s14: the vehicles owed precedence
-- ---------------------------------------------------------------------------------------------
/-- o at rest occupying a carrier entering x and not x, at an observation at which the ego is not
    at rest. -/
def otherHalt (x o : String) : Formula :=
  conj [ halted o, .not (halted "ego"), .not (occ o x)
       , .existsRegion (.lit "travel_region") "c2" (.and (entersX "c2" x) (occ o "c2")) ]

/-- s13: o, not in x through the ego's stay and its approach back to its stop at the place, came to
    rest on a carrier entering x before that stop and has not occupied x since. -/
def stoppedBefore (x c o : String) : Formula :=
  .since (.and (occ "ego" x) (.not (occ o x)))
    (.since (.and (approach x c) (.not (occ o x)))
      (conj [approach x c, halted "ego", atPlace x c, .since (.not (occ o x)) (otherHalt x o)]))

/-- s11: the predicted closest approach of the centres lies within the horizon, below the clearance. -/
def conflict (o : String) : Formula :=
  .and (.derived "prim_closest_approach_within" [vEgo, .var o] [pYieldConflictHorizon])
       (.cmp (.quantity "prim_closest_approach_distance" [vEgo, .var o] [pYieldConflictHorizon]) .lt
          pYieldConflictClearance)

/-- A vehicle other than the ego, owed precedence (s14 or s13), in conflict with the ego. -/
def owedInConflict (x c o : String) : Formula :=
  conj [ .not (.same (.var o) vEgo), vehicle o, .or (occ o x) (stoppedBefore x c o), conflict o ]

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsEgo : Formula := vehicle "ego"

/-- Applicability: s3 (trigger): enters an intersection; s4 (condition): controlled by a traffic-control signal which is installed and has its vehicular signals uncovered, but is inoperative at the time the vehicle enters the intersection; s9 (condition): After making such a stop; s13 (condition): vehicles which have previously completed a stop; s14 (condition): or are within the intersection -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.existsRegion (.lit "travel_region") "c" (selection "x" "c"))

/-- Obligation: s11 (standard): shall proceed cautiously; s12 (obligation): yielding to -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.forallRegion (.lit "travel_region") "c"
      (.implies (selection "x" "c")
        (.or (halted "ego") (.not (.existsUser "o" (owedInConflict "x" "c" "o"))))))

def rule : Rule :=
  { id := "NRS_484B_250_4_o2"
    laws := ["NRS-484B-250-4"]
    binders :=
      [ { name := "ego", cls := clsEgo } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "shall proceed cautiously"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.yield_conflict_horizon", "p.yield_conflict_clearance"]
          convention := "traffic-conflict technique: the ego proceeds cautiously, yielding, where no vehicle owed precedence has a predicted closest approach of the two centres under constant velocities (prim.closest_approach_within 'the centres of two road users approach each other at some time between the observation and the horizon') within the time-to-collision horizon at a centre distance (prim.closest_approach_distance 'the centre distance at that closest approach') below the near-contact clearance of passenger-car design vehicles; the primitives' exclusion (contact, clearance, danger) is why the bound is the rule's parameters and not the primitive"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_250_4_o2
