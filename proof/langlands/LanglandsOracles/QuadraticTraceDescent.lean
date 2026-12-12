import LanglandsOracles.PseudocharCompletion

/-!
# Explicit quadratic extension and trace descent

Work with k[θ]/(θ²-δ) in coordinates (a,b), without importing field extensions,
Galois descent, or a matrix-algebra splitting theorem. The norm and conjugation
are explicit. A nonsquare δ makes the extension a field.
-/
namespace Oracles.PseudocharRep

open Lean.Grind RingNorm

/-- Coordinates in k[θ], θ²=δ. The type index records the defining polynomial. -/
structure Quad (K : Type) (δ : K) where
  re : K
  im : K
deriving DecidableEq, Repr

namespace Quad
variable {K : Type} [CommRing K] {δ : K}

def lift (a : K) : Quad K δ := ⟨a,0⟩
def qadd (a b : Quad K δ) : Quad K δ := ⟨a.re+b.re,a.im+b.im⟩
def qneg (a : Quad K δ) : Quad K δ := ⟨-a.re,-a.im⟩
def qsub (a b : Quad K δ) : Quad K δ := ⟨a.re-b.re,a.im-b.im⟩
def qmul (a b : Quad K δ) : Quad K δ :=
  ⟨a.re*b.re+δ*a.im*b.im,a.re*b.im+a.im*b.re⟩
def qpow (a : Quad K δ) : Nat → Quad K δ
  | 0 => lift 1
  | n+1 => qmul (qpow a n) a

attribute [local instance] Semiring.natCast Ring.intCast

instance : CommRing (Quad K δ) where
  add := qadd
  mul := qmul
  neg := qneg
  sub := qsub
  natCast := ⟨fun n => lift (Nat.cast n)⟩
  ofNat := fun n => ⟨lift (OfNat.ofNat (α := K) n)⟩
  nsmul := ⟨fun n a => qmul (lift (Nat.cast n)) a⟩
  npow := ⟨qpow⟩
  intCast := ⟨fun i => lift (Int.cast i)⟩
  zsmul := ⟨fun i a => qmul (lift (Int.cast i)) a⟩
  add_zero a := by
    change qadd a (lift 0) = a
    cases a; simp only [qadd,lift,Quad.mk.injEq]
    exact ⟨Semiring.add_zero _,Semiring.add_zero _⟩
  add_comm a b := by
    change qadd a b = qadd b a
    simp only [qadd,Quad.mk.injEq]
    exact ⟨Semiring.add_comm _ _,Semiring.add_comm _ _⟩
  add_assoc a b c := by
    change qadd (qadd a b) c = qadd a (qadd b c)
    simp only [qadd,Quad.mk.injEq]
    exact ⟨Semiring.add_assoc _ _ _,Semiring.add_assoc _ _ _⟩
  mul_assoc a b c := by
    change qmul (qmul a b) c = qmul a (qmul b c)
    simp only [qmul,Quad.mk.injEq]
    exact ⟨by ring_eq,by ring_eq⟩
  mul_one a := by
    change qmul a (lift 1) = a
    cases a; simp only [qmul,lift,Quad.mk.injEq]
    exact ⟨by ring_eq,by ring_eq⟩
  one_mul a := by
    change qmul (lift 1) a = a
    cases a; simp only [qmul,lift,Quad.mk.injEq]
    exact ⟨by ring_eq,by ring_eq⟩
  left_distrib a b c := by
    change qmul a (qadd b c) = qadd (qmul a b) (qmul a c)
    simp only [qadd,qmul,Quad.mk.injEq]
    exact ⟨by ring_eq,by ring_eq⟩
  right_distrib a b c := by
    change qmul (qadd a b) c = qadd (qmul a c) (qmul b c)
    simp only [qadd,qmul,Quad.mk.injEq]
    exact ⟨by ring_eq,by ring_eq⟩
  zero_mul a := by
    change qmul (lift 0) a = lift 0
    simp only [qmul,lift,Quad.mk.injEq]
    exact ⟨by ring_eq,by ring_eq⟩
  mul_zero a := by
    change qmul a (lift 0) = lift 0
    simp only [qmul,lift,Quad.mk.injEq]
    exact ⟨by ring_eq,by ring_eq⟩
  pow_zero _ := rfl
  pow_succ _ _ := rfl
  ofNat_succ n := by
    change lift (OfNat.ofNat (α := K) (n+1)) =
      qadd (lift (OfNat.ofNat (α := K) n)) (lift 1)
    simp only [qadd,lift,Quad.mk.injEq]
    exact ⟨Semiring.ofNat_succ _,by ring_eq⟩
  ofNat_eq_natCast n := congrArg lift (Semiring.ofNat_eq_natCast n)
  neg_add_cancel a := by
    change qadd (qneg a) a = lift 0
    simp only [qadd,qneg,lift,Quad.mk.injEq]
    exact ⟨Ring.neg_add_cancel _,Ring.neg_add_cancel _⟩
  sub_eq_add_neg a b := by
    change qsub a b = qadd a (qneg b)
    simp only [qsub,qadd,qneg,Quad.mk.injEq]
    exact ⟨Ring.sub_eq_add_neg _ _,Ring.sub_eq_add_neg _ _⟩
  neg_zsmul i a := by
    change qmul (lift (Int.cast (-i))) a = qneg (qmul (lift (Int.cast i)) a)
    rw [Ring.intCast_neg]
    simp only [qmul,qneg,lift,Quad.mk.injEq]
    exact ⟨by ring_eq,by ring_eq⟩
  zsmul_natCast_eq_nsmul n a := by
    change qmul (lift (Int.cast (Int.ofNat n))) a = qmul (lift (Nat.cast n)) a
    rw [show Int.cast (Int.ofNat n) = (Nat.cast n : K) from
      (Ring.intCast_ofNat (α := K) n).trans (Semiring.ofNat_eq_natCast (α := K) n)]
  intCast_ofNat n := congrArg lift (Ring.intCast_ofNat n)
  intCast_neg i := by
    change lift (Int.cast (-i)) = qneg (lift (Int.cast i))
    rw [Ring.intCast_neg]
    simp only [qneg,lift,Quad.mk.injEq]
    exact ⟨True.intro,by ring_eq⟩
  mul_comm a b := by
    change qmul a b = qmul b a
    simp only [qmul,Quad.mk.injEq]
    exact ⟨by ring_eq,by ring_eq⟩

omit [CommRing K] in
theorem ext' {a b : Quad K δ} (hr : a.re=b.re) (hi : a.im=b.im) : a=b := by
  cases a; cases b
  simp only [Quad.mk.injEq]
  exact ⟨hr,hi⟩

@[simp] theorem re_lift (a : K) : (lift (δ := δ) a).re = a := rfl
@[simp] theorem im_lift (a : K) : (lift (δ := δ) a).im = 0 := rfl
@[simp] theorem re_add (a b : Quad K δ) : (a+b).re=a.re+b.re := rfl
@[simp] theorem im_add (a b : Quad K δ) : (a+b).im=a.im+b.im := rfl
@[simp] theorem re_mul (a b : Quad K δ) : (a*b).re=a.re*b.re+δ*a.im*b.im := rfl
@[simp] theorem im_mul (a b : Quad K δ) : (a*b).im=a.re*b.im+a.im*b.re := rfl
@[simp] theorem re_sub (a b : Quad K δ) : (a-b).re=a.re-b.re := rfl
@[simp] theorem im_sub (a b : Quad K δ) : (a-b).im=a.im-b.im := rfl
@[simp] theorem re_neg (a : Quad K δ) : (-a).re = -a.re := rfl
@[simp] theorem im_neg (a : Quad K δ) : (-a).im = -a.im := rfl
@[simp] theorem re_zero : (0 : Quad K δ).re=0 := rfl
@[simp] theorem im_zero : (0 : Quad K δ).im=0 := rfl
@[simp] theorem re_one : (1 : Quad K δ).re=1 := rfl
@[simp] theorem im_one : (1 : Quad K δ).im=0 := rfl

