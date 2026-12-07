/-
  LVMC_11_16_090_A_o1 — LVMC-11-16-090-A

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    a0 (boilerplate): (A)
    s1 (subject): No person
    o1 (obligation): shall engage in any
    s2 (subject): motor vehicle
    d1 (standard): speed contest
    d2 (standard): or exhibition of power or speed
    c1 (condition): on a highway
    b1 (boilerplate): and
    x1 (sibling): no person shall aid or abet in any such motor vehicle speed contest or exhibition upon any highway

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    o1: atoms ['ru.subject', 'kin.accel_longitudinal'], derived []
    s2: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle'], derived []
    c1: atoms ['st.highway', 'rel.occupies'], derived []

  How each span is written:
    s1, o1 (ru.subject): `ru_subject s` in the applicability; the agency reading is the record's.
    s2 (ru.aggregate): the class of `s`, and again of the other contestant `u` in d1, since
       "motor vehicle" qualifies the contest as a whole.
    c1 (st.highway, rel.occupies): some region of kind `highway` that s's footprint overlaps.
    o1 + d1 (speed contest): some road user u, not s, a motor vehicle, `rel_same_direction s u`
       with p.following_heading_tolerance, `rel_longitudinal_overlap s u ≥ 0`, and both
       kin.accel_longitudinal at or above p.hard_acceleration.
    o1 + d2 (exhibition): kin.accel_longitudinal of s at or above p.exhibition_acceleration.
    Obligation: neither d1 nor d2 ("No person shall engage").
    x1 is a sibling (aid or abet) and is not written here.
  No choice beyond the record's own reading was needed: no narrowing of this file's own.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_16_090_A_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pExhibitionAcceleration : Term := .param "p.exhibition_acceleration"
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHardAcceleration : Term := .param "p.hard_acceleration"

def zeroMetres : Term := .lit Q.zero .metre

/-- The other contestant of d1, a quantifier variable. -/
def vU : Arg := .var "u"

/-- The admitted aggregate of s2. -/
def motorVehicle : Arg := .lit "DEF-NRS-484A-130::motor_vehicle"

/-- Class of `s` (s2): ru.aggregate=DEF-NRS-484A-130::motor_vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, motorVehicle] []

/-- Applicability: s is the road user whose conduct is judged (s1, o1: ru.subject — the person
    read through the vehicle it drives), and (c1, "on a highway") s's footprint overlaps some
    highway region (st.highway as the region kind, rel.occupies as the anchor). -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.existsRegion (.lit "highway") "h" (.atom "rel_occupies" [vS, .var "h"] []))

/-- o1: the subject's longitudinal acceleration. -/
def accelOf (x : Arg) : Term := .measure "kin_accel_longitudinal" [x]

/-- d1 (speed contest, surrogate): some road user u other than s, a motor vehicle (s2 qualifies
    both contestants), heading aligned with s's within the tolerance, side by side with s
    (longitudinal overlap non-negative), with both s and u accelerating at or above the
    hard-acceleration threshold. -/
def speedContest : Formula :=
  .existsUser "u"
    (.and (.not (.same vU vS))
      (.and (.atom "ru_aggregate" [vU, motorVehicle] [])
        (.and (.atom "rel_same_direction" [vS, vU] [pFollowingHeadingTolerance])
          (.and (.cmp (.measure "rel_longitudinal_overlap" [vS, vU]) .ge zeroMetres)
            (.and (.cmp (accelOf vS) .ge pHardAcceleration)
                  (.cmp (accelOf vU) .ge pHardAcceleration))))))

/-- d2 (exhibition of power or speed, surrogate): s's longitudinal acceleration at or above the
    exhibition threshold. -/
def exhibition : Formula := .cmp (accelOf vS) .ge pExhibitionAcceleration

/-- Obligation (o1 "shall engage in any" negated by "No person"; d1 or d2): s neither takes part
    in a speed contest nor makes an exhibition of power or speed. -/
def obligation : Formula := .not (.or speedContest exhibition)

def rule : Rule :=
  { id := "LVMC_11_16_090_A_o1"
    laws := ["LVMC-11-16-090-A"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "speed contest"
          concepts := ["kin.accel_longitudinal", "rel.longitudinal_overlap", "rel.same_direction"]
          params := ["p.hard_acceleration", "p.following_heading_tolerance"]
          convention := "a race read as two motor vehicles travelling the same way side by side (non-negative rel.longitudinal_overlap, headings aligned within the heading tolerance) each accelerating at or above the harsh-acceleration threshold of naturalistic-driving and telematics studies"
          surrogate := true }
      , { standard := "exhibition of power or speed"
          concepts := ["kin.accel_longitudinal"]
          params := ["p.exhibition_acceleration"]
          convention := "an exhibition read as a full-throttle launch: a longitudinal acceleration at or above the traction-limited launch acceleration of a passenger car"
          surrogate := true } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := true
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_16_090_A_o1
