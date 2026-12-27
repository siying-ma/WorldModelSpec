/-
  NRS_484B_350_1b — NRS-484B-350-1b

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    g1 (subject): 1. The driver of a vehicle
    g2 (obligation): (b) Shall not proceed until the highway is clear of all persons
    g3 (condition): including, without limitation, the school crossing guard
    g4 (definitional): 4. As used in this section, “school crossing guard” means a volunteer or paid employee of a local authority, local law enforcement agency or school district whose duties include assisting pupils to cross a highway

  Elements (span → atoms, derived):
    g1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    g2: atoms ['rel.occupies', 'st.highway', 'ru.pedestrian'], derived ['drv.motion.at_rest']
    g3: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region', 'st.on_way', 'ru.pedestrian'], derived []
    g4: atoms ['dev.human_direction'], derived []

  How each span is written:
    g1  the binder's class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    g3/g4  a school crossing guard directing traffic is a device of kind `human_direction` whose
        role is `school_crossing_guard` (g4: the role the source records). "Governed" is
        `dev_governs d r` of a travel region `r` the vehicle's footprint overlaps (`rel_occupies`),
        `r` lying on a highway `h` (`st_on_way r h`).
        Applicability, as the record states it: now, s overlaps such a region lying on a highway
        (any indication); and `since` an observation at which s was at rest (drv.motion.at_rest)
        while a guard's direction showing `stop` governed a region s overlapped, s has overlapped a
        region governed by a guard's direction at every observation (`Formula.since`: the onset
        observation itself, or the guarded overlap at every observation after it).
    g2  obligation: s at rest (drv.motion.at_rest, p.halt_speed_tolerance), or, for every highway
        `h` re-selected with the applicability's whole selection (a travel region s overlaps, lying
        on `h`, governed by a guard's direction), no road user of class `ru_pedestrian` has its
        footprint overlapping `h`. The guard counts where the source tracks the guard as a
        pedestrian (the record's narrowing).
  Case `persons_on_highway_after_guard_stop` (requires halt): `when` adds to the applicability a
  pedestrian overlapping the highway on which the guarded region lies; `shown` is s at rest.

  No choice beyond the record's was made; no narrowing of this session's own.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_350_1b

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- s at rest: "complete cessation from movement" within the speed tolerance. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- `d` is a school crossing guard's direction. -/
def isGuard (d : String) : Formula :=
  .atom "dev_human_direction_role" [.var d, .lit "school_crossing_guard"] []

/-- s's footprint overlaps a travel region governed by a school crossing guard's direction. -/
def inGuardedRegion : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (.atom "rel_occupies" [vS, .var "r"] [])
      (.existsDevice (.lit "human_direction") "d"
        (.and (isGuard "d") (.atom "dev_governs" [.var "d", .var "r"] []))))

/-- s's footprint overlaps a travel region governed by a school crossing guard's direction
    (any indication), that region lying on a highway. -/
def inGuardedRegionOnHighway : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (.atom "rel_occupies" [vS, .var "r"] [])
      (.and
        (.existsDevice (.lit "human_direction") "d"
          (.and (isGuard "d") (.atom "dev_governs" [.var "d", .var "r"] [])))
        (.existsRegion (.lit "highway") "h" (.atom "st_on_way" [.var "r", .var "h"] []))))

/-- The halt made for the guard: s at rest while a guard's direction showing `stop` governed a
    travel region s overlapped. -/
def haltedForGuardStop : Formula :=
  .and atRest
    (.existsRegion (.lit "travel_region") "r"
      (.and (.atom "rel_occupies" [vS, .var "r"] [])
        (.existsDevice (.lit "human_direction") "d"
          (.and (isGuard "d")
            (.and (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] [])
              (.atom "dev_governs" [.var "d", .var "r"] []))))))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: g3 (condition): including, without limitation, the school crossing guard -/
def applicability : Formula :=
  .and inGuardedRegionOnHighway (.since inGuardedRegion haltedForGuardStop)

/-- Highway `h` is one on which a travel region lies that s overlaps and a school crossing
    guard's direction governs (the applicability's whole selection, re-bound). -/
def selectedHighway (h : String) : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (.atom "rel_occupies" [vS, .var "r"] [])
      (.and (.atom "st_on_way" [.var "r", .var h] [])
        (.existsDevice (.lit "human_direction") "d"
          (.and (isGuard "d") (.atom "dev_governs" [.var "d", .var "r"] [])))))

/-- Some pedestrian's footprint overlaps highway `h`. -/
def pedestrianOn (h : String) : Formula :=
  .existsUser "p" (.and (.atom "ru_pedestrian" [.var "p"] []) (.atom "rel_occupies" [.var "p", .var h] []))

/-- Obligation: g2 (obligation): (b) Shall not proceed until the highway is clear of all persons -/
def obligation : Formula :=
  .or atRest
    (.forallRegion (.lit "highway") "h"
      (.implies (selectedHighway "h") (.not (pedestrianOn "h"))))

/-- The case's situation: a pedestrian overlaps the highway on which the guarded region lies. -/
def caseWhen : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (.atom "rel_occupies" [vS, .var "r"] [])
      (.and
        (.existsDevice (.lit "human_direction") "d"
          (.and (isGuard "d") (.atom "dev_governs" [.var "d", .var "r"] [])))
        (.existsRegion (.lit "highway") "h"
          (.and (.atom "st_on_way" [.var "r", .var "h"] []) (pedestrianOn "h")))))

def rule : Rule :=
  { id := "NRS_484B_350_1b"
    laws := ["NRS-484B-350-1b"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases :=
      [ { name := "persons_on_highway_after_guard_stop"
          kind := .requires .halt
          shown := atRest
          when := caseWhen } ]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_350_1b
