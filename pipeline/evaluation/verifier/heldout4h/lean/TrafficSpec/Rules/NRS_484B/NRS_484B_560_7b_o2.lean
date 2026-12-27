/-
  NRS_484B_560_7b_o2 — NRS-484B-560-7b

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    c1 (boilerplate): 7.
    c2 (subject): It is unlawful for the driver of any vehicle:
    c3 (sibling): (b) To fail to obey
    c4 (sibling): an official traffic-control device
    c5 (obligation): or the directions of a police officer
    c6 (trigger): at a railroad crossing.

  Elements (span → atoms, derived):
    c2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c5: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived ['drv.motion.at_rest']
    c6: atoms ['st.railway_crossing', 'rel.occupies', 'st.region_geometry'], derived []

  How each span is written:
    c2: `ru_aggregate s "DEF-NRS-484A-320::vehicle"` as the class of `s`.
    c6: some region of kind `railway_crossing` whose kind (`st_railway_crossing_kind`) is
        `railroad`, that `s` occupies (`rel_occupies`) or whose ground distance from `s`'s body
        (`st_region_geometry_distance`) is at most `p.crossing_queue_reach`.
    c5: a police officer's direction: some device of kind `human_direction` whose role is
        `police_officer` and which governs (`dev_governs`) some `travel_region` that `s` occupies.
        In the applicability any indication; in the obligation, the indication `stop` having held
        at every observation of the `p.immediate_stop_window` window behind (`holdsFor .time`)
        requires `s` at rest (`drv_motion_at_rest`, `p.halt_speed_tolerance`). Proceed, slow and
        turn indications impose no check (the record's narrowing, not restated).
    Case `officer_directs_stop` (requires halt): `when` is the stop direction held over the window,
    `shown` is `s` at rest.

  No choice beyond the record's was made; no narrowing of this file's own.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_560_7b_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pCrossingQueueReach : Term := .param "p.crossing_queue_reach"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pImmediateStopWindow : Term := .param "p.immediate_stop_window"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- c6: `s` at a railroad crossing — its footprint on one, or its body within
    `p.crossing_queue_reach` of one. -/
def atRailroadCrossing : Formula :=
  .existsRegion (.lit "railway_crossing") "x"
    (.and (.atom "st_railway_crossing_kind" [.var "x", .lit "railroad"] [])
      (.or (.atom "rel_occupies" [vS, .var "x"] [])
        (.cmp (.measure "st_region_geometry_distance" [vS, .var "x"]) .le pCrossingQueueReach)))

/-- c5: a police officer's direction governing a travel region `s`'s footprint overlaps, with an
    extra condition `ind` on the device (its indication, or nothing). -/
def officerDirects (ind : Formula) : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [.var "d", .lit "police_officer"] [])
      (.and ind
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "dev_governs" [.var "d", .var "r"] [])
            (.atom "rel_occupies" [vS, .var "r"] [])))))

/-- c5: a police officer's stop direction over `s`'s travel region. -/
def officerDirectsStop : Formula :=
  officerDirects (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] [])

/-- c5: that stop direction held at every observation of the immediate-stop window behind. -/
def stopHeld : Formula := .holdsFor .time pImmediateStopWindow "s" officerDirectsStop

/-- c5: `s` at rest. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- Applicability: c6 (trigger) and a police officer's direction (c5) over `s`'s region. -/
def applicability : Formula := .and atRailroadCrossing (officerDirects .tt)

/-- Obligation: c5 (obligation): or the directions of a police officer -/
def obligation : Formula := .implies stopHeld atRest

def rule : Rule :=
  { id := "NRS_484B_560_7b_o2"
    laws := ["NRS-484B-560-7b"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases :=
      [ { name := "officer_directs_stop"
          kind := .requires .halt
          shown := atRest
          when := stopHeld } ]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_560_7b_o2
