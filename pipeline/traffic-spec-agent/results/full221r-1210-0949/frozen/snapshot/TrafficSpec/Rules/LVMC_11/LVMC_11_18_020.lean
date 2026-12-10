/-
  LVMC_11_18_020 — LVMC-11-18-020

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    u1 (condition): The City Traffic Engineer is authorized to mark and maintain with yellow paint or road buttons crosswalks approximately twelve feet in width at intersections in the vicinity of schools where in the opinion of the City Traffic Engineer crossing the roadway by schoolchildren is unsafe.
    u2 (condition): The City Traffic Engineer, if necessary, is further authorized to mark and maintain with a distinguishing color or road buttons upon the pavement or by signs erected along the curb in a conspicuous manner, the words "School-Xing," not less than one hundred feet in advance of each crosswalk established
    u3 (boilerplate): and
    u4 (subject): it shall be unlawful for the operator of any vehicle
    u5 (obligation): to drive into a crosswalk
    u6 (condition): where there is displayed a sign with the words "School-Xing,"
    u7 (condition): when there is in the crosswalk
    u8 (condition): upon the side of the roadway on which said vehicle is coming
    u9 (condition): any person attempting to cross
    u10 (condition): the street

  Elements (span → atoms, derived):
    u4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    u5: atoms ['rel.occupies', 'st.crosswalk'], derived ['drv.position.enters_region']
    u6: atoms ['dev.zone_sign', 'dev.governs', 'st.entrance_of', 'st.lane_enters', 'st.travel_region', 'st.lane', 'rel.occupies'], derived []
    u7: atoms ['rel.occupies', 'st.crosswalk'], derived []
    u8: atoms ['rel.occupies', 'st.entrance_of', 'st.travel_region'], derived []
    u9: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived ['drv.motion.moves_along_carrier']

  How each is written:
    u4  — class of s: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    u6  — `schoolXingCarrier k`: s's footprint overlaps a carrier c (rel_occupies) whose entrance
          crosswalk k marks (st_entrance_of k c), which st.lane_enters admits as an approach (it
          enters some intersection region i: `st_lane_enters c i`, i ranging over the travel
          regions, of which an intersection is one), and which a zone sign of kind
          school_crossing governs (existsDevice zone_sign, dev_zone_sign_kind, dev_governs).
          Lanes first: c is a lane (existsRegion lane), or a carrier of another travel-region kind
          only where s occupies no lane that k marks as an entrance and that enters an
          intersection (st.lane_enters contract's guard).
    u5  — obligation: for every crosswalk k, where s enters k (drv.position.enters_region s k) and
          k is selected as in the applicability (the whole selection re-bound), no person of u7–u9
          is there.
    u7/u8/u9 — `personCrossing k`: a road user p other than s, not of the vehicle aggregate,
          whose footprint overlaps k and a travel region c' that k marks as an entrance
          (st_entrance_of k c'), and that does not move along c'
          (drv.motion.moves_along_carrier p c' with p.halt_speed_tolerance and
          p.pedestrian_along_way_tolerance).
    u10 — asm.within_city_limits in the applicability.
  Choices not dictated: none beyond the record's (no narrowings of my own).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_18_020

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianAlongWayTolerance : Term := .param "p.pedestrian_along_way_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

def vehicleAggregate : Arg := .lit "DEF-NRS-484A-320::vehicle"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, vehicleAggregate] []

/-- Carrier `c` is an approach carrier st.lane_enters admits: it enters some intersection. -/
def entersSome (c : String) : Formula :=
  .existsRegion (.lit "travel_region") (c ++ "_i")
    (.atom "st_lane_enters" [.var c, .var (c ++ "_i")] [])

/-- s occupies carrier `c`, whose entrance crosswalk `k` marks and which is an approach. -/
def approachThrough (k c : String) : Formula :=
  .and (.atom "rel_occupies" [vS, .var c] [])
    (.and (.atom "st_entrance_of" [.var k, .var c] []) (entersSome c))

/-- A School-Xing zone sign governs carrier `c`. -/
def schoolXingSigned (c : String) : Formula :=
  .existsDevice (.lit "zone_sign") "d"
    (.and (.atom "dev_zone_sign_kind" [.var "d", .lit "school_crossing"] [])
          (.atom "dev_governs" [.var "d", .var c] []))

/-- u6: s is coming on a carrier (lanes first) whose entrance `k` marks and that a
    School-Xing zone sign governs. -/
def schoolXingCarrier (k : String) : Formula :=
  .or
    (.existsRegion (.lit "lane") "c"
      (.and (approachThrough k "c") (schoolXingSigned "c")))
    (.and
      (.existsRegion (.lit "travel_region") "c"
        (.and (approachThrough k "c") (schoolXingSigned "c")))
      (.not (.existsRegion (.lit "lane") "l" (approachThrough k "l"))))

/-- u7–u9: a person other than s, no vehicle, in `k` over a carrier whose entrance `k` marks,
    not moving along that carrier. -/
def personCrossing (k : String) : Formula :=
  .existsUser "p"
    (.and (.not (.same (.var "p") vS))
      (.and (.not (.atom "ru_aggregate" [.var "p", vehicleAggregate] []))
        (.and (.atom "rel_occupies" [.var "p", .var k] [])
          (.existsRegion (.lit "travel_region") "c2"
            (.and (.atom "rel_occupies" [.var "p", .var "c2"] [])
              (.and (.atom "st_entrance_of" [.var k, .var "c2"] [])
                (.not (.derived "drv_motion_moves_along_carrier" [.var "p", .var "c2"]
                        [pHaltSpeedTolerance, pPedestrianAlongWayTolerance]))))))))

/-- Applicability: u10 (asm.within_city_limits); u6 (s coming toward a School-Xing crosswalk). -/
def applicability : Formula :=
  .and (.asm "asm.within_city_limits")
    (.existsRegion (.lit "crosswalk") "k" (schoolXingCarrier "k"))

/-- Obligation: u5 (obligation): to drive into a crosswalk — at an entry of s into such a
    crosswalk, no person is in it on s's side (u7–u9). -/
def obligation : Formula :=
  .forallRegion (.lit "crosswalk") "k"
    (.implies
      (.and (.derived "drv_position_enters_region" [vS, .var "k"] []) (schoolXingCarrier "k"))
      (.not (personCrossing "k")))

def rule : Rule :=
  { id := "LVMC_11_18_020"
    laws := ["LVMC-11-18-020"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := ["asm.within_city_limits"]
    intentions := []
    facts := []
    operationalizations := []
    residues := ["The City Traffic Engineer's power to mark school crosswalks: the prohibition reads any crosswalk at which a School-Xing sign is displayed, whatever its paint, width or the engineer's opinion; the duty is the same whether or not the crosswalk was marked so, and the sign's presence evidences its status.", "The engineer's power to display the words in advance of a crosswalk: the prohibition reads the displayed sign (u6) whatever its distance from the crosswalk or the manner of erecting it; the duty is the same whether or not these words hold."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_18_020
