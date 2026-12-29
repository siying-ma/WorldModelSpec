/-
  NRS_484B_220_1 — NRS-484B-220-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    d0 (boilerplate): 1.
    d1 (trigger): Upon a highway designated and signposted for one-way traffic
    d2 (subject): a vehicle
    d3 (obligation): shall be driven only in the direction designated

  Elements (span → atoms, derived):
    d1: atoms ['st.highway', 'rel.occupies', 'st.on_way', 'st.lane', 'st.roadway', 'st.shoulder', 'st.bicycle_lane_or_path', 'dev.regulatory_sign', 'dev.governs'], derived []
    d2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    d3: atoms ['st.lane_direction', 'st.highway', 'st.on_way', 'st.lane', 'st.roadway', 'st.shoulder', 'st.bicycle_lane_or_path', 'dev.regulatory_sign', 'dev.governs', 'rel.occupies'], derived ['drv.motion.speed_along_carrier']

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_220_1

/-- The binders, as arguments (order and names are the node's). -/
def vX : Arg := .var "x"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pSpeedResolution : Term := .param "p.speed_resolution"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written.
    d2: `ru_aggregate x "DEF-NRS-484A-320::vehicle"`, the admitted aggregate, as x's class.
    d1: some `highway` h (st.highway, the quantifier's kind) that x's footprint overlaps
        (rel_occupies x h), and some carrier c lying on that same h (st_on_way c h) that some
        device of kind `regulatory_sign` (dev.regulatory_sign, the device quantifier's kind)
        with code `one_way` governs (dev_governs d c); c ranges, one region quantifier per kind
        as the record names them, over `lane` (st.lane, its refinements included), `roadway`
        (st.roadway, one-way roadway included), `shoulder` (st.shoulder) and
        `bicycle_lane_or_path` (st.bicycle_lane_or_path). The governed carrier need not be one
        x overlaps; a carrier lying on no highway x is upon raises nothing.
    d3: the d1 selection bound again: for every `highway` h with x overlapping h and some
        carrier of the four kinds lying on h governed by a one_way regulatory sign (`selected h`,
        the applicability's whole selection), all of:
        (1) for every `lane` c lying on h (st_on_way c h) that x overlaps and that a one_way
            regulatory sign governs (`signposted c`), x's signed speed along c's designated
            direction (drv.motion.speed_along_carrier x c, which reads st.lane_direction and
            kin.velocity) is at least minus p.speed_resolution;
        (2) for every `roadway` r (one-way roadway included) lying on h that x overlaps and that
            a one_way regulatory sign governs: where x overlaps no `lane` lying on h, the same
            bound on r; and the same bound on every `lane` lying on h that x overlaps, governed
            or not (the lane x travels in within the signed roadway decides; r is then not read);
        (3) where x overlaps no `lane` lying on h, the same bound on every `shoulder` and
            `bicycle_lane_or_path` c lying on h that x overlaps and that a one_way regulatory
            sign governs;
        (4) where x overlaps no carrier of the four kinds lying on h (x upon h on a part no
            carrier covers), some carrier s of the four kinds lying on h and governed by a one_way
            regulatory sign has x's signed speed along it at least minus p.speed_resolution.
        A carrier lying on no selected highway is never read: every carrier read is tied to h
        by st_on_way. A carrier of h no one_way sign governs is read only as a lane x overlaps
        within a signed roadway of h, as the record's obligation states.
  No choice beyond the record's: no narrowing is declared.
-/

/-- Class of `x`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsX : Formula := .atom "ru_aggregate" [vX, .lit "DEF-NRS-484A-320::vehicle"] []

/-- r is signposted for one-way traffic: a regulatory sign of code one_way governs it. -/
def signposted (r : String) : Formula :=
  .existsDevice (.lit "regulatory_sign") "d"
    (.and (.atom "dev_regulatory_sign_code" [.var "d", .lit "one_way"] [])
          (.atom "dev_governs" [.var "d", .var r] []))

/-- x's footprint overlaps region r. -/
def occ (r : String) : Formula := .atom "rel_occupies" [vX, .var r] []

/-- Carrier c lies on highway h and is signposted for one-way traffic (d1). -/
def signedOn (c h : String) : Formula :=
  .and (.atom "st_on_way" [.var c, .var h] []) (signposted c)

/-- The carrier kinds read only where x overlaps no lane. -/
def nonLaneKinds : List String := ["roadway", "shoulder", "bicycle_lane_or_path"]

def orAll : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (orAll rest)

def andAll : List Formula → Formula
  | [] => .tt
  | [φ] => φ
  | φ :: rest => .and φ (andAll rest)

/-- Applicability: d1 (trigger): Upon a highway designated and signposted for one-way traffic -/
def applicability : Formula :=
  .existsRegion (.lit "highway") "h"
    (.and (occ "h")
      (orAll ((["lane"] ++ nonLaneKinds).map fun k => .existsRegion (.lit k) "c" (signedOn "c" "h"))))

/-- x travels in r's designated direction (d3). -/
def inDirection (r : String) : Formula :=
  .cmp (.quantity "drv_motion_speed_along_carrier" [vX, .var r] []) .ge (.neg pSpeedResolution)

/-- The four carrier kinds. -/
def carrierKinds : List String := ["lane"] ++ nonLaneKinds

/-- d1's selection of highway h, bound again in the obligation: x overlaps h and some carrier of
    the four kinds lying on h is signposted for one-way traffic. -/
def selected (h : String) : Formula :=
  .and (occ h)
    (orAll (carrierKinds.map fun k => .existsRegion (.lit k) "g" (signedOn "g" h)))

/-- x overlaps carrier c, which lies on the selected highway h. -/
def occOnH (c : String) : Formula :=
  .and (occ c) (.atom "st_on_way" [.var c, .var "h"] [])

/-- Every carrier of kind k lying on h that x overlaps is travelled in its designated direction. -/
def onEvery (k : String) : Formula :=
  .forallRegion (.lit k) "c" (.implies (occOnH "c") (inDirection "c"))

/-- Every carrier of kind k lying on h that x overlaps and that a one_way sign governs is
    travelled in its designated direction. -/
def onSigned (k : String) : Formula :=
  .forallRegion (.lit k) "c"
    (.implies (.and (occOnH "c") (signposted "c")) (inDirection "c"))

/-- x overlaps some lane lying on h (kinds refining a lane included). -/
def onLane : Formula := .existsRegion (.lit "lane") "l" (occOnH "l")

/-- On every roadway r lying on h that x overlaps and a one_way sign governs: r's own direction
    where x overlaps no lane lying on h, and the direction of every lane lying on h x overlaps. -/
def onSignedRoadway : Formula :=
  .forallRegion (.lit "roadway") "r"
    (.implies (.and (occOnH "r") (signposted "r"))
      (.and (.implies (.not onLane) (inDirection "r")) (onEvery "lane")))

/-- x overlaps some carrier of the four kinds lying on h. -/
def onCarrier : Formula :=
  orAll (carrierKinds.map fun k => .existsRegion (.lit k) "o" (occOnH "o"))

/-- x travels in the direction of some carrier of h signposted for one-way traffic. -/
def withSigned : Formula :=
  orAll (carrierKinds.map fun k =>
    .existsRegion (.lit k) "s" (.and (signedOn "s" "h") (inDirection "s")))

/-- Obligation: d3 (obligation): shall be driven only in the direction designated -/
def obligation : Formula :=
  .forallRegion (.lit "highway") "h"
    (.implies (selected "h")
      (andAll
        [ onSigned "lane"
        , onSignedRoadway
        , .implies (.not onLane) (andAll [onSigned "shoulder", onSigned "bicycle_lane_or_path"])
        , .implies (.not onCarrier) withSigned ]))

def rule : Rule :=
  { id := "NRS_484B_220_1"
    laws := ["NRS-484B-220-1"]
    binders :=
      [ { name := "x", cls := clsX } ]
    applicability := applicability
    obligation := obligation
    purposes := [.deviceInstruction]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_220_1
