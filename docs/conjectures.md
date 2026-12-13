# Langlands conjectures and open questions

**Status review: 2026-12-11.** This is a research register, not a proof ledger.
It tracks the central conjectural directions of the Langlands program, important
scoped theorems, and the questions that the lab can actually investigate. It is
not a catalogue of every conjecture in automorphic representation theory.
The [dossier](dossier.md) remains the authority for local COMPUTED, PROVED and
IMPORTED claims; the [roadmap](roadmap.md) orders implementation obligations.

## What is being compared?

For an elliptic curve $E$ over a number field $F$, at a good finite place
$v$ of residue cardinality $q_v$, set
$a_v(E)=q_v+1-\#\widetilde E(\mathbb F_{q_v})$, with $\widetilde E$ the reduction.
With the usual weight-two arithmetic normalization, its local Euler polynomial is

```math
P_v(T)=1-a_v(E)T+q_vT^2.
```

Reciprocity predicts an automorphic representation with the same local
polynomials. Functoriality instead predicts a transfer *between automorphic
representations* induced by a map of dual groups. For instance, at an
unramified place a map of dual groups sends a Satake conjugacy class to another
one. Geometric Langlands replaces functions and representations with
categories of sheaves. These are related but different questions: verifying
a finite list of $P_v$ at tested places proves neither global reciprocity nor a categorical
equivalence.

### Reading the register

- **ESTABLISHED**: the precise scoped statement is a theorem in the literature;
  not necessarily proved in Lean here.
- **PARTIAL**: substantial cases are established but the stated general
  problem is not closed by those cases.
- **OPEN**: the stated general question remains unresolved in the literature
  checked for this review; this is not a proof of absence of a new result.
- **ANNOUNCED / PREPRINT CLAIM**: an announcement or manuscript reports a
  result; the lab has inspected the statement, not independently checked the
  proof. These labels never mean the entire broader conjecture is closed.
- **LAB OPEN**: missing proof, construction or certificate in this repository,
  even if a corresponding theorem is already established elsewhere.

The IDs below are stable tracking handles, not names for newly invented
conjectures. A broad conjecture can have more than one scoped row. Statuses
refer to that row's scope only, and must not be inherited by a stronger row.

## 1. Classical arithmetic Langlands

Let $F$ be a global field, $F_v$ a completion, $G/F$ a reductive group,
and ${}^LG$ its L-group (the dual group together with the appropriate Weil
or Galois action).

