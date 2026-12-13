# Roadmap: from instances of known theorems to proofs of conjectural statements

Status: a plan. Nothing below is started unless it is marked done. Each stage names what would
become PROVED, what stays IMPORTED, and the Lean theorem or test that would mark it complete.
The [dossier](dossier.md) remains the ledger of what is actually established here.
The [conjecture and open-question register](conjectures.md) records the distinct
literature status, scoped theorems, and the December 2026 frontier. Refer to its
LG-R01–R11 entries for the local acceptance boundaries; an external announcement
or preprint does not change the lab's proof state.

## What "proving theorems from the conjectures" can mean here

The lab cannot prove the Langlands conjectures in general, and no stage below claims to. It
works with explicit objects, finite coefficients and exact arithmetic, so its proofs are about
specific curves, specific forms, or algebraic structures with finite data. Within those limits,
three kinds of progress are possible. They are listed from closest to farthest from what
exists today.

1. **Closing a proved chain.** Some steps of a known proof are already formalized here. The
   remaining steps can be formalized too, so that the statement rests on fewer imported
   theorems. The GL₂ excursion chain is the main example.
2. **Proving a conjectural statement for one object.** Some theorems turn a finite computation
   into a proof that a specific object satisfies the conjecture. The model is the Faltings–Serre
   method, which proves that two Galois representations are isomorphic from finitely many trace
   comparisons. Each certificate is a theorem about that object, even where the general
   conjecture is open.
3. **Conditional theorems.** A conjecture can be stated as an explicit hypothesis in Lean and
   its consequences proved. The logical dependence then becomes exact, and when the conjecture
   is proved, the consequence follows. The lab already does this in one place: the mod-ℓ image
   theorems take the Eichler–Shimura relation as a hypothesis.

## Where the lab stands

- **Proved in Lean.** The excursion relations imply a character for GL₁ (`gl1_character`) and a
  2-dimensional pseudocharacter for GL₂ over every commutative semiring
  (`gl2_ring_pseudocharacter`). A 2-dimensional pseudocharacter is the trace of an explicit
  representation in the split, absolutely irreducible case, for every group (`pseudochar_rep`).
  The finite-field completion covers all five branches and semisimple
  conjugacy uniqueness for finite groups (`pseudochar_finite_group_field`), with explicit
  case decisions for arbitrary source groups (`pseudochar_finite_field_cases`).
  `excursion_finite_group_field` composes the finite-source result.
  `pseudochar_finitely_generated_field` and `pseudochar_compact_continuous`
  extend it to finitely generated and explicitly compact, trace-locally-constant sources.
  Satake for PGL₂ holds for every q, from two inputs computed on the tree.
- **Certified in the kernel.** The mod-ℓ Galois images of the lab's 15 elliptic curves (Cremona's
  11a1 to 101a1): S₃ or C₂ for ℓ = 2, full GL₂(𝔽_ℓ) for every prime ℓ from 7 to 31, and for ℓ = 5
  on 14 curves, with Eichler–Shimura as the one imported step.
- **Computed, both sides.** Trace formulas, Jacquet–Langlands at prime level, geometric class
  field theory for GL₁ on 37a1, and Drinfeld's dictionary for specific curves over 𝔽₂(t) and
  𝔽₃(t).

## Stage 1: GL₂ reconstruction with finite coefficients (PROVED in stated scope)

**Theorem.** Over an arbitrary finite field of odd characteristic, every
rank-two trace pseudocharacter on a finitely generated group has a semisimple GL₂
realization, unique up to simultaneous base-field conjugacy.
`pseudochar_finitely_generated_field` proves this in core Lean; the finite-source
theorem is preserved, and `pseudochar_compact_continuous` proves the corresponding
locally constant realization under explicit compactness and product-neighborhood
hypotheses, without finite generation. `pseudochar_finite_field_cases` applies to
arbitrary groups with explicit trace-case decisions. See [dossier §§3.9c–f](dossier.md).

