/-
  NRS_484B_250_4_o2 — NRS-484B-250-4

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    b0 (boilerplate): 4. When
    subj (subject): a vehicle
    t (trigger): enters an intersection
    c1 (condition): controlled by a traffic-control signal which is installed and has its vehicular signals uncovered, but is inoperative at the time the vehicle enters the intersection
    subj2 (sibling): the driver of the vehicle
    ob1 (sibling): shall proceed as if a stop sign had been erected at each entrance to the intersection and shall stop at a clearly marked stop line or, if there is none, before entering the crosswalk on the near side of the intersection or, if there is none, at the point nearest the intersection where the driver has a view of approaching traffic on the through highway
    ca (condition): After making such a stop,
    ob2 (obligation): the driver shall proceed
    std (standard): cautiously, yielding to vehicles which have previously completed a stop or are within the intersection

  Elements (span → atoms, derived):
    subj: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    t: atoms ['rel.occupies', 'st.intersection', 'st.lane_enters', 'st.travel_region'], derived ['drv.position.enters_region']
    c1: atoms ['dev.traffic_signal', 'dev.inoperative', 'dev.governs', 'st.lane_enters', 'st.travel_region', 'st.intersection'], derived []
    ca: atoms ['rel.occupies', 'st.lane_enters', 'st.travel_region'], derived ['drv.motion.at_rest']
    ob2: atoms ['rel.occupies', 'st.intersection'], derived ['drv.position.enters_region']

  How each is written:
    subj: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    t: an intersection x (region quantifier over kind `intersection`) that s enters here
       (`drv_position_enters_region s x`), and a carrier c (kind `travel_region`) whose entrance
       end is x (`st_lane_enters c x`).
    ca, with t's "from a carrier it occupied at the observation before": `since φ ψ` with
       ψ = s occupies c and is at rest (`drv_motion_at_rest s`, p.halt_speed_tolerance), and
       φ = s occupies c or enters x. Since is ψ at some observation j up to now and φ at every
       observation after j through now; the entry is a rise of the occupancy of x, so it holds at
       the judged observation only, and φ thus requires s on c at every observation from the halt
       to the one before the entry: the halt was made on c after s came onto c (it stayed on c
       since) and before the entry, and s occupied c at the observation before.
    c1: at the entry, some traffic signal head governs x or c (`dev_governs`), and every head that
       governs x or c is inoperative (`dev_inoperative`). `dev_governs` is read only for which
       intersection is controlled, never as a position.
    ob2 + std: the obligation restates the whole selection of x and c (rule 3c) and, for every such
       x and c, states that no vehicle v other than s (`same` excludes s; `ru_aggregate`) is
       (i) within x (`rel_occupies v x`) with the centres of s and v approaching within
       p.conflict_horizon (`prim_closest_approach_within`) to a centre distance below
       p.conflict_clearance (`prim_closest_approach_distance`); or
       (ii) at rest (`drv_motion_at_rest v`), outside x, on another carrier c2 ≠ c that enters x,
       its body within p.stop_point_tolerance of x (`st_region_geometry_distance v x`), its
       current halt older than s's last halt (`Term.sinceRise` of `drv_motion_at_rest`, compared
       by `gt`).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_250_4_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

def vehicleAggregate : String := "DEF-NRS-484A-320::vehicle"

/-- A road user `who` is a vehicle. -/
def isVehicle (who : String) : Formula := .atom "ru_aggregate" [.var who, .lit vehicleAggregate] []

/-- `who` is at rest (DEF-NRS-484A-255). -/
def atRest (who : String) : Formula := .derived "drv_motion_at_rest" [.var who] [pHaltSpeedTolerance]

/-- `who` occupies region `r`. -/
def occupies (who r : String) : Formula := .atom "rel_occupies" [.var who, .var r] []

/-- s enters region `x` at the observation. -/
def entersX (x : String) : Formula := .derived "drv_position_enters_region" [vS, .var x] []

/-- Carrier `c` enters intersection `x`. -/
def laneEnters (c x : String) : Formula := .atom "st_lane_enters" [.var c, .var x] []

