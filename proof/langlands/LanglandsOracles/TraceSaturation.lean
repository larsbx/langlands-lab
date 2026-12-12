import LanglandsOracles.FinitePseudochar

/-!
# A finite separation strategy for trace reconstruction

Inspired by the maximal disjoint-family argument in Best--Peres, not by a
substitution-specific edit metric. We count only *actual witnessed distinct
trace rows*. The upper bound is independent of any supplied global case
decision. A finite exact row cover then discharges those decisions.

The double-negated realization is intentionally NOT promoted to existence.
The bound is a stable consequence; it cannot by itself choose a saturated
family of representatives for an arbitrary infinite source group.
-/
namespace Oracles.PseudocharRep
open Lean.Grind RingNorm

set_option linter.unusedSectionVars false

section NegativeDecisions
variable {α : Type}

/-- Pointwise decidability proves that a counterexample-producing global
    case split cannot be refuted. It does not produce that split. -/
theorem all_or_counterexample_nn (p : α → Prop) (d : ∀ a, Decidable (p a)) :
    ¬¬ ((∀ a, p a) ∨ ∃ a, ¬p a) := by
  intro no
  have all (a : α) : p a := by
    cases d a with
    | isTrue yes => exact yes
    | isFalse n => exact False.elim (no (Or.inr ⟨a,n⟩))
  exact no (Or.inl all)

theorem all_pairs_or_counterexample_nn (p : α → α → Prop)
    (d : ∀ a b, Decidable (p a b)) :
    ¬¬ ((∀ a b, p a b) ∨ ∃ a b, ¬p a b) := by
  intro no
  have all (a b : α) : p a b := by
    cases d a b with
    | isTrue yes => exact yes
    | isFalse n => exact False.elim (no (Or.inr ⟨a,b,n⟩))
  exact no (Or.inl all)

end NegativeDecisions

section TraceNegation
variable {Γ K : Type} [CommRing K] [DecidableEq K] {G : Grp Γ} {T : Γ → K}

/-- Every algebraic branch of PR 31 still rules out an actual contradiction
    to realization, even for an infinite group with no supplied branch
    decisions. The theorem is double-negated; its stable consequences are
    usable without Classical.choice. -/
theorem pseudochar_no_refutation (F : FieldLaw K) (C : FiniteCarrier K)
    (h : Trace2 G T) {half : K} (hh : half+half=1) :
    ¬¬ UniqueRealization G T := by
  intro no
  apply all_or_counterexample_nn (fun g => discr G T half g=0) (fun _ => inferInstance)
  intro caseD
  cases caseD with
  | inl repeated =>
    have hr (g : Γ) : detOf G T half g=chiOf T half g*chiOf T half g :=
      discr_zero g (repeated g)
    have ch := repeated_character h hh hr F
    apply no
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
      have hm : mu.bar=lam := by rw [← hl,Quad.bar_bar]
      have two : (1+1 : K)*half=1 := lin_comb (by ring_eq) (lc_add lc_zero 1 hh)
      have nz : lam-mu≠0 := by
        intro z
        have zz := congrArg Quad.im z
        change (1 : K)-(-1)=0 at zz
        exact F.ne_zero_of_unit two (lin_comb (by ring_eq) (lc_add lc_zero 1 zz))
      obtain ⟨κ,hκ⟩ := FE.inv _ nz
      have hk : κ*(lam-mu)=1 := (CommSemiring.mul_comm _ _).trans hκ
      have hs := quad_roots (G := G) (T := T) (δ := δ) hh (g := g) rfl
      apply all_pairs_or_counterexample_nn
        (fun x y => BF G (fun v => Quad.lift (T v)) g lam mu κ x y=0)
        (fun _ _ => inferInstance)
      intro cb
      exact no (nonsplit_realization F C nonsquare h hh rfl hs.1 hs.2 hk hl hm cb)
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
      apply all_pairs_or_counterexample_nn (fun x y => BF G T g lam mu κ x y=0)
        (fun _ _ => inferInstance)
      intro cb
      exact no (split_realization F h hs.1 hs.2 hh hk cb)

end TraceNegation

section RowBound
variable {Γ K : Type} [CommRing K] [DecidableEq K] {G : Grp Γ} {T : Γ → K}

/-- Equality of all actual right-context observations, not equality of
    single trace values. -/
def RowEq (G : Grp Γ) (T : Γ → K) (x y : Γ) : Prop :=
  ∀ z, T (G.mul x z)=T (G.mul y z)

/-- Positive evidence that two rows differ. -/
def RowSeparated (G : Grp Γ) (T : Γ → K) (x y : Γ) : Prop :=
  ∃ z, T (G.mul x z)≠T (G.mul y z)

