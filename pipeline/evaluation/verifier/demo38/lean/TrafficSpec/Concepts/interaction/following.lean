/-
  drv.interaction.following — The follower travels directly behind the leader in the lane `lane`, the lane region the caller passes: the follower and the leader both occupy that lane (rel.occupies), the leader is ahead of the follower in the same lane along the lane direction (rel.ahead_behind_in_lane), their headings are aligned within the same-direction tolerance (rel.same_direction), the follower moves faster than the speed tolerance (kin.speed), and no other road user of the scene, whatever its class, both occupies that lane (rel.occupies) and is ahead of the follower and behind the leader (rel.ahead_behind_in_lane). A relation at one observation. A road user that lies ahead of the follower and behind the leader only through other lanes, without occupying the lane passed, is not between them. Not denoted: how close the follower is (the caller reads rel.surface_gap), a road user ahead in another lane, or an overtaking.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    the follower and the leader both occupy that lane (rel.occupies): atoms ['rel.occupies'], concepts []
    the leader is ahead of the follower in the same lane along the lane direction (rel.ahead_behind_in_lane): atoms ['rel.ahead_behind_in_lane'], concepts []
    their headings are aligned within the same-direction tolerance (rel.same_direction): atoms ['rel.same_direction'], concepts []
    the follower moves faster than the speed tolerance (kin.speed): atoms ['kin.speed'], concepts []
    no other road user of the scene, whatever its class, both occupies that lane (rel.occupies) and is ahead of the follower and behind the leader (rel.ahead_behind_in_lane): atoms ['rel.occupies', 'rel.ahead_behind_in_lane'], concepts []

  No magnitude below is this file's own: parameters are formals the caller fills.

  How the body writes it:
    bothOccupy      rel_occupies(follower, lane) ∧ rel_occupies(leader, lane)
    leaderAhead     rel_ahead_behind_in_lane(leader, follower)
    aligned         rel_same_direction(follower, leader; same_direction_tolerance)
    moving          kin_speed(follower) > speed_tolerance
    between(o)      rel_occupies(o, lane) ∧ rel_ahead_behind_in_lane(o, follower)
                      ∧ rel_ahead_behind_in_lane(leader, o)
    body            bothOccupy ∧ leaderAhead ∧ aligned ∧ moving ∧ ¬ ∃ o. between(o)
  The quantifier ranges over every road user of the scene, as the contract states ("whatever its
  class"), and stays in the body; `o` is anchored to the lane formal by rel_occupies. "Other" needs
  no `same` guard: the ordering is strict, so neither the follower (not ahead of itself) nor the
  leader (not behind itself) is ever between them. The occupancy of the lane passed is what keeps a
  road user ordered only through another lane from counting. No narrowing: every element is written
  as the record maps it.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.interaction.following

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aFollower : Arg := .var "follower"
def aLeader : Arg := .var "leader"
def aLane : Arg := .var "lane"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pSameDirectionTolerance : Term := .param "same_direction_tolerance"
def pSpeedTolerance : Term := .param "speed_tolerance"

/-- The follower and the leader both occupy the lane passed. -/
def bothOccupy : Formula :=
  .and (.atom "rel_occupies" [aFollower, aLane] []) (.atom "rel_occupies" [aLeader, aLane] [])

/-- The leader is ahead of the follower in the same lane, along the lane direction. -/
def leaderAhead : Formula := .atom "rel_ahead_behind_in_lane" [aLeader, aFollower] []

/-- Their headings are aligned within the same-direction tolerance. -/
def aligned : Formula := .atom "rel_same_direction" [aFollower, aLeader] [pSameDirectionTolerance]

/-- The follower moves faster than the speed tolerance. -/
def moving : Formula := .cmp (.measure "kin_speed" [aFollower]) .gt pSpeedTolerance

/-- Road user `o` occupies the lane passed and lies ahead of the follower and behind the leader. -/
def between (o : Arg) : Formula :=
  .and (.atom "rel_occupies" [o, aLane] [])
    (.and (.atom "rel_ahead_behind_in_lane" [o, aFollower] [])
          (.atom "rel_ahead_behind_in_lane" [aLeader, o] []))

/-- No road user of the scene, whatever its class, lies between them in that lane. The follower and
    the leader themselves are excluded by the strict ordering: neither is ahead of itself. -/
def nothingBetween : Formula := .not (.existsUser "o" (between (.var "o")))

def body : Formula :=
  .and bothOccupy (.and leaderAhead (.and aligned (.and moving nothingBetween)))

def concept : Concept :=
  { id := "drv.interaction.following"
    contract := "The follower travels directly behind the leader in the lane `lane`, the lane region the caller passes: the follower and the leader both occupy that lane (rel.occupies), the leader is ahead of the follower in the same lane along the lane direction (rel.ahead_behind_in_lane), their headings are aligned within the same-direction tolerance (rel.same_direction), the follower moves faster than the speed tolerance (kin.speed), and no other road user of the scene, whatever its class, both occupies that lane (rel.occupies) and is ahead of the follower and behind the leader (rel.ahead_behind_in_lane). A relation at one observation. A road user that lies ahead of the follower and behind the leader only through other lanes, without occupying the lane passed, is not between them. Not denoted: how close the follower is (the caller reads rel.surface_gap), a road user ahead in another lane, or an overtaking."
    definition := none
    args := [("follower", .track), ("leader", .track), ("lane", .region)]
    params := [⟨"same_direction_tolerance", .ratio⟩, ⟨"speed_tolerance", .metrePerSecond⟩]
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.interaction.following
