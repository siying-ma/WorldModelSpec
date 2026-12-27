/-
  LVMC_11_42_030 — LVMC-11-42-030

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    r1 (condition): The City
    r2 (condition): Traffic Engineer is authorized to determine and designate
    r3 (condition): streets, or specific lanes thereon
    r4 (condition): upon which vehicular traffic shall proceed in one direction during one period and the opposite direction during another period of the day
    r5 (condition): and may also erect signs temporarily designating lanes to be used by traffic moving in any particular direction
    r6 (condition): regardless of the centerline of the roadway
    r7 (subject): It shall be unlawful for any person to operate any vehicle
    r8 (obligation): in violation of such markings, signs, barriers, or other devices
    r9 (condition): so placed in accordance with this Section

  Elements (span → atoms, derived):
    r2: atoms ['dev.governs', 'dev.regulatory_sign', 'dev.lane_control_signal', 'dev.temporary_traffic_control'], derived []
    r3: atoms ['st.lane', 'st.highway', 'st.on_way', 'rel.occupies'], derived []
    r4: atoms ['st.lane_direction', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived []
    r5: atoms ['dev.regulatory_sign', 'dev.governs', 'st.lane', 'st.lane_direction', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived []
    r7: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived []
    r8: atoms ['st.lane', 'st.lane_direction', 'rel.occupies', 'dev.governs', 'dev.regulatory_sign', 'dev.lane_control_signal', 'dev.temporary_traffic_control'], derived ['drv.motion.moves_against_carrier']
    r9: atoms ['dev.governs'], derived []

  How each is written:
    r1: the declared assumption `asm.within_city_limits` (the city-limits part of "street").
    r7: the subject's class is `ru_aggregate s DEF-NRS-484A-320::vehicle`; its membership of
        traffic (`ru_aggregate s DEF-NRS-484A-285::traffic`) is conjoined in the applicability.
    r2, r5, r9: `designatingDevice l` — some device governing lane l (`dev_governs d l`) that is a
        regulatory sign of code lane_use_arrow (`existsDevice regulatory_sign` with
        `dev_regulatory_sign_code d lane_use_arrow`), a lane control signal (`existsDevice
        lane_control_signal`) or a temporary traffic control device (`existsDevice
        temporary_traffic_control`). Its presence is the status reading the record declares.
    r3: `designated l` — l is a lane (`existsRegion lane` / `forallRegion lane`) lying on some
        highway h (`existsRegion highway h`, `st_on_way l h`), with a designating device; the
        subject's lane is anchored by `rel_occupies s l`.
    r4, r8: on every designated lane the subject occupies, not
        `drv_motion_moves_against_carrier s l` (speed_tolerance p.halt_speed_tolerance,
        alignment_tolerance p.following_heading_tolerance); the concept reads the lane's designated
        direction at the observation (st.lane_direction) and the subject's velocity and speed.
        The obligation repeats the applicability's whole selection of the lane (lane, on a
        highway, governed by a designating device, occupied by s) and requires the duty at every
        such lane, as the record's "for every lane" states.
    r6: residue (the centre line is never read).

  No choice beyond the record's was needed; no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_42_030

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

def vL : Arg := .var "l"
def vH : Arg := .var "h"
def vD : Arg := .var "d"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- r2, r5, r9: a device of the kinds the section names governs lane `l`. -/
def designatingDevice : Formula :=
  .or (.existsDevice (.lit "regulatory_sign") "d"
        (.and (.atom "dev_governs" [vD, vL] [])
              (.atom "dev_regulatory_sign_code" [vD, .lit "lane_use_arrow"] [])))
    (.or (.existsDevice (.lit "lane_control_signal") "d" (.atom "dev_governs" [vD, vL] []))
         (.existsDevice (.lit "temporary_traffic_control") "d" (.atom "dev_governs" [vD, vL] [])))

/-- r3 with r2/r5/r9: lane `l`, occupied by `s`, lies on some highway and a designating device
    governs it. -/
def selectedLane : Formula :=
  .and (.atom "rel_occupies" [vS, vL] [])
    (.and (.existsRegion (.lit "highway") "h" (.atom "st_on_way" [vL, vH] []))
          designatingDevice)

/-- Applicability: r1, r2, r3, r4, r5, r7 (traffic), r9. -/
def applicability : Formula :=
  .and (.asm "asm.within_city_limits")
    (.and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-285::traffic"] [])
          (.existsRegion (.lit "lane") "l" selectedLane))

/-- Obligation: r8 — on every selected lane, s does not move against its designated direction. -/
def obligation : Formula :=
  .forallRegion (.lit "lane") "l"
    (.implies selectedLane
      (.not (.derived "drv_motion_moves_against_carrier" [vS, vL]
              [pHaltSpeedTolerance, pFollowingHeadingTolerance])))

def rule : Rule :=
  { id := "LVMC_11_42_030"
    laws := ["LVMC-11-42-030"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.deviceInstruction]
    assumptions := ["asm.within_city_limits"]
    intentions := []
    facts := []
    operationalizations := []
    residues := ["The designation may disregard the centre line; the rule reads the governed lane's designated direction and never the centre line, so the duty is the same whichever side of the centre line the designated lane lies."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_42_030