theorem lift_inj {a b : K} (h : lift (δ := δ) a=lift b) : a=b := congrArg Quad.re h
@[simp] theorem lift_zero : lift (δ := δ) (0 : K) = 0 := rfl
@[simp] theorem lift_one : lift (δ := δ) (1 : K) = 1 := rfl
theorem lift_add (a b : K) : lift (δ := δ) (a+b) = lift a+lift b := by
  apply ext' <;> simp only [re_lift,im_lift,re_add,im_add] <;> ring_eq
theorem lift_mul (a b : K) : lift (δ := δ) (a*b) = lift a*lift b := by
  apply ext' <;> simp only [re_lift,im_lift,re_mul,im_mul] <;> ring_eq
theorem lift_neg (a : K) : lift (δ := δ) (-a) = -lift a := by
  apply ext' <;> simp only [re_lift,im_lift,re_neg,im_neg] <;> ring_eq
theorem lift_sub (a b : K) : lift (δ := δ) (a-b) = lift a-lift b := by
  apply ext' <;> simp only [re_lift,im_lift,re_sub,im_sub] <;> ring_eq

/-- Conjugation is the nontrivial involution in the quadratic basis. -/
def bar (a : Quad K δ) : Quad K δ := ⟨a.re,-a.im⟩
@[simp] theorem re_bar (a : Quad K δ) : a.bar.re=a.re := rfl
@[simp] theorem im_bar (a : Quad K δ) : a.bar.im= -a.im := rfl
theorem bar_bar (a : Quad K δ) : a.bar.bar=a := by
  apply ext' <;> simp only [re_bar,im_bar] <;> ring_eq
theorem bar_lift (a : K) : (lift (δ := δ) a).bar=lift a := by
  apply ext' <;> simp only [re_bar,im_bar,re_lift,im_lift] <;> ring_eq
theorem bar_add (a b : Quad K δ) : (a+b).bar=a.bar+b.bar := by
  apply ext' <;> simp only [re_bar,im_bar,re_add,im_add] <;> ring_eq
theorem bar_mul (a b : Quad K δ) : (a*b).bar=a.bar*b.bar := by
  apply ext' <;> simp only [re_bar,im_bar,re_mul,im_mul] <;> ring_eq
theorem bar_sub (a b : Quad K δ) : (a-b).bar=a.bar-b.bar := by
  apply ext' <;> simp only [re_bar,im_bar,re_sub,im_sub] <;> ring_eq
theorem bar_neg (a : Quad K δ) : (-a).bar= -a.bar := by
  apply ext' <;> simp only [re_bar,im_bar,re_neg,im_neg] <;> ring_eq

def norm (a : Quad K δ) : K := a.re*a.re-δ*a.im*a.im

theorem mul_bar (a : Quad K δ) : a*a.bar=lift a.norm := by
  apply ext' <;> simp only [re_mul,im_mul,re_bar,im_bar,re_lift,im_lift,norm] <;> ring_eq

