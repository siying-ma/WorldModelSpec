/-
  NRS_484B_223_2_o2 — NRS-484B-223-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 2.
    s2 (trigger): Upon a highway which has been divided into three clearly marked lanes,
    s3 (sibling): a vehicle
    s4 (sibling): must not be driven in the extreme left lane at any time.
    s5 (subject): A vehicle
    s6 (condition): on such a highway
    s7 (obligation): must not be driven in the center lane
    s8 (boilerplate): except:
    s9 (exception): (a) When overtaking and passing another vehicle
    s10 (standard): where the highway is clearly visible
    s11 (exception): and the center lane is clear of traffic
    s16 (standard): for a safe distance;
    s12 (exception): (b) In preparation for a left turn;
    s13 (boilerplate): or
    s14 (exception): (c) When the center lane is allocated exclusively to traffic moving in the direction in which the vehicle is proceeding
    s15 (exception): and a sign is posted to give notice of such allocation.

  Elements (span → atoms, derived):
    s2: atoms ['st.highway', 'st.on_way', 'rel.occupies', 'st.lane', 'st.lane_marking', 'prim.region_gap_along'], derived []
    s5: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s6: atoms ['rel.occupies', 'st.highway', 'st.on_way'], derived []
    s7: atoms ['prim.region_lateral_offset', 'rel.occupies', 'st.lane'], derived ['drv.motion.at_rest']
    s9: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived ['drv.interaction.passes_alongside']
    s11: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'rel.occupies', 'st.lane'], derived []
    s14: atoms ['st.lane_direction', 'kin.heading'], derived []
    s15: atoms ['dev.regulatory_sign', 'dev.governs'], derived []

  Literals the text states (each written through its Units constructor):
    s2: 3 count — three (`threeLanes`: the three distinct lanes a, b, c each counted once where
        abreast of s along the carrier, the count equal to three, and every lane on h so abreast
        one of them; the unit of the count is written as three divided by itself, so that no
        figure but the text's enters the file)

  How each span is written:
    One `selection h e a b c` is stated once and read in the applicability (some h, e, a, b, c
    satisfy it) and again, whole, in the obligation (for every h, e, a, b, c that satisfy it).
    s5: class of s, ru_aggregate DEF-NRS-484A-320::vehicle.
    s2/s6: h a highway (region quantifier of kind highway); s occupies a lane e lying on h
      (rel_occupies, st_on_way); a, b, c are three pairwise distinct lanes lying on h; for some
      carrier d among them (written as the disjunction over d = a, d = b, d = c, so that no fourth
      region variable is needed), each of a, b, c is abreast of s's body along d's direction
      (prim_region_gap_along = 0) and every lane lying on h abreast of s's body along d's direction
      is one of a, b, c. d is never
      required to be the lane s occupies: where d is a lane with no direction the gap is unknown
      for that choice only, and another choice of d decides. The three are ordered by their signed
      lateral offset from s (prim_region_lateral_offset): b is the middle one (offset of c < offset
      of b < offset of a); since a, b, c range over every assignment, naming b the middle one
      loses no triple. The sides the three share are exactly the two sides of the middle lane b,
      so "clearly marked" is read as b carrying, on its left and on its right side, a painted
      marking (st_lane_marking of a type other than none and curb).
    s7: C is b with offset zero (s's reference point lies in it), a lying to its left (offset
      positive) and c to its right (offset negative); s is driven = not drv.motion.at_rest(s,
      p.halt_speed_tolerance). Obligation: for every selection with s in C, s not driven, or an
      exception holds.
    s9 (meets_duty): some road user v, not s, of the vehicle aggregate, with
      drv.interaction.passes_alongside(s, v) (heading_tolerance = p.following_heading_tolerance,
      speed_tolerance = p.halt_speed_tolerance, the reading's speed-noise floor) at the observation,
      at some observation within p.pass_manoeuvre_time behind (onceWithin) or within it ahead
      (within).
    s10: st_sight_distance of C (the lane s is driven in: s's place) and env_visibility each at
      least kin_speed(s) × p.passing_sight_time.
    s11/s16: every road user w, not s and not v, of the traffic aggregate, whose footprint is on C
      (rel_occupies), is not in conflict with s: not (prim_closest_approach_within(s, w,
      p.passing_completion_time) and prim_closest_approach_distance(s, w,
      p.passing_completion_time) < p.conflict_clearance).
    s12 (meets_duty): the declared intention int.left_turn of s at C, at the judged observation.
    s14/s15 (meets_duty): the dot product of C's designated direction (st_lane_direction) and s's
      heading (kin_heading), both read normalised, at least p.following_heading_tolerance, and some
      regulatory sign of code one_way governs C (dev_regulatory_sign_code, dev_governs). A centre
      lane with no direction leaves the dot product unknown; the sign conjunct then decides false
      where no such sign exists.
  No narrowing is declared: every choice above is the record's own wording.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_223_2_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPassManoeuvreTime : Term := .param "p.pass_manoeuvre_time"
def pPassingCompletionTime : Term := .param "p.passing_completion_time"
def pPassingSightTime : Term := .param "p.passing_sight_time"

def zeroMetres : Term := .lit Q.zero .metre

/-- The admitted aggregates of the node's claims. -/
def aggVehicle : String := "DEF-NRS-484A-320::vehicle"
def aggTraffic : String := "DEF-NRS-484A-285::traffic"

/-- A road user of the vehicle aggregate (s5, s9). -/
def vehicle (u : String) : Formula := .atom "ru_aggregate" [.var u, .lit aggVehicle] []
/-- A road user of the traffic aggregate (s11). -/
def traffic (u : String) : Formula := .atom "ru_aggregate" [.var u, .lit aggTraffic] []

/-- Footprint overlap (rel.occupies). -/
def occ (u r : String) : Formula := .atom "rel_occupies" [.var u, .var r] []
/-- Region `r` lies on way `h` (st.on_way). -/
def onWay (r h : String) : Formula := .atom "st_on_way" [.var r, .var h] []

/-- The gap between s's body and region `r` along carrier `l`'s direction (prim.region_gap_along). -/
def gapAlong (r l : String) : Term := .quantity "prim_region_gap_along" [vS, .var r, .var l] []
/-- Region `r` lies abreast of s's body along carrier `l`'s direction. -/
def abreast (r l : String) : Formula := .cmp (gapAlong r l) .eq zeroMetres

/-- s2: the text's "three" (lanes), a count. -/
def threeLanes : Term := .lit (Q.ofInt 3) .count
/-- One lane, counted: the text's three divided by itself (no figure of this file's own). -/
def oneLane : Term := .div threeLanes threeLanes
def zeroCount : Term := .lit Q.zero .count
/-- Lane `r` counted once where it lies abreast of s's body along carrier `l`'s direction. -/
def abreastCount (r l : String) : Term := .cond (abreast r l) oneLane zeroCount

/-- The signed lateral offset of region `r` from s (prim.region_lateral_offset, left positive). -/
def offset (r : String) : Term := .quantity "prim_region_lateral_offset" [vS, .var r] []

/-- `x` is one of `a`, `b`, `c`. -/
def oneOf (x a b c : String) : Formula :=
  .or (.same (.var x) (.var a)) (.or (.same (.var x) (.var b)) (.same (.var x) (.var c)))

/-- Lane `r` carries a painted marking on side `side`: its marking type is neither none nor curb. -/
def painted (r side : String) : Formula :=
  .and (.not (.atom "st_lane_marking" [.var r, .lit side, .lit "none"] []))
       (.not (.atom "st_lane_marking" [.var r, .lit side, .lit "curb"] []))

/-- s2: the three lanes `a`, `b`, `c` lying on `h` are abreast of s's body along carrier `d`'s
    direction (`d` one of the three), and every lane lying on `h` so abreast is one of them. -/
def exactlyThreeAlong (h a b c d : String) : Formula :=
  .and (.cmp (.add (abreastCount a d) (.add (abreastCount b d) (abreastCount c d))) .eq threeLanes)
     (.forallRegion (.lit "lane") "f"
       (.implies (.and (onWay "f" h) (abreast "f" d)) (oneOf "f" a b c)))

/-- s2, s6: the whole selection of the highway `h` and its three lanes `a`, `b` (the middle one),
    `c`, measured along the direction of some one of them, s occupying lane `e` lying on `h`. -/
def selection (h e a b c : String) : Formula :=
  .and (occ "s" e)
   (.and (onWay e h)
    (.and (.not (.same (.var a) (.var b)))
     (.and (.not (.same (.var b) (.var c)))
      (.and (.not (.same (.var a) (.var c)))
       (.and (onWay a h)
        (.and (onWay b h)
         (.and (onWay c h)
          (.and (.or (exactlyThreeAlong h a b c a)
                  (.or (exactlyThreeAlong h a b c b) (exactlyThreeAlong h a b c c)))
           (.and (.cmp (offset c) .lt (offset b))
            (.and (.cmp (offset b) .lt (offset a))
             (.and (painted b "left") (painted b "right"))))))))))))

/-- The selection quantified over its regions, with `body` read inside. -/
def overSelection (all : Bool) (body : Formula) : Formula :=
  let q := fun (k v : String) (φ : Formula) =>
    if all then Formula.forallRegion (.lit k) v φ else Formula.existsRegion (.lit k) v φ
  q "highway" "h" (q "lane" "e" (q "lane" "a" (q "lane" "b" (q "lane" "c" body))))

/-- s7: s's reference point lies in `b`, with `a` to its left and `c` to its right. -/
def inCentre (a b c : String) : Formula :=
  .and (.cmp (offset b) .eq zeroMetres)
    (.and (.cmp (offset a) .gt zeroMetres) (.cmp (offset c) .lt zeroMetres))

/-- s7: s is driven: not at rest. -/
def driven : Formula := .not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])

