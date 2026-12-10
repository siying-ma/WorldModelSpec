/-
  LVMC_11_40_110 — LVMC-11-40-110

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): Persons riding bicycles, electric bicycles, or electric scooters
    s2 (trigger): upon a roadway
    s3 (obligation): shall not ride more than two abreast
    s4 (exception): except on paths or parts of roadways set aside for the exclusive use of bicycles, electric bicycles, and electric scooters

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-025::bicycle', 'ru.aggregate=DEF-LVMC-11-02-082::electric_bicycle', 'ru.aggregate=DEF-LVMC-11-02-083::electric_scooter'], derived []
    s2: atoms ['rel.occupies', 'st.roadway'], derived []
    s3: atoms [], derived ['drv.interaction.abreast', 'drv.motion.at_rest']
    s4: atoms ['rel.occupies', 'st.bicycle_lane_or_path'], derived []

  Literals the text states (each written through its Units constructor):
    s3: 2 count — two

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_40_110

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pAbreastLateralGap : Term := .param "p.abreast_lateral_gap"
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- The text's figure (s3, "two"), a count. -/
def twoRiders : Term := .lit (Q.ofInt 2) .count
def zeroCount : Term := .lit Q.zero .count

/-
  How each span is written.
    s1: the class of a rider `x` is the disjunction of the three admitted aggregates
        (`ru_aggregate x "<id>"`), used for the subject binder and for every other rider counted
        in its rank. "riding" is read (the record's observable reading) as not at rest:
        `not drv_motion_at_rest x p.halt_speed_tolerance`, of the subject in the applicability and
        of each other rider counted in the obligation.
    s2: some region of kind `roadway` the subject's footprint overlaps (`rel_occupies s r`).
    s4: lifts_duty, negated in the applicability: no region of kind `bicycle_lane_or_path` the
        subject's footprint overlaps.
    s3: the rank is the subject together with every other road user `p` (not the subject), of one
        of the three aggregates, not at rest, riding abreast of it
        (`drv_interaction_abreast s p p.following_heading_tolerance p.abreast_lateral_gap`); its
        size is a `count` aggregate over road users, and the duty holds where that size is at most
        the text's two (one plus the count of the others not exceeding the literal). An unobserved
        relation leaves the count, and so the verdict, unknown only where it could cross two.
  No choice beyond the record's reading was made.
-/

/-- Membership of road user `x` in one of the three aggregates the subject names (s1). -/
def riderClass (x : String) : Formula :=
  .or (.atom "ru_aggregate" [.var x, .lit "DEF-NRS-484A-025::bicycle"] [])
    (.or (.atom "ru_aggregate" [.var x, .lit "DEF-LVMC-11-02-082::electric_bicycle"] [])
      (.atom "ru_aggregate" [.var x, .lit "DEF-LVMC-11-02-083::electric_scooter"] []))

/-- Road user `x` rides: not at rest (s1/s3, the record's observable reading of "riding"). -/
def riding (x : String) : Formula :=
  .not (.derived "drv_motion_at_rest" [.var x] [pHaltSpeedTolerance])

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-025::bicycle, ru.aggregate=DEF-LVMC-11-02-082::electric_bicycle, ru.aggregate=DEF-LVMC-11-02-083::electric_scooter -/
def clsS : Formula := riderClass "s"

/-- Applicability: s2 (trigger): upon a roadway; s4 (exception, lifts_duty: negated): except on paths or parts of roadways set aside for the exclusive use of bicycles, electric bicycles, and electric scooters -/
def applicability : Formula :=
  .and (riding "s")
    (.and (.existsRegion (.lit "roadway") "r" (.atom "rel_occupies" [vS, .var "r"] []))
      (.not (.existsRegion (.lit "bicycle_lane_or_path") "b" (.atom "rel_occupies" [vS, .var "b"] []))))

/-- A member of the subject's rank: the subject itself, or another rider of the three aggregates,
    not at rest, abreast of the subject (s3). -/
def rankMember : Formula :=
  .or (.same (.var "p") vS)
    (.and (.not (.same (.var "p") vS))
      (.and (riderClass "p")
        (.and (riding "p")
          (.derived "drv_interaction_abreast" [vS, .var "p"]
            [pFollowingHeadingTolerance, pAbreastLateralGap]))))

/-- Obligation: s3 (obligation): shall not ride more than two abreast -/
def obligation : Formula :=
  .cmp (.aggregate .count "p" rankMember zeroCount) .le twoRiders

def rule : Rule :=
  { id := "LVMC_11_40_110"
    laws := ["LVMC-11-40-110"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_40_110
