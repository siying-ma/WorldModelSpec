/-
  drv.motion.against_carrier_direction — Road user u moves against the designated direction of carrier c at the observation: the component of u's velocity (kin.velocity) along c's designated direction (st.lane_direction) is negative, with a magnitude above speed_tolerance (the source's speed resolution). Rest, and movement across the direction with no opposing component beyond the tolerance, are not against it. Not denoted: the direction u faces (kin.heading) — a road user backing in the designated direction while facing against it moves with the direction; whether u occupies c (a caller states that with rel.occupies); a carrier with no designated direction, on which the concept is unknown.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    the component of u's velocity (kin.velocity) along c's designated direction (st.lane_direction): atoms ['kin.velocity', 'st.lane_direction'], concepts []

  No magnitude below is this file's own: parameters are formals the caller fills.

  How it is written. The component of u's velocity along c's designated direction is the dot
  product of `kin_velocity u` (components "x", "y") with `st_lane_direction c` (components "x",
  "y", read normalised by Core); the concept holds where that product is below the negation of
  `speed_tolerance`: negative with a magnitude above the tolerance. Rest (zero velocity) gives a
  zero product, and motion across the direction a product within the tolerance: both false. The
  heading is not read, so a road user backing along the direction while facing against it gives a
  positive product: false. Occupancy is not read. A carrier with no designated direction leaves
  `st_lane_direction` unobserved, so the comparison is unknown.

  Narrowing (reading). Core reads the designated direction normalised: the exact unit vector times
  a factor of at least 1 and below 1 + 2·10⁻⁶ (exactly the unit vector on an axis-aligned
  carrier). The component compared is the projection on that vector as read, so on a carrier that
  is not axis-aligned an opposing component within two parts per million above the tolerance may
  count as beyond it; no other writing of "the component along c's designated direction" is
  available over the claimed atoms.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.motion.against_carrier_direction

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aU : Arg := .var "u"
def aC : Arg := .var "c"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pSpeedTolerance : Term := .param "speed_tolerance"

/-- The component of u's velocity along c's designated direction (as Core reads it, normalised). -/
def alongComponent : Term :=
  .add (.mul (.measure "kin_velocity" [aU, .lit "x"]) (.measure "st_lane_direction" [aC, .lit "x"]))
       (.mul (.measure "kin_velocity" [aU, .lit "y"]) (.measure "st_lane_direction" [aC, .lit "y"]))

/-- That component negative, with a magnitude above `speed_tolerance`. -/
def body : Formula := .cmp alongComponent .lt (.neg pSpeedTolerance)

def concept : Concept :=
  { id := "drv.motion.against_carrier_direction"
    contract := "Road user u moves against the designated direction of carrier c at the observation: the component of u's velocity (kin.velocity) along c's designated direction (st.lane_direction) is negative, with a magnitude above speed_tolerance (the source's speed resolution). Rest, and movement across the direction with no opposing component beyond the tolerance, are not against it. Not denoted: the direction u faces (kin.heading) — a road user backing in the designated direction while facing against it moves with the direction; whether u occupies c (a caller states that with rel.occupies); a carrier with no designated direction, on which the concept is unknown."
    definition := none
    args := [("u", .track), ("c", .region)]
    params := [⟨"speed_tolerance", .metrePerSecond⟩]
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings :=
      [ { span := "the component of u's velocity (kin.velocity) along c's designated direction (st.lane_direction)"
          why := "Core reads st.lane_direction normalised, the unit vector times a factor in [1, 1 + 2e-6), exact on an axis-aligned carrier; the component is the projection on the direction as read, so off-axis an opposing component within two parts per million of the tolerance may count as beyond it."
          kind := "reading" } ]
    supersedes := none }

end TrafficSpec.Concepts.motion.against_carrier_direction