/-- s9: s passes alongside `v`. -/
def passes (v : String) : Formula :=
  .derived "drv_interaction_passes_alongside" [vS, .var v] [pFollowingHeadingTolerance, pHaltSpeedTolerance]

/-- s9: s overtakes and passes `v` at the observation or within p.pass_manoeuvre_time of it. -/
def passing (v : String) : Formula :=
  .or (passes v)
    (.or (.onceWithin .time pPassManoeuvreTime "s" (passes v))
         (.within .time pPassManoeuvreTime "s" (passes v)))

/-- s10: the highway is clearly visible: sight distance at C and visibility each at least s's
    speed times p.passing_sight_time. -/
def clearlyVisible (c : String) : Formula :=
  let bound : Term := .mul (.measure "kin_speed" [vS]) pPassingSightTime
  .and (.cmp (.measure "st_sight_distance" [.var c]) .ge bound)
       (.cmp (.measure "env_visibility" []) .ge bound)

/-- s16: `w` approaches s within p.passing_completion_time to below p.conflict_clearance. -/
def conflict (w : String) : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, .var w] [pPassingCompletionTime])
    (.cmp (.quantity "prim_closest_approach_distance" [vS, .var w] [pPassingCompletionTime])
      .lt pConflictClearance)

/-- s11, s16: C is clear of traffic for a safe distance: no member of the traffic aggregate other
    than s and `v`, its footprint on C, in conflict with s. -/