def allMatrices (C : FiniteCarrier K) : List (M2 K) :=
  C.elems.flatMap fun a => C.elems.flatMap fun b =>
    C.elems.flatMap fun c => C.elems.map fun d => ⟨a,b,c,d⟩

theorem allMatrices_complete (C : FiniteCarrier K) (A : M2 K) : A∈allMatrices C := by
  cases A with
  | mk a b c d =>
    unfold allMatrices
    apply List.mem_flatMap.mpr
    refine ⟨a,C.complete a,?_⟩
    apply List.mem_flatMap.mpr
    refine ⟨b,C.complete b,?_⟩
    apply List.mem_flatMap.mpr
    exact ⟨c,C.complete c,List.mem_map_of_mem (C.complete d)⟩

private theorem flatMap_const_length {α β : Type} (xs : List α) (f : α → List β) (n : Nat)
    (h : ∀ x, (f x).length=n) : (xs.flatMap f).length=xs.length*n := by
  induction xs with
  | nil => simp [Nat.zero_mul]
  | cons x xs ih =>
    simp only [List.flatMap_cons,List.length_append,List.length_cons,h,ih,Nat.add_mul,Nat.one_mul]
    exact Nat.add_comm _ _

theorem allMatrices_length (C : FiniteCarrier K) :
    (allMatrices C).length=C.elems.length^4 := by
  unfold allMatrices
  rw [flatMap_const_length _ _ (C.elems.length*(C.elems.length*C.elems.length)) (by
      intro a
      rw [flatMap_const_length _ _ (C.elems.length*C.elems.length) (by
        intro b
        rw [flatMap_const_length _ _ C.elems.length (by intro c; exact List.length_map _)])])]
  simp only [Nat.pow_succ,Nat.pow_zero,Nat.one_mul]
  ac_rfl

theorem realized_same_matrix_same_row {A : Γ → M2 K} (hA : TraceRep G T A) {x y : Γ}
    (e : A x=A y) : RowEq G T x y := by
  intro z
  rw [← hA.trace (G.mul x z),← hA.trace (G.mul y z),hA.mul,hA.mul,e]

theorem separated_rows_map_nodup {A : Γ → M2 K} (hA : TraceRep G T A)
    {l : List Γ} (sep : l.Pairwise (RowSeparated G T)) : (l.map A).Nodup := by
  induction l with
  | nil => exact List.nodup_nil
  | cons x xs ih =>
    obtain ⟨distinct,tail⟩ := List.pairwise_cons.mp sep
    apply List.nodup_cons.mpr
    refine ⟨?_,ih tail⟩
    intro mx
    obtain ⟨y,hy,eq⟩ := List.mem_map.mp mx
    obtain ⟨z,nz⟩ := distinct y hy
    exact nz (realized_same_matrix_same_row hA eq.symm z)

/-- Stable quantitative bound without global branch choices. If a family
    has more than |k|^4 rows, pairwise actual separation witnesses contradict
    the algebraic rank-two identities. We do not extract a representation
    from the double-negated theorem. -/
theorem trace_row_family_bound (F : FieldLaw K) (C : FiniteCarrier K)
    (h : Trace2 G T) {half : K} (hh : half+half=1)
    (l : List Γ) (sep : l.Pairwise (RowSeparated G T)) :
    l.length≤C.elems.length^4 := by
  by_cases ok : l.length≤C.elems.length^4
  · exact ok
  · exfalso
    apply pseudochar_no_refutation F C h hh
    intro result
    obtain ⟨A,hA,_,_⟩ := result
    have nd := separated_rows_map_nodup hA sep
    have sub : l.map A ⊆ allMatrices C := fun x _ => allMatrices_complete C x
    have le := nodup_length_subset nd sub
    rw [List.length_map,allMatrices_length] at le
    exact ok le

end RowBound

section RowCover
variable {Γ K : Type} [CommRing K] {G : Grp Γ} {T : Γ → K}

theorem row_self (x : Γ) : RowEq G T x x := fun _ => rfl

theorem row_trace {x y : Γ} (e : RowEq G T x y) : T x=T y := by
  have h := e G.one
  rw [G.mul_one,G.mul_one] at h
  exact h

theorem row_right {x y : Γ} (e : RowEq G T x y) (a : Γ) :
    RowEq G T (G.mul x a) (G.mul y a) := by
  intro z
  rw [G.mul_assoc,G.mul_assoc]
  exact e (G.mul a z)

theorem row_left (central : ∀ a b, T (G.mul a b)=T (G.mul b a))
    {x y : Γ} (e : RowEq G T x y) (a : Γ) :
    RowEq G T (G.mul a x) (G.mul a y) := by
  intro z
  rw [G.mul_assoc a x z,G.mul_assoc a y z,central a (G.mul x z),
    central a (G.mul y z),G.mul_assoc x z a,G.mul_assoc y z a]
  exact e (G.mul z a)

