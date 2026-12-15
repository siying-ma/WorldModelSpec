/-
  LVMC_11_40_080 — LVMC-11-40-080

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    q1 (trigger): Whenever authorized signs are erected
    q2 (trigger): indicating that no right turn, left turn or U-turn is permitted
    q3 (subject): it shall be unlawful for any person operating a bicycle, electric bicycle, or electric scooter
    q4 (obligation): to disobey the direction of any such sign

  Elements (span → atoms, derived):
    q1: atoms ['dev.governs', 'prim.conditions_hold', 'rel.occupies', 'st.intersection', 'st.lane_enters', 'st.travel_region', 'st.lane'], derived ['drv.position.enters_region']
    q2: atoms ['dev.regulatory_sign'], derived []
    q3: atoms ['ru.aggregate=DEF-NRS-484A-025::bicycle', 'ru.aggregate=DEF-LVMC-11-02-082::electric_bicycle', 'ru.aggregate=DEF-LVMC-11-02-083::electric_scooter'], derived []
    q4: atoms ['rel.occupies', 'st.intersection', 'kin.yaw_rate'], derived ['drv.motion.heading_change_since_entry', 'drv.motion.turns_to_opposite_direction']

  How each span is written:
    q3: the class of `s` is the disjunction of the three admitted aggregates (`ru_aggregate`).
    q1+q2, case (i) (`selI`): an intersection `x` (existsRegion "intersection") that `s` occupies
      now and has occupied at every observation since an observation j at which `s` entered it
      (`drv_position_enters_region`; `Formula.since`), where at j a regulatory sign `d`
      (existsDevice "regulatory_sign") governs the carrier `s` entered through, or governs `x`
      itself, and `d`'s conditions hold for `s` (`prim_conditions_hold`). The carrier is taken
      lanes first (`carrierGov`): a lane `s` occupies that enters `x` (`st_lane_enters`), or a
      travel region of another kind that enters `x` while no lane `s` occupies enters it. The
      applicability adds that `d`'s code is no_right_turn, no_left_turn or no_u_turn (q2).
    q1+q2, case (ii) (`caseII`): the occasion of the U-turn, read `some_moment`, written
      `onceWithin .time p.u_turn_window s (U ∧ φ)`: φ a no_u_turn regulatory sign governing a
      travel region `s` occupies, its conditions holding for `s`; U the under-way element.
    U (occasion under_way, kin.yaw_rate): the yaw rate magnitude of `s` above
      p.yaw_rate_resolution at the observation (`underWay`). Declared as a narrowing on q4: an
      observation of a halt between the movements of a turn made in several movements is not read
      as under way.
    q4 (obligation): for every intersection `x` and sign `d` the case (i) selection picks again
      (rule 3c: the whole selection is restated), by `d`'s code: no_right_turn — the heading change
      of `s` since its entry into `x` (`drv_motion_heading_change_since_entry`, step
      p.heading_since_step_carla_scene_graph) above minus p.turn_heading_min; no_left_turn — below
      p.turn_heading_min; no_u_turn — `s` has not turned to the opposite direction
      (`drv_motion_turns_to_opposite_direction`, window p.u_turn_window, reversal
      p.u_turn_heading_min). Where case (ii) holds (restated whole), `s` has not turned to the
      opposite direction. The negated concept is false exactly at its recognition and while it
      holds, which is where the record judges it.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_40_080

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHeadingSinceStepCarlaSceneGraph : Term := .param "p.heading_since_step_carla_scene_graph"
def pTurnHeadingMin : Term := .param "p.turn_heading_min"
def pUTurnHeadingMin : Term := .param "p.u_turn_heading_min"
def pUTurnWindow : Term := .param "p.u_turn_window"
def pYawRateResolution : Term := .param "p.yaw_rate_resolution"

def zeroMetres : Term := .lit Q.zero .metre

/-- `s`'s footprint overlaps region `r` (rel.occupies). -/
def occ (r : String) : Formula := .atom "rel_occupies" [vS, .var r] []

/-- Sign `d` governs region `r` (dev.governs). -/
def gov (r : String) : Formula := .atom "dev_governs" [.var "d", .var r] []

/-- Carrier `c` enters intersection `x` (st.lane_enters). -/
def entersX (c : String) : Formula := .atom "st_lane_enters" [.var c, .var "x"] []

/-- Sign `d`'s code (dev.regulatory_sign code). -/
def code (k : String) : Formula := .atom "dev_regulatory_sign_code" [.var "d", .lit k] []

