/-
  LVMC_11_18_030_B — LVMC-11-18-030-B

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    b0 (boilerplate): (B)
    b1 (condition): Where such traffic lanes have been marked
    b2 (subject): it shall be unlawful for the operator of any vehicle
    b3 (obligation): to fail or refuse to keep such vehicle within the boundaries of any such lane
    b4 (exception): except when lawfully
    b5 (exception): passing another vehicle
    b6 (exception): or preparatory to making a
    b7 (exception): lawful turning movement.

  Elements (span → atoms, derived):
    b1: atoms ['st.lane', 'st.lane_marking', 'prim.region_lateral_offset'], derived []
    b2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    b3: atoms ['st.lane', 'st.shoulder', 'rel.occupies', 'st.lane_connectivity'], derived ['drv.position.lateral_intrusion']
    b5: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived ['drv.interaction.passes_alongside']

  How each span is written:
    b1: a side of lane L is painted where st.lane_marking of L on that side has type broken, solid,
      double_solid, solid_broken or dotted (one disjunct per spelling; curb and none are not
      painted). Applicability: some lane L that s overlaps (rel.occupies) has a painted left or
      right side. In the obligation, region M lies toward a painted side of L where L's left side
      is painted and prim.region_lateral_offset(s, M) >= 0, or L's right side is painted and the
      offset is <= 0 (a zero offset on both sides).
    b2: class of s, the admitted aggregate DEF-NRS-484A-320::vehicle (ru_aggregate).
    b3: some lane L that s overlaps such that every lane M other than L of which neither of L and M
      leads into the other (st.lane_connectivity false in both orders), and every shoulder M other
      than L, lying toward a painted side of L, has drv.position.lateral_intrusion(s, M) at most
      p.lane_intrusion_tolerance. The lane L is chosen anew in the obligation (rel.occupies of s,
      the record's "there is a lane L s overlaps"); it is not the applicability's L.
    b4/b7 (meets_duty): lawful(every, s), conjoined to each limb of the exception.
    b5 (meets_duty): some road user v other than s, a vehicle (ru_aggregate), with
      drv.interaction.passes_alongside(s, v; p.following_heading_tolerance, p.halt_speed_tolerance)
      at some observation within p.pass_manoeuvre_time behind (onceWithin, which reaches the
      judged observation) or ahead (within): the quantifier over v is read at that observation.
    b6 (meets_duty): the declared intention int.turn of s at some lane s overlaps, read at the
      judged observation.
    The exceptions are joined beside the duty: duty, or ((b5 or b6) and lawful(every, s)).
  No narrowing is declared: every choice above is the record's own wording.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_18_030_B

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pLaneIntrusionTolerance : Term := .param "p.lane_intrusion_tolerance"
def pPassManoeuvreTime : Term := .param "p.pass_manoeuvre_time"

def zeroMetres : Term := .lit Q.zero .metre

/-- The admitted aggregate of the node's claims (b2, b5). -/
def aggVehicle : String := "DEF-NRS-484A-320::vehicle"

/-- A road user of the vehicle aggregate. -/
def vehicle (u : String) : Formula := .atom "ru_aggregate" [.var u, .lit aggVehicle] []

/-- Footprint overlap (rel.occupies). -/
def occ (u r : String) : Formula := .atom "rel_occupies" [.var u, .var r] []

/-- Lane `a` leads into lane `b` (st.lane_connectivity). -/
def conn (a b : String) : Formula := .atom "st_lane_connectivity" [.var a, .var b] []

/-- b1: the side `side` of lane `l` is a painted line (st.lane_marking of type broken, solid,
    double_solid, solid_broken or dotted). -/
def painted (l side : String) : Formula :=
  let mk (t : String) : Formula := .atom "st_lane_marking" [.var l, .lit side, .lit t] []
  .or (mk "broken") (.or (mk "solid") (.or (mk "double_solid") (.or (mk "solid_broken") (mk "dotted"))))

/-- prim.region_lateral_offset(s, m): signed lateral offset of region `m` from s (left positive). -/
def offset (m : String) : Term := .quantity "prim_region_lateral_offset" [vS, .var m] []

/-- b1/b3: region `m` lies toward a painted side of lane `l`: `l`'s left side painted and the
    offset non-negative, or its right side painted and the offset non-positive. -/
def towardPainted (l m : String) : Formula :=
  .or (.and (painted l "left") (.cmp (offset m) .ge zeroMetres))
      (.and (painted l "right") (.cmp (offset m) .le zeroMetres))

/-- b3: s's body reaches across the boundary of region `m` by at most p.lane_intrusion_tolerance
    (drv.position.lateral_intrusion). -/
def keepsOut (m : String) : Formula :=
  .cmp (.quantity "drv_position_lateral_intrusion" [vS, .var m] []) .le pLaneIntrusionTolerance

/-- b3: s keeps within the boundaries of lane `l`: every lane beside it (other than `l`, neither
    leading into the other) and every shoulder, lying toward a painted side of `l`, is kept out of. -/
def withinLane (l : String) : Formula :=
  .and
    (.forallRegion (.lit "lane") "m"
      (.implies
        (.and (.not (.same (.var "m") (.var l)))
          (.and (.not (conn l "m")) (.and (.not (conn "m" l)) (towardPainted l "m"))))
        (keepsOut "m")))
    (.forallRegion (.lit "shoulder") "h"
      (.implies (.and (.not (.same (.var "h") (.var l))) (towardPainted l "h"))
        (keepsOut "h")))

/-- b3: the duty — some lane s overlaps within whose boundaries s keeps. -/
def duty : Formula :=
  .existsRegion (.lit "lane") "l" (.and (occ "s" "l") (withinLane "l"))

/-- b5: s passes some other vehicle at this observation. -/
def passingNow : Formula :=
  .existsUser "v"
    (.and (.not (.same (.var "v") vS))
      (.and (vehicle "v")
        (.derived "drv_interaction_passes_alongside" [vS, .var "v"]
          [pFollowingHeadingTolerance, pHaltSpeedTolerance])))

/-- b5: s passes another vehicle at an observation within p.pass_manoeuvre_time behind or ahead. -/
def passing : Formula :=
  .or (.onceWithin .time pPassManoeuvreTime "s" passingNow)
      (.within .time pPassManoeuvreTime "s" passingNow)

/-- b6: the source declares int.turn for s at a lane s overlaps. -/
def preparingTurn : Formula :=
  .existsRegion (.lit "lane") "lt" (.and (occ "s" "lt") (.intent "int.turn" vS (.var "lt")))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := vehicle "s"

/-- Applicability: b1 (condition): Where such traffic lanes have been marked -/
def applicability : Formula :=
  .existsRegion (.lit "lane") "la"
    (.and (occ "s" "la") (.or (painted "la" "left") (painted "la" "right")))

/-- Obligation: b3 (obligation): to fail or refuse to keep such vehicle within the boundaries of any such lane; b4 (exception, meets_duty: beside the duty): except when lawfully; b5 (exception, meets_duty: beside the duty): passing another vehicle; b6 (exception, meets_duty: beside the duty): or preparatory to making a; b7 (exception, meets_duty: beside the duty): lawful turning movement. -/
def obligation : Formula :=
  .or duty
    (.or (.and passing (.lawful .every "s"))
         (.and preparingTurn (.lawful .every "s")))

def rule : Rule :=
  { id := "LVMC_11_18_030_B"
    laws := ["LVMC-11-18-030-B"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := ["int.turn"]
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_18_030_B
