# Plan — batch 34

## NRS_486_351_2 (NRS-486-351-2, with NRS 486.351(3) as supplementary context)

**Decision.** One node, subject `s` of the admitted aggregates `DEF-NRS-486-041::motorcycle`,
`DEF-NRS-486-038::moped` and `DEF-NRS-486-057::trimobile`. The trimobile is claimed through its
admitted aggregate, not the class atom `ru.trimobile`. The obligation span
"abreast of or overtake or pass another vehicle within the same traffic lane" is one prohibition
with alternative acts, so the line gets one node, not two. The node is violated when either of the
following holds for some other road user `b` of the vehicle aggregate:

- **(A)** `s` is abreast of `b` (`drv.interaction.abreast`) while both footprints overlap one lane,
  and subsection 3 does not except it.
- **(B)** `s` passes `b` from behind (`drv.interaction.passes_from_behind`), and the two have shared
  a lane at every observation since `s` was last wholly behind `b` (`drv.interaction.wholly_behind`
  under `since`).

Under (B), an overtaking made from an adjacent lane is not "within the same traffic lane". A "pass"
that does not complete an overtaking means being side by side within the lane, so (A) carries it.
That reading is disclosed as a narrowing.

`b` is quantified inside the obligation, not made a binder. So a motorcycle alone in the scene is
judged, and it complies (the `permit` scenario).

**Reversal signal:** label disagreement on a lawful pass made from an adjacent lane and finished
back in the original lane (`branch_6`), or on a lane split inside one lane that does not complete.

**Subsection 3 (exception, meets_duty).** Riding two abreast is excepted only when all of these
hold:

- Both road users are motorcycles or mopeds. A trimobile is never covered (`branch_4`).
- Both drivers consent. This is the new declared fact `fact.consent_to_travel_abreast`, kind
  `consent`, subjects `user_pair`, read for (s, b) and for (b, s). "Of the drivers" is plural, so
  the consent of both is needed.
- The rank in that lane holds no more than the literal two: the road users abreast of `s` on that
  lane, plus `s` itself, number at most two (`branch_3`).

The exception lifts only branch (A). Subsection 3 permits riding abreast, not overtaking within the
lane (`branch_5`). `branch_1` and `branch_2` differ only in the second driver's consent, which
shows that one-sided consent is weaker than what the words require.

**Reversal signal:** an operator ruling that one driver's consent suffices, or that subsection 3
also permits passing within the lane.

**Other decisions:**

- **"Except as provided in subsection 3"** is boilerplate. It only connects the prohibition to the
  subsection 3 spans, which carry the exception's content. Subsection 3 is not a corpus node, so
  there is nothing to compose.
- **"a person shall not drive"** is one subject span on `ru.subject`, reusing the index mapping of
  "a person". It carries an `observable_reading` narrowing of category `agency`, and so does
  "be operated" / "the drivers". Being abreast needs no motion: a vehicle brought to rest beside
  another in the same lane is still driven abreast of it.
- **"traffic lane"** is mapped to `st.lane` only, as the mapping index does for NRS_486_341 and
  NRS_486_351_1. The definitions table lists "traffic" for this law, but here the word only names
  the lane and decides no road user's membership, so `DEF-NRS-484A-285::traffic` is not claimed.
- **Parameters.**
  - `p.following_heading_tolerance` is proposed again with its earlier value and convention.
  - `p.in_lane_abreast_lateral_gap` is new, set to a lane width (3.7 m). It makes the abreast
    concept's lateral bound decide nothing that the shared lane does not already decide. The
    existing rider value `p.abreast_lateral_gap` (1.0 m) would miss a motorcycle at one edge of a
    wide lane beside a car at the other.
  - **Reversal signal:** a reviewer preferring a dedicated "side by side in one lane" concept with
    no lateral bound.
- **Blind scenario.** It masks `rel.longitudinal_overlap` with `kin.extent` and `rel.surface_gap`,
  so that Core cannot recompute the overlap.

## For the operator

- New declared fact `fact.consent_to_travel_abreast` (consent, user_pair). A source declares it
  from a group-ride or formation record. Without such a record, riding two abreast stays unknown
  rather than excepted.
- New parameter `p.in_lane_abreast_lateral_gap` = 3.7 m (AASHTO 12 ft lane), awaiting review.
- No gaps were filed.
