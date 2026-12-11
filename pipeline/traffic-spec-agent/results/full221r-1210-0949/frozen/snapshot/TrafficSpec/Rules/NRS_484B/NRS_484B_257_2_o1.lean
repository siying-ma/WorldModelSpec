/-
  NRS_484B_257_2_o1 — NRS-484B-257-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    h1 (exception): Except when traffic is being controlled by a police officer or a traffic-control signal:
    h2 (subject): 2. The driver of a vehicle
    h3 (obligation): shall stop in obedience to a stop sign or yield in compliance with a yield sign,
    h4 (reference): in compliance with the manner prescribed in subsection 1 [NRS-484B-257-1],
    h5 (condition): prior to entering an intersection
    h6 (trigger): if a stop sign or a yield sign is erected at one or more entrances thereto
    h7 (condition): although not a part of a through highway
    h8 (sibling): and shall proceed cautiously, yielding to vehicles not so obligated to stop or yield and which are within the intersection or approaching so closely as to constitute an immediate hazard during the time such driver is moving across or within the intersection.

  Elements (span → atoms, derived):
    h1: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region', 'st.intersection', 'st.lane_enters'], derived ['drv.control.stop_go_signal_operating']
    h2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    h3: atoms ['dev.stop_sign', 'dev.yield_sign', 'dev.governs', 'kin.accel_longitudinal', 'rel.occupies', 'st.lane', 'st.lane_enters', 'st.travel_region', 'st.stop_line', 'st.crosswalk', 'st.entrance_of', 'st.region_geometry', 'prim.region_offset_along'], derived ['drv.motion.at_rest']
    h5: atoms ['rel.occupies', 'st.intersection'], derived ['drv.position.enters_region']
    h6: atoms ['dev.stop_sign', 'dev.yield_sign', 'dev.governs', 'st.lane_enters', 'st.travel_region', 'st.lane'], derived []

  Compositions (span → node, as, map):
    h4: NRS_484B_257_1_o1 as compliance map {'s': 's'}

  No effect (span → node, reason; no formula reads it, its witnesses evaluate it beside this rule):
    h4: NRS_484B_257_1_o2 cumulative map {'s': 's'} — witnesses no_effect_1_complied, no_effect_1_broken

  How each span is written:
    h2  `clsS`: ru_aggregate s "DEF-NRS-484A-320::vehicle".
    h5  the event: some intersection x (`existsRegion "intersection"`) with
        drv_position_enters_region s x.
    h6  the approach carrier c through which the entry is made: a lane s occupies that enters x
        (`existsRegion "lane"`, rel_occupies, st_lane_enters), or another travel region s occupies
        that enters x where s occupies no lane entering x (`existsRegion "travel_region"` with the
        guard `noLaneEnters`); a stop sign or a yield sign governs c (`existsDevice` of each kind,
        dev_governs on c).
    h1  lifts_duty, part of the selection of (c, x) because it speaks of them: s is traffic
        (ru_aggregate s "DEF-NRS-484A-285::traffic") and either a human direction of role
        police_officer governs c or x, or drv_control_stop_go_signal_operating x. `selected c x`
        carries it negated; the obligation re-selects (c, x) with the same formula.
    h3 + h4 (place and act, borrowed from subsection 1):
        place: a stop line recorded as marking c (st_entrance_of) and marked by pavement; where no
        such line marks c, a crosswalk recorded as marking c, s's footprint not overlapping it;
        where neither, c's entrance end at x, s's footprint not overlapping x. Near the place:
        st_region_geometry_distance s place ≤ p.stop_point_tolerance and
        prim_region_offset_along s place c ≥ 0 (not past it along c's direction).
        act: s on c (rel_occupies), near the place, and either a stop sign governs c and
        drv_motion_at_rest s (p.halt_speed_tolerance), or a yield sign and no stop sign governs c
        and s is at rest or kin_accel_longitudinal s ≤ −p.deceleration_resolution.
        history bound: the approach start is an observation at which s, on c, is short of the
        place (offset > 0) and farther than p.stop_point_tolerance from it (for every such mark
        of the place's kind marking c); the previous entry is drv_position_enters_region s x at
        an earlier observation. `searchFound c x` is `since (¬ bound) act`. Because the current
        entry is itself an entry, the search is read at the observation before the entry: with
        s outside x there (the entry is a rise of occupancy), `rises (occupies s x ∨ found)` at
        the entry is exactly "found did not hold at the previous observation", so
        `¬ rises (occupies s x ∨ found)` is the search from the previous observation back. The
        act at the entry observation itself also counts (`act ∨ …`).
        Several approach carriers: the duty is required for every selected carrier (forall).
    h4  compliance: `.rule "NRS_484B_257_1_o1" [("s","s")]` conjoined into the obligation.
    h7  residue (the node's).
    h8  sibling: not this node.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_257_2_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pDecelerationResolution : Term := .param "p.deceleration_resolution"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- s's footprint overlaps region `r`. -/
def occ (r : String) : Formula := .atom "rel_occupies" [vS, .var r] []

/-- Carrier `c` enters intersection `x` at its entrance end. -/
def entersCarrier (c x : String) : Formula := .atom "st_lane_enters" [.var c, .var x] []

/-- Device `d` governs region `r`. -/
def governs (d r : String) : Formula := .atom "dev_governs" [.var d, .var r] []

/-- h5: s enters intersection `x` at this observation. -/
def entersX (x : String) : Formula := .derived "drv_position_enters_region" [vS, .var x] []

/-- h3: complete cessation from movement. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- h3 (yield): slowed, a deceleration of at least the resolution. -/
def decelerating : Formula :=
  .cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pDecelerationResolution)

/-- Ground distance from s's body to region `r`. -/
def dist (r : String) : Term := .measure "st_region_geometry_distance" [vS, .var r]

/-- Signed distance from s's reference point to `r` along carrier `c`'s designated direction. -/
def offsetAlong (r c : String) : Term := .quantity "prim_region_offset_along" [vS, .var r, .var c] []

/-- h6/h3: a stop sign governs carrier `c`. -/
def stopSignOn (c : String) : Formula :=
  .existsDevice (.lit "stop_sign") "dStop" (governs "dStop" c)

/-- h6/h3: a yield sign governs carrier `c`. -/
def yieldSignOn (c : String) : Formula :=
  .existsDevice (.lit "yield_sign") "dYield" (governs "dYield" c)

/-- h1: a police officer's direction governs the carrier `c` or the intersection `x`. -/
def policeControls (c x : String) : Formula :=
  .existsDevice (.lit "human_direction") "dPolice"
    (.and (.atom "dev_human_direction_role" [.var "dPolice", .lit "police_officer"] [])
          (.or (governs "dPolice" c) (governs "dPolice" x)))

/-- h1: traffic (s among it) is being controlled by a police officer or a traffic-control signal. -/
def trafficControlled (c x : String) : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-285::traffic"] [])
       (.or (policeControls c x) (.derived "drv_control_stop_go_signal_operating" [.var x] []))

/-- h6 + h1: `c` is an approach carrier of `x` that s occupies, a stop or yield sign governs it,
    and traffic there is not being controlled by a police officer or a traffic-control signal. -/
def selected (c x : String) : Formula :=
  .and (occ c)
    (.and (entersCarrier c x)
      (.and (.or (stopSignOn c) (yieldSignOn c))
            (.not (trafficControlled c x))))

/-- s occupies no lane that enters `x` (a non-lane carrier is an approach only then). -/
def noLaneEnters (x : String) : Formula :=
  .not (.existsRegion (.lit "lane") "lOcc" (.and (occ "lOcc") (entersCarrier "lOcc" x)))

/-- Stop line `l` is recorded as marking `c`'s entrance and is marked on the pavement. -/
def lineMarks (l c : String) : Formula :=
  .and (.atom "st_entrance_of" [.var l, .var c] [])
       (.atom "st_stop_line_marked_by" [.var l, .lit "pavement"] [])

/-- Some pavement stop line marks `c`. -/
def lineExists (c : String) : Formula :=
  .existsRegion (.lit "stop_line") "lMark" (lineMarks "lMark" c)

/-- Some crosswalk is recorded as marking `c`. -/
def crosswalkExists (c : String) : Formula :=
  .existsRegion (.lit "crosswalk") "wMark" (.atom "st_entrance_of" [.var "wMark", .var c] [])

/-- s's body within the tolerance of `r` and not past it along `c`. -/
def nearShort (r c : String) : Formula :=
  .and (.cmp (dist r) .le pStopPointTolerance) (.cmp (offsetAlong r c) .ge zeroMetres)

/-- s short of `r` along `c` and farther than the tolerance from it. -/
def farShort (r c : String) : Formula :=
  .and (.cmp (offsetAlong r c) .gt zeroMetres) (.cmp (dist r) .gt pStopPointTolerance)

/-- h3/h4: s is at the place subsection 1 prescribes for carrier `c` into `x`. -/
def atPlace (c x : String) : Formula :=
  .or (.existsRegion (.lit "stop_line") "lAct" (.and (lineMarks "lAct" c) (nearShort "lAct" c)))
    (.or (.and (.not (lineExists c))
           (.existsRegion (.lit "crosswalk") "wAct"
             (.and (.atom "st_entrance_of" [.var "wAct", .var c] [])
               (.and (.not (occ "wAct")) (nearShort "wAct" c)))))
         (.and (.not (lineExists c))
           (.and (.not (crosswalkExists c))
             (.and (.not (occ x)) (nearShort x c)))))

/-- The approach start's position: s outside the place's stopping zone upstream. -/
def upstreamOfPlace (c x : String) : Formula :=
  .or (.and (lineExists c)
         (.forallRegion (.lit "stop_line") "lUp" (.implies (lineMarks "lUp" c) (farShort "lUp" c))))
    (.or (.and (.not (lineExists c))
           (.and (crosswalkExists c)
             (.forallRegion (.lit "crosswalk") "wUp"
               (.implies (.atom "st_entrance_of" [.var "wUp", .var c] []) (farShort "wUp" c)))))
         (.and (.not (lineExists c))
           (.and (.not (crosswalkExists c)) (farShort x c))))

/-- h3: stop at a stop sign; at a yield sign (and no stop sign), at rest or slowing. -/
def conduct (c : String) : Formula :=
  .or (.and (stopSignOn c) atRest)
      (.and (.and (yieldSignOn c) (.not (stopSignOn c))) (.or atRest decelerating))

/-- The act at the place, s on `c`. -/
def act (c x : String) : Formula :=
  .and (conduct c) (.and (occ c) (atPlace c x))

/-- The approach start: s on `c`, outside the stopping zone upstream. -/
def approachStart (c x : String) : Formula :=
  .and (occ c) (upstreamOfPlace c x)

/-- The act found since the later of the approach start and an entry into `x`. -/
def searchFound (c x : String) : Formula :=
  .since (.not (.or (approachStart c x) (entersX x))) (act c x)

/-- The duty at the entry into `x` through `c`: the act now, or found by the search read from
    the observation before the entry (s was outside `x` there). -/
def duty (c x : String) : Formula :=
  .or (act c x) (.not (.rises (.or (occ x) (searchFound c x))))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: h1 (exception, lifts_duty: negated, inside the selection of c and x); h5 (the
    entry); h6 (the sign governing the approach carrier); h7 residue. -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.and (entersX "x")
      (.or (.existsRegion (.lit "lane") "c" (selected "c" "x"))
           (.existsRegion (.lit "travel_region") "c" (.and (noLaneEnters "x") (selected "c" "x")))))

/-- Obligation: h3 + h4 through every selected approach carrier, and NRS_484B_257_1_o1. -/
def obligation : Formula :=
  .and
    (.forallRegion (.lit "intersection") "x"
      (.implies (entersX "x")
        (.and (.forallRegion (.lit "lane") "c" (.implies (selected "c" "x") (duty "c" "x")))
              (.forallRegion (.lit "travel_region") "c"
                (.implies (.and (noLaneEnters "x") (selected "c" "x")) (duty "c" "x"))))))
    (.rule "NRS_484B_257_1_o1" [("s", "s")])

def rule : Rule :=
  { id := "NRS_484B_257_2_o1"
    laws := ["NRS-484B-257-2"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := ["'although' concedes rather than restricts: the duty to stop or yield in obedience to the sign is the same whether or not the intersection is part of a through highway (where subsection 1 also requires it)."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_257_2_o1
