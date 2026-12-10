/-
  NRS_484B_350_1a — NRS-484B-350-1a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    g1 (subject): 1. The driver of a vehicle
    g2 (obligation): (a) Shall stop
    g3 (condition): in obedience to the direction or traffic-control signal of a school crossing guard
    g4 (boilerplate): and
    g5 (definitional): 4. As used in this section, “school crossing guard” means a volunteer or paid employee of a local authority, local law enforcement agency or school district whose duties include assisting pupils to cross a highway

  Elements (span → atoms, derived):
    g1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    g2: atoms [], derived ['drv.motion.at_rest']
    g3: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    g5: atoms ['dev.human_direction'], derived []

  How each is written:
    g1: the binder class `ru_aggregate s "DEF-NRS-484A-320::vehicle"`; 'driver' is the record's
        observable reading (the vehicle's controlled motion), not restated here.
    g3/g5: some device of kind human_direction (dev.human_direction) whose role is
        school_crossing_guard and whose indication is stop governs (dev.governs) some region of kind
        travel_region (st.travel_region) that s occupies (rel.occupies). No other role is read as
        the guard. The device and the region are tied to s through rel.occupies and dev.governs.
    g2: `drv_motion_at_rest s` with p.halt_speed_tolerance, the obligation and the `shown` of the
        record's case guard_directs_stop (requires halt; its situation is the whole applicability,
        so `when` is `tt`).
    Timing (the record's g2 narrowing): the applicability holds where the guard's stop direction has
        reached s at every observation of the time window of length p.immediate_stop_window behind
        (holdsFor .time); a vehicle still within that window is not judged.
    Purpose: device_instruction.
  No choice beyond the record's was needed: no narrowing of this file's own.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_350_1a

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pImmediateStopWindow : Term := .param "p.immediate_stop_window"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s` (g1): a member of the admitted aggregate DEF-NRS-484A-320::vehicle. -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- g3/g5, at one observation: some person directing traffic (dev.human_direction, the device
    quantifier's kind) of role school_crossing_guard displays the indication stop and governs
    (dev.governs) a travel region (st.travel_region, the region quantifier's kind) that the
    vehicle's footprint overlaps (rel.occupies). -/
def guardStopReaches : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.existsRegion (.lit "travel_region") "r"
      (.and (.atom "rel_occupies" [vS, .var "r"] [])
        (.and (.atom "dev_governs" [.var "d", .var "r"] [])
          (.and (.atom "dev_human_direction_role" [.var "d", .lit "school_crossing_guard"] [])
            (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] [])))))

/-- Applicability (g3, with the record's g2 narrowing): the guard's stop direction has reached the
    vehicle at every observation of the window of length p.immediate_stop_window behind. -/
def applicability : Formula := .holdsFor .time pImmediateStopWindow "s" guardStopReaches

/-- Obligation (g2): s is at rest (drv.motion.at_rest with p.halt_speed_tolerance). -/
def obligation : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

def rule : Rule :=
  { id := "NRS_484B_350_1a"
    laws := ["NRS-484B-350-1a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases :=
      [ { name := "guard_directs_stop"
          kind := .requires .halt
          shown := obligation
          when := .tt } ]
    purposes := [.deviceInstruction]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_350_1a