/-- Nonsquare δ implies the norm has no nonzero kernel. -/
theorem norm_ne_zero [DecidableEq K] (F : FieldLaw K)
    (hn : ∀ x : K, x*x ≠ δ) {a : Quad K δ} (ha : a ≠ 0) : a.norm ≠ 0 := by
  intro z
  unfold norm at z
  by_cases him : a.im=0
  · have reSq : a.re*a.re=0 := lin_comb (by ring_eq) (lc_add (lc_add lc_zero 1 z) (δ*a.im) him)
    by_cases hre : a.re=0
    · exact ha (ext' hre him)
    · exact hre (F.cancel_zero hre reSq)
  · obtain ⟨u,hu⟩ := F.inv _ him
    apply hn (a.re*u)
    exact lin_comb (by ring_eq) (lc_add (lc_add lc_zero (u*u) z) (δ*(a.im*u+1)) hu)

theorem fieldLaw [DecidableEq K] (F : FieldLaw K) (hn : ∀ x : K, x*x ≠ δ) :
    FieldLaw (Quad K δ) := by
  refine ⟨fun e => F.one_ne_zero (congrArg Quad.re e), ?_⟩
  intro a ha
  obtain ⟨u,hu⟩ := F.inv _ (norm_ne_zero F hn ha)
  refine ⟨a.bar*lift u,?_⟩
  rw [← Semiring.mul_assoc,mul_bar,← lift_mul,hu,lift_one]

end Quad

/-- Constructive alternative to a classical existential split: a finite list
    can either certify a predicate or exhibit a failing entry. -/
theorem list_all_or_counterexample {α : Type} (l : List α) (p : α → Prop)
    (dec : ∀ x, Decidable (p x)) :
    (∀ x, x∈l → p x) ∨ ∃ x, x∈l ∧ ¬p x := by
  induction l with
  | nil => exact Or.inl (fun _ h => False.elim (List.not_mem_nil h))
  | cons x xs ih =>
    cases dec x with
    | isFalse n => exact Or.inr ⟨x,List.mem_cons_self,n⟩
    | isTrue yes =>
      cases ih with
      | inl all =>
        apply Or.inl
        intro y hy
        cases List.mem_cons.mp hy with
        | inl e => rw [e]; exact yes
        | inr hm => exact all y hm
      | inr no =>
        obtain ⟨y,hy,ny⟩ := no
        exact Or.inr ⟨y,List.mem_cons_of_mem _ hy,ny⟩

section FiniteNorm
variable {K : Type} [CommRing K] [DecidableEq K]

/-- A finite carrier, with no cardinality or cyclic-multiplicative-group
    theorem imported. Enumeration is data, coverage and nodup are proofs. -/
structure FiniteCarrier (K : Type) where
  elems : List K
  nodup : elems.Nodup
  complete : ∀ x : K, x ∈ elems

def square (x : K) : K := x*x

/-- One representative of each square in the input list. -/
def squareReps : List K → List K
  | [] => []
  | x::xs =>
    let rs := squareReps xs
    if square x ∈ rs.map square then rs else x::rs

theorem square_reps_nodup (l : List K) : (squareReps l |>.map square).Nodup := by
  induction l with
  | nil => exact List.nodup_nil
  | cons x xs ih =>
    simp only [squareReps]
    split
    · exact ih
    · rename_i h
      exact List.nodup_cons.mpr ⟨h,ih⟩

theorem square_reps_cover (l : List K) (x : K) (hx : x ∈ l) :
    square x ∈ (squareReps l).map square := by
  induction l with
  | nil => cases hx
  | cons y ys ih =>
    have h := List.mem_cons.mp hx
    simp only [squareReps]
    split
    · rename_i hy
      cases h with
      | inl e => rw [e]; exact hy
      | inr hm => exact ih hm
    · cases h with
      | inl e => rw [e]; exact List.mem_cons_self
      | inr hm => exact List.mem_cons_of_mem _ (ih hm)

/-- Equal squares have just the two sign possibilities. -/
theorem square_eq_sign (F : FieldLaw K) {a b : K} (e : square a=square b) :
    a=b ∨ a= -b := by
  by_cases h : a=b
  · exact Or.inl h
  · have z : (a-b)*(a+b)=0 := by
      unfold square at e
      exact lin_comb (by ring_eq) (lc_add lc_zero 1 e)
    have z' := F.cancel_zero (diff_ne_zero F h) z
    exact Or.inr (lin_comb (by ring_eq) (lc_add lc_zero 1 z'))

theorem zero_in_square_reps (F : FieldLaw K) (C : FiniteCarrier K) :
    (0 : K) ∈ squareReps C.elems := by
  obtain ⟨a,ha,eq⟩ := List.mem_map.mp (square_reps_cover C.elems 0 (C.complete 0))
  cases square_eq_sign F eq with
  | inl h => rw [h] at ha; exact ha
  | inr h => rw [neg_zero'] at h; rw [h] at ha; exact ha

/-- Constructive one-occurrence deletion. The core list cardinality
    lemmas currently depend on Classical.choice, so prove only the
    elementary counting facts required here. -/
def removeFirst {α : Type} [DecidableEq α] (a : α) : List α → List α
  | [] => []
  | b::bs => if a=b then bs else b::removeFirst a bs

theorem remove_length {α : Type} [DecidableEq α] {a : α} {l : List α}
    (mem : a∈l) : (removeFirst a l).length+1=l.length := by
  induction l with
  | nil => cases mem
  | cons b bs ih =>
    simp only [removeFirst]
    split
    · simp only [List.length_cons]
    · rename_i ne
      have m : a∈bs := by
        cases List.mem_cons.mp mem with
        | inl e => exact False.elim (ne e)
        | inr h => exact h
      have e := ih m
      simp only [List.length_cons]
      omega

theorem remove_mem_other {α : Type} [DecidableEq α] {a b : α} {l : List α}
    (ne : b≠a) (mem : b∈l) : b∈removeFirst a l := by
  induction l with
  | nil => cases mem
  | cons x xs ih =>
    simp only [removeFirst]
    split
    · rename_i h
      cases List.mem_cons.mp mem with
      | inl e => exact False.elim (ne (e.trans h.symm))
      | inr m => exact m
    · cases List.mem_cons.mp mem with
      | inl e => rw [e]; exact List.mem_cons_self
      | inr m => exact List.mem_cons_of_mem _ (ih m)

theorem nodup_length_subset {α : Type} [DecidableEq α] {l r : List α}
    (nd : l.Nodup) (sub : l ⊆ r) : l.length≤r.length := by
  induction l generalizing r with
  | nil => exact Nat.zero_le _
  | cons x xs ih =>
    obtain ⟨hx,hxs⟩ := List.nodup_cons.mp nd
    have xm : x∈r := sub List.mem_cons_self
    have sub' : xs ⊆ removeFirst x r := by
      intro y hy
      have ne : y≠x := fun e => hx (e ▸ hy)
      exact remove_mem_other ne (sub (List.mem_cons_of_mem _ hy))
    have le := ih hxs sub'
    have len := remove_length xm
    simp only [List.length_cons]
    omega

theorem square_reps_more_than_half (F : FieldLaw K) (C : FiniteCarrier K) :
    C.elems.length < 2 * (squareReps C.elems).length := by
  let rs := squareReps C.elems
  have zeroM : (0 : K) ∈ rs := zero_in_square_reps F C
  have sub : C.elems ⊆ rs ++ (removeFirst 0 rs).map (fun x => -x) := by
    intro x _
    obtain ⟨a,ha,eq⟩ := List.mem_map.mp (square_reps_cover C.elems x (C.complete x))
    cases square_eq_sign F eq.symm with
    | inl h => rw [h]; exact List.mem_append_left _ ha
    | inr h =>
      by_cases e : a=0
      · rw [e,neg_zero'] at h
        rw [h]; exact List.mem_append_left _ zeroM
      · have ha' := remove_mem_other e ha
        rw [h]; exact List.mem_append_right _ (List.mem_map_of_mem ha')
  have le := nodup_length_subset C.nodup sub
  rw [List.length_append,List.length_map] at le
  have len := remove_length zeroM
  change C.elems.length < 2 * rs.length
  omega

theorem nodup_map_injective {α β : Type} {l : List α} (f : α → β)
    (inj : ∀ a b, f a=f b → a=b) (n : l.Nodup) : (l.map f).Nodup := by
  induction l with
  | nil => exact List.nodup_nil
  | cons x xs ih =>
    obtain ⟨hn,ht⟩ := List.nodup_cons.mp n
    apply List.nodup_cons.mpr
    refine ⟨?_,ih ht⟩
    intro hm
    obtain ⟨y,hy,he⟩ := List.mem_map.mp hm
    rw [inj y x he] at hy
    exact hn hy

/-- The elementary finite-field norm argument: the set of squares and its
    translate u+δ·squares each contain more than half the field. They meet,
    so u=x²-δy². No cyclicity or imported norm-surjectivity theorem. -/
theorem finite_norm_surjective (F : FieldLaw K) (C : FiniteCarrier K) {δ : K}
    (hδ : δ ≠ 0) (u : K) : ∃ z : Quad K δ, z.norm=u := by
  let rs := squareReps C.elems
  let S := rs.map square
  let f : K → K := fun x => u+δ*x
  let U := S.map f
  have ns : S.Nodup := square_reps_nodup C.elems
  have inj (a b : K) (e : f a=f b) : a=b := by
    change u+δ*a=u+δ*b at e
    have z : δ*(a-b)=0 := lin_comb (by ring_eq) (lc_add lc_zero 1 e)
    exact eq_of_diff_zero (F.cancel_zero hδ z)
  have nu : U.Nodup := nodup_map_injective f inj ns
  cases list_all_or_counterexample S (fun s => s∉U) (fun _ => inferInstance) with
  | inr meet =>
    obtain ⟨s,hs,nnot⟩ := meet
    have hu : s∈U := by
      by_cases e : s∈U
      · exact e
      · exact False.elim (nnot e)
    obtain ⟨a,_,ea⟩ := List.mem_map.mp hs
    obtain ⟨t,ht,et⟩ := List.mem_map.mp hu
    obtain ⟨b,_,eb⟩ := List.mem_map.mp ht
    refine ⟨⟨a,b⟩,?_⟩
    change a*a-δ*b*b=u
    change a*a=s at ea
    change b*b=t at eb
    change u+δ*t=s at et
    exact lin_comb (by ring_eq) (lc_add (lc_add (lc_add lc_zero 1 ea) (-δ) eb) (-1) et)
  | inl disjoint =>
    have nd : (S++U).Nodup := by
      apply List.nodup_append.mpr
      exact ⟨ns,nu,fun x hx y hy eq => disjoint x hx (eq ▸ hy)⟩
    have sub : S++U ⊆ C.elems := fun x _ => C.complete x
    have le := nodup_length_subset nd sub
    have big := square_reps_more_than_half F C
    change C.elems.length < 2*rs.length at big
    change (S++S.map f).length ≤ C.elems.length at le
    simp only [List.length_append,List.length_map] at le
    unfold S at le
    simp only [List.length_map] at le
    exfalso
    omega

end FiniteNorm

section QuadraticTrace
variable {Γ K : Type} [CommRing K] {G : Grp Γ} {T : Γ → K} {δ : K}
local notation "E" => Quad K δ
local notation "L" => (Quad.lift (δ := δ))
local notation "S" => (fun x => L (T x))

theorem lift_trace (h : Trace2 G T) : Trace2 G S := by
  refine ⟨?_,?_,?_⟩
  · rw [h.one,Quad.lift_add,Quad.lift_one]
  · intro x y; rw [h.central]
  · intro x y z
    simp only [← Quad.lift_mul,← Quad.lift_add]
    rw [h.procesi]

theorem lift_half {half : K} (hh : half+half=1) : L half+L half=1 := by
  rw [← Quad.lift_add,hh,Quad.lift_one]

def discr (G : Grp Γ) (T : Γ → K) (half : K) (g : Γ) : K :=
  chiOf T half g * chiOf T half g - detOf G T half g

theorem discr_zero {half : K} (g : Γ) (eq : discr G T half g=0) :
    detOf G T half g=chiOf T half g*chiOf T half g := by
  unfold discr at eq
  exact lin_comb (by ring_eq) (lc_add lc_zero (-1) eq)

theorem split_roots {half r : K} (hh : half+half=1) {g : Γ}
    (hr : r*r=discr G T half g) :
    let a := chiOf T half g+r
    let b := chiOf T half g-r
    a+b=T g ∧ a*b+a*b=T g*T g-T (G.mul g g) := by
  dsimp
  have t := trace_eq_two_chi (T := T) hh g
  refine ⟨lin_comb (by ring_eq) (lc_add lc_zero (-1) t),?_⟩
  unfold discr detOf chiOf at hr
  unfold chiOf
  exact lin_comb (by ring_eq) (lc_add (lc_add lc_zero (- (1+1)) hr)
    (T g*T g-T (G.mul g g)) hh)

theorem quad_roots {half : K} (hh : half+half=1) {g : Γ}
    (hδ : δ=discr G T half g) :
    let a : E := ⟨chiOf T half g,1⟩
    let b : E := ⟨chiOf T half g,-1⟩
    a+b=S g ∧ a*b+a*b=S g*S g-S (G.mul g g) := by
  dsimp
  refine ⟨?_,?_⟩
  · apply Quad.ext'
    · simp only [Quad.re_add,Quad.re_lift]
      exact (trace_eq_two_chi (T := T) hh g).symm
    · simp only [Quad.im_add,Quad.im_lift]; ring_eq
  · apply Quad.ext'
    · simp only [Quad.re_add,Quad.re_mul,Quad.re_sub,Quad.re_lift,Quad.im_lift]
      unfold discr detOf chiOf at hδ
      unfold chiOf
      exact lin_comb (by ring_eq) (lc_add (lc_add lc_zero (-(1+1)) hδ)
        (T g*T g-T (G.mul g g)) hh)
    · simp only [Quad.im_add,Quad.im_mul,Quad.im_sub,Quad.re_lift,Quad.im_lift]
      ring_eq

theorem quad_root_bar (c : K) : (⟨c,1⟩ : E).bar=⟨c,-1⟩ :=
  rfl

theorem bar_inv_diff (F : FieldLaw E) {lam mu κ : E}
    (hl : lam.bar=mu) (hm : mu.bar=lam) (hk : κ*(lam-mu)=1) :
    κ.bar= -κ := by
  have e := congrArg Quad.bar hk
  rw [Quad.bar_mul,Quad.bar_sub,hl,hm,← Quad.lift_one,Quad.bar_lift,Quad.lift_one] at e
  have z : (lam-mu)*(κ.bar+κ)=0 :=
    lin_comb (by ring_eq) (lc_add (lc_add lc_zero (-1) e) 1 hk)
  have nz := F.ne_zero_of_unit (show (lam-mu)*κ=1 by rw [CommSemiring.mul_comm]; exact hk)
  exact lin_comb (by ring_eq) (lc_add lc_zero 1 (F.cancel_zero nz z))

/-- The base-valued trace forces the two diagonal coordinates to be exchanged. -/
theorem aF_bar (h : Trace2 G T) {g : Γ} {lam mu κ : E} {half : K}
    (hs : lam+mu=S g) (hp : lam*mu+lam*mu=S g*S g-S (G.mul g g))
    (hh : half+half=1) (hk : κ*(lam-mu)=1) (hm : mu.bar=lam)
    (hc : κ.bar= -κ) (x : Γ) :
    (aF G S g mu κ x).bar=S x-aF G S g mu κ x := by
  have hE := lift_trace (δ := δ) h
  rw [aF_eq hE.one hE.central hE.procesi hs hp (lift_half (δ := δ) hh) hk]
  simp only [Quad.bar_sub,Quad.bar_mul,Quad.bar_lift,hm,hc]
  exact lin_comb (by ring_eq) (lc_add lc_zero (L (T x)) hk)

/-- Expanded trace pairing; it is a polynomial in four trace values. -/
theorem BF_four {R : Type} [CommRing R] (U : Γ → R) (g x y : Γ) (lam mu κ : R) :
    BF G U g lam mu κ x y =
      κ*(-κ)*(U (G.mul g (G.mul x (G.mul g y))) -
        lam*U (G.mul g (G.mul x y)) -
        mu*U (G.mul x (G.mul g y)) + mu*lam*U (G.mul x y)) := by
  simp only [BF,pr,fmul,smulL,idem,sing,List.nil_append,List.cons_append,
    List.append_nil,tr,G.one_mul,G.mul_one]
  ring_eq

/-- The off-diagonal trace pairing is Hermitian under the quadratic involution. -/
theorem BF_bar (h : Trace2 G T) {g : Γ} {lam mu κ : E}
    (hl : lam.bar=mu) (hm : mu.bar=lam) (hc : κ.bar= -κ) (x y : Γ) :
    (BF G S g lam mu κ x y).bar=BF G S g lam mu κ y x := by
  rw [BF_four, BF_four]
  simp only [Quad.bar_mul,Quad.bar_sub,Quad.bar_add,Quad.bar_neg,Quad.bar_lift,hl,hm,hc]
  have e1 : T (G.mul g (G.mul x (G.mul g y)))=T (G.mul g (G.mul y (G.mul g x))) := by
    rw [← G.mul_assoc g x (G.mul g y), h.central (G.mul g x) (G.mul g y), G.mul_assoc g y]
  have e2 : T (G.mul g (G.mul x y))=T (G.mul y (G.mul g x)) := by
    rw [← G.mul_assoc g x y,h.central]
  have e3 : T (G.mul x (G.mul g y))=T (G.mul g (G.mul y x)) := by
    rw [h.central x (G.mul g y),G.mul_assoc]
  rw [e1,e2,e3,h.central x y]
  ring_eq

theorem bar_fixed_lift {half : K} (hh : half+half=1) {z : E}
    (hz : z.bar=z) : z=L z.re := by
  have imag : -z.im=z.im := congrArg Quad.im hz
  apply Quad.ext'
  · rfl
  · change z.im=0
    exact lin_comb (by ring_eq) (lc_add (lc_add lc_zero (-half) imag) (-z.im) hh)

/-- If a pairing entry is nonzero, Hermitian symmetry and rank one force
    a nonzero diagonal pairing. This avoids an arbitrary choice of norm data. -/
theorem nonzero_diag_pair (h : Trace2 G T) (F : FieldLaw E)
    {g : Γ} {lam mu κ : E} {half : K}
    (hs : lam+mu=S g) (hp : lam*mu+lam*mu=S g*S g-S (G.mul g g))
    (hh : half+half=1) (hk : κ*(lam-mu)=1)
    (hl : lam.bar=mu) (hm : mu.bar=lam) (hc : κ.bar= -κ)
    {x y : Γ} (hne : BF G S g lam mu κ x y ≠ 0) :
    BF G S g lam mu κ x x ≠ 0 := by
  have hE := lift_trace (δ := δ) h
  have herm := BF_bar (g := g) h hl hm hc x y
  have hne' : BF G S g lam mu κ y x ≠ 0 := by
    intro z
    rw [z] at herm
    have t := congrArg Quad.bar herm
    rw [Quad.bar_bar,← Quad.lift_zero,Quad.bar_lift,Quad.lift_zero] at t
    exact hne t
  have p := B_rank_one (x₀ := y) (y₀ := y) hE.one hE.central hE.procesi hs hp
    (lift_half (δ := δ) hh) hk x x
  intro z
  rw [z,Semiring.zero_mul] at p
  exact F.mul_ne_zero hne hne' p

end QuadraticTrace

section MatrixDescent
variable {Γ K : Type} [CommRing K] {G : Grp Γ} {T : Γ → K} {δ : K}
local notation "E" => Quad K δ
local notation "L" => (Quad.lift (δ := δ))
local infixl:70 " ⬝ " => M2.mul

/-- Matrix on (v,bar v), with v in the quadratic extension. -/
def hermitianForm (a b : E) : M2 E := ⟨a,b,b.bar,a.bar⟩

/-- On k-coordinates (v₀,v₁), the action v ↦ a·v+b·bar v. -/
def descendMatrix (a b : E) : M2 K :=
  ⟨a.re+b.re,δ*(a.im-b.im),a.im+b.im,a.re-b.re⟩

theorem form_mul (a b c d : E) :
    hermitianForm a b ⬝ hermitianForm c d =
      hermitianForm (a*c+b*d.bar) (a*d+b*c.bar) := by
  simp only [hermitianForm,M2.mul,M2.mk.injEq,Quad.bar_add,Quad.bar_mul,Quad.bar_bar]
  refine ⟨True.intro,True.intro,?_,?_⟩ <;> ring_eq

theorem descend_mul (a b c d : E) :
    descendMatrix (a*c+b*d.bar) (a*d+b*c.bar) =
      descendMatrix a b ⬝ descendMatrix c d := by
  simp only [descendMatrix,M2.mul,M2.mk.injEq,
    Quad.re_add,Quad.im_add,Quad.re_mul,Quad.im_mul,Quad.re_bar,Quad.im_bar]
  refine ⟨?_,?_,?_,?_⟩ <;> ring_eq

theorem descend_one : descendMatrix (1 : E) 0 = (M2.one : M2 K) := by
  simp only [descendMatrix,Quad.re_one,Quad.im_one,Quad.re_zero,Quad.im_zero,M2.one,M2.mk.injEq]
  refine ⟨?_,?_,?_,?_⟩ <;> ring_eq

theorem descend_trace (a b : E) : M2.trace (descendMatrix a b) =
    (M2.trace (hermitianForm a b)).re := by
  simp only [M2.trace,descendMatrix,hermitianForm,Quad.re_add,Quad.re_bar]
  ring_eq

/-- An extension-valued representation in the conjugate-pair basis descends
    to an explicit base-field representation; the trace equality is proved. -/
theorem descend_trace_rep {A : Γ → M2 E} (hA : TraceRep G (fun x => L (T x)) A)
    (shape : ∀ x, A x=hermitianForm (A x).a (A x).b) :
    TraceRep G T (fun x => descendMatrix (A x).a (A x).b) := by
  refine ⟨?_,?_,?_⟩
  · change descendMatrix (A G.one).a (A G.one).b=M2.one
    rw [hA.one]
    exact descend_one
  · intro x y
    have m : A (G.mul x y) =
        hermitianForm ((A x).a*(A y).a+(A x).b*((A y).b).bar)
          ((A x).a*(A y).b+(A x).b*((A y).a).bar) := by
      calc A (G.mul x y) = A x ⬝ A y := hA.mul x y
        _ = hermitianForm (A x).a (A x).b ⬝ hermitianForm (A y).a (A y).b :=
          congr (congrArg M2.mul (shape x)) (shape y)
        _ = _ := form_mul _ _ _ _
    change descendMatrix (A (G.mul x y)).a (A (G.mul x y)).b = _
    rw [m]
    exact descend_mul _ _ _ _
  · intro x
    rw [descend_trace,← shape x,hA.trace]
    rfl

end MatrixDescent

section QuadraticExistence
variable {Γ K : Type} [CommRing K] [DecidableEq K] {G : Grp Γ} {T : Γ → K}
  {δ : K}
local notation "E" => Quad K δ
local notation "L" => (Quad.lift (δ := δ))
local notation "S" => (fun x => L (T x))
local infixl:70 " ⬝ " => M2.mul

/-- The nonsplit zero-pairing case descends the pair of exchanged characters
    to multiplication on the two-dimensional base vector space E. -/
theorem quadratic_reducible_descend (F : FieldLaw K) (hn : ∀ v : K, v*v≠δ)
    (h : Trace2 G T) {g : Γ} {lam mu κ : E} {half : K}
    (hs : lam+mu=S g) (hp : lam*mu+lam*mu=S g*S g-S (G.mul g g))
    (hh : half+half=1) (hk : κ*(lam-mu)=1) (hl : lam.bar=mu) (hm : mu.bar=lam)
    (hz : ∀ x y, BF G S g lam mu κ x y=0) :
    ∃ A : Γ → M2 K, TraceRep G T A := by
  have hE := lift_trace (δ := δ) h
  have FE := Quad.fieldLaw F hn
  have hc := bar_inv_diff FE hl hm hk
  have r := pseudochar_rep_reducible hE hs hp (lift_half (δ := δ) hh) hk hz
  let A : Γ → M2 E := fun x => diag (aF G S g mu κ x) (S x-aF G S g mu κ x)
  have hA : TraceRep G S A := r.2.2
  have shape (x : Γ) : A x=hermitianForm (A x).a (A x).b := by
    unfold A diag hermitianForm
    simp only [M2.mk.injEq]
    refine ⟨True.intro,True.intro,?_,?_⟩
    · rw [← Quad.lift_zero,Quad.bar_lift,Quad.lift_zero]
    · exact (aF_bar h hs hp hh hk hm hc x).symm
  exact ⟨_,descend_trace_rep hA shape⟩

/-- A nonzero Hermitian pairing is normalized by a norm witness. Unlike
    descent by trace values alone, the explicit normalization constructs the
    base matrices and proves the group law. -/
theorem quadratic_irreducible_descend (F : FieldLaw K) (C : FiniteCarrier K)
    (hn : ∀ v : K, v*v≠δ) (h : Trace2 G T) {g : Γ} {lam mu κ : E} {half : K}
    (hs : lam+mu=S g) (hp : lam*mu+lam*mu=S g*S g-S (G.mul g g))
    (hh : half+half=1) (hk : κ*(lam-mu)=1) (hl : lam.bar=mu) (hm : mu.bar=lam)
    {x y : Γ} (hne : BF G S g lam mu κ x y≠0) :
    ∃ A : Γ → M2 K, TraceRep G T A := by
  have hE := lift_trace (δ := δ) h
  have FE := Quad.fieldLaw F hn
  have hc := bar_inv_diff FE hl hm hk
  let u := BF G S g lam mu κ x x
  have un : u≠0 := nonzero_diag_pair h FE hs hp hh hk hl hm hc hne
  have ub : u.bar=u := BF_bar (g := g) h hl hm hc x x
  have ulift := bar_fixed_lift hh ub
  have nd : δ≠0 := by
    intro e
    exact hn 0 (lin_comb (by ring_eq) (lc_add lc_zero (-1) e))
  obtain ⟨z,hz⟩ := finite_norm_surjective F C nd u.re
  have normEq : z*z.bar=u := (Quad.mul_bar z).trans ((congrArg L hz).trans ulift.symm)
  have nz : z≠0 := by
    intro e
    rw [e,Semiring.zero_mul] at normEq
    exact un normEq.symm
  obtain ⟨w,hw⟩ := FE.inv z nz
  obtain ⟨ui,hu⟩ := FE.inv u un
  have wb' := congrArg Quad.bar hw
  rw [Quad.bar_mul,← Quad.lift_one,Quad.bar_lift,Quad.lift_one] at wb'
  have wb : w.bar=z*ui :=
    lin_comb (by ring_eq) (lc_add (lc_add (lc_add lc_zero (z*ui) wb')
      (-ui*w.bar) normEq) (-w.bar) hu)
  let A := rho G S g x x lam mu κ ui
  have ra := pseudochar_rep hE.one hE.central hE.procesi hs hp (lift_half (δ := δ) hh) hk hu
  have hA : TraceRep G S A := ⟨ra.1,ra.2.1,ra.2.2⟩
  let P := diag z (1 : E)
  let Q := diag w (1 : E)
  have hPQ : P ⬝ Q=M2.one := by
    simp only [P,Q,diag,M2.mul,M2.one,M2.mk.injEq]
    refine ⟨?_,?_,?_,?_⟩ <;> first | ring_eq | exact lin_comb (by ring_eq) (lc_add lc_zero 1 hw)
  have hQP : Q ⬝ P=M2.one := by
    simp only [P,Q,diag,M2.mul,M2.one,M2.mk.injEq]
    refine ⟨?_,?_,?_,?_⟩ <;> first | ring_eq | exact lin_comb (by ring_eq) (lc_add lc_zero 1 hw)
  let B := inBasis A P Q
  have hB := inBasis_rep hA P Q hPQ hQP
  have form (v : Γ) : B v=hermitianForm (aF G S g mu κ v) (w*BF G S g lam mu κ v x) := by
    simp only [B,A,inBasis,P,Q,diag,rho,hermitianForm,M2.mul,M2.mk.injEq,
      Quad.bar_mul,wb,BF_bar (g := g) h hl hm hc,
      aF_bar h hs hp hh hk hm hc]
    refine ⟨?_,?_,?_,?_⟩
    · exact lin_comb (by ring_eq) (lc_add lc_zero (aF G S g mu κ v) hw)
    · ring_eq
    · ring_eq
    · ring_eq
  have shape (v : Γ) : B v=hermitianForm (B v).a (B v).b := by
    rw [form v]
    rfl
  exact ⟨_,descend_trace_rep hB shape⟩

end QuadraticExistence

section ConjugacyDescent
variable {Γ K : Type} [CommRing K] {G : Grp Γ} {T : Γ → K} {δ : K}
local notation "E" => Quad K δ
local notation "L" => (Quad.lift (δ := δ))
local infixl:70 " ⬝ " => M2.mul

def liftMatrix (A : M2 K) : M2 E := ⟨L A.a,L A.b,L A.c,L A.d⟩
def realMatrix (A : M2 E) : M2 K := ⟨A.a.re,A.b.re,A.c.re,A.d.re⟩
def imagMatrix (A : M2 E) : M2 K := ⟨A.a.im,A.b.im,A.c.im,A.d.im⟩
def plusMatrix (A B : M2 K) : M2 K := ⟨A.a+B.a,A.b+B.b,A.c+B.c,A.d+B.d⟩
def minusMatrix (A B : M2 K) : M2 K := ⟨A.a-B.a,A.b-B.b,A.c-B.c,A.d-B.d⟩

theorem lift_matrix_one : liftMatrix (δ := δ) (M2.one : M2 K)=M2.one := by
  simp only [liftMatrix,M2.one,Quad.lift_one,Quad.lift_zero]
theorem lift_matrix_mul (A B : M2 K) :
    liftMatrix (δ := δ) (A ⬝ B)=liftMatrix A ⬝ liftMatrix B := by
  simp only [liftMatrix,M2.mul,Quad.lift_add,Quad.lift_mul]
theorem lift_matrix_trace (A : M2 K) :
    M2.trace (liftMatrix (δ := δ) A)=L (M2.trace A) := by
  simp only [M2.trace,liftMatrix,Quad.lift_add]

theorem lift_trace_rep {A : Γ → M2 K} (hA : TraceRep G T A) :
    TraceRep G (fun x => L (T x)) (fun x => liftMatrix (A x)) := by
  refine ⟨?_,?_,?_⟩
  · rw [hA.one,lift_matrix_one]
  · intro x y; rw [hA.mul,lift_matrix_mul]
  · intro x; rw [lift_matrix_trace,hA.trace]

theorem determinant_mul {R : Type} [CommRing R] (A B : M2 R) :
    determinant (A ⬝ B)=determinant A*determinant B := by
  simp only [M2.mul,determinant]
  ring_eq
theorem determinant_one {R : Type} [CommRing R] :
    determinant (M2.one : M2 R)=1 := by
  simp only [determinant,M2.one]; ring_eq

theorem real_mul_left (A : M2 K) (P : M2 E) :
    realMatrix (liftMatrix A ⬝ P)=A ⬝ realMatrix P := by
  simp only [realMatrix,liftMatrix,M2.mul,M2.mk.injEq,Quad.re_add,Quad.re_mul,Quad.re_lift,Quad.im_lift]
  refine ⟨?_,?_,?_,?_⟩ <;> ring_eq
theorem real_mul_right (P : M2 E) (A : M2 K) :
    realMatrix (P ⬝ liftMatrix A)=realMatrix P ⬝ A := by
  simp only [realMatrix,liftMatrix,M2.mul,M2.mk.injEq,Quad.re_add,Quad.re_mul,Quad.re_lift,Quad.im_lift]
  refine ⟨?_,?_,?_,?_⟩ <;> ring_eq
theorem imag_mul_left (A : M2 K) (P : M2 E) :
    imagMatrix (liftMatrix A ⬝ P)=A ⬝ imagMatrix P := by
  simp only [imagMatrix,liftMatrix,M2.mul,M2.mk.injEq,Quad.im_add,Quad.im_mul,Quad.re_lift,Quad.im_lift]
  refine ⟨?_,?_,?_,?_⟩ <;> ring_eq
theorem imag_mul_right (P : M2 E) (A : M2 K) :
    imagMatrix (P ⬝ liftMatrix A)=imagMatrix P ⬝ A := by
  simp only [imagMatrix,liftMatrix,M2.mul,M2.mk.injEq,Quad.im_add,Quad.im_mul,Quad.re_lift,Quad.im_lift]
  refine ⟨?_,?_,?_,?_⟩ <;> ring_eq

theorem plus_intertwines (A B P Q : M2 K)
    (hP : A ⬝ P=P ⬝ B) (hQ : A ⬝ Q=Q ⬝ B) :
    A ⬝ plusMatrix P Q=plusMatrix P Q ⬝ B := by
  simp only [M2.mul,M2.mk.injEq] at hP hQ
  simp only [plusMatrix,M2.mul,M2.mk.injEq]
  exact ⟨lin_comb (by ring_eq) (lc_add (lc_add lc_zero 1 hP.1) 1 hQ.1),
    lin_comb (by ring_eq) (lc_add (lc_add lc_zero 1 hP.2.1) 1 hQ.2.1),
    lin_comb (by ring_eq) (lc_add (lc_add lc_zero 1 hP.2.2.1) 1 hQ.2.2.1),
    lin_comb (by ring_eq) (lc_add (lc_add lc_zero 1 hP.2.2.2) 1 hQ.2.2.2)⟩
theorem minus_intertwines (A B P Q : M2 K)
    (hP : A ⬝ P=P ⬝ B) (hQ : A ⬝ Q=Q ⬝ B) :
    A ⬝ minusMatrix P Q=minusMatrix P Q ⬝ B := by
  simp only [M2.mul,M2.mk.injEq] at hP hQ
  simp only [minusMatrix,M2.mul,M2.mk.injEq]
  exact ⟨lin_comb (by ring_eq) (lc_add (lc_add lc_zero 1 hP.1) (-1) hQ.1),
    lin_comb (by ring_eq) (lc_add (lc_add lc_zero 1 hP.2.1) (-1) hQ.2.1),
    lin_comb (by ring_eq) (lc_add (lc_add lc_zero 1 hP.2.2.1) (-1) hQ.2.2.1),
    lin_comb (by ring_eq) (lc_add (lc_add lc_zero 1 hP.2.2.2) (-1) hQ.2.2.2)⟩

/-- A degree-two determinant cannot vanish at the three distinct base-field
    points 0,1,-1 unless the extension determinant also vanishes. -/
theorem singular_three {half : K} (hh : half+half=1) (P : M2 E)
    (z0 : determinant (realMatrix P)=0)
    (zp : determinant (plusMatrix (realMatrix P) (imagMatrix P))=0)
    (zm : determinant (minusMatrix (realMatrix P) (imagMatrix P))=0) :
    determinant P=0 := by
  have zi : determinant (imagMatrix P)=0 := by
    simp only [determinant,realMatrix,imagMatrix,plusMatrix,minusMatrix] at z0 zp zm ⊢
    exact lin_comb (by ring_eq) (lc_add (lc_add (lc_add (lc_add lc_zero half zp) half zm) (-1) z0)
      (-(P.a.re*P.d.re-P.b.re*P.c.re+P.a.im*P.d.im-P.b.im*P.c.im)) hh)
  apply Quad.ext'
  · simp only [determinant,Quad.re_sub,Quad.re_mul,Quad.re_zero]
    simp only [determinant,realMatrix,imagMatrix] at z0 zi
    exact lin_comb (by ring_eq) (lc_add (lc_add lc_zero 1 z0) δ zi)
  · simp only [determinant,Quad.im_sub,Quad.im_mul,Quad.im_zero]
    simp only [determinant,realMatrix,imagMatrix,plusMatrix,minusMatrix] at zp zm
    exact lin_comb (by ring_eq) (lc_add (lc_add (lc_add lc_zero half zp) (-half) zm)
      (-(P.a.re*P.d.im+P.a.im*P.d.re-P.b.re*P.c.im-P.b.im*P.c.re)) hh)

/-- Descent of simultaneous conjugacy is constructive in dimension two and
    odd characteristic: use the real part or its sum/difference with the
    imaginary part. Invertibility is checked; trace equality alone does not
    supply a conjugator. -/
theorem conjugacy_descends [DecidableEq K] (F : FieldLaw K) (FE : FieldLaw E)
    {half : K} (hh : half+half=1) {A B : Γ → M2 K}
    (hc : Conjugate (fun x => liftMatrix (δ := δ) (A x)) (fun x => liftMatrix (B x))) :
    Conjugate A B := by
  obtain ⟨P,Q,hPQ,hQP,h⟩ := hc
  have du : determinant P*determinant Q=1 := by
    rw [← determinant_mul,hPQ,determinant_one]
  have dn := FE.ne_zero_of_unit du
  have real (x : Γ) : A x ⬝ realMatrix P=realMatrix P ⬝ B x := by
    have e := congrArg realMatrix (h x)
    rw [real_mul_left,real_mul_right] at e
    exact e
  have imag (x : Γ) : A x ⬝ imagMatrix P=imagMatrix P ⬝ B x := by
    have e := congrArg imagMatrix (h x)
    rw [imag_mul_left,imag_mul_right] at e
    exact e
  have make (C : M2 K) (hC : determinant C≠0) (inter : ∀ x, A x ⬝ C=C ⬝ B x) : Conjugate A B := by
    obtain ⟨D,hCD,hDC⟩ := matrix_inverse_of_det F C hC
    exact ⟨C,D,hCD,hDC,inter⟩
  by_cases z0 : determinant (realMatrix P)=0
  · by_cases zp : determinant (plusMatrix (realMatrix P) (imagMatrix P))=0
    · by_cases zm : determinant (minusMatrix (realMatrix P) (imagMatrix P))=0
      · exact False.elim (dn (singular_three hh P z0 zp zm))
      · exact make _ zm (fun x => minus_intertwines _ _ _ _ (real x) (imag x))
    · exact make _ zp (fun x => plus_intertwines _ _ _ _ (real x) (imag x))
  · exact make _ z0 real

end ConjugacyDescent

section NonsplitUniqueness
variable {Γ K : Type} [CommRing K] [DecidableEq K] {G : Grp Γ} {T : Γ → K}
  {δ : K}
local notation "E" => Quad K δ
local notation "L" => (Quad.lift (δ := δ))
local notation "S" => (fun x => L (T x))
local infixl:70 " ⬝ " => M2.mul

omit [DecidableEq K] in
/-- A nonsquare discriminant excludes a triangular matrix over the base
    field, since either diagonal entry would give a square root. -/
theorem nonsplit_offdiagonal {A : Γ → M2 K} (hA : TraceRep G T A)
    {half : K} (hh : half+half=1) {g : Γ} (hδ : δ=discr G T half g)
    (hn : ∀ v : K, v*v≠δ) : (A g).b≠0 ∧ (A g).c≠0 := by
  have t : (A g).a+(A g).d=chiOf T half g+chiOf T half g :=
    (hA.trace g).trans (trace_eq_two_chi (T := T) hh g)
  have d : (A g).a*(A g).d-(A g).b*(A g).c=detOf G T half g :=
    determinant_rep hA hh g
  unfold discr at hδ
  constructor
  · intro z
    exact hn ((A g).a-chiOf T half g)
      (lin_comb (by ring_eq) (lc_add (lc_add (lc_add (lc_add lc_zero ((A g).a) t)
        (-1) d) (-1) hδ) (-(A g).c) z))
  · intro z
    exact hn ((A g).a-chiOf T half g)
      (lin_comb (by ring_eq) (lc_add (lc_add (lc_add (lc_add lc_zero ((A g).a) t)
        (-1) d) (-1) hδ) (-(A g).b) z))

omit [DecidableEq K] in
theorem nonsplit_irreducible {A : Γ → M2 K} (hA : TraceRep G T A)
    {half : K} (hh : half+half=1) {g : Γ} (hδ : δ=discr G T half g)
    (hn : ∀ v : K, v*v≠δ) : Irreducible2 A := by
  intro P Q hPQ hQP
  have hB := inBasis_rep hA P Q hPQ hQP
  have h := nonsplit_offdiagonal hB hh hδ hn
  exact ⟨fun e => h.1 (e g),fun e => h.2 (e g)⟩

def barMatrix (A : M2 E) : M2 E := ⟨A.a.bar,A.b.bar,A.c.bar,A.d.bar⟩
def swapMatrix : M2 E := ⟨0,1,1,0⟩

theorem matrix_ext' {R : Type} {A B : M2 R}
    (ha : A.a=B.a) (hb : A.b=B.b) (hc : A.c=B.c) (hd : A.d=B.d) : A=B := by
  cases A; cases B
  simp only [M2.mk.injEq]
  exact ⟨ha,hb,hc,hd⟩

omit [DecidableEq K] in
theorem bar_matrix_mul (A B : M2 E) : barMatrix (A ⬝ B)=barMatrix A ⬝ barMatrix B := by
  simp only [barMatrix,M2.mul,Quad.bar_add,Quad.bar_mul]
omit [DecidableEq K] in
theorem bar_matrix_lift (A : M2 K) : barMatrix (liftMatrix (δ := δ) A)=liftMatrix A := by
  simp only [barMatrix,liftMatrix,Quad.bar_lift]
omit [DecidableEq K] in
theorem bar_matrix_one : barMatrix (M2.one : M2 E)=M2.one := by
  rw [← lift_matrix_one (δ := δ),bar_matrix_lift]
omit [DecidableEq K] in
theorem swap_mul_swap : (swapMatrix : M2 E) ⬝ swapMatrix=M2.one := by
  simp only [swapMatrix,M2.mul,M2.one,M2.mk.injEq]
  refine ⟨?_,?_,?_,?_⟩ <;> ring_eq

/-- In the nonsplit case diagonalize over the extension by two conjugate
    eigenvectors. The resulting matrices have conjugate-paired entries,
    not merely base-valued trace. -/
theorem nonsplit_conjugate_basis (F : FieldLaw K) (hn : ∀ v : K, v*v≠δ)
    {A : Γ → M2 K} (hA : TraceRep G T A) {g : Γ} {half : K}
    (hh : half+half=1) (hδ : δ=discr G T half g) {lam mu κ : E}
    (hs : lam+mu=S g) (hp : lam*mu+lam*mu=S g*S g-S (G.mul g g))
    (hk : κ*(lam-mu)=1) (hl : lam.bar=mu) (hm : mu.bar=lam) :
    ∃ P Q : M2 E, P ⬝ Q=M2.one ∧ Q ⬝ P=M2.one ∧
      inBasis (fun x => liftMatrix (A x)) P Q g=diag lam mu ∧
      ∀ x, let B := inBasis (fun v => liftMatrix (A v)) P Q x
           B=hermitianForm B.a B.b := by
  have FE := Quad.fieldLaw F hn
  let A' : Γ → M2 E := fun x => liftMatrix (A x)
  have hA' : TraceRep G S A' := lift_trace_rep (δ := δ) hA
  have nb : (A' g).b≠0 := by
    intro z
    exact (nonsplit_offdiagonal hA hh hδ hn).1 (congrArg Quad.re z)
  have nmu := diff_ne_zero FE (Ne.symm (split_distinct FE hk))
  have d : determinant (A' g)=lam*mu := by
    rw [determinant_rep hA' (lift_half (δ := δ) hh),detOf]
    change lam*mu+lam*mu=L (T g)*L (T g)-L (T (G.mul g g)) at hp
    exact lin_comb (by ring_eq) (lc_add (lc_add lc_zero (-L half) hp) (lam*mu) (lift_half (δ := δ) hh))
  have hs' : lam+mu=(A' g).a+(A' g).d := hs.trans (hA'.trace g).symm
  have dp : (A' g).a*(A' g).d-(A' g).b*(A' g).c=lam*mu := d
  let P : M2 E := ⟨(A' g).b,(A' g).b,lam-(A' g).a,mu-(A' g).a⟩
  have detP : determinant P=(A' g).b*(mu-lam) := by
    simp only [P,determinant]; ring_eq
  obtain ⟨Q,hPQ,hQP⟩ := matrix_inverse_of_det FE P
    (by rw [detP]; exact FE.mul_ne_zero nb nmu)
  have ev : A' g ⬝ P=P ⬝ diag lam mu := by
    simp only [P,diag,M2.mul,M2.mk.injEq]
    refine ⟨?_,?_,?_,?_⟩
    · ring_eq
    · ring_eq
    · exact lin_comb (by ring_eq) (lc_add (lc_add lc_zero (-1) dp) (-lam) hs')
    · exact lin_comb (by ring_eq) (lc_add (lc_add lc_zero (-1) dp) (-mu) hs')
  have diagG : inBasis A' P Q g=diag lam mu := by
    unfold inBasis
    rw [ev,← M2.mul_assoc csrOfRing,hQP,M2.one_mul csrOfRing]
  have pbar : barMatrix P=P ⬝ swapMatrix := by
    simp only [P,A',liftMatrix,barMatrix,swapMatrix,Quad.bar_lift,Quad.bar_sub,hl,hm,M2.mul,M2.mk.injEq]
    refine ⟨?_,?_,?_,?_⟩ <;> ring_eq
  have barPQ : barMatrix P ⬝ barMatrix Q=M2.one := by
    rw [← bar_matrix_mul,hPQ,bar_matrix_one]
  have altInv : (swapMatrix ⬝ Q) ⬝ barMatrix P=M2.one := by
    rw [pbar,M2.mul_assoc csrOfRing swapMatrix Q,← M2.mul_assoc csrOfRing Q P,
      hQP,M2.one_mul csrOfRing,swap_mul_swap]
  have qbar : barMatrix Q=swapMatrix ⬝ Q := by
    calc barMatrix Q = M2.one ⬝ barMatrix Q := (M2.one_mul csrOfRing _).symm
      _ = ((swapMatrix ⬝ Q) ⬝ barMatrix P) ⬝ barMatrix Q := by rw [altInv]
      _ = (swapMatrix ⬝ Q) ⬝ (barMatrix P ⬝ barMatrix Q) := M2.mul_assoc csrOfRing _ _ _
      _ = swapMatrix ⬝ Q := by rw [barPQ,M2.mul_one csrOfRing]
  refine ⟨P,Q,hPQ,hQP,diagG,?_⟩
  intro x
  change inBasis A' P Q x=_
  let B := inBasis A' P Q x
  change B=hermitianForm B.a B.b
  have bbar : barMatrix B=swapMatrix ⬝ B ⬝ swapMatrix := by
    unfold B inBasis
    simp only [bar_matrix_mul,qbar,pbar,A',bar_matrix_lift,M2.mul_assoc csrOfRing]
  have a := congrArg M2.a bbar
  have b := congrArg M2.b bbar
  simp only [barMatrix,swapMatrix,M2.mul] at a b
  apply matrix_ext' (A := B) (B := hermitianForm B.a B.b) rfl rfl
  · change B.c=B.b.bar
    exact lin_comb (by ring_eq) (lc_add lc_zero (-1) b)
  · change B.d=B.a.bar
    exact lin_comb (by ring_eq) (lc_add lc_zero (-1) a)

/-- Any base representation in the nonsplit zero-pairing branch becomes the
    *diagonal* reconstruction over E. Conjugation exchanges the two lines;
    a nontrivial one-sided triangular extension would violate that exchange. -/
theorem nonsplit_zero_diagonal (F : FieldLaw K) (hn : ∀ v : K, v*v≠δ)
    {A : Γ → M2 K} (hA : TraceRep G T A) (h : Trace2 G T) {g : Γ} {half : K}
    (hh : half+half=1) (hδ : δ=discr G T half g) {lam mu κ : E}
    (hs : lam+mu=S g) (hp : lam*mu+lam*mu=S g*S g-S (G.mul g g))
    (hk : κ*(lam-mu)=1) (hl : lam.bar=mu) (hm : mu.bar=lam)
    (hz : ∀ x y, BF G S g lam mu κ x y=0) :
    Conjugate (fun x => liftMatrix (A x))
      (fun x => diag (aF G S g mu κ x) (S x-aF G S g mu κ x)) := by
  have FE := Quad.fieldLaw F hn
  obtain ⟨P,Q,hPQ,hQP,hg,shape⟩ := nonsplit_conjugate_basis F hn hA hh hδ hs hp hk hl hm
  let A' : Γ → M2 E := fun x => liftMatrix (A x)
  let B := inBasis A' P Q
  have hb : TraceRep G S B := inBasis_rep (lift_trace_rep hA) P Q hPQ hQP
  apply conjugate_trans (basis_conjugate A' P Q hPQ hQP)
  apply conj_of_eq
  intro x
  have ae := aF_of_diagonal hb (lift_trace (δ := δ) h) hs hp (lift_half (δ := δ) hh) hk hg x
  have prod : (B x).b*(B x).c=0 :=
    (BF_of_diagonal hb hk hg x x).symm.trans (hz x x)
  have cbar : (B x).c=((B x).b).bar := congrArg M2.c (shape x)
  have bz : (B x).b=0 := by
    by_cases e : (B x).b=0
    · exact e
    · have z := FE.cancel_zero e prod
      rw [cbar] at z
      have zz := congrArg Quad.bar z
      rw [Quad.bar_bar,← Quad.lift_zero,Quad.bar_lift,Quad.lift_zero] at zz
      exact zz
  have cz : (B x).c=0 := by rw [cbar,bz,← Quad.lift_zero,Quad.bar_lift,Quad.lift_zero]
  apply matrix_ext' ae.symm bz cz
  have ht : (B x).a+(B x).d=L (T x) := hb.trace x
  change (B x).d=L (T x)-aF G S g mu κ x
  rw [ae]
  exact lin_comb (by ring_eq) (lc_add lc_zero 1 ht)

/-- All base-field realizations in a nonsplit branch are conjugate. The
    nonzero pairing uses the split uniqueness theorem over E; the zero
    pairing uses the conjugate eigenbasis theorem above. In both cases the
    conjugator is descended by the three-point determinant argument. -/
theorem nonsplit_unique (F : FieldLaw K) (hn : ∀ v : K, v*v≠δ)
    {A B : Γ → M2 K} (hA : TraceRep G T A) (hB : TraceRep G T B)
    (h : Trace2 G T) {g : Γ} {half : K}
    (hh : half+half=1) (hδ : δ=discr G T half g) {lam mu κ : E}
    (hs : lam+mu=S g) (hp : lam*mu+lam*mu=S g*S g-S (G.mul g g))
    (hk : κ*(lam-mu)=1) (hl : lam.bar=mu) (hm : mu.bar=lam)
    (casesB : (∀ x y, BF G S g lam mu κ x y=0) ∨
      ∃ x y, BF G S g lam mu κ x y≠0) :
    Conjugate A B := by
  have FE := Quad.fieldLaw F hn
  apply conjugacy_descends F FE hh
  cases casesB with
  | inl hz =>
    exact conjugate_trans (nonsplit_zero_diagonal F hn hA h hh hδ hs hp hk hl hm hz)
      (conjugate_symm (nonsplit_zero_diagonal F hn hB h hh hδ hs hp hk hl hm hz))
  | inr hne =>
    obtain ⟨x,y,hxy⟩ := hne
    obtain ⟨u,hu⟩ := FE.inv _ hxy
    exact conjugate_trans
      (pseudochar_rep_unique FE (lift_trace_rep hA) (lift_trace (δ := δ) h) hs hp
        (lift_half (δ := δ) hh) hk hu)
      (conjugate_symm (pseudochar_rep_unique FE (lift_trace_rep hB) (lift_trace (δ := δ) h) hs hp
        (lift_half (δ := δ) hh) hk hu))

end NonsplitUniqueness

end Oracles.PseudocharRep