| ID | Question and scope | Status and established boundary | Remaining question / lab connection |
|---|---|---|---|
| LG-A01 | **Class field theory:** reciprocity for GL₁, locally and globally. | ESTABLISHED. Local and global Artin reciprocity; geometric rank-one class field theory, with ramification via ray classes and generalized Jacobians. | No open general GL₁ reciprocity claim here. Branch 1 constructs finite examples, not arbitrary local systems; Branch 3 computes Carlitz reciprocity. |
| LG-A02 | **Global reciprocity over number fields:** match irreducible motives / suitable geometric Galois representations with cuspidal algebraic GLₙ automorphic representations, compatibly with local factors. | PARTIAL. Modularity over ℚ and many Galois-construction and automorphy-lifting results; general reciprocity is not established ([Calegari, ICM 2022](https://ems.press/books/standalone/274/5411)). | Existence in both directions, correct algebraicity and ramification hypotheses, full local-global compatibility; the lab has no general number-field construction. |
| LG-A03 | **Global functoriality:** for an appropriate L-homomorphism ${}^LH\to{}^LG$, lift automorphic data on $H$ to $G$ with compatible unramified Satake parameters. | PARTIAL. Base change, Jacquet–Langlands and many transfers; all symmetric-power lifts for holomorphic Hecke eigenforms ([Newton–Thorne II](https://arxiv.org/abs/2009.07180)). See [Arthur's introduction](https://www.math.utoronto.ca/arthur/pdf/Introduction_to_Langlands_Functoriality_June29.pdf). | General transfers (including beyond holomorphic forms and for exceptional groups), ramified compatibility and existence. Branch 2 checks a very specific Jacquet–Langlands comparison. |
| LG-A04 | **Global GLₙ over function fields:** match cuspidal representations with finite-order central character and irreducible continuous rank-$n$ ℓ-adic Galois representations unramified outside finitely many places, with finite-order determinant and $\ell\ne\operatorname{char}F$, in the compatible normalization. | ESTABLISHED (Drinfeld for rank 2; [L. Lafforgue, 2002](https://doi.org/10.1007/s002220100174) for general rank). | The lab's examples and finite comparison criteria are not new cases of the general theorem. The explicit curve–form binding in Stage 3 is still LAB OPEN. |
| LG-A05 | **Global correspondence for general reductive groups over function fields:** identify the occurring parameters and their automorphic packets, multiplicities and compatibility at all places. | PARTIAL. [V. Lafforgue](https://arxiv.org/abs/1209.5352) constructs a canonical cuspidal decomposition indexed by semisimple global parameters, automorphic → Galois. | A general converse, occurrence and packet multiplicities are not consequences of that direction. See LG-A06 and the geometric work below. Branch 3 formalizes restricted excursion identities, not shtuka cohomology. |
| LG-A06 | **Arthur classification and global multiplicity formulas:** classify discrete automorphic spectra via Arthur parameters, with an auxiliary SL₂ and component-group multiplicities. | PARTIAL. Arthur's endoscopic classification for quasi-split symplectic and special orthogonal groups is established in its scope ([2013 monograph](https://doi.org/10.1090/coll/061)); function-field progress is tracked at LG-F01–F03. | General groups/inner forms, identification of occurring enhancements, and full packet multiplicities, including ramified data. A semisimple excursion parameter alone is not an Arthur parameter. |
| LG-A07 | **Generalized Ramanujan–Petersson:** tempered local components of cuspidal GLₙ representations (and globally generic cuspidal representations for the appropriate more general groups). | PARTIAL. Deligne's bounds for holomorphic modular eigenforms and Lafforgue's function-field GLₙ purity are established; many other bounds and cases. For arbitrary cuspidal representations of a general group temperedness need not hold without a genericity hypothesis; Arthur parameters account for non-tempered cases. | Number-field Maass/higher-rank cases and unrestricted generic versions; see LG-F01–F03 for 2026 claims. Branch 2 tests the polynomial root bound in finite examples rather than proving analytic temperedness. |
| LG-A08 | **Strong Artin conjecture:** every irreducible finite-image complex Galois representation of dimension $n$ over a number field is automorphic on GLₙ with matching Artin factors. | PARTIAL. Class field theory and many solvable and odd 2-dimensional cases; the [2026 generalized-octahedral preprint](https://arxiv.org/abs/2609.38231) claims the remaining solvable projective-image case in dimension 3. | General finite-image representations, including beyond solvable cases. Artin holomorphy is a weaker analytic prediction, not the same assertion. |
| LG-A09 | **Fontaine–Mazur:** irreducible continuous ℓ-adic representations of number-field Galois groups that are unramified almost everywhere and potentially semistable at places above ℓ should arise from geometry up to the usual Tate-twist formulation. | PARTIAL. Extensive regular, odd GL₂ modularity results. [Towards Fontaine–Mazur for GL₂ (2026)](https://arxiv.org/abs/2608.07186), introduction, specifies the remaining hypotheses in its $p=2$ work and distinguishes potential automorphy from automorphy. | Arbitrary ranks, base fields, weights and parity, and exact missing cases of the modularity version. Finite residual images are not geometricity or ℓ-adic continuity certificates. |
| LG-A10 | **General number-field elliptic-curve modularity:** every elliptic curve over a number field should have the corresponding weight-two arithmetic automorphic representation of GL₂. | PARTIAL. All over ℚ ([BCDT, 2001](https://doi.org/10.1090/S0894-0347-01-00370-8)); all over real quadratic and totally real cubic fields ([Derickx–Najman–Siksek](https://arxiv.org/abs/1901.03436)); all over imaginary quadratic fields satisfying the Caraiani–Newton rank condition, including ℚ(i), ℚ(√−2), ℚ(√−3), ℚ(√−5) (see LG-U01). | General number fields; choose potential new instances outside applicable theorems, not merely outside ℚ. A Bianchi oracle over ℚ(i) is now a known-theorem calibration. |
| LG-A11 | **Paramodularity of abelian surfaces:** in the typical case over ℚ with geometric endomorphism ring ℤ, seek a weight-two paramodular eigenform with matching spin L-function and predicted conductor/level. | PARTIAL. Explicit instances via [Brumer et al.](https://arxiv.org/abs/1805.10873); [Boxer–Calegari–Gee–Pilloni (2025 manuscript)](https://arxiv.org/abs/2502.20645) prove modularity for a positive proportion subject to ordinarity, distinguishedness and specified torsion-image/local hypotheses. | General surfaces and the full exact paramodular conductor and local matching statements. Stage 2 needs independent degree-four Frobenius and Siegel Hecke oracles and a sufficient comparison criterion. |
| LG-A12 | **Galois representations for general reductive groups over number fields (Buzzard–Gee):** attach an L-group-valued Galois representation to an L-algebraic automorphic representation, with matching unramified parameters. | PARTIAL. See [Buzzard–Gee](https://www.ma.imperial.ac.uk/~buzzard/maths/research/papers/bgagsvn.pdf), §§2–3, for L-algebraicity, the precise normalization and the conjectural general construction. | General groups and nonregular representations; compatibility with functoriality. A conjectural global Langlands group organizing *all* automorphic parameters is a further question, not the ordinary absolute Galois group. |
| LG-A13 | **Selberg eigenvalue conjecture:** every Maass cusp form for a congruence subgroup of SL₂(ℤ) has Laplace eigenvalue $\lambda\ge1/4$. | OPEN for the general statement; Selberg's $3/16$ and Kim–Sarnak's $975/4096$ are lower bounds. See [Automorphic Density Theorems and Applications, ICM 2026](https://doi.org/10.1137/25M1794905). | Archimedean part of the Ramanujan problem in this scope. Branch 2's finite-field Brandt spectral bound is not a proof of this hyperbolic Laplacian bound. |

## 2. Local and integral correspondence

| ID | Question and scope | Status and established boundary | Remaining question / lab connection |
|---|---|---|---|
| LG-L01 | **Classical local Langlands:** describe irreducible smooth representations of $G(F_v)$ by enhanced L-parameters, allowing nontrivial packets. | PARTIAL for general nonarchimedean reductive groups. GLₙ local correspondence is established (Laumon–Rapoport–Stuhler in equal characteristic; Harris–Taylor, Henniart, [Scholze](https://arxiv.org/abs/1010.1540) in mixed characteristic); many classical groups are classified. | Full packets, character identities, inner forms and compatibility for arbitrary groups, not just semisimple/unramified parameters. |
| LG-L02 | **Local-global compatibility:** identify the local Langlands parameter of a local automorphic component with the restriction of the global Galois parameter, including monodromy and inertia. | PARTIAL. Broad established cases for GLₙ, but exact hypotheses depend on coefficient characteristic, weight and place; [Scholze](https://arxiv.org/abs/1010.1540) and [Caraiani–Newton](https://arxiv.org/abs/2301.10509) give examples. | Arbitrary ramified places, torsion/nonregular settings and general groups. Matching good-prime traces does not certify bad-place Euler factors or conductor. |
| LG-L03 | **Categorical local Langlands / Fargues–Scholze:** compare sheaves on the bundle stack of the Fargues–Fontaine curve with spectral categories of L-parameters. | PARTIAL. [Fargues–Scholze](https://arxiv.org/abs/2102.13459) construct spectral action, geometric Satake and semisimple parameters. [2026 generic-parameter work](https://arxiv.org/abs/2610.38954) explicitly uses additional forthcoming/conjectural compatibilities. | General categorical equivalence, full parameter including monodromy and classical LLC agreement. Branch 3's ordinary tree Satake construction is not this equivalence. |
| LG-L04 | **p-adic Langlands:** match p-adic Galois representations with appropriate p-adic group representations. | PARTIAL. [Colmez–Dospinescu–Paškūnas](https://arxiv.org/abs/1310.2235) for GL₂(ℚₚ); [Dotto–Emerton–Gee (2026 preprint)](https://arxiv.org/abs/2603.26887) report a fully faithful categorical functor with fixed central character for $p\ge5$. | Higher rank, fields beyond ℚₚ, full categorical and local-global compatibility statements. This is not the complex/ℓ-adic LLC of LG-L01. |
| LG-L05 | **Residual modularity and Serre weights:** modularity of continuous odd irreducible two-dimensional representations of $G_{\mathbb Q}$ over $\overline{\mathbb F}_p$, and generalizations of weight/level recipes. | PARTIAL as a family: the classical Serre conjecture over ℚ is a theorem (Khare–Wintenberger, 2009; see the [2026 Fontaine–Mazur introduction](https://arxiv.org/abs/2608.07186)); higher-rank and general-field formulations have further conjectural cases. | Exact residual representation identification and comparison; a finite trace match or an abstract Galois image is not a modularity proof. Stage 4 needs a form-side representation. |

## 3. Geometric and relative directions

For a smooth projective connected curve $X$ over a characteristic-zero field in the
de Rham formulation, write $\operatorname{Bun}_G(X)$ for the moduli stack
of $G$-bundles, and $\operatorname{LocSys}_{\check G}(X)$ for the derived
stack of local systems for the dual group. The unramified categorical
prediction takes the form

```math
D(\operatorname{Bun}_G(X))\simeq
\operatorname{IndCoh}_{\mathrm{Nilp}}(\operatorname{LocSys}_{\check G}(X)).
```

Here the automorphic category is a category of D-modules (with the
appropriate normalization), and the spectral subscript imposes nilpotent
singular support. This is not just a bijection of points or a polynomial
identity.

| ID | Question and scope | Status and established boundary | Remaining question / lab connection |
|---|---|---|---|
| LG-G01 | **Unramified global geometric Langlands in characteristic zero:** the categorical equivalence with its appropriate spectral support and Hecke compatibility for connected reductive groups on smooth projective connected curves. | ESTABLISHED in the scope of the five-paper 2024 proof series ([I](https://arxiv.org/abs/2405.03599) constructs the functor; [V](https://arxiv.org/abs/2409.09856) completes the multiplicity-one step; [IHES](https://www.ihes.fr/en/gaitsgory-glc/) describes the completed unramified theorem). | Do not carry this status over to ramified, quantum, positive-characteristic or arithmetic settings. The lab's GL₁ sheaf functions only illustrate one shadow of it. |
| LG-G02 | **Restricted geometric Langlands in positive characteristic:** equivalence of nilpotent-support ℓ-adic automorphic sheaves and nilpotent-support ind-coherent sheaves on restricted dual local systems. | PARTIAL. [Gaitsgory–Raskin 2025, Main Theorem 1.3.9](https://arxiv.org/abs/2508.02237v1) prove an equivalence onto a union of spectral components under the theory's hypotheses, full in the GLₙ case in scope. Full support is Conj. 1.3.10. A September 2026 preprint claims full support in two restricted regimes (LG-F04). | The remaining scope is not settled by the characteristic-zero theorem; check the stated Lie-theoretic hypotheses and the chosen coefficient/category version. |
| LG-G03 | **Ramified geometric Langlands / local-to-global gluing:** incorporate marked points, level data, tame/wild monodromy and corresponding sheaf categories. | PARTIAL; substantial special cases and constructions. The 2024 global theorem is unramified; 2026 tame-eigensheaf manuscripts in LG-F05 address only specific existence/compatibility claims. | Arbitrary groups, levels, wild ramification, full categorical equivalences and gluing. Branch 1's conductor-2 rank-one instance does not establish higher-rank cases. |
| LG-G04 | **Quantum geometric Langlands:** equivalences between appropriately twisted D-module categories at dual levels. | PARTIAL / PREPRINT CLAIM. An October 2026 manuscript claims the unramified de Rham equivalence at irrational shifted level $c$, with dual level $-1/(rc)$ and lacing number $r$, for connected simple complex groups (LG-F06). | Rational/special/critical levels and more general settings require separate statements; the claimed irrational-level result is not a proof of all quantum Langlands. |
| LG-G05 | **Relative Langlands:** relate spectra and periods on spherical varieties to dual-group data and special L-values. | PARTIAL. Many individual results (Jacquet, Gan–Gross–Prasad, Ichino–Ikeda); see the [2025 relative Langlands survey](https://arxiv.org/abs/2509.18062). | General relative duality, distinguished representations, relative trace formulas and period identities beyond known cases; no relative oracle in this lab. |

## 4. Recent function-field and geometric frontier

These are source-tracking entries, separate from established theorems in
the sections above. Conjecture numbers refer to the cited manuscript
versions, not to this lab. In particular, the source for the September and
October 2026 model-generated manuscripts explicitly cautions that verification
is uneven: [release README, pinned 2026-12-05 revision](https://github.com/openai/math/blob/231fff3d84657fd4e36282e32c099d048bbe6b68/README.md).
No proof audit or Lean replay of those manuscripts was performed for this
review. A title search of the pinned [formalization catalogue](https://github.com/openai/math/blob/231fff3d84657fd4e36282e32c099d048bbe6b68/lean/formalization.yaml)
did not identify a matching Langlands/Arthur–Ramanujan formalization; this is
not proof of absence of formal artifacts elsewhere. The claims are tracked so they are not missed **and** not treated as
settled imports.

| ID | Source-specific claim | Status and boundary | Remaining question / lab connection |
|---|---|---|---|
| LG-F01 | Arthur–Ramanujan for unramified automorphic forms over function fields; canonical filtration. | ANNOUNCED in [Raskin, ICM 2026](https://doi.org/10.1137/25M1810763); [Gaitsgory–Lafforgue–Raskin, arXiv:2603.26925](https://arxiv.org/abs/2603.26925) develops the canonical nilpotent-orbit filtration and poses conjectures linking it to the analytic spectrum (including rationality and Ramanujan–Arthur versions). | Track theorem-by-theorem proofs and versions. The announcement is not a full classification of packets or general ramified Ramanujan. |
| LG-F02 | Rationality of the canonical filtration and finite-level Ramanujan–Arthur decompositions; [GLR v1](https://arxiv.org/abs/2603.26925v1), Conjs. 2.7.3, 3.4.5–3.4.6. | PREPRINT CLAIM: [rationality](https://github.com/openai/math/tree/231fff3d84657fd4e36282e32c099d048bbe6b68/preprints/Rationality-of-the-Canonical-Unramified-Arthur-Filtration-September-24-2026) for split connected semisimple groups under the restricted theory's characteristic assumptions; [decomposition](https://github.com/openai/math/tree/231fff3d84657fd4e36282e32c099d048bbe6b68/preprints/Ramanujan-Arthur-Decompositions-of-Cuspidal-Functions-at-Full-Finite-Level-September-24-2026) of cuspidal functions indexed by dual nilpotent orbits at full finite levels for split semisimple groups. The latter claims temperedness at every unramified place of a split connected adjoint absolutely simple group if one local component is generic and unramified. | Audit scope, the claimed compatibility with the canonical filtration, proof dependencies and ramification. The decomposition manuscript also claims canonical-filtration compatibility in the common scope of GLR v1 Conjs. 3.4.9 and 3.4.11; do not infer Conjs. 3.4.13–3.4.14 or the full Arthur classification. Finite Hecke/spectrum experiments calibrate individual cases only. |
| LG-F03 | Global Arthur enhancements and ramified generic Ramanujan. | PREPRINT CLAIM: [enhancements](https://github.com/openai/math/tree/231fff3d84657fd4e36282e32c099d048bbe6b68/preprints/Global-Arthur-Enhancements-of-Cuspidal-Excursion-Parameters-October-5-2026) constructs enhancements of occurring cuspidal excursion parameters for split connected semisimple groups at a specified full finite level **assuming** the LG-F02 decomposition, with recovery on the entire Weil group. [Ramified temperedness](https://github.com/openai/math/tree/231fff3d84657fd4e36282e32c099d048bbe6b68/preprints/Temperedness-at-ramified-places-for-globally-generic-exceptional-groups-October-5-2026) claims all local components tempered for globally generic cuspidal representations of split connected adjoint exceptional groups over global function fields, without characteristic or depth restrictions. | Independently assess the companion proof(s) and the local/group scope; enhancement existence, uniqueness and packet multiplicity are distinct. No implication for general number fields. |
| LG-F04 | Full support for the restricted positive-characteristic equivalence (Gaitsgory–Raskin Conj. 1.3.10). | PREPRINT CLAIM: [September 24 manuscript, introduction and full-support theorem](https://github.com/openai/math/blob/231fff3d84657fd4e36282e32c099d048bbe6b68/preprints/The-Restricted-Geometric-Langlands-Equivalence-in-Positive-Characteristic-September-24-2026/build/sections/01-introduction.tex) claims equality of the primed and full stacks under the four conditions listed below, over $\overline{\mathbb F}_q$ with split finite-field descent, or over any algebraically closed characteristic-$p$ field with the additional very-good-prime and $p\nmid\lvert W_G\rvert$ conditions. Coefficients are $\overline{\mathbb Q}_\ell$, $\ell\ne p$. | Outside these regimes; independently verify the support argument and inputs. The rational-coefficient support statement assumes a rational spectral action; it is not an unconditional rational arithmetic equivalence. |
| LG-F05 | Constructible tame Hecke eigensheaves, multiple marked points and Frobenius structures. | PREPRINT CLAIM: the [October 5 manuscripts](https://github.com/openai/math/blob/231fff3d84657fd4e36282e32c099d048bbe6b68/overview.tex) in family 014 report such results in specified regimes. | Read each manuscript's exact hypotheses and compatibility statement before importing; existence of eigensheaves is not the full ramified equivalence. |
| LG-F06 | Global quantum geometric Langlands at irrational level. | PREPRINT CLAIM: [October 4 manuscript, main theorem](https://github.com/openai/math/blob/231fff3d84657fd4e36282e32c099d048bbe6b68/preprints/Global-quantum-geometric-Langlands-at-irrational-level-October-4-2026/build/sections/01-introduction.tex), scope as LG-G04. | Audit equivalence and compatibility conditions; rational shifted levels are outside its theorem. |

The four common Lie-theoretic assumptions in LG-F04 (for the reductive
group over the algebraically closed base) are:

1. A nondegenerate invariant symmetric bilinear form on its Lie algebra
   whose restriction to the Lie-algebra center of every Levi is nondegenerate.
2. Chevalley restriction is an isomorphism on invariant polynomial rings
   for each Levi and its maximal torus.
3. Scheme-theoretic centralizers of semisimple Lie-algebra elements are Levi
   subgroups.
4. After any field extension, a nilpotent Lie-algebra element lies in the
   Lie algebra of the unipotent radical of a parabolic defined over that field.

These are conditions of the restricted theory, not the vague assumption
that the characteristic is "large." The manuscript's regime over an
arbitrary algebraically closed field adds the two conditions in LG-F04.

## 5. Status changes directly affecting the roadmap

| ID | Status update | Consequence |
|---|---|---|
| LG-U01 | ESTABLISHED in stated scope: Caraiani–Newton's [modularity over imaginary quadratic fields](https://arxiv.org/abs/2301.10509), [accepted 2026-10-19](https://spiral.imperial.ac.uk/entities/publication/37d35cb0-d7cd-4bb1-aee9-f5a7c5e1aa09). Every elliptic curve over an imaginary quadratic field $F$ with $\operatorname{rank}X_0(15)(F)=0$ is modular. In particular $F=\mathbb Q(i)$ is covered. The more general CM result has additional residual-image and field hypotheses. | Keep ℚ(i) as a benchmark for the proposed Bianchi oracle. Before calling an example a novel modularity case, check the rank criterion and all applicable general/instance modularity theorems. |
| LG-U02 | ESTABLISHED in stated scope: the fundamental lemma for standard endoscopy is a theorem (Ngô's [Lie-algebra fundamental lemma](https://arxiv.org/abs/0801.0446), with transfer/reduction). | Do not list the original fundamental lemma as open. General relative or other transfer identities are separate problems. Branch 2's class-number trace formulas are much narrower. |
| LG-U03 | ESTABLISHED in stated scope: all elliptic curves over ℚ modular (LG-A10), GLₙ over function fields (LG-A04), GL₁ reciprocity (LG-A01), classical Serre modularity (LG-L05), and unramified characteristic-zero geometric Langlands (LG-G01). | Treat these as calibrations/imports, not candidate novel results, even when a local formal construction is missing. |

Adjacent open questions include the Birch–Swinnerton-Dyer and Bloch–Kato
special-value conjectures, the Tate conjecture for algebraic cycles, general
automorphic L-function analytic continuation and functional equations in
unknown cases, and generalized Riemann hypotheses. They intersect Langlands
but are not equivalent to its reciprocity or functoriality statements. The
lab does not claim to tackle analytic non-vanishing, zero statistics or
equidistribution; its scope remains exact algebraic computation. The
H10/ℚ biextension questions in the dossier likewise remain a separate
research thread, not a Langlands conjecture.

## 6. The lab's own open obligations and dependencies

These are internal proof obligations, including scoped closures. Closing one may
complete a local formalization of a known theorem, not a general conjecture in the register.

| ID | Question / deliverable | Acceptance boundary | Related entries |
|---|---|---|---|
| LG-R01 | GL₂ finite-field reconstruction, descent and semisimple uniqueness. | **PROVED in scope (2026-12-12):** `pseudochar_finitely_generated_field` for finitely generated groups over any odd finite field; `pseudochar_compact_continuous` for compact sources with explicitly jointly locally constant trace; arbitrary groups with supplied row cover or trace-case decisions. Stable separation bound and double-negated existence hold without these hypotheses. Remaining: unconditional constructive existence on unrestricted abstract groups; characteristic two excluded. | LG-A05, LG-F03; [Stage 1](roadmap.md), dossier §§3.9c–e. |
| LG-R02 | Prove abstract tree Satake inputs instead of computing them for small $q$; extend the algebra to central character and higher rank only after that. | Lean theorems for the up/down walk and Hecke recurrence on the abstract regular tree, then composition with existing Satake algebra. No appeal to a sampled lattice tree as general proof. | LG-A03, LG-L01; [roadmap](roadmap.md), dossier §§3.11–3.13. |
| LG-R03 | Complete finite-prime comparison certificates for the 15 ℚ curves using explicit Livné / Faltings–Serre criteria. | Independent form and curve traces, residual *representation* identification, determinant and ramification, justified completeness of the test set, and separate bad-place compatibility. Name imported theorems. | LG-A02, LG-A10, LG-L02; [Stage 2](roadmap.md). |
| LG-R04 | Explicit function-field GL₂ curve–form matching from a proven finite comparison bound. | Certify conductor, local factors and sufficient place set against an applicable comparison criterion; distinguish comparing established automorphic representations from attaching one to the curve. | LG-A04; [Stage 3](roadmap.md). |
| LG-R05 | Conditional Galois–automorphic match structure and Sturm congruence certificates. | State a universal match hypothesis explicitly; quantify the Sturm bound for the given weight and level. A residual representation needs additional identification, not just coefficient congruences. | LG-A02, LG-L05; [Stage 4](roadmap.md). |
| LG-R06 | Extend Branch 1 duality beyond prime torsion and formally check Lang fibres, Abel descent, tame reciprocity and the elliptic-net quotient by algebraic recurrences; port Law A and the Miller-ladder cross-check. | Exact independent arithmetic and Lean lemmas with imported Weil reciprocity/duality clearly named whenever still required. | LG-A01, LG-G03; dossier §§1.1–1.9. |
| LG-R07 | Build a Bianchi oracle (ℚ(i) first) and then investigate eligible objects outside known general modularity theorems; alternative: a Siegel paramodular oracle. | Calibrate on established cases; exact conductor, eigenform, residual comparison, test-set and bad-place hypotheses before any new instance claim. Record theorem coverage first (LG-U01 and LG-A11). | LG-A10, LG-A11; [Stage 2 horizon](roadmap.md). |
| LG-R08 | Explore higher-rank finite excursion and Satake models relevant to the new Arthur-filtration questions. | Define the dual group and exact coefficient ring, invariant/evaluation identities and negative controls; isolate any nilpotent-orbit/parameter enhancement assumption. Finite analogues cannot establish the geometric existence or full automorphic decomposition. | LG-A05–A07, LG-F01–F04. |
| LG-R09 | Quantify what the Branch 2 Frobenius-trace floor can hide, and characterize the relation of finite supersingular graphs to expanding families. | State a finite algebraic inequality/comparison and exact spectral certificates; do not infer analytic Selberg bounds from finite graphs. | LG-A07, LG-A13; dossier §2.6 and next steps. |
| LG-R10 | Construct directly specified rank-two local systems over the function field and investigate Drinfeld modular forms beyond the rank-one Carlitz model. | Specify the local system, ramification and coefficients, derive exact Frobenius data independently, and distinguish the rank-one carrier from higher-rank constructions. | LG-A04–A05, LG-G02; dossier Branch 3 next steps. |
| LG-R11 | Extend the finite-coefficient excursion chain to an appropriate ℓ-adic coefficient/topological setting. | **PROVED in scope (2026-12-12):** finite-field profinite factorization; split and nonsplit residual unit-pairing lifting, integral uniqueness, actual inverse-limit ring and coordinatewise continuity; both exactly zero-pairing branches and supplied compatible character sums. Witnessed uniformizer factorization, coherent unit-norm lifting and the exact even-exponent norm criterion for the unramified nonsplit weighted family, with a supplied zero/nonzero-coordinate decision for the case-complete form. **REFUTED:** unrestricted residually reducible integral lifting by `AdicCounterexample.no_adic_integral_realization`, an actual compatible trace tower. Remaining: the general companion/weighted-algebra adapter, admissible arbitrary nonunit and repeated-root traces, lattice conjugacy, explicit fraction-field and concrete Galois/continuity adapters. Geometric origin of excursion data remains imported. | LG-A05, LG-L02; dossier §§3.9c–f. |

**Research priority.** LG-R01 is closed in the finitely generated and explicit
compact locally constant scopes; unrestricted abstract sources remain conditional
on finite coverage or named case decisions. LG-R02 is the next independent internal theorem
closure. LG-R03–R05 turn existing independent arithmetic into justified
instance certificates. LG-R06 is parallel rank-one formalization. LG-R07
requires a new automorphic oracle; LG-R08–R10 are exploratory, dependent on
precise source hypotheses and new invariant theory or arithmetic constructions.
LG-R11 now contains integral inverse-limit reconstruction and a proved
obstruction to unrestricted lifting; its remaining admissibility,
fraction-field and concrete topological inputs are separate. Neither the latest
literature nor a bigger computation changes the current Lean claim state.

## Maintenance rule

On a refresh, preserve IDs; date any revised scope, link the exact theorem,
version or preprint source, and record whether the change is established,
claimed, conditional or only an announcement. A proof review must identify
the statement, hypotheses, dependencies, and any reproducible verification.
If a claimed proof is not audited, keep it distinct from the imported
theorems used by the executable oracles. No status promotion follows solely
from a press announcement, a recently posted paper, or a successful finite
test. Update the roadmap if a proposed frontier is now a benchmark.
