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
    d3: atoms ['st.lane_direction', 'st.lane', 'st.roadway', 'st.shoulder', 'st.bicycle_lane_or_path', 'rel.occupies'], derived ['drv.motion.speed_along_carrier']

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
    d3: lanes first. For every `lane` l x overlaps, x's signed speed along l's designated
        direction (drv.motion.speed_along_carrier x l, which reads st.lane_direction and
        kin.velocity) is at least minus p.speed_resolution; and, where x overlaps no `lane`
        (the guard's own quantifier, anchored by rel_occupies x), the same bound on every
        `roadway`, `shoulder` and `bicycle_lane_or_path` c x overlaps. The obligation's carriers
        are every carrier x overlaps, governed or not, as the record's obligation states.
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

/-- Every carrier of kind k that x overlaps is travelled in its designated direction. -/
def onEvery (k : String) : Formula :=
  .forallRegion (.lit k) "c" (.implies (occ "c") (inDirection "c"))

/-- x overlaps some lane (kinds refining a lane included). -/
def onLane : Formula := .existsRegion (.lit "lane") "l" (occ "l")

/-- Obligation: d3 (obligation): shall be driven only in the direction designated -/
def obligation : Formula :=
  .and (onEvery "lane")
    (.implies (.not onLane) (andAll (nonLaneKinds.map onEvery)))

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