/-- Device `d` governs `x` or `c`. -/
def governsXorC (x c : String) : Formula :=
  .or (.atom "dev_governs" [.var "d", .var x] []) (.atom "dev_governs" [.var "d", .var c] [])

/-- c1: some traffic signal head governs x or c, and every such head is inoperative. -/
def darkSignal (x c : String) : Formula :=
  .and (.existsDevice (.lit "traffic_signal") "d" (governsXorC x c))
       (.forallDevice (.lit "traffic_signal") "d"
          (.implies (governsXorC x c) (.atom "dev_inoperative" [.var "d"] [])))

/-- ca: s was at rest on c at some observation after it came onto c, and stayed on c through the
    observation before the entry. -/
def stoppedOnC (x c : String) : Formula :=
  .since (.or (occupies "s" c) (entersX x)) (.and (occupies "s" c) (atRest "s"))

/-- The whole selection of the intersection x and the approach carrier c. -/
def selection (x c : String) : Formula :=
  .and (entersX x)
    (.and (laneEnters c x)
      (.and (stoppedOnC x c) (darkSignal x c)))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := isVehicle "s"

/-- Applicability: t (trigger): enters an intersection; c1 (condition): controlled by a traffic-control signal which is installed and has its vehicular signals uncovered, but is inoperative at the time the vehicle enters the intersection; ca (condition): After making such a stop, -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.existsRegion (.lit "travel_region") "c" (selection "x" "c"))

/-- std (i): v is within x and the centres of s and v approach to a serious conflict. -/
def withinConflict (x : String) : Formula :=
  .and (occupies "v" x)
    (.and (.derived "prim_closest_approach_within" [vS, .var "v"] [pConflictHorizon])
      (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "v"] [pConflictHorizon]) .lt
        pConflictClearance))

/-- std (ii): v completed its stop before s did and still waits at another entrance of x. -/
def stoppedEarlier (x c : String) : Formula :=
  .and (atRest "v")
    (.and (.not (occupies "v" x))
      (.and (.existsRegion (.lit "travel_region") "c2"
              (.and (occupies "v" "c2") (.and (.not (.same (.var "c2") (.var c))) (laneEnters "c2" x))))
        (.and (.cmp (.measure "st_region_geometry_distance" [.var "v", .var x]) .le pStopPointTolerance)
          (.cmp (.sinceRise (atRest "v")) .gt (.sinceRise (atRest "s"))))))

/-- A vehicle v other than s to which the entry fails to yield. -/
def notYieldedTo (x c : String) : Formula :=
  .existsUser "v"
    (.and (.not (.same (.var "v") vS))
      (.and (isVehicle "v")
        (.or (withinConflict x) (stoppedEarlier x c))))

/-- Obligation: ob2 (obligation): the driver shall proceed; std (standard): cautiously, yielding to vehicles which have previously completed a stop or are within the intersection -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.forallRegion (.lit "travel_region") "c"
      (.implies (selection "x" "c") (.not (notYieldedTo "x" "c"))))

def rule : Rule :=
  { id := "NRS_484B_250_4_o2"
    laws := ["NRS-484B-250-4"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "proceed cautiously, yielding to vehicles which have previously completed a stop or are within the intersection"
          concepts := ["drv.motion.at_rest", "prim.closest_approach_distance", "prim.closest_approach_within", "rel.occupies", "st.intersection", "st.lane_enters", "st.region_geometry", "st.travel_region"]
          params := ["p.conflict_clearance", "p.conflict_horizon", "p.stop_point_tolerance", "p.halt_speed_tolerance"]
          convention := "Vehicles within the intersection: the traffic-conflict technique; the subject's entry yields to such a vehicle unless, under constant velocities, their centres do not approach within p.conflict_horizon (prim.closest_approach_within) or the centre distance at closest approach is not below p.conflict_clearance (prim.closest_approach_distance), so caution is read as entering without a serious conflict with a vehicle already in the intersection. Vehicles that have previously completed a stop: the first-come-first-served order of all-way stop control; a vehicle at rest (drv.motion.at_rest) on another carrier entering the intersection, outside it and within p.stop_point_tolerance of it (st.region_geometry), whose current halt began before the subject's last halt began (the time since each halt began, Term.sinceRise of drv.motion.at_rest), is due to go first."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_250_4_o2