| Substage | Status and Lean endpoint |
|---|---|
| 1.1 | PROVED — split nonzero pairing, actual basis and conjugator: `pseudochar_rep_unique`. |
| 1.2 | PROVED — split zero pairing: `pseudochar_rep_reducible`, `split_reducible_unique`. |
| 1.3 | PROVED — nonsplit quadratic reconstruction: `Quad.fieldLaw`, `finite_norm_surjective`, `quadratic_reducible_descend`, `quadratic_irreducible_descend`, `nonsplit_unique`, `conjugacy_descends`. |
| 1.4 | PROVED — repeated roots and uniqueness: `repeated_character`, `repeated_unique`. |
| 1.5 | PROVED — positive row-separation bound, finite generator saturation and finite probe completeness; `pseudochar_finitely_generated_field`. |
| 1.6 | PROVED — two compactness passes and the trace-row group quotient; `pseudochar_compact_continuous` (explicit topology hypotheses). |
| 1.7 | PROVED — compact directed finite-quotient cylinder basis + pointwise trace continuity imply factorization and continuous realization on one actual quotient; `pseudochar_profinite_factor`. |
| 1.8 | PROVED — square-zero lifting, native prime-power transition, split and nonsplit unit-pairing inverse-limit realization and integral conjugacy; `split_adic_realization`, `nonsplit_adic_realization`, `split_adic_unique`, `nonsplit_adic_unique`. |
| 1.9 | PROVED in scope — both zero-pairing tower branches and compatible character sums. REFUTED — unrestricted residually reducible integral realization (`AdicCounterexample.no_adic_integral_realization`). |
| Composition | PROVED — `excursion_finite_group_field`, `excursion_finitely_generated_field`, `excursion_compact_continuous`, `excursion_profinite_continuous`. |

Finite coverage discharges the branch choices. Without finite generation,
compact coverage or supplied trace-case decisions, general constructive
existence is still open; only the double-negated existence and stable
row-separation bound hold unconditionally. Characteristic two is excluded.
The geometric construction of excursion data remains IMPORTED. The finite-field
profinite adapter now consumes the compact directed quotient basis and
pointwise trace continuity directly (§3.9e). Concrete Galois data still must instantiate these hypotheses.
The integral unit-pairing branches now lift with literal matrix
compatibility, integral uniqueness and coordinatewise continuity.
LG-R11 retains the fraction-field/topology adapter, concrete Galois
inputs, and characterization of the admissible residually reducible
cases; the unrestricted integral claim is formally refuted.

## Stage 2: prove modularity of specific curves by the Faltings–Serre method

**Goal.** For a specific elliptic curve E over ℚ and a newform f computed in the lab, prove
that their 2-adic Galois representations have isomorphic semisimplifications, so E is modular,
from finitely many trace comparisons.

**Criteria to be used (IMPORTED).** Choose and state an exact Livné or Faltings–Serre
criterion before generating a certificate. There is no general rule that equal residual
semisimplifications and an arbitrary finite list of matching traces suffice. The two continuous
2-adic representations need a specified coefficient field and stable lattices, controlled
ramification outside S (including 2), and matching determinant characters. The applicable
residual and test-set hypotheses must also be established.

- **C₂ curves.** 17a1, 73a1 and 89b1 have certified curve-side image C₂ (§3.8), hence trivial
  residual semisimplification. This suggests Livné's even-trace criterion; it does not yet
  verify that criterion on the form side. Establish residual trace/determinant conditions
  on both sides and a non-cubic test set in the elementary 2-extension unramified outside S.
- **S₃ curves.** The other twelve have curve-side image S₃. Establish isomorphism of the
  two residual representations, not just equality of their abstract image groups. A
  Faltings–Serre comparison then needs the relevant finite deviation extensions and test
  primes detecting them, with completeness justified from the ramification bounds.

**What the lab already supplies.** Curve-side residual certificates, exact point counts,
and Brandt/modular-symbol computations. It does not yet supply the complete comparison
extensions, a sufficient test set, or the form-side residual identification.

**Steps.**

1. Identify and certify the actual normalized weight-2 eigenform (including its level,
   character and coefficient field). Import the existence of its 2-adic Galois representation,
   its Frobenius/Hecke compatibility and ramification properties; this is not the modularity
   theorem for E and must not assume the desired curve–form match.
2. Establish matching determinants, ramification bounds and the chosen criterion's residual
   hypotheses; construct the auxiliary extensions and certify the test-set sufficiency.
3. Compute a_p(E) by exact point counts and a_p(f) independently on that test set. A finite
   kernel equality check supplies this premise, not the global comparison theorem.
4. Record one certificate per curve as finite checked data with the global conclusion
   conditional on the named IMPORTED criterion and form-side Galois construction. State
   separately any bad-place compatibility needed for an equality of complete L-functions.