/-- `d`'s posted conditions hold for `s` (prim.conditions_hold). -/
def condHold : Formula := .derived "prim_conditions_hold" [.var "d", vS] []

/-- `s` enters `x` at the observation (drv.position.enters_region). -/
def entryX : Formula := .derived "drv_position_enters_region" [vS, .var "x"] []

/-- Sign `d` governs the carrier through which `s` is entering `x` (lanes first), or `x` itself. -/
def carrierGov : Formula :=
  .or (.existsRegion (.lit "lane") "c" (.and (occ "c") (.and (entersX "c") (gov "c"))))
    (.or (.existsRegion (.lit "travel_region") "c"
          (.and (occ "c") (.and (entersX "c") (.and (gov "c")
            (.not (.existsRegion (.lit "lane") "l" (.and (occ "l") (entersX "l"))))))))
      (gov "x"))

/-- Case (i) selection of `x` and `d`: `s` in `x` at every observation since it entered `x` at an
    observation where `d` governed its carrier (or `x`) and `d`'s conditions held for it. -/
def selI : Formula :=
  .and (occ "x") (.since (occ "x") (.and entryX (.and carrierGov condHold)))

/-- q2: a no-turn code. -/
def noTurnCode : Formula :=
  .or (code "no_right_turn") (.or (code "no_left_turn") (code "no_u_turn"))

/-- Case (i). -/
def caseI : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.existsDevice (.lit "regulatory_sign") "d" (.and noTurnCode selI))

/-- The occasion's under-way element: `s`'s heading changing (yaw rate magnitude above the
    resolution). -/
def underWay : Formula :=
  .cmp (.abs (.measure "kin_yaw_rate" [vS])) .gt pYawRateResolution

/-- A no_u_turn sign whose conditions hold for `s` governs a travel region `s` overlaps. -/
def uTurnSign : Formula :=
  .existsDevice (.lit "regulatory_sign") "d"
    (.and (code "no_u_turn")
      (.and (.existsRegion (.lit "travel_region") "r" (.and (occ "r") (gov "r"))) condHold))

/-- Case (ii): the sign's region overlapped at some observation while the U-turn is under way. -/
def caseII : Formula :=
  .onceWithin .time pUTurnWindow "s" (.and underWay uTurnSign)

/-- The heading change of `s` since its entry into `x`. -/
def headingSinceEntry : Term :=
  .quantity "drv_motion_heading_change_since_entry" [vS, .var "x"] [pHeadingSinceStepCarlaSceneGraph]

/-- `s` has turned to the opposite direction. -/
def turnsOpposite : Formula :=
  .derived "drv_motion_turns_to_opposite_direction" [vS] [pUTurnWindow, pUTurnHeadingMin]

/-- The direction of sign `d` at `x`, by its code. -/
def signDirection : Formula :=
  .and (.implies (code "no_right_turn") (.cmp headingSinceEntry .gt (.neg pTurnHeadingMin)))
    (.and (.implies (code "no_left_turn") (.cmp headingSinceEntry .lt pTurnHeadingMin))
      (.implies (code "no_u_turn") (.not turnsOpposite)))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-025::bicycle, ru.aggregate=DEF-LVMC-11-02-082::electric_bicycle, ru.aggregate=DEF-LVMC-11-02-083::electric_scooter -/
def clsS : Formula :=
  .or (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-025::bicycle"] [])
    (.or (.atom "ru_aggregate" [vS, .lit "DEF-LVMC-11-02-082::electric_bicycle"] [])
      (.atom "ru_aggregate" [vS, .lit "DEF-LVMC-11-02-083::electric_scooter"] []))

/-- Applicability: q1 (trigger): Whenever authorized signs are erected; q2 (trigger): indicating that no right turn, left turn or U-turn is permitted -/
def applicability : Formula := .or caseI caseII

/-- Obligation: q4 (obligation): to disobey the direction of any such sign -/
def obligation : Formula :=
  .and
    (.forallRegion (.lit "intersection") "x"
      (.forallDevice (.lit "regulatory_sign") "d" (.implies selI signDirection)))
    (.implies caseII (.not turnsOpposite))

def rule : Rule :=
  { id := "LVMC_11_40_080"
    laws := ["LVMC-11-40-080"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.deviceInstruction]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings :=
      [ { span := "q4"
          why := "The U-turn's under-way stretch is read at the observations at which s's yaw rate magnitude is above p.yaw_rate_resolution: an observation of a halt between the movements of a turn made in several movements, at which s occupies the governed region, is not read as inside the turn."
          kind := "reading" } ]
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_40_080
