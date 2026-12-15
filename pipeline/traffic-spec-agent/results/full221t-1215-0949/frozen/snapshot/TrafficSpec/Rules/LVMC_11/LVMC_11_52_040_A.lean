/-
  LVMC_11_52_040_A — LVMC-11-52-040-A

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (reference): Except as otherwise provided in this Chapter
    s2 (subject): (A) No person
    s3 (trigger): shall stand or park
    s4 (subject): a vehicle
    s5 (condition): in a roadway
    s6 (obligation): other than parallel with the edge of the roadway headed in the direction of lawful traffic movement

  Elements (span → atoms, derived):
    s2: atoms ['ru.subject'], derived []
    s3: atoms [], derived ['drv.motion.standing']
    s4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s5: atoms ['rel.occupies', 'st.roadway'], derived []
    s6: atoms ['kin.heading', 'st.lane', 'st.lane_direction', 'st.on_way', 'st.highway', 'st.region_geometry', 'rel.occupies'], derived []

  Compositions (span → node, as, map):
    s1: LVMC_11_52_070 as exception map {'s': 's'}

  How each span is written:
    s1: `.not (.ruleApplies "LVMC_11_52_070" [("s","s")])` in the applicability (exception).
    s2: `ru_subject s` in the applicability.
    s3: `drv_motion_standing s` with p.halt_speed_tolerance.
    s4: `ru_aggregate s "DEF-NRS-484A-320::vehicle"` as the class of s.
    s5: some roadway r with `rel_occupies s r`.
    s6: the dot product of kin_heading (normalised, x·x + y·y) with st_lane_direction (normalised)
        is at least p.curb_parallel_heading_tolerance for every lane s occupies; and, unless s
        occupies some lane, for every roadway r s occupies, every highway h r lies on (st_on_way),
        every lane l on h whose st_region_geometry_distance from s is at most that of every lane on
        h. The record's selection is written whole; no choice beyond it was made.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_52_040_A

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pCurbParallelHeadingTolerance : Term := .param "p.curb_parallel_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle (s4), the admitted aggregate as one atom. -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s3: standing, through drv.motion.standing with p.halt_speed_tolerance. -/
def standing : Formula := .derived "drv_motion_standing" [vS] [pHaltSpeedTolerance]

/-- s5: s's footprint overlaps a roadway. -/
def inRoadway : Formula :=
  .existsRegion (.lit "roadway") "r" (.atom "rel_occupies" [vS, .var "r"] [])

/-- s1: the exception LVMC_11_52_070 (angle parking where permitted). -/
def angleParkingApplies : Formula := .ruleApplies "LVMC_11_52_070" [("s", "s")]

/-- Applicability: s2 (ru.subject), s3 (standing), s5 (in a roadway), not where s1's
    LVMC_11_52_070 applies. -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.and standing (.and inRoadway (.not angleParkingApplies)))

/-- The dot product of s's heading (normalised) with lane `l`'s designated direction (normalised). -/
def dotWith (l : String) : Term :=
  .add (.mul (.measure "kin_heading" [vS, .lit "x"]) (.measure "st_lane_direction" [.var l, .lit "x"]))
       (.mul (.measure "kin_heading" [vS, .lit "y"]) (.measure "st_lane_direction" [.var l, .lit "y"]))

/-- s6: headed along (parallel with and in) the direction of lane `l`, by one cosine bound. -/
def alongLane (l : String) : Formula := .cmp (dotWith l) .ge pCurbParallelHeadingTolerance

def dist (l : String) : Term := .measure "st_region_geometry_distance" [vS, .var l]

/-- s6, the lanes s's footprint overlaps: each carries the direction. -/
def occupiedLanes : Formula :=
  .forallRegion (.lit "lane") "l"
    (.implies (.atom "rel_occupies" [vS, .var "l"] []) (alongLane "l"))

/-- s6, where s's footprint overlaps no lane: every lane of the highway the occupied roadway lies on
    whose ground distance from s's body is least among that highway's lanes. -/
def nearestLanes : Formula :=
  .or (.existsRegion (.lit "lane") "l0" (.atom "rel_occupies" [vS, .var "l0"] []))
    (.forallRegion (.lit "roadway") "r"
      (.implies (.atom "rel_occupies" [vS, .var "r"] [])
        (.forallRegion (.lit "highway") "h"
          (.implies (.atom "st_on_way" [.var "r", .var "h"] [])
            (.forallRegion (.lit "lane") "l"
              (.implies
                (.and (.atom "st_on_way" [.var "l", .var "h"] [])
                  (.forallRegion (.lit "lane") "l2"
                    (.implies (.atom "st_on_way" [.var "l2", .var "h"] [])
                      (.cmp (dist "l") .le (dist "l2")))))
                (alongLane "l")))))))

/-- Obligation: s6 (obligation): other than parallel with the edge of the roadway headed in the
    direction of lawful traffic movement. -/
def obligation : Formula := .and occupiedLanes nearestLanes

def rule : Rule :=
  { id := "LVMC_11_52_040_A"
    laws := ["LVMC-11-52-040-A"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_52_040_A
