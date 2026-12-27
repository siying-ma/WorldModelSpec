/-
  LVMC_11_52_040_B — LVMC-11-52-040-B

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (reference): Except as otherwise provided in this Chapter
    s2 (subject): (B) No person
    s3 (trigger): shall stand or park
    s4 (subject): a vehicle
    s5 (condition): in a roadway
    s6 (obligation): with the wheels of the vehicle farther than eighteen inches from the curb or edge of the roadway

  Elements (span → atoms, derived):
    s2: atoms ['ru.subject'], derived []
    s3: atoms [], derived ['drv.motion.standing']
    s4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s5: atoms ['rel.occupies', 'st.roadway'], derived []
    s6: atoms ['st.road_edge', 'st.region_geometry'], derived []

  Compositions (span → node, as, map):
    s1: LVMC_11_52_070 as exception map {'s': 's'}

  Literals the text states (each written through its Units constructor):
    s6: 18 in — eighteen inches

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_52_040_B

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written:
    s2: `ru_subject s` — the judged road user.
    s4: the class of `s` is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`, the admitted aggregate whole.
    s3: "stand or park" is `drv_motion_standing s` with speed_tolerance `p.halt_speed_tolerance`
        (parking is a kind of standing, as the record reads it).
    s5: some roadway `r` (existsRegion "roadway") that `s` occupies (`rel_occupies s r`).
    s1: exception — `.not (.ruleApplies "LVMC_11_52_070" [("s","s")])` in the applicability.
    s6: some road edge `e` (existsRegion "road_edge") whose ground distance from the body outline
        of `s` (`st_region_geometry_distance s e`) is at most eighteen inches (`Units.inches 18`);
        violated where every road edge lies farther. Both readings (body for wheels, nearest edge)
        are the record's own narrowings; no further choice was made here.
-/

/-- Eighteen inches, the text's literal (s6). -/
def eighteenInches : Term := .lit (Units.inches 18) .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: s3 (trigger): shall stand or park; s5 (condition): in a roadway -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.and (.derived "drv_motion_standing" [vS] [pHaltSpeedTolerance])
      (.and (.existsRegion (.lit "roadway") "r" (.atom "rel_occupies" [vS, .var "r"] []))
        (.not (.ruleApplies "LVMC_11_52_070" [("s", "s")]))))

/-- Obligation: s6 (obligation): with the wheels of the vehicle farther than eighteen inches from the curb or edge of the roadway -/
def obligation : Formula :=
  .existsRegion (.lit "road_edge") "e"
    (.cmp (.measure "st_region_geometry_distance" [vS, .var "e"]) .le eighteenInches)

def rule : Rule :=
  { id := "LVMC_11_52_040_B"
    laws := ["LVMC-11-52-040-B"]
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

end TrafficSpec.Rules.LVMC_11_52_040_B
