/-
  NRS_484B_310_2 — NRS-484B-310-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    b1 (condition): Whenever an illuminated flashing red or yellow signal is used in conjunction with an official traffic-control device
    b2 (subject): it shall require obedience by vehicular traffic as follows:
    b3 (boilerplate): 2.
    b4 (condition): When a yellow lens is illuminated with rapid intermittent flashes
    b5 (subject): drivers of vehicles
    b6 (obligation): may proceed past such signal and through the intersection or other hazardous location
    b7 (standard): only with caution

  Elements (span → atoms, derived):
    b1: atoms ['dev.traffic_signal', 'dev.governs', 'st.travel_region'], derived []
    b2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived []
    b4: atoms ['dev.traffic_signal', 'dev.governs', 'st.lane_enters', 'st.lane', 'st.travel_region', 'rel.occupies'], derived []
    b5: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    b6: atoms ['rel.occupies', 'st.intersection', 'st.travel_region', 'st.lane_enters'], derived []

  How each span is written.
    b2, b5 — the class of `s`: `ru_aggregate s DEF-NRS-484A-320::vehicle` and
      `ru_aggregate s DEF-NRS-484A-285::traffic`, both as aggregates.
    b1, b4 — "a flashing yellow head used with an official device": a device of kind
      `traffic_signal` (existsDevice, dev.traffic_signal) showing `flashing_yellow`
      (`dev_traffic_signal_shows`) that governs (`dev_governs`) a region tied to `s`.
      The device is anchored through the governed region, itself anchored by `rel_occupies`.
    b4, b6 — two limbs, as the record's applicability states:
      (i) through the intersection: `s` overlaps an intersection `x` (`rel_occupies`,
          existsRegion `intersection`) and `since` an observation at which it occupied an approach
          carrier `c` entering `x` (`st_lane_enters c x`) governed by a flashing-yellow head, it has
          overlapped `x` at every observation. The approach carrier is taken as the st.lane_enters
          contract prescribes: a lane (existsRegion `lane`) entering `x`, or a travel region
          (existsRegion `travel_region`) entering `x` while no lane `s` occupies enters `x`. A
          carrier of the travel-region branch is no intersection (the contract's carriers are lanes,
          roadways, shoulders and bicycle lanes or paths): an intersection carries no entrance
          record, and the branch would otherwise read it.
      (ii) other hazardous location: `s` overlaps a travel region `r` that is no intersection
          (no intersection `y` that `s` occupies is the same region as `r`) and that a
          flashing-yellow head governs directly.
    b7 — the record's surrogate, verbatim: for every road user `u` of the traffic aggregate other
      than `s`, not (`prim_closest_approach_within s u horizon` and
      `prim_closest_approach_distance s u horizon < clearance`); or `s` at rest
      (`drv_motion_at_rest s halt_speed_tolerance`); or `kin_accel_longitudinal s ≤ −deceleration`.

  No choice beyond the record's own was made: no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_310_2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pConflictResponseDeceleration : Term := .param "p.conflict_response_deceleration"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

def aggVehicle : String := "DEF-NRS-484A-320::vehicle"
def aggTraffic : String := "DEF-NRS-484A-285::traffic"

/-- `s` occupies region `r`. -/
def occ (r : String) : Formula := .atom "rel_occupies" [vS, .var r] []

/-- Region `r` is governed by a traffic signal head showing flashing yellow (b1, b4). -/
def flashingYellowGoverns (r : String) : Formula :=
  .existsDevice (.lit "traffic_signal") "d"
    (.and (.atom "dev_traffic_signal_shows" [.var "d", .lit "flashing_yellow"] [])
          (.atom "dev_governs" [.var "d", .var r] []))

/-- Region `r`, occupied by `s`, is no intersection that `s` occupies. -/
def notIntersection (r : String) (y : String) : Formula :=
  .not (.existsRegion (.lit "intersection") y (.and (occ y) (.same (.var y) (.var r))))

/-- `s` occupies an approach carrier entering intersection `x`, governed by a flashing yellow
    head (b4): a lane entering `x`, or a travel region of another kind entering `x` while no lane
    `s` occupies enters `x` (st.lane_enters). -/
def approach (x : String) : Formula :=
  .or
    (.existsRegion (.lit "lane") "c"
      (.and (occ "c")
        (.and (.atom "st_lane_enters" [.var "c", .var x] [])
              (flashingYellowGoverns "c"))))
    (.existsRegion (.lit "travel_region") "c"
      (.and (occ "c")
        (.and (notIntersection "c" "y")
          (.and (.atom "st_lane_enters" [.var "c", .var x] [])
            (.and (flashingYellowGoverns "c")
                  (.not (.existsRegion (.lit "lane") "l"
                    (.and (occ "l") (.atom "st_lane_enters" [.var "l", .var x] [])))))))))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle, ru.aggregate=DEF-NRS-484A-285::traffic -/
def clsS : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit aggVehicle] [])
       (.atom "ru_aggregate" [vS, .lit aggTraffic] [])

/-- Applicability: b1 (condition): Whenever an illuminated flashing red or yellow signal is used in conjunction with an official traffic-control device; b4 (condition): When a yellow lens is illuminated with rapid intermittent flashes -/
def applicability : Formula :=
  .or
    -- (i) through the intersection entered from a governed approach carrier
    (.existsRegion (.lit "intersection") "x"
      (.and (occ "x") (.since (occ "x") (approach "x"))))
    -- (ii) another hazardous location: a travel region, no intersection, governed directly
    (.existsRegion (.lit "travel_region") "r"
      (.and (occ "r")
        (.and (notIntersection "r" "z") (flashingYellowGoverns "r"))))

/-- A serious conflict between `s` and road user `u` (b7). -/
def conflict : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, .var "u"] [pConflictHorizon])
       (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "u"] [pConflictHorizon])
             .lt pConflictClearance)

/-- Obligation: b6 (obligation): may proceed past such signal and through the intersection or other hazardous location; b7 (standard): only with caution -/
def obligation : Formula :=
  .or
    (.forallUser "u"
      (.implies
        (.and (.atom "ru_aggregate" [.var "u", .lit aggTraffic] [])
              (.not (.same (.var "u") vS)))
        (.not conflict)))
    (.or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
         (.cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pConflictResponseDeceleration)))

def rule : Rule :=
  { id := "NRS_484B_310_2"
    laws := ["NRS-484B-310-2"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "only with caution"
          concepts := ["drv.motion.at_rest", "kin.accel_longitudinal", "prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.conflict_horizon", "p.conflict_clearance", "p.conflict_response_deceleration", "p.halt_speed_tolerance"]
          convention := "traffic-conflict technique: a road user of the traffic aggregate approaching s within the conflict horizon to a closest-approach centre distance below the conflict clearance is a serious conflict; s proceeds with caution where no such conflict arises while it moves through, or where it answers one by decelerating at least the conflict response deceleration or by being at rest"
          surrogate := true } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := true
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_310_2