def clearOf (c v : String) : Formula :=
  .forallUser "w"
    (.implies
      (.and (.not (.same (.var "w") vS))
        (.and (.not (.same (.var "w") (.var v)))
          (.and (traffic "w") (occ "w" c))))
      (.not (conflict "w")))

/-- s9–s11, s16 (exception (a)). -/
def overtaking (c : String) : Formula :=
  .existsUser "v"
    (.and (.not (.same (.var "v") vS))
      (.and (vehicle "v")
        (.and (passing "v") (.and (clearlyVisible c) (clearOf c "v")))))

/-- s12 (exception (b)). -/
def leftTurn (c : String) : Formula := .intent "int.left_turn" vS (.var c)

/-- s14, s15 (exception (c)): C's designated direction aligned with s's heading, and a one_way
    regulatory sign governs C. -/
def allocated (c : String) : Formula :=
  let dot : Term :=
    .add (.mul (.measure "st_lane_direction" [.var c, .lit "x"]) (.measure "kin_heading" [vS, .lit "x"]))
         (.mul (.measure "st_lane_direction" [.var c, .lit "y"]) (.measure "kin_heading" [vS, .lit "y"]))
  .and (.cmp dot .ge pFollowingHeadingTolerance)
    (.existsDevice (.lit "regulatory_sign") "g"
      (.and (.atom "dev_regulatory_sign_code" [.var "g", .lit "one_way"] [])
            (.atom "dev_governs" [.var "g", .var c] [])))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := vehicle "s"

/-- Applicability: s2 (trigger): Upon a highway which has been divided into three clearly marked lanes,; s6 (condition): on such a highway -/
def applicability : Formula := overSelection false (selection "h" "e" "a" "b" "c")

/-- Obligation: s7 (obligation): must not be driven in the center lane; s9 (exception, meets_duty: beside the duty): (a) When overtaking and passing another vehicle; s10 (standard): where the highway is clearly visible; s11 (exception, meets_duty: beside the duty): and the center lane is clear of traffic; s16 (standard): for a safe distance;; s12 (exception, meets_duty: beside the duty): (b) In preparation for a left turn;; s14 (exception, meets_duty: beside the duty): (c) When the center lane is allocated exclusively to traffic moving in the direction in which the vehicle is proceeding; s15 (exception, meets_duty: beside the duty): and a sign is posted to give notice of such allocation. -/
def obligation : Formula :=
  overSelection true
    (.implies (.and (selection "h" "e" "a" "b" "c") (inCentre "a" "b" "c"))
      (.or (.not driven)
        (.or (overtaking "b") (.or (leftTurn "b") (allocated "b")))))

def rule : Rule :=
  { id := "NRS_484B_223_2_o2"
    laws := ["NRS-484B-223-2"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := ["int.left_turn"]
    facts := []
    operationalizations :=
      [ { standard := "where the highway is clearly visible"
          concepts := ["env.visibility", "kin.speed", "st.sight_distance"]
          params := ["p.passing_sight_time"]
          convention := "minimum passing sight distance: the highway is clearly visible for the pass where both the sight distance at the subject's place (st.sight_distance) and the visibility distance (env.visibility) are at least the subject's speed (kin.speed) times p.passing_sight_time, the MUTCD minimum passing sight distance per unit of speed; the bound moves with the speed"
          surrogate := false }
      , { standard := "for a safe distance"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.passing_completion_time", "p.conflict_clearance"]
          convention := "passing-completion conflict: the center lane is clear for a safe distance where no road user of the traffic aggregate other than the subject and the overtaken vehicle, its footprint on the centre lane, approaches the subject within p.passing_completion_time (the time a passing vehicle needs to complete the pass) to a closest-approach centre distance below p.conflict_clearance"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_223_2_o2
