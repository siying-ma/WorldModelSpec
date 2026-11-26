/-
  drv.motion.moving_against_direction — The road user moves against the designated direction of the carrier: the component of its velocity (kin.velocity) along the carrier's designated direction of travel (st.lane_direction) is below the negative of the speed tolerance. m/s, world frame; a relation at one observation. Not denoted: the road user being on the carrier (the caller states occupancy), its heading (a vehicle facing the direction may roll against it, and one facing against it may stand), or a carrier with no direction, for which the concept is unknown.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    the component of its velocity (kin.velocity): atoms ['kin.velocity'], concepts []
    the carrier's designated direction of travel (st.lane_direction): atoms ['st.lane_direction'], concepts []

  How they are written: the component along the direction is the dot product
    vx·dx + vy·dy of `kin_velocity u` (components "x", "y") with `st_lane_direction carrier`
    (read normalised by Core); the body is that component `< -speed_tolerance`. No occupancy, no
    heading is read, as the contract excludes them. No choice was left open: no narrowing.

  No magnitude below is this file's own: parameters are formals the caller fills.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.motion.moving_against_direction

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aU : Arg := .var "u"
def aCarrier : Arg := .var "carrier"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pSpeedTolerance : Term := .param "speed_tolerance"

/-- The component of the road user's velocity along the carrier's designated direction of travel:
    the dot product of `kin_velocity u` with the (unit) `st_lane_direction carrier`, m/s, world
    frame. Unknown where either vector is unobserved, so a carrier with no direction leaves the
    concept unknown. -/
def alongComponent : Term :=
  .add (.mul (.measure "kin_velocity" [aU, .lit "x"]) (.measure "st_lane_direction" [aCarrier, .lit "x"]))
       (.mul (.measure "kin_velocity" [aU, .lit "y"]) (.measure "st_lane_direction" [aCarrier, .lit "y"]))

/-- The component is below the negative of the speed tolerance. -/
def body : Formula := .cmp alongComponent .lt (.neg pSpeedTolerance)

def concept : Concept :=
  { id := "drv.motion.moving_against_direction"
    contract := "The road user moves against the designated direction of the carrier: the component of its velocity (kin.velocity) along the carrier's designated direction of travel (st.lane_direction) is below the negative of the speed tolerance. m/s, world frame; a relation at one observation. Not denoted: the road user being on the carrier (the caller states occupancy), its heading (a vehicle facing the direction may roll against it, and one facing against it may stand), or a carrier with no direction, for which the concept is unknown."
    definition := none
    args := [("u", .track), ("carrier", .region)]
    params := [⟨"speed_tolerance", .metrePerSecond⟩]
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.motion.moving_against_direction
