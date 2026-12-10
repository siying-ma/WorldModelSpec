/-
  drv.road.yield_controlled_carrier — The travel region c is a carrier whose traffic a device directs to halt or to give way before going on, at the observation: a stop sign (dev.stop_sign), a yield sign (dev.yield_sign), or a traffic signal head (dev.traffic_signal) displaying the state flashing_red governs c (dev.governs). False where no device of these kinds, in that state, is recorded as governing c and what each device present governs is observed; unknown where what a device present governs, or a governing head's state, is unobserved. Not denoted: where a halt is to be made, whether a road user on c halted or gave way, a steady red or any other signal indication, or which intersection c enters.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    a stop sign (dev.stop_sign): atoms ['dev.stop_sign'], concepts []
    a yield sign (dev.yield_sign): atoms ['dev.yield_sign'], concepts []
    a traffic signal head (dev.traffic_signal) displaying the state flashing_red: atoms ['dev.traffic_signal'], concepts []
    governs c (dev.governs): atoms ['dev.governs', 'st.travel_region'], concepts []

  Writing:
    - "a stop sign … governs c": some device of kind stop_sign (`existsDevice`, which ranges over
      the devices of that kind and those whose kind the source cannot tell) with dev_governs(d, c).
    - "a yield sign … governs c": the same over kind yield_sign.
    - "a traffic signal head … displaying the state flashing_red governs c": some device of kind
      traffic_signal with dev_governs(h, c) and dev_traffic_signal_shows(h, flashing_red); a head
      whose indications are unobserved leaves this unknown, as the contract says; a steady red or
      any other indication does not satisfy it.
    - "The travel region c" (st.travel_region): c is of the abstract kind travel_region, written as
      a travel-region quantifier pinned to c by `same` — no quantification over other regions; the
      formula language has no Boolean leaf for a region's kind other than the quantifier's kind.
    The three device disjuncts are joined by `or`, so the body is false exactly where every
    device of these kinds present is observed not to govern c (or, for a head, not to show
    flashing_red), and unknown where a governance or a head's state is unobserved.

  No magnitude below is this file's own: parameters are formals the caller fills.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.road.yield_controlled_carrier

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aC : Arg := .var "c"

/-- "The travel region c": c is of the abstract kind `st.travel_region`, read by pinning a
    travel-region quantifier to the formal itself (`same`), the only reading of a kind the
    formula language gives a region variable. -/
def isTravelRegion : Formula :=
  .existsRegion (.lit "travel_region") "r" (.same (.var "r") aC)

/-- "a stop sign (dev.stop_sign) … governs c (dev.governs)". -/
def stopSignGoverns : Formula :=
  .existsDevice (.lit "stop_sign") "d" (.atom "dev_governs" [.var "d", aC] [])

/-- "a yield sign (dev.yield_sign) … governs c (dev.governs)". -/
def yieldSignGoverns : Formula :=
  .existsDevice (.lit "yield_sign") "e" (.atom "dev_governs" [.var "e", aC] [])

/-- "a traffic signal head (dev.traffic_signal) displaying the state flashing_red governs c". -/
def flashingRedHeadGoverns : Formula :=
  .existsDevice (.lit "traffic_signal") "h"
    (.and (.atom "dev_governs" [.var "h", aC] [])
          (.atom "dev_traffic_signal_shows" [.var "h", .lit "flashing_red"] []))

def body : Formula :=
  .and isTravelRegion
    (.or stopSignGoverns (.or yieldSignGoverns flashingRedHeadGoverns))

def concept : Concept :=
  { id := "drv.road.yield_controlled_carrier"
    contract := "The travel region c is a carrier whose traffic a device directs to halt or to give way before going on, at the observation: a stop sign (dev.stop_sign), a yield sign (dev.yield_sign), or a traffic signal head (dev.traffic_signal) displaying the state flashing_red governs c (dev.governs). False where no device of these kinds, in that state, is recorded as governing c and what each device present governs is observed; unknown where what a device present governs, or a governing head's state, is unobserved. Not denoted: where a halt is to be made, whether a road user on c halted or gave way, a steady red or any other signal indication, or which intersection c enters."
    definition := none
    args := [("c", .region)]
    params := []
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.road.yield_controlled_carrier
