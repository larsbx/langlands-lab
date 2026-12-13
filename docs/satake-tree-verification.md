# Satake abstract-tree proposal (partial closure)
PR #31 merged, head 0b88d52c19670067f1fbc8aa189736261cb02d80,
merge 6923f24264f56b572916d6d517b3639d31889194.
Main Satake.lean blob d63f2bfa3699e6a99bdf51cf864634258998f977.
Main roadmap blob e177a9937de8b71a5c45c6c7560d68574795179d.

Lean 4.34.1 compiled the unmodified fetched Satake.lean and the proposed
SatakeTree.lean against its olean. See axiom-audit.txt: no choice or sorry.
Independent Python control passes (q=1,2,3,5; radius six; all target
vertices and n=1..5; horocycle profiles n=0..5).
At proposal time no full repository build or hosted CI was run.

## Proven
* Local parent-map down/up backtrack, orientation word no-turn lemma,
  signed height formula.
* Actual list-of-vertex-walk enumeration, uniform branching length
  and first-edge-list length; profile_eq_sat composes it with existing
  Satake polynomial. The offRay lists and their sizes are explicit inputs.
* Spherical Hecke kernel relations by finite literal neighbor enumeration
  with a radial-star interface; polynomial recurrence compositions.

## Still open
The radial-star split is supplied as data, not derived from connected
acyclic graph axioms. Also missing: prove the offRay list is the children
list of the correct ray vertex with precisely the inbound edge deleted;
prove path uniqueness, exhaustiveness and endpoint injectivity for
profile (it counts walks, not distinct vertices without these theorems).
This is not yet an unconditional general abstract-tree proof.
Then identify actual PGL2 lattices, adjacency, distance, Busemann heights,
double cosets and convolution; existing lattice checks are computed data.
Do not mark the roadmap closed. No claim of new Langlands reciprocity.

## Integration
The module is imported by the aggregate and audited by Audit.lean.\n