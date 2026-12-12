import LanglandsOracles.QuadraticTraceDescent

/-!
# Finite-field reconstruction and uniqueness

The coefficient field is arbitrary, finite and of odd characteristic.
For a finite source group the branch decisions are made by complete
enumeration; for any source group the same proof applies with explicit
counterexample-producing decisions for the relevant predicates. This
distinguishes the constructive proof from an implicit use of choice.
-/
namespace Oracles.PseudocharRep
open Lean.Grind RingNorm

section Split
variable {Γ K : Type} [CommRing K] [DecidableEq K] {G : Grp Γ} {T : Γ → K}
  {A : Γ → M2 K} {g : Γ} {lam mu κ half : K}

omit [DecidableEq K] in
/-- A triangular representation has diagonal characters with the original
    trace, regardless of whether the extension itself splits. -/
theorem triangular_characters (hA : TraceRep G T A)
    (tri : (∀ x, (A x).b=0) ∨ (∀ x, (A x).c=0)) :
    Character G (fun x => (A x).a) ∧ Character G (fun x => (A x).d) := by
  have ea : (A G.one).a=1 := congrArg M2.a hA.one
  have ed : (A G.one).d=1 := congrArg M2.d hA.one
  refine ⟨⟨ea,?_⟩,⟨ed,?_⟩⟩
  · intro x y
    have e := congrArg M2.a (hA.mul x y)
    change (A (G.mul x y)).a=(A x).a*(A y).a+(A x).b*(A y).c at e
    cases tri with
    | inl hb => rw [hb x,Semiring.zero_mul,Semiring.add_zero] at e; exact e
    | inr hc => rw [hc y,Semiring.mul_zero,Semiring.add_zero] at e; exact e
  · intro x y
    have e := congrArg M2.d (hA.mul x y)
    change (A (G.mul x y)).d=(A x).c*(A y).b+(A x).d*(A y).d at e
    cases tri with
    | inl hb => rw [hb y,Semiring.mul_zero,zero_add'] at e; exact e
    | inr hc => rw [hc x,Semiring.zero_mul,zero_add'] at e; exact e

/-- Nonzero trace pairing rules out an invariant line in *every* basis. -/
theorem split_nonzero_irreducible (F : FieldLaw K) (hA : TraceRep G T A)
    (hs : lam+mu=T g) (hp : lam*mu+lam*mu=T g*T g-T (G.mul g g))
    (hh : half+half=1) (hk : κ*(lam-mu)=1) {u v : Γ}
    (hn : BF G T g lam mu κ u v≠0) : Irreducible2 A := by
  intro P Q hPQ hQP
  let B := inBasis A P Q
  have hB := inBasis_rep hA P Q hPQ hQP
  have impossible (tri : (∀ x, (B x).b=0) ∨ (∀ x, (B x).c=0)) : False := by
    obtain ⟨ca,cd⟩ := triangular_characters hB tri
    have ht (x : Γ) : (B x).a+(B x).d=T x := hB.trace x
    cases diag_sum_normalize F ca cd ht hs hp hh with
    | inl roots =>
      have hD := diag_rep ca cd ht
      have hg : diag (B g).a (B g).d=diag lam mu := by rw [roots.1,roots.2]
      have z := BF_of_diagonal hD hk hg u v
      exact hn (z.trans (Semiring.zero_mul _))
    | inr roots =>
      have ht' (x : Γ) : (B x).d+(B x).a=T x := (Semiring.add_comm _ _).trans (ht x)
      have hD := diag_rep cd ca ht'
      have hg : diag (B g).d (B g).a=diag lam mu := by rw [roots.2,roots.1]
      have z := BF_of_diagonal hD hk hg u v
      exact hn (z.trans (Semiring.zero_mul _))
  exact ⟨fun e => impossible (Or.inl e),fun e => impossible (Or.inr e)⟩

/-- A semisimple realization with a simultaneous base-field conjugacy
    theorem for every other semisimple realization. -/
def UniqueRealization (G : Grp Γ) (T : Γ → K) : Prop :=
  ∃ A : Γ → M2 K, TraceRep G T A ∧ Semisimple2 G A ∧
    ∀ B : Γ → M2 K, TraceRep G T B → Semisimple2 G B → Conjugate B A

theorem split_realization (F : FieldLaw K) (h : Trace2 G T)
    (hs : lam+mu=T g) (hp : lam*mu+lam*mu=T g*T g-T (G.mul g g))
    (hh : half+half=1) (hk : κ*(lam-mu)=1)
    (casesB : (∀ x y, BF G T g lam mu κ x y=0) ∨
      ∃ x y, BF G T g lam mu κ x y≠0) :
    UniqueRealization G T := by
  cases casesB with
  | inl hz =>
    have r := pseudochar_rep_reducible h hs hp hh hk hz
    refine ⟨_,r.2.2,Or.inr ⟨_,_,r.1,r.2.1,conjugate_refl _⟩,?_⟩
    intro B hB hS
    exact split_reducible_unique F hB hS h hs hp hh hk hz
  | inr hn =>
    obtain ⟨x,y,nz⟩ := hn
    obtain ⟨u,hu⟩ := F.inv _ nz
    have r := pseudochar_rep h.one h.central h.procesi hs hp hh hk hu
    have hr : TraceRep G T (rho G T g x y lam mu κ u) := ⟨r.1,r.2.1,r.2.2⟩
    refine ⟨_,hr,Or.inl (split_nonzero_irreducible F hr hs hp hh hk nz),?_⟩
    intro B hB _
    exact pseudochar_rep_unique F hB h hs hp hh hk hu

end Split

section Nonsplit
variable {Γ K : Type} [CommRing K] [DecidableEq K] {G : Grp Γ} {T : Γ → K}
  {δ : K}
local notation "E" => Quad K δ
local notation "L" => (Quad.lift (δ := δ))
local notation "S" => (fun x => L (T x))

theorem nonsplit_realization (F : FieldLaw K) (C : FiniteCarrier K) (hn : ∀ v : K, v*v≠δ)
    (h : Trace2 G T) {g : Γ} {half : K} (hh : half+half=1) (hδ : δ=discr G T half g)
    {lam mu κ : E} (hs : lam+mu=S g) (hp : lam*mu+lam*mu=S g*S g-S (G.mul g g))
    (hk : κ*(lam-mu)=1) (hl : lam.bar=mu) (hm : mu.bar=lam)
    (casesB : (∀ x y, BF G S g lam mu κ x y=0) ∨
      ∃ x y, BF G S g lam mu κ x y≠0) : UniqueRealization G T := by
  have existsA : ∃ A : Γ → M2 K, TraceRep G T A := by
    cases casesB with
    | inl hz => exact quadratic_reducible_descend F hn h hs hp hh hk hl hm hz
    | inr hn' =>
      obtain ⟨x,y,hxy⟩ := hn'
      exact quadratic_irreducible_descend F C hn h hs hp hh hk hl hm hxy
  obtain ⟨A,hA⟩ := existsA
  refine ⟨A,hA,Or.inl (nonsplit_irreducible hA hh hδ hn),?_⟩
  intro B hB _
  exact nonsplit_unique F hn hB hA h hh hδ hs hp hk hl hm casesB

end Nonsplit

section CounterexampleSearch

/-- Two explicit case-decision interfaces. They are proved from a finite
    carrier below; for arbitrary groups they are additional hypotheses,
    not classical axioms or an implicit termination claim. -/
structure CaseSearch (Γ : Type) : Prop where
  unary : ∀ (p : Γ → Prop), (∀ x, Decidable (p x)) →
    (∀ x, p x) ∨ ∃ x, ¬p x
  binary : ∀ (p : Γ → Γ → Prop), (∀ x y, Decidable (p x y)) →
    (∀ x y, p x y) ∨ ∃ x y, ¬p x y

theorem FiniteCarrier.caseSearch {Γ : Type} (C : FiniteCarrier Γ) : CaseSearch Γ := by
  refine ⟨?_,?_⟩
  · intro p d
    cases list_all_or_counterexample C.elems p d with
    | inl h => exact Or.inl (fun x => h x (C.complete x))
    | inr h => obtain ⟨x,_,n⟩ := h; exact Or.inr ⟨x,n⟩
  · intro p d
    let pairs := C.elems.flatMap (fun x => C.elems.map (fun y => (x,y)))
    have complete (x y : Γ) : (x,y)∈pairs := by
      apply List.mem_flatMap.mpr
      exact ⟨x,C.complete x,List.mem_map_of_mem (C.complete y)⟩
    cases list_all_or_counterexample pairs (fun z => p z.1 z.2) (fun z => d z.1 z.2) with
    | inl h => exact Or.inl (fun x y => h (x,y) (complete x y))
    | inr h => obtain ⟨z,_,n⟩ := h; exact Or.inr ⟨z.1,z.2,n⟩

end CounterexampleSearch

section Main
variable {Γ K : Type} [CommRing K] [DecidableEq K] {G : Grp Γ} {T : Γ → K}

/-- Only the three trace-specific choices used by the proof, as a narrow
    alternative to a general case-search interface on an infinite group. -/
structure TraceBranchDecisions (G : Grp Γ) (T : Γ → K) (half : K) : Prop where
  discr : (∀ g, discr G T half g=0) ∨ ∃ g, discr G T half g≠0
  splitPair : ∀ (g : Γ) (lam mu κ : K),
    (∀ x y, BF G T g lam mu κ x y=0) ∨ ∃ x y, BF G T g lam mu κ x y≠0
  nonsplitPair : ∀ (δ : K) (g : Γ) (lam mu κ : Quad K δ),
    (∀ x y, BF G (fun v => Quad.lift (T v)) g lam mu κ x y=0) ∨
      ∃ x y, BF G (fun v => Quad.lift (T v)) g lam mu κ x y≠0

theorem CaseSearch.traceDecisions (S : CaseSearch Γ) (G : Grp Γ) (T : Γ → K) (half : K) :
    TraceBranchDecisions G T half := by
  refine ⟨S.unary _ (fun _ => inferInstance),?_,?_⟩
  · intro g lam mu κ
    exact S.binary _ (fun _ _ => inferInstance)
  · intro δ g lam mu κ
    exact S.binary _ (fun _ _ => inferInstance)

/-- The entire algebraic case partition, with constructive case decisions
    for a possibly infinite Γ. The coefficient field is finite. The proof
    yields existence, semisimplicity and conjugacy uniqueness over K. -/
theorem pseudochar_finite_field_cases (F : FieldLaw K) (C : FiniteCarrier K)
    (h : Trace2 G T) {half : K} (hh : half+half=1)
    (search : TraceBranchDecisions G T half) : UniqueRealization G T := by
  cases search.discr with
  | inl repeated =>
    have hr (g : Γ) : detOf G T half g=chiOf T half g*chiOf T half g :=
      discr_zero g (repeated g)
    have ch := repeated_character h hh hr F
    refine ⟨_,pseudochar_rep_repeated h hh hr F,Or.inr ⟨_,_,ch,ch,conjugate_refl _⟩,?_⟩
    intro B hB hS
    exact repeated_unique h hh hr F hB hS
  | inr distinct =>
    obtain ⟨g,dn⟩ := distinct
    let δ := discr G T half g
    cases C.caseSearch.unary (fun r => r*r≠δ) (fun _ => inferInstance) with
    | inl nonsquare =>
      let E := Quad K δ
      have FE := Quad.fieldLaw F nonsquare
      let lam : E := ⟨chiOf T half g,1⟩
      let mu : E := ⟨chiOf T half g,-1⟩
      have hl : lam.bar=mu := rfl
      have hm : mu.bar=lam := by
        rw [← hl,Quad.bar_bar]
      have two : (1+1 : K)*half=1 := lin_comb (by ring_eq) (lc_add lc_zero 1 hh)
      have nz : lam-mu≠0 := by
        intro z
        have zz := congrArg Quad.im z
        change (1 : K)-(-1)=0 at zz
        exact F.ne_zero_of_unit two (lin_comb (by ring_eq) (lc_add lc_zero 1 zz))
      obtain ⟨κ,hκ⟩ := FE.inv _ nz
      have hk : κ*(lam-mu)=1 := (CommSemiring.mul_comm _ _).trans hκ
      have hs := quad_roots (G := G) (T := T) (δ := δ) hh (g := g) rfl
      have cb := search.nonsplitPair δ g lam mu κ
      exact nonsplit_realization F C nonsquare h hh rfl hs.1 hs.2 hk hl hm cb
    | inr square =>
      obtain ⟨r,hn⟩ := square
      have root : r*r=δ := by
        by_cases e : r*r=δ
        · exact e
        · exact False.elim (hn e)
      have rn : r≠0 := by
        intro e
        rw [e,Semiring.zero_mul] at root
        exact dn root.symm
      let lam := chiOf T half g+r
      let mu := chiOf T half g-r
      have two : (1+1 : K)*half=1 := lin_comb (by ring_eq) (lc_add lc_zero 1 hh)
      have diff : lam-mu=(1+1)*r := by unfold lam mu; ring_eq
      have nz : lam-mu≠0 := by rw [diff]; exact F.mul_ne_zero (F.ne_zero_of_unit two) rn
      obtain ⟨κ,hκ⟩ := F.inv _ nz
      have hk : κ*(lam-mu)=1 := (CommSemiring.mul_comm _ _).trans hκ
      have hs := split_roots (G := G) (T := T) hh root
      have cb := search.splitPair g lam mu κ
      exact split_realization F h hs.1 hs.2 hh hk cb

theorem pseudochar_finite_field (F : FieldLaw K) (C : FiniteCarrier K)
    (search : CaseSearch Γ) (h : Trace2 G T) {half : K} (hh : half+half=1) :
    UniqueRealization G T :=
  pseudochar_finite_field_cases F C h hh (search.traceDecisions G T half)

/-- Unconditional constructive theorem for a finite group: the enumeration
    supplies the case decisions. No finite-field restriction to prime fields
    and no irreducibility hypothesis on the input trace. -/
theorem pseudochar_finite_group_field (F : FieldLaw K) (C : FiniteCarrier K)
    (D : FiniteCarrier Γ) (h : Trace2 G T) {half : K} (hh : half+half=1) :
    UniqueRealization G T :=
  pseudochar_finite_field F C D.caseSearch h hh

/-- The same result for GL₂ excursion data with coefficients in any finite
    field of odd characteristic, not just Z/n. The global geometric origin
    and continuity of the excursion data are separate obligations. -/
theorem excursion_finite_group_field (F : FieldLaw K) (C : FiniteCarrier K)
    (D : FiniteCarrier Γ) (data : ExcursionData G (grpGL2 csrOfRing) K)
    {half : K} (hh : half+half=1) :
    UniqueRealization G (exChar data traceGL2) :=
  pseudochar_finite_group_field F C D
    ⟨gl2_ring_pseudocharacter_one csrOfRing data,
      gl2_ring_pseudocharacter_comm csrOfRing data,
      gl2_ring_pseudocharacter csrOfRing data⟩ hh

end Main

end Oracles.PseudocharRep
