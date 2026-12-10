/-
  NRS_484B_410_o1 — NRS-484B-410

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): A person
    s2 (exception): except when stopping, standing or parking where no parking is permitted
    s3 (obligation): shall not start
    s4 (subject): a vehicle
    s5 (condition): which is stopped, standing or parked on a highway
    s6 (sibling): nor enter upon a highway
    s7 (standard): unless and until such movement can be made with safety

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms ['drv.motion.at_rest', 'dev.regulatory_sign', 'dev.governs', 'prim.conditions_hold', 'rel.occupies', 'st.travel_region', 'st.curb_zone'], derived ['drv.motion.at_rest']
    s3: atoms [], derived ['drv.motion.at_rest']
    s4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s5: atoms ['rel.occupies', 'st.highway'], derived ['drv.motion.at_rest']

  How each span is written.
    s1, s4: the class of `s` is the judged road user (`ru_subject`) that is a member of the admitted
      aggregate DEF-NRS-484A-320::vehicle (`ru_aggregate`); the agency reading is the record's.
    s5: the halt is `drv_motion_at_rest s` with p.halt_speed_tolerance; "on a highway" is some
      region of kind `highway` that `s`'s footprint overlaps (`rel_occupies`).
    s2 (lifts_duty, negated in the applicability): a regulatory sign whose code is no_parking,
      no_standing or no_stopping, whose conditions hold for `s` (`prim_conditions_hold`) and that
      governs a travel region `s` overlaps; or a curb zone of kind no_parking, no_stopping or
      fire_lane that `s` overlaps.
    "At the previous observation": the language has no `previous` operator (no `next` either, by
      design); φ at the previous observation is written from the edge operator, which compares with
      the previous observation: `(φ ∧ ¬rises φ) ∨ rises ¬φ` (`prev` below). At the trace's first
      observation `rises` is false, so `prev φ` reads φ at that observation itself. The
      applicability is `prev (at rest ∧ on a highway ∧ ¬no-parking place)`.
    s3: "start": `s` not at rest at the judged observation while the applicability holds (it was at
      rest at the observation before); the obligation is `at rest ∨ safe`.
    s7: "can be made with safety": no road user other than `s` (any class) both approaches `s`
      within p.conflict_horizon (`prim_closest_approach_within`) and has a closest-approach centre
      distance (`prim_closest_approach_distance`) below p.conflict_clearance — neither now nor at the
      previous observation. "Neither now nor before" is `¬A ∧ ¬prev A`, which given `¬A` is
      `¬A ∧ ¬rises ¬A`, the form written.
    Case `unsafe_to_start` (requires halt): its situation is `prev A` (an unsafe approach at the
      previous observation); `shown` is `s` at rest.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_410_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- φ at the previous observation, from the edge against it: φ here and no rise of φ here, or a
    rise of ¬φ here. At the first observation (no previous one) it reads φ there. -/
def prev (φ : Formula) : Formula := .or (.and φ (.not (.rises φ))) (.rises (.not φ))

/-- `s` at rest (s2, s3, s5). -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- s5: `s`'s footprint overlaps a highway. -/
def onHighway : Formula :=
  .existsRegion (.lit "highway") "h" (.atom "rel_occupies" [vS, .var "h"] [])

/-- s2: a no_parking, no_standing or no_stopping regulatory sign whose conditions hold for `s`
    governs a travel region `s`'s footprint overlaps. -/
def noParkingSign : Formula :=
  .existsDevice (.lit "regulatory_sign") "d"
    (.and
      (.or (.atom "dev_regulatory_sign_code" [.var "d", .lit "no_parking"] [])
        (.or (.atom "dev_regulatory_sign_code" [.var "d", .lit "no_standing"] [])
          (.atom "dev_regulatory_sign_code" [.var "d", .lit "no_stopping"] [])))
      (.and (.derived "prim_conditions_hold" [.var "d", vS] [])
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "dev_governs" [.var "d", .var "r"] [])
            (.atom "rel_occupies" [vS, .var "r"] [])))))

/-- s2: `s`'s footprint overlaps a no_parking, no_stopping or fire_lane curb zone. -/
def noParkingCurb : Formula :=
  .existsRegion (.lit "curb_zone") "z"
    (.and
      (.or (.atom "st_curb_zone_kind" [.var "z", .lit "no_parking"] [])
        (.or (.atom "st_curb_zone_kind" [.var "z", .lit "no_stopping"] [])
          (.atom "st_curb_zone_kind" [.var "z", .lit "fire_lane"] [])))
      (.atom "rel_occupies" [vS, .var "z"] []))

/-- s2 + s5 at one observation: `s` halted on a highway, not where no parking is permitted. -/
def haltedOnHighway : Formula :=
  .and atRest (.and onHighway (.and (.not noParkingSign) (.not noParkingCurb)))

/-- s7: some road user other than `s` approaches `s` within the horizon to a closest-approach
    centre distance below the clearance. -/
def unsafeApproach : Formula :=
  .existsUser "u"
    (.and (.not (.same (.var "u") vS))
      (.and (.derived "prim_closest_approach_within" [vS, .var "u"] [pConflictHorizon])
        (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "u"] [pConflictHorizon])
          .lt pConflictClearance)))

/-- Class of `s`: ru.subject (s1), ru.aggregate=DEF-NRS-484A-320::vehicle (s4) -/
def clsS : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- Applicability: s2 (exception, lifts_duty: negated): except when stopping, standing or parking where no parking is permitted; s5 (condition): which is stopped, standing or parked on a highway — read at the previous observation. -/
def applicability : Formula := prev haltedOnHighway

/-- Obligation: s3 (obligation): shall not start; s7 (standard): unless and until such movement can be made with safety — `s` at rest, or no unsafe approach now nor at the previous observation (`¬A ∧ ¬prev A` = `¬A ∧ ¬rises ¬A`). -/
def obligation : Formula :=
  .or atRest (.and (.not unsafeApproach) (.not (.rises (.not unsafeApproach))))

def rule : Rule :=
  { id := "NRS_484B_410_o1"
    laws := ["NRS-484B-410"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases :=
      [ { name := "unsafe_to_start"
          kind := .requires .halt
          shown := atRest
          when := prev unsafeApproach } ]
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "such movement can be made with safety"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.conflict_horizon", "p.conflict_clearance"]
          convention := "traffic-conflict technique: a movement is made with safety where no other road user, of whatever class, approaches s within the time-to-collision horizon p.conflict_horizon (prim.closest_approach_within) to a closest-approach centre distance (prim.closest_approach_distance) below p.conflict_clearance, read at the start and at the observation before it."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_410_o1