For the criterion hypotheses and extension computations, see Dieulefait–Guerberoff–Pacetti,
[§§3–4](https://www.famaf.unc.edu.ar/~apacetti/papers/Mod.pdf). Its algorithms are for imaginary
quadratic fields; a ℚ implementation must state its own applicable specialization.

**Honest scope.** Modularity of these curves is already a theorem (Wiles; Taylor–Wiles;
Breuil, Conrad, Diamond and Taylor). The proposed certificates avoid invoking that theorem
for E, but still depend on imported Galois constructions and comparison criteria. They are
not self-contained Lean proofs of modularity.

**Toward open cases (LG-R07).** The same method has proved modularity for individual
objects where no general theorem applied at the time. Examples include elliptic curves
over imaginary quadratic fields (Dieulefait, Guerberoff and Pacetti) and paramodularity of
particular abelian surfaces (Brumer, Pacetti, Poor, Tornaría, Voight and Yuen).

The field ℚ(i) is no longer an open general modularity case: Caraiani–Newton
([arXiv:2301.10509](https://arxiv.org/abs/2301.10509);
[accepted October 19, 2026](https://spiral.imperial.ac.uk/entities/publication/37d35cb0-d7cd-4bb1-aee9-f5a7c5e1aa09))
prove modularity of every elliptic curve over each imaginary quadratic field
where X₀(15) has rank zero, including ℚ(i). Use a Bianchi modular-form oracle over
ℚ(i) as a calibration against established results. For possible new instances, select a
field and curve not covered by that theorem or other applicable modularity results;
record the coverage check before asserting novelty. For genus 2, test coverage against
the [Boxer–Calegari–Gee–Pilloni modularity theorems](https://arxiv.org/abs/2502.20645)
as well as existing instance proofs, and distinguish modularity from the exact
paramodular level and all-local-factor match.

A Bianchi or Siegel paramodular oracle remains a substantial new project at the
horizon of Stage 2, not a near-term step. See LG-A10, LG-A11 and LG-U01 in the
[register](conjectures.md).

## Stage 3: prove instances of Drinfeld's dictionary from finitely many places

Over 𝔽_q(t) the correspondence for GL₂ is a theorem (Drinfeld). The goal here is instance
proofs: that a given elliptic curve over 𝔽_q(t) corresponds to a given eigenform on the tree,
checked at finitely many places rather than all.

- **Mechanism.** Strong multiplicity one, with an effective bound in terms of the conductor,
  can reduce a comparison of two established automorphic representations to finitely many
  places. A curve is not itself an automorphic representation: either import Drinfeld to
  attach one, or state a separate effective Galois comparison criterion. No such bound is
  currently implemented here. Specify its hypotheses and certify conductors, local factors
  and test-set sufficiency before interpreting a finite match globally. The bound and degree formula for the
  L-functions (Grothendieck–Ogg–Shafarevich) stay IMPORTED. The proposed work would compute that bound for
  the curves in §3.4 of the dossier and check the a_𝔭 below it in the kernel.
- **Satake inputs as theorems.** This is already an open item: prove the walk model of the tree
  seen from an end, and the relation A₁A_n = A_{n+1} + qA_{n−1}, for the abstract (q+1)-regular
  tree. Satake then holds with no computed inputs.

## Stage 4: conditional theorems, with conjectures as explicit Lean hypotheses

The mod-ℓ image theorems already show the pattern: the Frobenius trace and determinant
equalities enter as hypotheses, and the image is the conclusion. This stage makes the pattern
systematic.

1. **Congruences from Sturm's bound.** Sturm's theorem (IMPORTED) says two modular forms of
   given weight and level that agree mod ℓ up to an explicit bound agree mod ℓ in every
   coefficient. With it, a finite kernel check proves a congruence between two forms; it does
   not prove modularity of a residual Galois representation.
   An instance of Serre's theorem requires a continuous, odd, absolutely irreducible residual
   representation, the predicted weight/level, a form-side Galois representation and a
   justified identification with it. Sturm alone does not supply that identification.
2. **A hypothesis structure for a Galois–automorphic match.** Define a Lean structure stating
   that a_p(E) equals the Hecke eigenvalue λ_p(f) for every good prime p. Prove its consequences
   for specific E and f: the Hecke recursions for a_{p^k}, the mod-ℓ images, and congruences
   between curves. When the matching is proved for an instance (Stage 2), the consequences
   follow without the match hypothesis, but retain all imported dependencies of Stage 2.

**Excluded.** Analytic statements such as Sato–Tate equidistribution, non-vanishing of
L-functions, and zero statistics. The lab works in exact arithmetic without analysis.

## Order of work

| stage | deliverable | becomes PROVED or KERNEL | stays IMPORTED | prerequisite |
|---|---|---|---|---|
| 1.1–1.2 | **DONE** split uniqueness and reducible case | `pseudochar_rep_unique`, `pseudochar_rep_reducible`, `split_reducible_unique` | none | split roots and field/half laws |
| 1.3–1.9 | **DONE in scope** finite fields and finitely generated or compact locally constant sources; arbitrary source with explicit decisions | `pseudochar_finitely_generated_field`, `pseudochar_compact_continuous`; base-field uniqueness | no algebraic reconstruction/descent theorem imported | finite field carrier, odd characteristic, generation/compact coverage or case decisions |
| 4.1 | Sturm congruences | per-pair congruence certificates | Sturm's theorem | modular-symbol coefficients |
| 2.1–2.4 | modularity of the 15 curves by Faltings–Serre | one certificate per curve | Livné / Faltings–Serre; form-side Galois construction | residual identification, ramification and test-set sufficiency |
| 3 | Drinfeld instances from finitely many places | per-curve certificates; Satake inputs | effective comparison, GOS; Drinfeld if used | §3.4 data and justified bound |
| 4.2 | match hypothesis and its consequences | conditional theorems per curve | the match, until Stage 2 supplies it | 2.4 |
| 2 horizon | Bianchi oracle calibration over ℚ(i), then eligible not-yet-covered objects, or Siegel paramodular oracle | instance certificates; possible conjectural instances only after coverage check | the method's criteria | a new automorphic oracle and literature eligibility review |

Stage 1 is proved in its finite-group scope, with the explicit case-decision
boundary for arbitrary groups. Prioritize the abstract-tree Satake input proof
in Stage 3 next, and keep LG-R11 continuity and compatible ℓ-adic reconstruction separate.
Stages 2–4 supply comparison and conditional certificates with precise imported
dependencies. The Stage 2 horizon requires new automorphic computations and an
applicable comparison theorem; this roadmap makes no claim of novelty.

Beyond these stages, the new function-field Arthur and Ramanujan work
(LG-F01–F04) motivates a possible higher-rank finite-excursion/Satake laboratory
(LG-R08). First isolate the exact dual-group invariants, parameter or nilpotent-orbit
hypotheses and adversarial controls. This is exploratory, not a stage toward
claiming a proof of geometric Langlands or the Arthur multiplicity formula.
The lab has not audited the new manuscripts or adopted them as imported theorems.

## Discipline for every stage

- Each result lands in the dossier labelled COMPUTED, PROVED or IMPORTED, with every imported
  theorem named.
- Instance proofs name the exact object. None is described as proving "the conjecture".
- The axiom audit still allows only `propext` and `Quot.sound`, and the Lean gate still fails,
  never skips.

### LG-R11 follow-up: nonunit weighted pairings

The weighted quadratic algebra now has an integral realization whenever
the weight is a witnessed quadratic norm, even when the witness is a
nonunit. The construction is `v ↦ av + bz·bar(v)`, with
(N(z)=p); it never divides by the pairing. A coherent norm witness
gives a realization over the literal coefficient inverse limit.
In a fixed companion basis the traceless orthogonal anchor forces a
norm witness (hence the mod-9 obstruction is retained).
For a supplied scalar factorization (z=r w) with primitive residual
factor in a nonsplit quadratic field, (N(z)=r^2 N(w)) and the latter
norm has nonzero residue. The existing Newton correction lifts the
unit part before scaling. These are proved criteria, not a complete
classification of arbitrary nonunit trace pseudocharacters.
The literal adic uniformizer factorization is now proved from a
supplied finite nonzero coordinate (`witnessed_uniformizer_factor`);
its exponent is the unique first nonzero coordinate. A nonzero
residual scalar has an actual inverse, and finite-field norm
surjectivity plus recursive Newton lifting gives coherent norm
witnesses for every such scalar. The nonsplit norm-image criterion
`adic_norm_valuation_iff` says exactly that the witnessed nonzero
weight exponent is even; zero is also a norm. A zero/nonzero-coordinate
decision remains explicit, and the residual field, nonsquare and
half hypotheses are retained. The direct weighted realization and
companion-anchor obstruction compose with this criterion.

Next prove the general simple-root companion-basis and weighted-algebra
adapter for integral trace data. Then treat split nonunit and repeated-root
branches, integral lattice conjugacy and the fraction-field and concrete
Galois/continuity adapters. The norm-image theorem does not itself
prove a general integral pseudocharacter realization.