theorem row_product (central : ∀ a b, T (G.mul a b)=T (G.mul b a))
    {x x' y y' : Γ} (ex : RowEq G T x x') (ey : RowEq G T y y') :
    RowEq G T (G.mul x y) (G.mul x' y') :=
  fun z => (row_right ex y z).trans (row_left central ey x' z)

theorem discr_row_congr (central : ∀ a b, T (G.mul a b)=T (G.mul b a))
    (half : K) {x y : Γ} (e : RowEq G T x y) :
    discr G T half x=discr G T half y := by
  unfold discr chiOf detOf
  rw [row_trace e,row_trace (row_product central e e)]

theorem pairing_row_congr (central : ∀ a b, T (G.mul a b)=T (G.mul b a))
    (g : Γ) (lam mu κ : K) {x x' y y' : Γ}
    (ex : RowEq G T x x') (ey : RowEq G T y y') :
    BF G T g lam mu κ x y=BF G T g lam mu κ x' y' := by
  rw [BF_four,BF_four]
  have gg := row_self (G := G) (T := T) g
  have xy := row_product central ex ey
  have gy := row_product central gg ey
  rw [row_trace (row_product central gg (row_product central ex gy)),
      row_trace (row_product central gg xy),
      row_trace (row_product central ex gy),row_trace xy]

/-- A finite cover by ACTUAL group representatives. Agreement is tested in
    every right context, not at a single trace value. -/
def TraceRowCover (G : Grp Γ) (T : Γ → K) : Prop :=
  ∃ l : List Γ, ∀ g, ∃ r∈l, RowEq G T g r

theorem trace_row_cover_decisions [DecidableEq K] (h : Trace2 G T) (half : K)
    (cover : TraceRowCover G T) : TraceBranchDecisions G T half := by
  obtain ⟨l,hl⟩ := cover
  have coverPairs (p : Γ → Γ → Prop) (dec : ∀ x y, Decidable (p x y))
      (transport : ∀ {x x' y y'}, RowEq G T x x' → RowEq G T y y' → p x' y' → p x y) :
      (∀ x y,p x y) ∨ ∃ x y, ¬p x y := by
    let pairs := l.flatMap (fun x => l.map (fun y => (x,y)))
    have mem (x y : Γ) (hx : x∈l) (hy : y∈l) : (x,y)∈pairs := by
      apply List.mem_flatMap.mpr
      exact ⟨x,hx,List.mem_map_of_mem hy⟩
    cases list_all_or_counterexample pairs (fun z => p z.1 z.2) (fun z => dec z.1 z.2) with
    | inl all =>
      apply Or.inl
      intro x y
      obtain ⟨a,ha,ex⟩ := hl x
      obtain ⟨b,hb,ey⟩ := hl y
      exact transport ex ey (all (a,b) (mem a b ha hb))
    | inr no =>
      obtain ⟨pair,_,n⟩ := no
      exact Or.inr ⟨pair.1,pair.2,n⟩
  refine ⟨?_,?_,?_⟩
  · cases list_all_or_counterexample l (fun g => discr G T half g=0) (fun _ => inferInstance) with
    | inl all =>
      apply Or.inl
      intro g
      obtain ⟨r,hr,eq⟩ := hl g
      exact (discr_row_congr h.central half eq).trans (all r hr)
    | inr no =>
      obtain ⟨g,_,n⟩ := no
      exact Or.inr ⟨g,n⟩
  · intro g lam mu κ
    apply coverPairs (fun x y => BF G T g lam mu κ x y=0) (fun _ _ => inferInstance)
    intro x x' y y' hx hy hp
    exact (pairing_row_congr h.central g lam mu κ hx hy).trans hp
  · intro δ g lam mu κ
    let U := fun v => Quad.lift (δ := δ) (T v)
    have hU := lift_trace (δ := δ) h
    apply coverPairs (fun x y => BF G U g lam mu κ x y=0) (fun _ _ => inferInstance)
    intro x x' y y' hx hy hp
    have liftRow {a b : Γ} (e : RowEq G T a b) : RowEq G U a b :=
      fun z => congrArg (Quad.lift (δ := δ)) (e z)
    exact (pairing_row_congr hU.central g lam mu κ (liftRow hx) (liftRow hy)).trans hp

/-- The finite carrier is at the level of the literal trace, not necessarily
    the source group itself. This is an unconditional realization given that
    independently certified coverage. -/
theorem pseudochar_of_trace_row_cover [DecidableEq K] (F : FieldLaw K) (C : FiniteCarrier K)
    (h : Trace2 G T) {half : K} (hh : half+half=1)
    (cover : TraceRowCover G T) : UniqueRealization G T :=
  pseudochar_finite_field_cases F C h hh (trace_row_cover_decisions h half cover)

/-- Finite quotient factorization is a particular certificate of literal
    row coverage. Surjectivity is used to choose actual source representatives,
    only inside an existential proposition by finite induction. -/
theorem trace_row_cover_of_quotient {H : Type} {Q : Grp H} (D : FiniteCarrier H)
    (f : Hom G Q) (surj : ∀ y, ∃ x, f.toFun x=y) (U : H → K)
    (factor : ∀ x, T x=U (f.toFun x)) : TraceRowCover G T := by
  have repsFor (ys : List H) : ∃ l : List Γ, ∀ y∈ys, ∃ x∈l, f.toFun x=y := by
    induction ys with
    | nil => exact ⟨[],fun _ m => False.elim (List.not_mem_nil m)⟩
    | cons y ys ih =>
      obtain ⟨x,e⟩ := surj y
      obtain ⟨l,hl⟩ := ih
      refine ⟨x::l,?_⟩
      intro z hz
      cases List.mem_cons.mp hz with
      | inl eq => exact ⟨x,List.mem_cons_self,e.trans eq.symm⟩
      | inr mem =>
        obtain ⟨r,hr,eq⟩ := hl z mem
        exact ⟨r,List.mem_cons_of_mem _ hr,eq⟩
  obtain ⟨l,hl⟩ := repsFor D.elems
  refine ⟨l,?_⟩
  intro g
  obtain ⟨r,hr,e⟩ := hl (f.toFun g) (D.complete _)
  refine ⟨r,hr,?_⟩
  intro z
  rw [factor (G.mul g z),factor (G.mul r z),f.map_mul,f.map_mul,e]

theorem pseudochar_of_finite_quotient [DecidableEq K] {H : Type} {Q : Grp H}
    (F : FieldLaw K) (C : FiniteCarrier K) (h : Trace2 G T) {half : K} (hh : half+half=1)
    (D : FiniteCarrier H) (f : Hom G Q) (surj : ∀ y, ∃ x, f.toFun x=y)
    (U : H → K) (factor : ∀ x,T x=U (f.toFun x)) : UniqueRealization G T :=
  pseudochar_of_trace_row_cover F C h hh (trace_row_cover_of_quotient D f surj U factor)

end RowCover

section Saturation
variable {Γ : Type} (G : Grp Γ)

/-- Literal words in a supplied finite generating list (include inverses when
    necessary). No finiteness assumption on the source type. -/
def evalWord : List Γ → Γ
  | [] => G.one
  | x::xs => G.mul x (evalWord xs)

def GeneratedBy (gens : List Γ) : Prop :=
  ∀ x, ∃ w : List Γ, (∀ a∈w, a∈gens) ∧ evalWord G w=x

/-- All values of words of length at most n, with repetitions retained. -/
def wordBall (gens : List Γ) : Nat → List Γ
  | 0 => [G.one]
  | n+1 => wordBall gens n ++ gens.flatMap (fun s => (wordBall gens n).map (G.mul s))

theorem wordBall_mono (gens : List Γ) {m n : Nat} (h : m≤n) :
    wordBall G gens m ⊆ wordBall G gens n := by
  induction n with
  | zero =>
    have e : m=0 := Nat.eq_zero_of_le_zero h
    subst m
    exact fun _ e => e
  | succ n ih =>
    intro x hx
    by_cases e : m=n+1
    · rw [e] at hx
      exact hx
    · have le : m≤n := by omega
      exact List.mem_append_left _ (ih le hx)

theorem wordBall_step (gens : List Γ) {n : Nat} {s r : Γ}
    (hs : s∈gens) (hr : r∈wordBall G gens n) :
    G.mul s r∈wordBall G gens (n+1) := by
  apply List.mem_append_right
  exact List.mem_flatMap.mpr ⟨s,hs,List.mem_map_of_mem hr⟩

/-- Local matching of all generator extensions propagates to every word. -/
theorem generator_closed_cover (gens reps : List Γ) (e : Γ → Γ → Prop)
    (refl : ∀ x, e x x) (trans : ∀ {x y z}, e x y → e y z → e x z)
    (left : ∀ s {x y}, e x y → e (G.mul s x) (G.mul s y))
    (gen : GeneratedBy G gens) (one : G.one∈reps)
    (closed : ∀ s∈gens, ∀ r∈reps, ∃ t∈reps, e (G.mul s r) t) :
    ∀ x, ∃ r∈reps, e x r := by
  have words (w : List Γ) (hw : ∀ a∈w,a∈gens) : ∃ r∈reps, e (evalWord G w) r := by
    induction w with
    | nil => exact ⟨G.one,one,refl _⟩
    | cons s w ih =>
      obtain ⟨r,hr,er⟩ := ih (fun a ha => hw a (List.mem_cons_of_mem _ ha))
      obtain ⟨t,ht,et⟩ := closed s (hw s List.mem_cons_self) r hr
      exact ⟨t,ht,trans (left s er) et⟩
  intro x
  obtain ⟨w,hw,eq⟩ := gen x
  rw [← eq]
  exact words w hw

/-- Maximal-family saturation with finitely many local moves. Each unsuccessful
    matching round inserts a genuinely new representative, using a decidable
    test, and consumes one unit of a uniform separation budget. -/
theorem bounded_generator_saturation (gens : List Γ) (gen : GeneratedBy G gens)
    (e : Γ → Γ → Prop) (d : ∀ x y, Decidable (e x y))
    (refl : ∀ x,e x x) (trans : ∀ {x y z},e x y → e y z → e x z)
    (left : ∀ s {x y},e x y → e (G.mul s x) (G.mul s y))
    (N : Nat) (bound : ∀ l : List Γ, l.Pairwise (fun x y => ¬e x y) → l.length≤N) :
    ∃ l : List Γ, l⊆wordBall G gens N ∧ (∀ x,∃ r∈l,e x r) := by
  have search (l : List Γ) :
      (∀ s∈gens, ∀ r∈l, ∃ t∈l,e (G.mul s r) t) ∨
      ∃ s∈gens, ∃ r∈l, ∀ t∈l, ¬e (G.mul s r) t := by
    let pairs := gens.flatMap (fun s => l.map (fun r => (s,r)))
    let p := fun z : Γ × Γ => ∀ t∈l, ¬e (G.mul z.1 z.2) t
    have dp (z : Γ × Γ) : p z ∨ ∃ t∈l, e (G.mul z.1 z.2) t := by
      cases list_all_or_counterexample l (fun t => ¬e (G.mul z.1 z.2) t)
          (fun t => @instDecidableNot _ (d _ t)) with
      | inl no => exact Or.inl no
      | inr yes =>
        obtain ⟨t,ht,nt⟩ := yes
        cases d (G.mul z.1 z.2) t with
        | isTrue et => exact Or.inr ⟨t,ht,et⟩
        | isFalse ne => exact False.elim (nt ne)
    have scan (ps : List (Γ × Γ)) :
        (∀ z∈ps, ∃ t∈l,e (G.mul z.1 z.2) t) ∨ ∃ z∈ps,p z := by
      induction ps with
      | nil => exact Or.inl (fun _ h => False.elim (List.not_mem_nil h))
      | cons z zs ih =>
        cases dp z with
        | inl no => exact Or.inr ⟨z,List.mem_cons_self,no⟩
        | inr yes =>
          cases ih with
          | inr bad =>
            obtain ⟨a,ha,hp⟩ := bad
            exact Or.inr ⟨a,List.mem_cons_of_mem _ ha,hp⟩
          | inl all =>
            apply Or.inl
            intro a ha
            cases List.mem_cons.mp ha with
            | inl eq => subst a; exact yes
            | inr hm => exact all a hm
    cases scan pairs with
    | inl all =>
      exact Or.inl (fun s hs r hr => all (s,r)
        (List.mem_flatMap.mpr ⟨s,hs,List.mem_map_of_mem hr⟩))
    | inr bad =>
      obtain ⟨z,hz,hp⟩ := bad
      obtain ⟨s,hs,hz⟩ := List.mem_flatMap.mp hz
      obtain ⟨r,hr,eq⟩ := List.mem_map.mp hz
      subst z
      exact Or.inr ⟨s,hs,r,hr,hp⟩
  have grow (fuel : Nat) (k : Nat) (l : List Γ)
      (hl : l⊆wordBall G gens k) (ho : G.one∈l)
      (sep : l.Pairwise (fun x y => ¬e x y))
      (budget : N≤l.length+fuel) :
      ∃ reps : List Γ, reps⊆wordBall G gens (k+fuel) ∧
        (∀ x,∃ r∈reps,e x r) := by
    induction fuel generalizing k l with
    | zero =>
      cases search l with
      | inl closed =>
        exact ⟨l,hl,generator_closed_cover G gens l e refl trans left gen ho closed⟩
      | inr bad =>
        obtain ⟨s,_,r,_,fresh⟩ := bad
        have newSep : (G.mul s r::l).Pairwise (fun x y => ¬e x y) :=
          List.pairwise_cons.mpr ⟨fresh,sep⟩
        have cap := bound _ newSep
        simp only [List.length_cons] at cap
        exfalso
        omega
    | succ fuel ih =>
      cases search l with
      | inl closed =>
        have le : k≤k+(fuel+1) := Nat.le_add_right _ _
        exact ⟨l,fun x hx => wordBall_mono G gens le (hl hx),
          generator_closed_cover G gens l e refl trans left gen ho closed⟩
      | inr bad =>
        obtain ⟨s,hs,r,hr,fresh⟩ := bad
        let new := G.mul s r::l
        have hn : new⊆wordBall G gens (k+1) := by
          intro a ha
          cases List.mem_cons.mp ha with
          | inl eq =>
            rw [eq]
            exact wordBall_step G gens hs (hl hr)
          | inr hm => exact wordBall_mono G gens (Nat.le_succ k) (hl hm)
        have hb : N≤new.length+fuel := by
          simp only [new,List.length_cons]
          omega
        have result := ih (k+1) new hn (List.mem_cons_of_mem _ ho)
          (List.pairwise_cons.mpr ⟨fresh,sep⟩) hb
        rw [show k+1+fuel=k+(fuel+1) by omega] at result
        exact result
  have result := grow N 0 [G.one] (fun _ hx => hx) List.mem_cons_self
    (List.pairwise_singleton _ _) (Nat.le_add_left N 1)
  simpa only [Nat.zero_add] using result

end Saturation

section FiniteGeneration
variable {Γ K : Type} [CommRing K] [DecidableEq K] {G : Grp Γ} {T : Γ → K}

theorem matrix_word_cover (C : FiniteCarrier K) {A : Γ → M2 K}
    (hA : TraceRep G T A) (gens : List Γ) (gen : GeneratedBy G gens) :
    ∀ x, ∃ r∈wordBall G gens (C.elems.length^4), A x=A r := by
  have bound (l : List Γ) (sep : l.Pairwise (fun x y => A x≠A y)) :
      l.length≤C.elems.length^4 := by
    have nd : (l.map A).Nodup := by
      induction l with
      | nil => exact List.nodup_nil
      | cons x xs ih =>
        obtain ⟨distinct,tail⟩ := List.pairwise_cons.mp sep
        refine List.nodup_cons.mpr ⟨?_,ih tail⟩
        intro mx
        obtain ⟨y,hy,eq⟩ := List.mem_map.mp mx
        exact distinct y hy eq.symm
    have le := nodup_length_subset nd (fun x _ => allMatrices_complete C x)
    rw [List.length_map,allMatrices_length] at le
    exact le
  obtain ⟨l,hl,cover⟩ := bounded_generator_saturation G gens gen
    (fun x y => A x=A y) (fun _ _ => inferInstance) (fun _ => rfl)
    (fun e f => e.trans f) (fun s {x y} e => by rw [hA.mul,hA.mul,e]) _ bound
  intro x
  obtain ⟨r,hr,eq⟩ := cover x
  exact ⟨r,hl hr,eq⟩

/-- Agreement on the finite word ball is equivalent to agreement in every
    context. The hypothetical matrix realization is used only to contradict
    an actual mismatching context, never to choose a representation. -/
theorem finite_probes_complete (F : FieldLaw K) (C : FiniteCarrier K)
    (h : Trace2 G T) {half : K} (hh : half+half=1)
    (gens : List Γ) (gen : GeneratedBy G gens) (x y : Γ)
    (matchProbes : ∀ r∈wordBall G gens (C.elems.length^4),
      T (G.mul x r)=T (G.mul y r)) : RowEq G T x y := by
  intro z
  by_cases eq : T (G.mul x z)=T (G.mul y z)
  · exact eq
  · exfalso
    apply pseudochar_no_refutation F C h hh
    intro result
    obtain ⟨A,hA,_,_⟩ := result
    obtain ⟨r,hr,er⟩ := matrix_word_cover C hA gens gen z
    have matchZ : T (G.mul x z)=T (G.mul y z) := by
      rw [← hA.trace (G.mul x z),← hA.trace (G.mul y z),hA.mul,hA.mul,er,
        ← hA.mul,← hA.mul,hA.trace,hA.trace]
      exact matchProbes r hr
    exact eq matchZ

/-- Finite, exhaustive probe search gives a positive separation witness, not
    merely the negation of row equality. -/
theorem finite_probes_decision (F : FieldLaw K) (C : FiniteCarrier K)
    (h : Trace2 G T) {half : K} (hh : half+half=1)
    (gens : List Γ) (gen : GeneratedBy G gens) (x y : Γ) :
    RowEq G T x y ∨ RowSeparated G T x y := by
  cases list_all_or_counterexample (wordBall G gens (C.elems.length^4))
    (fun r => T (G.mul x r)=T (G.mul y r)) (fun _ => inferInstance) with
  | inl eq => exact Or.inl (finite_probes_complete F C h hh gens gen x y eq)
  | inr no =>
    obtain ⟨r,_,ne⟩ := no
    exact Or.inr ⟨r,ne⟩

/-- The bounded saturation works with a decidable finite observation, so it
    does not require decidable equality on the source group. -/
theorem finite_generation_row_cover (F : FieldLaw K) (C : FiniteCarrier K)
    (h : Trace2 G T) {half : K} (hh : half+half=1)
    (gens : List Γ) (gen : GeneratedBy G gens) : TraceRowCover G T := by
  let probes := wordBall G gens (C.elems.length^4)
  let obs := fun x => probes.map (fun r => T (G.mul x r))
  have same (x y : Γ) : obs x=obs y ↔ RowEq G T x y := by
    constructor
    · intro eq
      apply finite_probes_complete F C h hh gens gen x y
      intro r hr
      exact List.map_inj_left.mp eq r hr
    · intro eq
      apply List.map_congr_left
      intro r _
      exact eq r
  have bound (l : List Γ) (sep : l.Pairwise (fun x y => obs x≠obs y)) :
      l.length≤C.elems.length^4 := by
    apply trace_row_family_bound F C h hh l
    apply sep.imp
    intro x y ne
    cases finite_probes_decision F C h hh gens gen x y with
    | inl eq => exact False.elim (ne ((same x y).mpr eq))
    | inr e => exact e
  obtain ⟨l,_,cover⟩ := bounded_generator_saturation G gens gen
    (fun x y => obs x=obs y) (fun _ _ => inferInstance) (fun _ => rfl)
    (fun e f => e.trans f)
    (fun s {x y} e => (same _ _).mpr (row_left h.central ((same x y).mp e) s))
    _ bound
  exact ⟨l,fun x => by
    obtain ⟨r,hr,e⟩ := cover x
    exact ⟨r,hr,(same _ _).mp e⟩⟩

/-- GL2 reconstruction and base-field conjugacy uniqueness on every finitely
    generated group over an odd finite field, without global decision oracles. -/
theorem pseudochar_finitely_generated_field (F : FieldLaw K) (C : FiniteCarrier K)
    (h : Trace2 G T) {half : K} (hh : half+half=1)
    (gens : List Γ) (gen : GeneratedBy G gens) : UniqueRealization G T :=
  pseudochar_of_trace_row_cover F C h hh (finite_generation_row_cover F C h hh gens gen)

/-- Composition with the abstract GL2 excursion relations. -/
theorem excursion_finitely_generated_field (F : FieldLaw K) (C : FiniteCarrier K)
    (gens : List Γ) (gen : GeneratedBy G gens)
    (data : ExcursionData G (grpGL2 csrOfRing) K)
    {half : K} (hh : half+half=1) :
    UniqueRealization G (exChar data traceGL2) :=
  pseudochar_finitely_generated_field F C
    ⟨gl2_ring_pseudocharacter_one csrOfRing data,
      gl2_ring_pseudocharacter_comm csrOfRing data,
      gl2_ring_pseudocharacter csrOfRing data⟩ hh gens gen

end FiniteGeneration

section Compactness
variable {Γ K : Type} [CommRing K] {G : Grp Γ} {T : Γ → K}

/-- The precise compactness interface needed here: a finite subcover of any
    covering family of open predicates. This is an explicit *hypothesis*,
    not a compactness or choice axiom imported into core Lean. -/
structure CompactOpen (Γ : Type) where
  isOpen : (Γ → Prop) → Prop
  univ : isOpen (fun _ => True)
  inter : ∀ {U V}, isOpen U → isOpen V → isOpen (fun x => U x ∧ V x)
  subcover : ∀ p : (Γ → Prop) → Prop,
    (∀ U, p U → isOpen U) →
    (∀ x, ∃ U, p U ∧ U x) →
    ∃ l : List (Γ → Prop), (∀ U∈l,p U) ∧ (∀ x,∃ U∈l,U x)

/-- The finite-discrete trace is locally constant on product neighborhoods.
    For a topological group and a continuous trace into a discrete finite
    field, this is the joint continuity statement for T ∘ multiplication. -/
def JointTraceLocal (O : CompactOpen Γ) (G : Grp Γ) (T : Γ → K) : Prop :=
  ∀ x z, ∃ U V : Γ → Prop,
    O.isOpen U ∧ O.isOpen V ∧ U x ∧ V z ∧
    (∀ a b, U a → V b → T (G.mul a b)=T (G.mul x z))

/-- First compactness pass: pointwise local agreement becomes agreement
    simultaneously in *all* right contexts. -/
theorem uniform_row_neighborhood (O : CompactOpen Γ) (localTrace : JointTraceLocal O G T)
    (x : Γ) : ∃ U : Γ → Prop, O.isOpen U ∧ U x ∧ (∀ a,U a → RowEq G T a x) := by
  let good : (Γ → Prop) → Prop := fun V =>
    O.isOpen V ∧ ∃ U : Γ → Prop, O.isOpen U ∧ U x ∧
      (∀ a b, U a → V b → T (G.mul a b)=T (G.mul x b))
  have cov (z : Γ) : ∃ V, good V ∧ V z := by
    obtain ⟨U,V,openU,openV,ux,vz,e⟩ := localTrace x z
    refine ⟨V,⟨openV,U,openU,ux,?_⟩,vz⟩
    intro a b ua vb
    exact (e a b ua vb).trans (e x b ux vb).symm
  obtain ⟨l,hl,hcov⟩ := O.subcover good (fun V h => h.1) cov
  have finiteMeet (vs : List (Γ → Prop)) (hvs : ∀ V∈vs,good V) :
      ∃ U : Γ → Prop, O.isOpen U ∧ U x ∧
      (∀ a b, U a → (∃ V∈vs,V b) → T (G.mul a b)=T (G.mul x b)) := by
    induction vs with
    | nil =>
      refine ⟨fun _ => True,O.univ,True.intro,?_⟩
      intro a b ua hb
      obtain ⟨V,hV,_⟩ := hb
      exact False.elim (List.not_mem_nil hV)
    | cons V vs ih =>
      obtain ⟨_,U,openU,ux,e⟩ := hvs V List.mem_cons_self
      obtain ⟨W,openW,wx,ew⟩ := ih (fun Z hz => hvs Z (List.mem_cons_of_mem _ hz))
      refine ⟨fun a => U a ∧ W a,O.inter openU openW,⟨ux,wx⟩,?_⟩
      intro a b ha hb
      obtain ⟨Z,hZ,zb⟩ := hb
      cases List.mem_cons.mp hZ with
      | inl eq => subst Z; exact e a b ha.1 zb
      | inr mem => exact ew a b ha.2 ⟨Z,mem,zb⟩
  obtain ⟨U,openU,ux,e⟩ := finiteMeet l hl
  exact ⟨U,openU,ux,fun a ua b => e a b ua (hcov b)⟩

/-- Second compactness pass: a uniform row neighborhood around every point
    yields finitely many actual representatives. No finite generation is
    needed, and no simultaneous choice of neighborhoods is invoked. -/
theorem compact_trace_row_cover (O : CompactOpen Γ) (localTrace : JointTraceLocal O G T) :
    TraceRowCover G T := by
  let good : (Γ → Prop) → Prop := fun U =>
    O.isOpen U ∧ ∃ x, U x ∧ (∀ a,U a → RowEq G T a x)
  have cov (x : Γ) : ∃ U,good U ∧ U x := by
    obtain ⟨U,op,ux,e⟩ := uniform_row_neighborhood O localTrace x
    exact ⟨U,⟨op,x,ux,e⟩,ux⟩
  obtain ⟨l,hl,hcov⟩ := O.subcover good (fun U h => h.1) cov
  have reps (vs : List (Γ → Prop)) (hvs : ∀ U∈vs,good U) :
      ∃ r : List Γ, ∀ a,(∃ U∈vs,U a) → ∃ x∈r,RowEq G T a x := by
    induction vs with
    | nil =>
      refine ⟨[],?_⟩
      intro a ha
      obtain ⟨U,hU,_⟩ := ha
      exact False.elim (List.not_mem_nil hU)
    | cons U us ih =>
      obtain ⟨_,x,_,e⟩ := hvs U List.mem_cons_self
      obtain ⟨r,hr⟩ := ih (fun V hV => hvs V (List.mem_cons_of_mem _ hV))
      refine ⟨x::r,?_⟩
      intro a ha
      obtain ⟨V,hV,va⟩ := ha
      cases List.mem_cons.mp hV with
      | inl eq => subst V; exact ⟨x,List.mem_cons_self,e a va⟩
      | inr mem =>
        obtain ⟨y,hy,ey⟩ := hr a ⟨V,mem,va⟩
        exact ⟨y,List.mem_cons_of_mem _ hy,ey⟩
  obtain ⟨r,hr⟩ := reps l hl
  exact ⟨r,fun a => hr a (hcov a)⟩

theorem pseudochar_compact_field [DecidableEq K] (F : FieldLaw K) (C : FiniteCarrier K)
    (h : Trace2 G T) {half : K} (hh : half+half=1)
    (O : CompactOpen Γ) (localTrace : JointTraceLocal O G T) : UniqueRealization G T :=
  pseudochar_of_trace_row_cover F C h hh (compact_trace_row_cover O localTrace)

end Compactness

end Oracles.PseudocharRep
