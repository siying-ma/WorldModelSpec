/-
  NRS_484B_257_1_o1 — NRS-484B-257-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (exception): Except when traffic is being controlled by a police officer or a traffic-control signal
    s2 (boilerplate): 1. When
    s3 (trigger): proper signs have been erected
    s4 (subject): the driver of a vehicle
    s5 (obligation): shall stop or yield at a clearly marked stop line or, if there is none, before entering the crosswalk on the near side of the intersection or, if there is none, then at the point nearest the intersection
    s6 (standard): where the driver has a view of approaching traffic on the through highway
    s7 (sibling): After having stopped or, in the event of a yield sign, slowed or stopped
    s8 (sibling): the driver
    s9 (sibling): shall yield
    s10 (sibling): the right-of-way
    s11 (sibling): to other vehicles which have entered the intersection from such through highway
    s12 (sibling): or which are approaching so closely on such through highway as to constitute an immediate hazard
    s13 (sibling): during the time such driver is moving across or within the intersection

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'dev.human_direction', 'dev.traffic_signal', 'dev.inoperative', 'dev.governs', 'st.lane_enters', 'st.intersection', 'st.travel_region'], derived []
    s3: atoms ['dev.stop_sign', 'dev.yield_sign', 'dev.governs', 'st.lane_enters', 'st.intersection', 'st.travel_region', 'rel.occupies'], derived []
    s4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s5: atoms ['st.stop_line', 'st.entrance_of', 'st.crosswalk', 'st.intersection', 'st.lane_enters', 'st.lane_direction', 'st.region_geometry', 'prim.region_offset_along', 'rel.occupies', 'st.travel_region', 'dev.stop_sign', 'dev.yield_sign', 'dev.governs'], derived ['drv.motion.halted', 'drv.motion.decelerating']

  How each span is written.
    s4: the class `ru_aggregate ego DEF-NRS-484A-320::vehicle`.
    s3 + entry: the rule is engaged at the observation at which the ego enters an intersection x
      (a region of kind `intersection`) through a carrier c (a region of kind `travel_region`) with
      `st_lane_enters c x`: `entry c x` is the ego's footprint overlapping x here while, at the
      observation before, it did not overlap x and did overlap c — written
      `occ x ∧ rises (occ x ∨ ¬occ c)` (the rise of that disjunction is exactly "here true, before
      ¬occ x ∧ occ c" given occ x here). A stop sign or a yield sign governs c (`dev_governs`).
    s1 (lifts_duty): negated in the selection of (c, x): the ego (a member of the traffic
      aggregate DEF-NRS-484A-285::traffic) is controlled where a `human_direction` device of role
      police_officer giving an indication (any of the HumanIndication spellings) governs c or x,
      or a `traffic_signal` that is not inoperative governs c or x. The exception speaks of the
      selected carrier and intersection, so per rule 3c it is carried into the obligation's
      re-selection of (c, x), negated, for each pair.
    s5: the obligation re-selects every (c, x) the applicability selects (owed through each
      carrier) and requires at the place that governs c:
      (1) every stop line s with `st_entrance_of s c` and `st_stop_line_marked_by s pavement`;
      (2) where no such line marks c, every crosswalk w with `st_entrance_of w c`;
      (3) where neither marks c, x itself, the halt short of x with the footprint not overlapping
          x and the view of s6 met.
      The act at a place: a halt (`drv_motion_halted`) found by the history search, or, where no
      stop sign governs c (so a yield sign does), a slowing (`drv_motion_decelerating`) while
      occupying c short of the place, found by its search.
      Halt at (1): reference point short of s or on it (offset along c ≥ 0) and footprint within
      p.stop_point_tolerance of s; at (2): footprint not on w, short of it (offset > 0), within the
      tolerance; at (3): footprint not on x, short of it (offset > 0), view met.
      History bound (6c): the halt search is `since (¬End) (halt at place)`, End being the approach
      start (on c, short of the place, farther than the tolerance from it) or an entry of the ego
      into x through c; the slowing search's End is the ego beginning to occupy c
      (`rises (occ c)`) or such an entry. Both searches are read at the observation before the
      entry, since the entry being judged is itself an End: `prevOf z` is z at the observation
      before, written `(z ∧ ¬rises z) ∨ (¬z ∧ rises ¬z)`. The trace start is no End: `since`
      carries the unobserved past as unknown.
    s6 (operationalization): `view c x`: for every highway h that x lies on and c does not
      (`st_on_way`), that is a through highway (no carrier entering x on h is governed by a stop
      or yield sign) or, where x has no through highway, any such h:
      `st_sight_along_way ego h ≥ p.stop_view_sight_distance`.

  Choices the record left open (declared below as narrowings):
    - several pavement stop lines, or several crosswalks, marking c: the halt is owed at each;
    - the approach start ("on a carrier the place marks") is read on c itself, and for place (3)
      the place's stopping zone is measured from x;
    - "before reaching the place" for the slowing is the reference point short of the place
      (offset along c > 0).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_257_1_o1

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pDecelResolution : Term := .param "p.decel_resolution"
def pSpeedResolution : Term := .param "p.speed_resolution"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"
def pStopViewSightDistance : Term := .param "p.stop_view_sight_distance"

def zeroMetres : Term := .lit Q.zero .metre

/-- A variable argument. -/
def av (n : String) : Arg := .var n

/-- Leaves. -/
def occ (r : String) : Formula := .atom "rel_occupies" [vEgo, av r] []
def entersX (c x : String) : Formula := .atom "st_lane_enters" [av c, av x] []
def governs (d r : String) : Formula := .atom "dev_governs" [av d, av r] []
def onWay (r h : String) : Formula := .atom "st_on_way" [av r, av h] []
def entranceOf (l c : String) : Formula := .atom "st_entrance_of" [av l, av c] []
def pavementLine (s : String) : Formula := .atom "st_stop_line_marked_by" [av s, .lit "pavement"] []
def offsetAlong (p c : String) : Term := .quantity "prim_region_offset_along" [vEgo, av p, av c] []
def distTo (p : String) : Term := .measure "st_region_geometry_distance" [vEgo, av p]
def halted : Formula := .derived "drv_motion_halted" [vEgo] [pSpeedResolution]
def decelerating : Formula := .derived "drv_motion_decelerating" [vEgo] [pDecelResolution, pSpeedResolution]

/-- z at the observation before the judged one (unknown at the first observation). -/
def prevOf (z : Formula) : Formula :=
  .or (.and z (.not (.rises z))) (.and (.not z) (.rises (.not z)))

/-- The ego enters x here, having occupied c (and not x) at the observation before. -/
def entry (c x : String) : Formula :=
  .and (occ x) (.rises (.or (occ x) (.not (occ c))))

/-- s3: a stop sign / a yield sign governs c. -/
def stopGov (c : String) : Formula := .existsDevice (.lit "stop_sign") "dStop" (governs "dStop" c)
def yieldGov (c : String) : Formula := .existsDevice (.lit "yield_sign") "dYield" (governs "dYield" c)

/-- s1: the ego's traffic is controlled by a police officer or an operating signal governing c or x. -/
def officerIndicates (d : String) : Formula :=
  .or (.atom "dev_human_direction_indication" [av d, .lit "stop"] [])
  (.or (.atom "dev_human_direction_indication" [av d, .lit "proceed"] [])
  (.or (.atom "dev_human_direction_indication" [av d, .lit "slow"] [])
  (.or (.atom "dev_human_direction_indication" [av d, .lit "turn(left)"] [])
  (.or (.atom "dev_human_direction_indication" [av d, .lit "turn(right)"] [])
  (.or (.atom "dev_human_direction_indication" [av d, .lit "turn(straight)"] [])
       (.atom "dev_human_direction_indication" [av d, .lit "turn(u_turn)"] []))))))

def controlled (c x : String) : Formula :=
  .and (.atom "ru_aggregate" [vEgo, .lit "DEF-NRS-484A-285::traffic"] [])
    (.or
      (.existsDevice (.lit "human_direction") "dHuman"
        (.and (.atom "dev_human_direction_role" [av "dHuman", .lit "police_officer"] [])
          (.and (officerIndicates "dHuman")
            (.or (governs "dHuman" c) (governs "dHuman" x)))))
      (.existsDevice (.lit "traffic_signal") "dSignal"
        (.and (.not (.atom "dev_inoperative" [av "dSignal"] []))
          (.or (governs "dSignal" c) (governs "dSignal" x)))))

/-- The applicability's whole selection of (c, x), repeated in the obligation (rule 3c). -/
def selected (c x : String) : Formula :=
  .and (entry c x)
    (.and (entersX c x)
      (.and (.or (stopGov c) (yieldGov c))
        (.not (controlled c x))))

/-- s6: the view of approaching traffic on the through highway, from the ego's position. -/
def otherWay (c x h : String) : Formula := .and (onWay x h) (.not (onWay c h))

def signedEntrance (k : String) : Formula :=
  .or (.existsDevice (.lit "stop_sign") "dKStop" (governs "dKStop" k))
      (.existsDevice (.lit "yield_sign") "dKYield" (governs "dKYield" k))

def throughWay (c x h : String) : Formula :=
  .and (otherWay c x h)
    (.forallRegion (.lit "travel_region") "k"
      (.implies (.and (onWay "k" h) (entersX "k" x)) (.not (signedEntrance "k"))))

def view (c x : String) : Formula :=
  .forallRegion (.lit "highway") "h"
    (.implies
      (.and (otherWay c x "h")
        (.or (throughWay c x "h")
             (.not (.existsRegion (.lit "highway") "h2" (throughWay c x "h2")))))
      (.cmp (.measure "st_sight_along_way" [vEgo, av "h"]) .ge pStopViewSightDistance))

/-- The duty at one place: a halt there found by the halt search, or, where no stop sign governs c,
    a slowing on c short of the place found by the slowing search. -/
def dutyAt (c x : String) (atPlace zoneOut before : Formula) : Formula :=
  .or
    (prevOf (.since (.not (.or zoneOut (entry c x))) (.and halted atPlace)))
    (.and (.not (stopGov c))
      (prevOf (.since (.not (.or (.rises (occ c)) (entry c x)))
        (.and decelerating (.and (occ c) before)))))

/-- Place (1): a pavement stop line s marking c. -/
def dutyLine (c x s : String) : Formula :=
  dutyAt c x
    (.and (.cmp (offsetAlong s c) .ge zeroMetres) (.cmp (distTo s) .le pStopPointTolerance))
    (.and (occ c) (.and (.cmp (offsetAlong s c) .gt zeroMetres) (.cmp (distTo s) .gt pStopPointTolerance)))
    (.cmp (offsetAlong s c) .gt zeroMetres)

/-- Place (2): a crosswalk w marking c. -/
def dutyWalk (c x w : String) : Formula :=
  dutyAt c x
    (.and (.not (occ w)) (.and (.cmp (offsetAlong w c) .gt zeroMetres) (.cmp (distTo w) .le pStopPointTolerance)))
    (.and (occ c) (.and (.cmp (offsetAlong w c) .gt zeroMetres) (.cmp (distTo w) .gt pStopPointTolerance)))
    (.cmp (offsetAlong w c) .gt zeroMetres)

/-- Place (3): short of x, with the view. -/
def dutyPoint (c x : String) : Formula :=
  dutyAt c x
    (.and (.not (occ x)) (.and (.cmp (offsetAlong x c) .gt zeroMetres) (view c x)))
    (.and (occ c) (.and (.cmp (offsetAlong x c) .gt zeroMetres) (.cmp (distTo x) .gt pStopPointTolerance)))
    (.cmp (offsetAlong x c) .gt zeroMetres)

def anyLine (c : String) : Formula :=
  .existsRegion (.lit "stop_line") "sAny" (.and (entranceOf "sAny" c) (pavementLine "sAny"))

def anyWalk (c : String) : Formula :=
  .existsRegion (.lit "crosswalk") "wAny" (entranceOf "wAny" c)

def duty (c x : String) : Formula :=
  .and
    (.forallRegion (.lit "stop_line") "s"
      (.implies (.and (entranceOf "s" c) (pavementLine "s")) (dutyLine c x "s")))
    (.and
      (.implies (.not (anyLine c))
        (.forallRegion (.lit "crosswalk") "w"
          (.implies (entranceOf "w" c) (dutyWalk c x "w"))))
      (.implies (.and (.not (anyLine c)) (.not (anyWalk c)))
        (dutyPoint c x)))

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsEgo : Formula := .atom "ru_aggregate" [vEgo, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: s1 (exception, lifts_duty: negated): Except when traffic is being controlled by a police officer or a traffic-control signal; s3 (trigger): proper signs have been erected -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.existsRegion (.lit "travel_region") "c" (selected "c" "x"))

/-- Obligation: s5 (obligation): shall stop or yield at a clearly marked stop line or, if there is none, before entering the crosswalk on the near side of the intersection or, if there is none, then at the point nearest the intersection; s6 (standard): where the driver has a view of approaching traffic on the through highway -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.forallRegion (.lit "travel_region") "c"
      (.implies (selected "c" "x") (duty "c" "x")))

