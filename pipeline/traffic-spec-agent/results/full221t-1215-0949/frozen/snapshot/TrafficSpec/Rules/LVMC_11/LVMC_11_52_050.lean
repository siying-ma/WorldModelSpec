/-
  LVMC_11_52_050 — LVMC-11-52-050

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): No person
    s2 (trigger): shall park
    s3 (subject): any vehicle
    s4 (condition): upon a street or alley
    s5 (obligation): in such a manner or under such conditions as to leave available less than ten feet of the width of the roadway or alley for free movement of vehicular traffic

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms [], derived ['drv.motion.standing']
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['rel.occupies', 'st.highway', 'st.alley'], derived []
    s5: atoms ['st.road_edge', 'st.region_geometry', 'prim.region_lateral_offset', 'rel.surface_gap', 'rel.longitudinal_overlap', 'rel.bearing'], derived ['drv.motion.at_rest']

  Literals the text states (each written through its Units constructor):
    s5: 10 ft — ten feet

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_52_050

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written.
    s1: `ru_subject s` in the applicability.
    s3: class of `s` is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    s2: "park" read as standing: `drv_motion_standing s` with p.halt_speed_tolerance (the record's
        observable reading of the loading/unloading exception through an open door lives in the
        concept).
    s4: some highway (street) or some alley region the body of `s` occupies (`rel_occupies`), the
        two kinds being the quantifier kinds `highway` and `alley`.
    s5: per side (left / right of the heading of `s`):
          an edge on the side   — a `road_edge` region `e` with prim_region_lateral_offset(s, e) > 0
                                  (left) or < 0 (right);
          the edge is close     — st_region_geometry_distance(s, e) < 10 ft;
          a road user is close  — another road user `o` (not `s`) at rest (drv_motion_at_rest with
                                  p.halt_speed_tolerance), abreast (rel_longitudinal_overlap(s, o) > 0),
                                  on the side (rel_bearing(s, o) left / right), with the lateral
                                  component of rel_surface_gap(s, o) < 10 ft;
          blocked(side)         — some edge on the side is close, or some road user is close;
          free(side)            — some edge on the side is at least 10 ft away and the side is not
                                  blocked (equivalently: an edge lies on the side, every edge on it is
                                  at least 10 ft away, every road user at rest abreast on it is at
                                  least 10 ft away).
        Compliant where a side is free, violated where both sides are blocked, unknown otherwise
        (the record's "unknown otherwise"): written `definedWhen (freeL ∨ freeR ∨ (blockedL ∧
        blockedR)) (freeL ∨ freeR)`.
        A road edge whose lateral offset is exactly zero (the reference point of `s` inside the edge
        region) has no sign and lies on neither side; this follows the record's "sign of".
-/

def vE : Arg := .var "e"
def vO : Arg := .var "o"

/-- s5's literal: ten feet. -/
def tenFeet : Term := .lit (Units.feet 10) .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: s2 (trigger): shall park; s4 (condition): upon a street or alley -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.and (.derived "drv_motion_standing" [vS] [pHaltSpeedTolerance])
      (.or (.existsRegion (.lit "highway") "r" (.atom "rel_occupies" [vS, .var "r"] []))
           (.existsRegion (.lit "alley") "r" (.atom "rel_occupies" [vS, .var "r"] []))))

/-- The signed lateral offset of road edge `e` from `s` (left positive). -/
def edgeOffset : Term := .quantity "prim_region_lateral_offset" [vS, vE] []

/-- Ground distance from the body of `s` to road edge `e`. -/
def edgeDist : Term := .measure "st_region_geometry_distance" [vS, vE]

/-- Edge `e` lies on the given side of `s`. -/
def edgeOnSide (side : String) : Formula :=
  if side == "left" then .cmp edgeOffset .gt zeroMetres else .cmp edgeOffset .lt zeroMetres

/-- Some road edge on the side lies less than ten feet from the body of `s`. -/
def edgeClose (side : String) : Formula :=
  .existsRegion (.lit "road_edge") "e" (.and (edgeOnSide side) (.cmp edgeDist .lt tenFeet))

/-- Some road edge on the side lies at least ten feet from the body of `s`. -/
def edgeFar (side : String) : Formula :=
  .existsRegion (.lit "road_edge") "e" (.and (edgeOnSide side) (.cmp edgeDist .ge tenFeet))

/-- Some other road user at rest, abreast of `s` on the side, less than ten feet across its heading. -/
def userClose (side : String) : Formula :=
  .existsUser "o"
    (.and (.not (.same vO vS))
      (.and (.derived "drv_motion_at_rest" [vO] [pHaltSpeedTolerance])
        (.and (.cmp (.measure "rel_longitudinal_overlap" [vS, vO]) .gt zeroMetres)
          (.and (.atom "rel_bearing" [vS, vO, .lit side] [])
            (.cmp (.measure "rel_surface_gap" [vS, vO, .lit "lateral"]) .lt tenFeet)))))

/-- The side leaves less than ten feet. -/
def blocked (side : String) : Formula := .or (edgeClose side) (userClose side)

/-- The side leaves at least ten feet. -/
def free (side : String) : Formula := .and (edgeFar side) (.not (blocked side))

/-- Obligation: s5 (obligation): in such a manner or under such conditions as to leave available less than ten feet of the width of the roadway or alley for free movement of vehicular traffic -/
def obligation : Formula :=
  .definedWhen
    (.or (.or (free "left") (free "right")) (.and (blocked "left") (blocked "right")))
    (.or (free "left") (free "right"))

def rule : Rule :=
  { id := "LVMC_11_52_050"
    laws := ["LVMC-11-52-050"]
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

end TrafficSpec.Rules.LVMC_11_52_050
