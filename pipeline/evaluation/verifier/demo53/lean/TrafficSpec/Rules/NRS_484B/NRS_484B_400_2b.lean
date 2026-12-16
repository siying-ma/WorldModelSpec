/-
  NRS_484B_400_2b — NRS-484B-400-2b

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): If the driver of a vehicle
    t1 (trigger): intends to turn
    t2 (trigger): at an intersection
    b1 (boilerplate): and:
    b2 (boilerplate): 2.
    c1 (condition): Both intersecting highways are two-directional:
    b3 (boilerplate): (b)
    c2 (condition): After entering the intersection,
    t3 (trigger): the left turn
    o1 (obligation): must be made so as to leave the intersection to the right of the centerline of the highway being entered
    b4 (boilerplate): and

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    t2: atoms ['rel.occupies', 'st.intersection'], derived []
    c1: atoms ['st.highway', 'st.on_way', 'st.median_or_divider', 'st.one_way_roadway', 'st.roadway', 'st.centre_line', 'st.lane', 'st.lane_enters', 'st.lane_direction'], derived []
    c2: atoms ['rel.occupies', 'st.intersection'], derived []
    t3: atoms [], derived ['drv.motion.turned_left_since_entering']
    o1: atoms ['rel.occupies', 'st.intersection', 'st.highway', 'st.on_way', 'st.lane', 'st.roadway', 'st.shoulder', 'st.centre_line', 'st.region_geometry', 'kin.position', 'kin.heading', 'kin.extent', 'prim.region_lateral_offset'], derived []

  How each span is written:
    s1: `ru_aggregate x "DEF-NRS-484A-320::vehicle"` (the binder's class).
    t2, c2: some intersection `i` that x leaves here: `rises (not (rel_occupies x i))` — x's footprint
        overlapped i at the observation before and does not here (the exit observation).
    t1: the declaration current at the observation at which x entered i (the latest rise of
        `rel_occupies x i`) says x intends `int.turn_left` at i: `since φ ψ` with
        ψ = `rises (rel_occupies x i) ∧ intent int.turn_left x i` and
        φ = `¬ rises (rel_occupies x i) ∨ ψ` (no later entry without that declaration), which
        selects the latest entry whichever end of the `since` interval φ is read at.
    t3: `drv_motion_turned_left_since_entering x i` with p.left_turn_min_angle and the reviewed step
        p.heading_since_step_carla_scene_graph.
    c1: `twoHighways`: two highway regions h1, h2 with `st_on_way i h1`, `st_on_way i h2` and
        `¬ same h1 h2`. `twoDirectional`: every highway h with `st_on_way i h` has no median or
        divider and no one-way roadway lying on it (`st_on_way m h`, `st_on_way w h`), and is shown
        to carry travel both ways by one of: a roadway lies on it (`st_on_way r h`); a centre line
        lies on it (`st_on_way k h`); or two lanes l1, l2 lie on it, each entering i
        (`st_lane_enters l1 i`, `st_lane_enters l2 i`), whose designated directions
        (`st_lane_direction`, x and y components, read normalised) have a dot product below zero.
    o1: for every intersection i selected again whole (leavesI, intendedLeftAtEntry, turnedLeft,
        twoHighways, twoDirectional, as in the applicability). `rightOf cl`:
        `prim_region_lateral_offset x cl > 0` and either `st_region_geometry_distance x cl > 0` or
        `prim_region_lateral_offset x cl + prim_region_lateral_offset x cl > kin_extent x width`
        (twice the offset above the full width, so no literal 2 enters the rule; the offset reads
        kin.position and kin.heading). `covered`: some highway hc with `st_on_way i hc` carries a
        lane, roadway or shoulder c that x overlaps (`rel_occupies x c`, `st_on_way c hc`).
        `aloneOn h`: `st_on_way i h`, `rel_occupies x h`, and no other highway ha with
        `st_on_way i ha` and `rel_occupies x ha`. `came h`: `lastAlone h` =
        `since (¬ ∃hs aloneOn hs) (aloneOn h)` (alone held of h at the latest observation at which
        it held of some highway), read at x's latest entry into i and carried to the exit as t1's
        declaration is: `since (¬ rises inI ∨ E) E` with E = `rises inI ∧ lastAlone h`.
        `candidate he`: `st_on_way i he`, `¬ came he`, `covered → (a lane, roadway or shoulder on he
        that x overlaps)` and `¬ covered → rel_occupies x he`, three-valued implications.
        `side he`: `definedWhen` some centre line lies on he (unknown where none is represented),
        and there `rightOf cl` for every centre line cl on he to which no other centre line cl2 on
        he is nearer x's body (`st_region_geometry_distance x cl2 < st_region_geometry_distance x cl`
        refuted). The duty is `definedWhen (∃ candidate ∧ (∀ candidate → side ∨ ∀ candidate → ¬ side))`
        of `∀ he, candidate he → side he`: decided only where the candidates agree; no centre line
        of one candidate is ranked against another's. No choice of this file's own.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_400_2b