def rule : Rule :=
  { id := "NRS_484B_257_1_o1"
    laws := ["NRS-484B-257-1"]
    binders :=
      [ { name := "ego", cls := clsEgo } ]
    applicability := applicability
    obligation := obligation
    purposes := [.deviceInstruction]
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "where the driver has a view of approaching traffic on the through highway"
          concepts := ["dev.governs", "dev.stop_sign", "dev.yield_sign", "st.highway", "st.lane_enters", "st.on_way", "st.sight_along_way"]
          params := ["p.stop_view_sight_distance"]
          convention := "intersection sight distance model (departure sight triangle of a stop-controlled approach): a point gives a view of approaching traffic on the through highway where st.sight_along_way along that highway is at least the design sight distance; the through highway (DEF-NRS-484A-275 'at the entrances to which vehicular traffic from intersecting highways is required by law to yield right-of-way ... in obedience to either an authorized stop sign or a yield sign') is a highway x lies on (st.highway, st.on_way) other than c's, none of whose carriers entering x a stop or yield sign governs (dev.governs, st.lane_enters)"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings :=
      [ { span := "s5", why := "Where several pavement stop lines, or several crosswalks, are recorded as marking c, the halt is owed at each of them.", kind := "reading" }
      , { span := "s5", why := "The approach start that ends the halt search ('on a carrier the place marks') is read on c itself; for the point nearest the intersection (place 3) the stopping zone is measured from x.", kind := "reading" }
      , { span := "s5", why := "'Before reaching the place' for the slowing under a yield sign is the ego's reference point short of the place along c's direction (prim.region_offset_along > 0).", kind := "reading" } ]
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_257_1_o1
