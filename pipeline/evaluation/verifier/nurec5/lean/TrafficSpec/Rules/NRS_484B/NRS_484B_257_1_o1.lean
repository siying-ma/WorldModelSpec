/-
  NRS_484B_257_1_o1 — NRS-484B-257-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (exception): Except when traffic is being controlled by a police officer or a traffic-control signal:
    s2 (boilerplate): 1.
    s3 (trigger): When proper signs have been erected,
    s4 (subject): the driver of a vehicle
    s5 (obligation): shall stop or yield at a clearly marked stop line or, if there is none, before entering the crosswalk on the near side of the intersection or, if there is none, then at the point nearest the intersection where the driver has a view of approaching traffic on the through highway.
    s6 (condition): After having stopped or, in the event of a yield sign, slowed or stopped,
    s7 (sibling): the driver shall yield the right-of-way to other vehicles
    s8 (sibling): which have entered the intersection from such through highway
    s9 (sibling): or which are approaching so closely on such through highway as to constitute an immediate hazard
    s10 (sibling): during the time such driver is moving across or within the intersection.

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'dev.human_direction', 'dev.traffic_signal', 'dev.inoperative', 'dev.governs', 'st.lane_enters', 'st.intersection'], derived []
    s3: atoms ['dev.stop_sign', 'dev.yield_sign', 'dev.governs', 'st.lane_enters', 'st.intersection', 'st.travel_region', 'st.lane', 'rel.occupies'], derived []
    s4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s5: atoms ['st.stop_line', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'rel.occupies', 'prim.region_offset_along', 'st.region_geometry'], derived ['drv.position.halted_at_region', 'drv.position.halted_short_of_region', 'drv.motion.halted']
    s6: atoms [], derived ['drv.motion.halted', 'drv.motion.slowing']

  How each is written.
    The events (applicability). (E1) An entry of x into intersection j is `rises (occupies x j)`. What
    held at the observation before the entry is read as `since (occupies x j) (¬ occupies x j ∧ φ)`:
    at an entry observation the only observation that can witness it is the one just before
    (`beforeEntry`). (E2) An entry of x into a crosswalk k is `rises (occupies x k)`, read the same
    way (`beforeWalkEntry`), with x off j at the observation before, k marking c (st_entrance_of) and
    no pavement stop line marking c (`noLine`), so that k is the place for c (`selectedWalk`).
    s3: the approach carrier c is a travel region x occupied at that observation that enters j
    (st_lane_enters c j), lanes first: c is a lane x occupies, or x occupies no lane entering j
    (`laneFirst`). A stop sign or a yield sign governs c (dev_governs).
    s1 (lifts_duty): x is traffic (ru_aggregate DEF-NRS-484A-285::traffic) and a police officer
    (human direction, role police_officer) or a traffic signal head that is uncovered
    (dev_traffic_signal_uncovered, the head's uncovered attribute) and not inoperative governs c or j
    at the entry observation: control in fact, so a covered head lifts nothing. The words speak of the selected carrier and intersection, so the
    exception is part of the selection (`selected`), negated, in the applicability, the obligation
    and the case alike.
    s4: x is a DEF-NRS-484A-320::vehicle.
    s5/s6 (obligation): for every intersection x enters here and every carrier so selected, the duty
    is met through c (`met`). The place is taken in the words' order: a stop line marked on the
    pavement whose observed entrance list holds c; only where none (`noLine`), a crosswalk whose
    entrance list holds c; only where neither (`noWalk`), the edge of j. The act at the place is
    drv.position.halted_at_region (stop line) or drv.position.halted_short_of_region along c (crosswalk,
    edge), and, where only a yield sign governs c, also drv.motion.slowing or drv.motion.halted (s6
    "slowed or stopped"; a halt there is mostly the act already) at an observation at which
    the body is within p.stop_point_tolerance of the place (st_region_geometry_distance) and not past
    it (prim_region_offset_along ≥ 0, and the footprint off a crosswalk or j). Several marks of the
    governing kind: the act at any one of them.
    Minimum stop duration (the record's reading of 'stop'): each halt by a position concept counts
    only conjoined with `restedLong`, `sinceRise (drv_motion_halted p.speed_resolution) ≥
    p.min_stop_duration`, read at that observation itself (no window behind it). Where x is moving
    the position concept is false, so the conjunction never reads an undefined sinceRise; a rest
    held from the first observation is timed from it (Core's sinceRise). The yield sign's
    "slowed or stopped" (`slowNear`) keeps drv_motion_halted without a duration, as the record says.
    The search is `since (¬ reset) act` read at the observation before the event: the act at some
    observation no later than it with no reset after. A reset is x's previous occurrence of the
    event for the same place (E1: `rises (occupies x j)`; E2: `rises (occupies x k)`, `resetWalk`) or
    x, on c, outside the place's stopping zone upstream (`outside`): the
    place ahead of x along c's direction (prim_region_offset_along > 0) and farther than
    p.stop_point_tolerance (for several marks, of each). "Footprint off the place" is not written
    apart: a ground distance above the tolerance is never zero, so it implies it. Every branch of the
    place is written as an implication on its selection, so the zone is always that of the place the
    order selects. History before the recording is not counted: a search that reaches the first
    observation without the act is false (violated). The obligation holds for every E1 and every
    E2 at the observation, each through every carrier selected for it.
    A stop line marking c whose marked_by is unobserved: (i) the act is also met where it is done at
    every stop line marking c and at the next place (a crosswalk marking c, or, where none does, j's
    edge) (`actAlt`); (ii) x is not outside where it is outside the zone of none of the stop lines
    and crosswalks marking c nor of j's edge (`noneOut`, conjoined negated into `outside`); (iii) x
    outside the zone of every stop line, every crosswalk marking c and, where no crosswalk does, of
    j's edge already makes `outside` true in three values (each implication there has a true
    consequent), so that reading is not written apart. Each is sound wherever the marking is
    observed, so it adds nothing there.
    Case halt_before_entry: the rule's applicability (an E1 or E2 event) with a stop sign governing
    a selected carrier; the conduct shown is the obligation itself.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_257_1_o1

/-- The binders, as arguments (order and names are the node's). -/
def vX : Arg := .var "x"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pDecelResolution : Term := .param "p.decel_resolution"
def pMinStopDuration : Term := .param "p.min_stop_duration"
def pSpeedResolution : Term := .param "p.speed_resolution"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- x's footprint overlaps region `r`. -/
def occ (r : String) : Formula := .atom "rel_occupies" [vX, .var r] []
/-- Carrier `c` is an approach to intersection `j`. -/
def enters (c j : String) : Formula := .atom "st_lane_enters" [.var c, .var j] []
/-- Device `d` governs region `r`. -/
def governs (d r : String) : Formula := .atom "dev_governs" [.var d, .var r] []
/-- Line or crossing `l` marks carrier `c`'s entrance. -/
def entranceOf (l c : String) : Formula := .atom "st_entrance_of" [.var l, .var c] []
/-- Ground distance from x's body to region `r`. -/
def dist (r : String) : Term := .measure "st_region_geometry_distance" [vX, .var r]
/-- Signed distance from x's reference point to region `r` along carrier `c`'s direction. -/
def offsetAlong (r c : String) : Term := .quantity "prim_region_offset_along" [vX, .var r, .var c] []

/-- x enters j here. -/
def entry : Formula := .rises (occ "j")

/-- φ at the observation before an entry into j (read at the entry observation). -/
def beforeEntry (φ : Formula) : Formula := .since (occ "j") (.and (.not (occ "j")) φ)

/-- x enters crosswalk k here. -/
def walkEntry : Formula := .rises (occ "k")

/-- φ at the observation before an entry into k (read at the entry observation). -/
def beforeWalkEntry (φ : Formula) : Formula := .since (occ "k") (.and (.not (occ "k")) φ)

/-- Lanes first: c is a lane x occupies, or x occupies no lane entering j. -/
def laneFirst : Formula :=
  .or (.existsRegion (.lit "lane") "ln" (.and (.same (.var "ln") (.var "c")) (occ "ln")))
      (.not (.existsRegion (.lit "lane") "ln" (.and (occ "ln") (enters "ln" "j"))))

/-- c is an approach carrier of j that x occupies. -/
def approachCarrier : Formula := .and (occ "c") (.and (enters "c" "j") laneFirst)

def stopGoverns : Formula := .existsDevice (.lit "stop_sign") "ds" (governs "ds" "c")
def yieldGoverns : Formula := .existsDevice (.lit "yield_sign") "dy" (governs "dy" "c")
/-- s3: proper signs erected for c. -/
def signed : Formula := .or stopGoverns yieldGoverns
/-- Only a yield sign governs c. -/
def yieldOnly : Formula := .and (.not stopGoverns) yieldGoverns

/-- s1: traffic, x included, controlled at c or j by a police officer or a signal head that is
    uncovered and not inoperative. -/
def controlled : Formula :=
  .and (.atom "ru_aggregate" [vX, .lit "DEF-NRS-484A-285::traffic"] [])
    (.or (.existsDevice (.lit "human_direction") "dp"
            (.and (.atom "dev_human_direction_role" [.var "dp", .lit "police_officer"] [])
                  (.or (governs "dp" "c") (governs "dp" "j"))))
         (.existsDevice (.lit "traffic_signal") "dt"
            (.and (.atom "dev_traffic_signal_uncovered" [.var "dt"] [])
              (.and (.not (.atom "dev_inoperative" [.var "dt"] []))
                    (.or (governs "dt" "c") (governs "dt" "j"))))))

/-- At an entry into j: c was x's approach carrier at the observation before, a sign governs it,
    and no officer or operating signal controls c or j. -/
def selected : Formula := .and (beforeEntry approachCarrier) (.and signed (.not controlled))

/-- Stop line `l` is marked on the pavement and marks c. -/
def lineMarks (l : String) : Formula :=
  .and (.atom "st_stop_line_marked_by" [.var l, .lit "pavement"] []) (entranceOf l "c")
/-- No pavement stop line marks c. -/
def noLine : Formula := .not (.existsRegion (.lit "stop_line") "lo" (lineMarks "lo"))
/-- No crosswalk marks c. -/
def noWalk : Formula := .not (.existsRegion (.lit "crosswalk") "ko" (entranceOf "ko" "c"))

/-- At an entry into crosswalk k: x overlapped neither k nor j and c was its approach carrier at
    the observation before, k marks c and no pavement stop line does (k is the place for c), a sign
    governs c, and no officer or operating signal controls c or j. -/
def selectedWalk : Formula :=
  .and (beforeWalkEntry (.and (.not (occ "j")) approachCarrier))
    (.and (entranceOf "k" "c") (.and noLine (.and signed (.not controlled))))

/-- x is outside the stopping zone of `r`, upstream along c. -/
def outOfZone (r : String) : Formula :=
  .and (.cmp (offsetAlong r "c") .gt zeroMetres) (.cmp (dist r) .gt pStopPointTolerance)

/-- x is outside the zone of none of the stop lines and crosswalks marking c, nor of j's edge. -/
def noneOut : Formula :=
  .and (.forallRegion (.lit "stop_line") "ls" (.implies (entranceOf "ls" "c") (.not (outOfZone "ls"))))
    (.and (.forallRegion (.lit "crosswalk") "ks" (.implies (entranceOf "ks" "c") (.not (outOfZone "ks"))))
          (.not (outOfZone "j")))

/-- x, on c, is outside the governing place's stopping zone upstream (of each mark of its kind). -/
def outside : Formula :=
  .and (occ "c")
    (.and (.forallRegion (.lit "stop_line") "lz" (.implies (lineMarks "lz") (outOfZone "lz")))
      (.and (.implies noLine
               (.forallRegion (.lit "crosswalk") "kz" (.implies (entranceOf "kz" "c") (outOfZone "kz"))))
            (.and (.implies (.and noLine noWalk) (outOfZone "j")) (.not noneOut))))

/-- A new approach begins: x's previous entry into j, or an exit from the zone upstream. -/
def reset : Formula := .or (.rises (occ "j")) outside

/-- For an entry into k: x's previous entry into k, or an exit from the zone upstream. -/
def resetWalk : Formula := .or (.rises (occ "k")) outside

/-- Under a yield sign only (s6 "slowed or stopped"): x slowing or at rest with its body within
    reach of `r` and `r` not behind it. -/
def slowNear (r : String) : Formula :=
  .and yieldOnly
    (.and (.or (.derived "drv_motion_slowing" [vX] [pDecelResolution, pSpeedResolution])
               (.derived "drv_motion_halted" [vX] [pSpeedResolution]))
      (.and (.cmp (dist r) .le pStopPointTolerance) (.cmp (offsetAlong r "c") .ge zeroMetres)))

/-- x has been at rest for at least p.min_stop_duration: the time since drv.motion.halted last
    became true, read at this observation (a rest from the first observation is timed from it). -/
def restedLong : Formula :=
  .cmp (.sinceRise (.derived "drv_motion_halted" [vX] [pSpeedResolution])) .ge pMinStopDuration

/-- The act done at stop line `l`. -/
def lineDone (l : String) : Formula :=
  .or (.and (.derived "drv_position_halted_at_region" [vX, .var l] [pSpeedResolution, pStopPointTolerance])
            restedLong)
      (slowNear l)

/-- The act at a pavement stop line marking c. -/
def lineAct : Formula :=
  .existsRegion (.lit "stop_line") "la" (.and (lineMarks "la") (lineDone "la"))

/-- The act short of region `r` (a crosswalk, or j), along c. -/
def shortAct (r : String) : Formula :=
  .or (.and (.derived "drv_position_halted_short_of_region" [vX, .var "c", .var r] [pSpeedResolution, pStopPointTolerance])
            restedLong)
      (.and (.not (occ r)) (slowNear r))

/-- The act before some crosswalk marking c. -/
def walkDone : Formula :=
  .existsRegion (.lit "crosswalk") "ka" (.and (entranceOf "ka" "c") (shortAct "ka"))

/-- The act at the edge of j, where no crosswalk marks c. -/
def edgeDone : Formula := .and noWalk (shortAct "j")

/-- The act before a crosswalk marking c, where no stop line marks it. -/
def walkAct : Formula := .and noLine walkDone

/-- The act at the edge of j, where neither a stop line nor a crosswalk marks c. -/
def edgeAct : Formula := .and noLine edgeDone

/-- A stop line's marking unobserved: the act done at every stop line marking c and at the next
    place in the words' order (a crosswalk marking c, or, where none does, j's edge). -/
def actAlt : Formula :=
  .and (.forallRegion (.lit "stop_line") "lb" (.implies (entranceOf "lb" "c") (lineDone "lb")))
    (.or walkDone edgeDone)

def act : Formula := .or lineAct (.or walkAct (.or edgeAct actAlt))

/-- The duty met through c: the act at some observation of the approach, read at the entry. -/
def met : Formula := beforeEntry (.since (.not reset) act)

/-- The duty met through c at an entry into k: the act at some observation of the approach. -/
def metWalk : Formula := beforeWalkEntry (.since (.not resetWalk) act)

/-- Class of `x`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsX : Formula := .atom "ru_aggregate" [vX, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: s1 (exception, lifts_duty: negated): Except when traffic is being controlled by a police officer or a traffic-control signal:; s3 (trigger): When proper signs have been erected,; s6 (condition): After having stopped or, in the event of a yield sign, slowed or stopped, -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "j"
    (.or (.and entry (.existsRegion (.lit "travel_region") "c" selected))
         (.existsRegion (.lit "crosswalk") "k"
            (.and walkEntry (.existsRegion (.lit "travel_region") "c" selectedWalk))))

/-- Obligation: s5 (obligation): shall stop or yield at a clearly marked stop line or, if there is none, before entering the crosswalk on the near side of the intersection or, if there is none, then at the point nearest the intersection where the driver has a view of approaching traffic on the through highway. -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "j"
    (.and (.implies entry (.forallRegion (.lit "travel_region") "c" (.implies selected met)))
          (.forallRegion (.lit "crosswalk") "k"
             (.implies walkEntry (.forallRegion (.lit "travel_region") "c" (.implies selectedWalk metWalk)))))

/-- Case halt_before_entry: an entry into j, or into the crosswalk that is the place, through a
    selected carrier a stop sign governs. -/
def caseWhen : Formula :=
  .existsRegion (.lit "intersection") "j"
    (.or (.and entry (.existsRegion (.lit "travel_region") "c" (.and selected stopGoverns)))
         (.existsRegion (.lit "crosswalk") "k"
            (.and walkEntry (.existsRegion (.lit "travel_region") "c" (.and selectedWalk stopGoverns)))))

def rule : Rule :=
  { id := "NRS_484B_257_1_o1"
    laws := ["NRS-484B-257-1"]
    binders :=
      [ { name := "x", cls := clsX } ]
    applicability := applicability
    obligation := obligation
    cases := [ { name := "halt_before_entry", kind := .requires .halt, shown := obligation, when := caseWhen } ]
    purposes := [.deviceInstruction]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_257_1_o1