/-- The binders, as arguments (order and names are the node's). -/
def vX : Arg := .var "x"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHeadingSinceStepCarlaSceneGraph : Term := .param "p.heading_since_step_carla_scene_graph"
def pLeftTurnMinAngle : Term := .param "p.left_turn_min_angle"

def zeroMetres : Term := .lit Q.zero .metre

/-- Zero, for a dot product of two normalised directions. -/
def zeroRatio : Term := .lit Q.zero .ratio

def vI : Arg := .var "i"

def andAll : List Formula → Formula
  | [] => .tt
  | [φ] => φ
  | φ :: rest => .and φ (andAll rest)

def orAll : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (orAll rest)

/-- Class of `x`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsX : Formula := .atom "ru_aggregate" [vX, .lit "DEF-NRS-484A-320::vehicle"] []

/-- x's footprint overlaps the intersection `i`. -/
def inI : Formula := .atom "rel_occupies" [vX, vI] []

/-- c2/t2: the exit observation: x overlapped i at the observation before and does not here. -/
def leavesI : Formula := .rises (.not inI)

/-- t1: the entry observation at which the source declared the left-turn intention at i. -/
def entryWithIntent : Formula := .and (.rises inI) (.intent "int.turn_left" vX vI)

/-- t1: the declaration made at x's latest entry into i. -/
def intendedLeftAtEntry : Formula :=
  .since (.or (.not (.rises inI)) entryWithIntent) entryWithIntent

/-- t3: x has turned left since entering i. -/
def turnedLeft : Formula :=
  .derived "drv_motion_turned_left_since_entering" [vX, vI]
    [pLeftTurnMinAngle, pHeadingSinceStepCarlaSceneGraph]

/-- Region `a` lies on highway `b`. -/
def onWay (a b : String) : Formula := .atom "st_on_way" [.var a, .var b] []

/-- The intersection i lies on highway `h`. -/
def iOn (h : String) : Formula := .atom "st_on_way" [vI, .var h] []

/-- c1 'Both intersecting highways': two distinct highways lie under i. -/
def twoHighways : Formula :=
  .existsRegion (.lit "highway") "h1"
    (.and (iOn "h1")
      (.existsRegion (.lit "highway") "h2"
        (.and (iOn "h2") (.not (.same (.var "h1") (.var "h2"))))))

/-- A component of lane `l`'s designated direction. -/
def dirComp (l k : String) : Term := .measure "st_lane_direction" [.var l, .lit k]

/-- Lane `l` enters the intersection i. -/
def entersI (l : String) : Formula := .atom "st_lane_enters" [.var l, vI] []

/-- c1: two lanes lie on highway `h`, each entering i, whose designated directions are opposed. -/
def opposedLanes (h : String) : Formula :=
  .existsRegion (.lit "lane") "l1"
    (andAll [onWay "l1" h, entersI "l1",
      .existsRegion (.lit "lane") "l2"
        (andAll [onWay "l2" h, entersI "l2",
          .cmp
            (.add (.mul (dirComp "l1" "x") (dirComp "l2" "x"))
              (.mul (dirComp "l1" "y") (dirComp "l2" "y")))
            .lt zeroRatio])])

/-- c1 'are two-directional': every highway i lies on has no median or divider and no one-way
    roadway lying on it, and is shown to carry travel both ways (a roadway, a centre line, or two
    opposed lanes entering i). -/
def twoDirectional : Formula :=
  .forallRegion (.lit "highway") "h"
    (.implies (iOn "h")
      (andAll
        [ .not (.existsRegion (.lit "median_or_divider") "m" (onWay "m" "h"))
        , .not (.existsRegion (.lit "one_way_roadway") "w" (onWay "w" "h"))
        , orAll
            [ .existsRegion (.lit "roadway") "r" (onWay "r" "h")
            , .existsRegion (.lit "centre_line") "k" (onWay "k" "h")
            , opposedLanes "h" ] ]))

/-- The whole selection of the intersection i. -/
def selection : Formula :=
  andAll [leavesI, intendedLeftAtEntry, turnedLeft, twoHighways, twoDirectional]

/-- Applicability: t1 (trigger): intends to turn; t2 (trigger): at an intersection; c1 (condition): Both intersecting highways are two-directional:; c2 (condition): After entering the intersection,; t3 (trigger): the left turn -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "i" selection

def occ (v : String) : Formula := .atom "rel_occupies" [vX, .var v] []

/-- x overlaps a region of kind `kind` lying on highway `he`. -/
def overlapsOn (kind v he : String) : Formula :=
  .existsRegion (.lit kind) v (.and (occ v) (onWay v he))

/-- o1 'the highway being entered': i lies on `he`, and x overlaps a lane, roadway or shoulder
    lying on it. -/
def beingEntered (he : String) : Formula :=
  .and (iOn he)
    (orAll [overlapsOn "lane" "c" he, overlapsOn "roadway" "c" he, overlapsOn "shoulder" "c" he])

/-- The ground distance from x's body to region `v`. -/
def bodyDistance (v : String) : Term := .measure "st_region_geometry_distance" [vX, .var v]

/-- o1 'the centerline': no other centre line lying on `he` is nearer x's body than `cl`. -/
def nearestCentreLine (cl he : String) : Formula :=
  .not (.existsRegion (.lit "centre_line") "cl2"
    (.and (onWay "cl2" he) (.cmp (bodyDistance "cl2") .lt (bodyDistance cl))))

/-- The signed lateral offset (left positive) of region `v` from x. -/
def lateralOffset (v : String) : Term := .quantity "prim_region_lateral_offset" [vX, .var v] []

/-- o1 'to the right of': x's reference point lies right of the centre line `v` across its heading
    (`v` on x's left), and x's body does not reach across it: its body is clear of `v`, or twice
    the lateral offset exceeds x's full width. -/
def rightOf (v : String) : Formula :=
  .and (.cmp (lateralOffset v) .gt zeroMetres)
    (.or (.cmp (bodyDistance v) .gt zeroMetres)
      (.cmp (.add (lateralOffset v) (lateralOffset v)) .gt (.measure "kin_extent" [vX, .lit "width"])))

/-- o1: x overlaps a lane, roadway or shoulder lying on some highway i lies on. -/
def covered : Formula := .existsRegion (.lit "highway") "hc" (beingEntered "hc")

/-- o1 alone(h): i lies on highway `h`, x's footprint overlaps h's region and the region of no
    other highway i lies on. -/
def aloneOn (h : String) : Formula :=
  andAll [iOn h, occ h,
    .not (.existsRegion (.lit "highway") "ha"
      (andAll [iOn "ha", occ "ha", .not (.same (.var "ha") (.var h))]))]

/-- o1: alone holds of some highway i lies on. -/
def aloneSome : Formula := .existsRegion (.lit "highway") "hs" (aloneOn "hs")

/-- o1: at the latest observation so far at which alone held of some highway, it held of `h`. -/
def lastAlone (h : String) : Formula := .since (.not aloneSome) (aloneOn h)

/-- o1: an entry into i at which the latest highway x overlapped alone was `h`. -/
def entryFrom (h : String) : Formula := .and (.rises inI) (lastAlone h)

/-- o1 came(h): `h` is the highway x came from, read at x's latest entry into i and carried as the
    entry's declaration is carried (no later entry intervening). -/
def came (h : String) : Formula :=
  .since (.or (.not (.rises inI)) (entryFrom h)) (entryFrom h)

/-- o1 cand(he): a highway i lies on, not the one x came from, that x moves onto here: carrying a
    lane, roadway or shoulder x overlaps where x overlaps such a carrier on some highway of i,
    otherwise one whose own region x overlaps. -/
def candidate (he : String) : Formula :=
  andAll [iOn he, .not (came he),
    .implies covered (beingEntered he),
    .implies (.not covered) (occ he)]

/-- o1 side(he): defined only where a centre line lies on `he`; the centre line on it nearest x's
    body (among that highway's own) lies to x's left. -/
def side (he : String) : Formula :=
  .definedWhen (.existsRegion (.lit "centre_line") "cl0" (onWay "cl0" he))
    (.forallRegion (.lit "centre_line") "cl"
      (.implies (.and (onWay "cl" he) (nearestCentreLine "cl" he))
        (rightOf "cl")))

/-- o1: every candidate's answer is met. -/
def allSide : Formula :=
  .forallRegion (.lit "highway") "he" (.implies (candidate "he") (side "he"))

/-- o1: every candidate's answer is broken. -/
def noneSide : Formula :=
  .forallRegion (.lit "highway") "hn" (.implies (candidate "hn") (.not (side "hn")))

/-- o1: some candidate is found. -/
def someCandidate : Formula := .existsRegion (.lit "highway") "hk" (candidate "hk")

/-- Obligation: o1 (obligation): must be made so as to leave the intersection to the right of the centerline of the highway being entered.
    For every intersection the applicability selects (re-selected whole): defined only where some
    candidate is found and the candidates agree; there, every candidate's centre line lies to
    x's left. -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "i"
    (.implies selection
      (.definedWhen (.and someCandidate (.or allSide noneSide)) allSide))

def rule : Rule :=
  { id := "NRS_484B_400_2b"
    laws := ["NRS-484B-400-2b"]
    binders :=
      [ { name := "x", cls := clsX } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := ["int.turn_left"]
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_400_2b
