/-
  LVMC_11_12_070_B — LVMC-11-12-070-B

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    b1 (condition): (B) Said driver
    b2 (condition): having so yielded
    b3 (condition): may proceed
    b4 (boilerplate): and
    b5 (subject): the drivers of all other vehicles
    b6 (trigger): approaching the intersection on the through highway
    b7 (obligation): shall yield right-of-way
    b8 (condition): to the vehicle about to enter or cross the through highway

  Elements (span → atoms, derived):
    b1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.highway', 'st.intersection', 'st.lane', 'st.lane_enters', 'st.on_way', 'st.travel_region'], derived ['drv.road.priority_way_at']
    b2: atoms ['rel.occupies', 'st.intersection'], derived ['drv.motion.at_rest']
    b3: atoms [], derived ['drv.motion.at_rest']
    b5: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    b6: atoms ['rel.occupies', 'st.highway', 'st.intersection', 'st.lane', 'st.lane_enters', 'st.on_way', 'st.travel_region'], derived ['drv.road.priority_way_at']
    b7: atoms ['prim.closest_approach_within', 'prim.closest_approach_distance', 'rel.occupies', 'st.intersection'], derived ['drv.position.enters_region']
    b8: atoms ['rel.occupies', 'st.intersection', 'st.lane_enters'], derived []

  How each span is written:
    b5/class: s is ru_aggregate DEF-NRS-484A-320::vehicle.
    b6 (applicability, `subjectApproach`): some intersection x and an approach carrier c_s of s into
      x — a lane s occupies that enters x, or a travel region (not x itself) that enters x while no
      lane s occupies enters x (lanes first, st.lane_enters) — lying on a highway h with
      drv.road.priority_way_at x h.
    b7 (obligation): for every intersection x selected as in b6 (the whole selection repeated), where
      some vehicle u satisfies b1–b3/b8 and the conflict, s does not enter x
      (drv.position.enters_region s x).
    b1 (a): u's carrier c enters x and lies on no highway with priority at x; lanes first for u, the
      guard read at the halt observation.
    b2/b8: `since` — at the halt u was at rest (drv.motion.at_rest, p.halt_speed_tolerance),
      occupied c and not x; at every observation since, u occupies c without x, or x. A halt before
      the recording is not seen (the recording-relative `since`).
    b3: u not at rest now.
    b7 danger: prim.closest_approach_within s u (p.conflict_horizon) and
      prim.closest_approach_distance s u (p.conflict_horizon) < p.conflict_clearance.
  Choice not dictated by the words: a travel-region carrier is never the intersection itself
  (`.not (.same c x)`): an intersection is no approach carrier into itself, and st.lane_enters on an
  intersection is unrecorded. No narrowing declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_12_070_B

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- The admitted aggregate (b1, b5). -/
def vehicleAggregate : String := "DEF-NRS-484A-320::vehicle"

def isVehicle (who : String) : Formula := .atom "ru_aggregate" [.var who, .lit vehicleAggregate] []
def occ (who r : String) : Formula := .atom "rel_occupies" [.var who, .var r] []
def entersInto (c x : String) : Formula := .atom "st_lane_enters" [.var c, .var x] []
def onWay (c h : String) : Formula := .atom "st_on_way" [.var c, .var h] []
def priorityAt (x h : String) : Formula := .derived "drv_road_priority_way_at" [.var x, .var h] []
def atRest (who : String) : Formula := .derived "drv_motion_at_rest" [.var who] [pHaltSpeedTolerance]

/-- Lanes first (st.lane_enters): no lane `who` occupies enters `x`. -/
def noLaneInto (who x l : String) : Formula :=
  .not (.existsRegion (.lit "lane") l (.and (occ who l) (entersInto l x)))

/-- b6: `s` occupies an approach carrier `c_s` into `x` (lanes first; a carrier of another kind only
    where no lane `s` occupies enters `x`, and never `x` itself) lying on a highway `h` with priority
    at `x`. The whole selection of `x`, written again in the obligation. -/
def throughOnWay (c : String) (x : String) : Formula :=
  .existsRegion (.lit "highway") "h" (.and (onWay c "h") (priorityAt x "h"))

def subjectApproach (x : String) : Formula :=
  .or
    (.existsRegion (.lit "lane") "c_s"
      (.and (.and (occ "s" "c_s") (entersInto "c_s" x)) (throughOnWay "c_s" x)))
    (.existsRegion (.lit "travel_region") "c_s"
      (.and (.and (.and (.not (.same (.var "c_s") (.var x))) (occ "s" "c_s")) (entersInto "c_s" x))
        (.and (noLaneInto "s" x "l_s") (throughOnWay "c_s" x))))

/-- b1 (a): `u`'s approach carrier `c` into `x` lies on no highway with priority at `x`. -/
def minorCarrier (c x : String) : Formula :=
  .and (entersInto c x)
    (.not (.existsRegion (.lit "highway") "h_u" (.and (onWay c "h_u") (priorityAt x "h_u"))))

/-- b2/b8: since the halt, `u` has occupied `c` without `x`, or `x`. -/
def stayed (c x : String) : Formula :=
  .or (.and (occ "u" c) (.not (occ "u" x))) (occ "u" x)

/-- b2: the halt on `c` outside `x`. -/
def haltOn (c x : String) : Formula :=
  .and (.and (atRest "u") (occ "u" c)) (.not (occ "u" x))

/-- b1, b2, b8: `u` came to rest on its approach carrier `c` into `x` (lanes first, at the halt) and
    has since stayed on `c` or in `x`. -/
def soYielded (x : String) : Formula :=
  .or
    (.existsRegion (.lit "lane") "c"
      (.and (minorCarrier "c" x) (.since (stayed "c" x) (haltOn "c" x))))
    (.existsRegion (.lit "travel_region") "c"
      (.and (.and (.not (.same (.var "c") (.var x))) (minorCarrier "c" x))
        (.since (stayed "c" x) (.and (haltOn "c" x) (noLaneInto "u" x "l_u")))))

/-- b7: the danger of a crash, read on the closest approach of the centres. -/
def conflict : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, .var "u"] [pConflictHorizon])
    (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "u"] [pConflictHorizon]) .lt
      pConflictClearance)

/-- b1–b3, b5, b8, b7: some vehicle `u` other than `s` has so yielded, is proceeding, and is in
    conflict with `s`. -/
def yieldedVehicle (x : String) : Formula :=
  .existsUser "u"
    (.and (.and (.and (.not (.same (.var "u") vS)) (isVehicle "u")) (soYielded x))
      (.and (.not (atRest "u")) conflict))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := isVehicle "s"

/-- Applicability: b6, `s` on an approach of a through highway into an intersection. -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x" (subjectApproach "x")

/-- Obligation: b7 — `s` does not enter any intersection it approaches on the through highway while a
    vehicle that so yielded proceeds in conflict with it. -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.implies (.and (subjectApproach "x") (yieldedVehicle "x"))
      (.not (.derived "drv_position_enters_region" [vS, .var "x"] [])))

def rule : Rule :=
  { id := "LVMC_11_12_070_B"
    laws := ["LVMC-11-12-070-B"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_12_070_B
