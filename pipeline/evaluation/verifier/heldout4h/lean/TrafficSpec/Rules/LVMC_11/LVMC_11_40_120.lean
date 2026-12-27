/-
  LVMC_11_40_120 — LVMC-11-40-120

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): Whenever a
    s2 (standard): usable
    s3 (condition): path for bicycles, electric bicycles, or electric scooters has been provided
    s4 (condition): adjacent to a roadway
    s5 (subject): riders of bicycles, electric bicycles, and electric scooters
    s6 (obligation): shall use such path and shall not use the roadway

  Elements (span → atoms, derived):
    s3: atoms ['st.bicycle_lane_or_path'], derived []
    s4: atoms ['st.on_way', 'st.highway', 'st.roadway'], derived []
    s5: atoms ['ru.aggregate=DEF-NRS-484A-025::bicycle', 'ru.aggregate=DEF-LVMC-11-02-082::electric_bicycle', 'ru.aggregate=DEF-LVMC-11-02-083::electric_scooter'], derived []
    s6: atoms ['rel.occupies', 'st.roadway', 'st.bicycle_lane_or_path', 'st.intersection'], derived ['drv.motion.at_rest']

  How each is written:
    s5: the class of `s` is the disjunction of `ru_aggregate` over the three admitted ids; the
        riding is `not drv_motion_at_rest s` (p.halt_speed_tolerance), in the applicability.
    s6 ("shall not use the roadway"): `s` occupies some roadway `r` (rel_occupies) and no
        intersection (no intersection region it occupies).
    s4: `r` lies on a highway `h` (st_on_way r h); s3: a bicycle lane or path `b` lies on that
        same `h` (st_on_way b h).
    s2 (usable, the operationalization): `usable b` = the ground distance from `s`'s body to `b`
        (st_region_geometry_distance) is at most p.bicycle_path_reach; no temporary traffic
        control device and no regulatory sign of code closed_to_traffic,
        bicycle_ebike_escooter_prohibited, or (for a bicycle subject) bicycles_prohibited governs
        `b` (dev_governs) with its conditions holding for `s` (prim_conditions_hold); and not
        drv_motion_moves_against_carrier s b (p.halt_speed_tolerance,
        p.following_heading_tolerance).
        Choice the text left open: "with its conditions holding" is read of both the temporary
        traffic control device and the regulatory sign, as the record's sentence joins them
        under one "governs ... with its conditions holding".
    s6 ("shall use such path"): the obligation restates the applicability's whole selection
        (an occupied roadway `r`, its highway `h`, a usable bicycle lane or path `b` on `h`) and
        requires `s` to occupy `b` (rel_occupies s b).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_40_120

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pBicyclePathReach : Term := .param "p.bicycle_path_reach"
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

def aggBicycle : String := "DEF-NRS-484A-025::bicycle"
def aggEBicycle : String := "DEF-LVMC-11-02-082::electric_bicycle"
def aggEScooter : String := "DEF-LVMC-11-02-083::electric_scooter"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-025::bicycle, ru.aggregate=DEF-LVMC-11-02-082::electric_bicycle, ru.aggregate=DEF-LVMC-11-02-083::electric_scooter -/
def clsS : Formula :=
  .or (.atom "ru_aggregate" [vS, .lit aggBicycle] [])
    (.or (.atom "ru_aggregate" [vS, .lit aggEBicycle] [])
      (.atom "ru_aggregate" [vS, .lit aggEScooter] []))

/-- The subject rides: not at rest (s5, s6). -/
def riding : Formula := .not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])

/-- A regulatory sign's code closes the path to the subject. -/
def closingCode (d : String) : Formula :=
  .or (.atom "dev_regulatory_sign_code" [.var d, .lit "closed_to_traffic"] [])
    (.or (.atom "dev_regulatory_sign_code" [.var d, .lit "bicycle_ebike_escooter_prohibited"] [])
      (.and (.atom "ru_aggregate" [vS, .lit aggBicycle] [])
        (.atom "dev_regulatory_sign_code" [.var d, .lit "bicycles_prohibited"] [])))

/-- s2 (usable): path `b` is at hand, open to the subject, and not ridden against its direction. -/
def usable (b : String) : Formula :=
  .and (.cmp (.measure "st_region_geometry_distance" [vS, .var b]) .le pBicyclePathReach)
    (.and
      (.not (.existsDevice (.lit "temporary_traffic_control") "dTtc"
        (.and (.atom "dev_governs" [.var "dTtc", .var b] [])
          (.derived "prim_conditions_hold" [.var "dTtc", vS] []))))
      (.and
        (.not (.existsDevice (.lit "regulatory_sign") "dSign"
          (.and (.atom "dev_governs" [.var "dSign", .var b] [])
            (.and (closingCode "dSign")
              (.derived "prim_conditions_hold" [.var "dSign", vS] [])))))
        (.not (.derived "drv_motion_moves_against_carrier" [vS, .var b]
          [pHaltSpeedTolerance, pFollowingHeadingTolerance]))))

/-- The selection: an occupied roadway `r` on a highway `h` that also carries a bicycle lane or
    path `b` of which `extra b` holds. -/
def selection (extra : String → Formula) : Formula :=
  .existsRegion (.lit "roadway") "r"
    (.and (.atom "rel_occupies" [vS, .var "r"] [])
      (.existsRegion (.lit "highway") "h"
        (.and (.atom "st_on_way" [.var "r", .var "h"] [])
          (.existsRegion (.lit "bicycle_lane_or_path") "b"
            (.and (.atom "st_on_way" [.var "b", .var "h"] [])
              (extra "b"))))))

/-- Not within an intersection (s6). -/
def outsideIntersection : Formula :=
  .not (.existsRegion (.lit "intersection") "i" (.atom "rel_occupies" [vS, .var "i"] []))

/-- Applicability: s3 (condition): path for bicycles, electric bicycles, or electric scooters has been provided; s4 (condition): adjacent to a roadway -/
def applicability : Formula :=
  .and riding (.and outsideIntersection (selection usable))

/-- Obligation: s2 (standard): usable; s6 (obligation): shall use such path and shall not use the roadway -/
def obligation : Formula :=
  selection fun b => .and (usable b) (.atom "rel_occupies" [vS, .var b] [])

def rule : Rule :=
  { id := "LVMC_11_40_120"
    laws := ["LVMC-11-40-120"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "usable"
          concepts := ["dev.governs", "dev.regulatory_sign", "dev.temporary_traffic_control", "drv.motion.moves_against_carrier", "prim.conditions_hold", "st.region_geometry"]
          params := ["p.bicycle_path_reach", "p.halt_speed_tolerance", "p.following_heading_tolerance"]
          convention := "a bicycle path is usable by a rider on the roadway where it is at hand, its ground distance from the rider's body (st.region_geometry) within the cross-section reach of a parking lane, a buffer and a path width (p.bicycle_path_reach); it is open to the rider, no temporary traffic control device and no regulatory sign of code closed_to_traffic, bicycle_ebike_escooter_prohibited, or (for a bicycle) bicycles_prohibited governing it (dev.governs) with its conditions holding (prim.conditions_hold); and riding it would not be against its designated direction (drv.motion.moves_against_carrier with p.halt_speed_tolerance and alignment tolerance p.following_heading_tolerance)"
          surrogate := false } ]
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_40_120
