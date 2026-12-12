import LanglandsOracles.TraceQuotient

/-! A finite-quotient neighborhood basis for a profinite source.
The compactness property is a supplied topological hypothesis, not a
theorem of core Lean about arbitrary inverse limits. We prove that pointwise
trace continuity implies factorization through one actual finite quotient,
then reconstruct on that quotient. -/
namespace Oracles.PseudocharRep
open Lean.Grind

variable {Γ K I : Type} {G : Grp Γ}

/-- A directed system of finite group quotients. Only a common refinement,
    not a chosen total ordering of level indices, is required. -/
structure FiniteQuotientBasis (G : Grp Γ) (I : Type) where
  level : I → Type
  group : ∀ i, Grp (level i)
  carrier : ∀ i, FiniteCarrier (level i)
  decEq : ∀ i, DecidableEq (level i)
  proj : ∀ i, Hom G (group i)
  surj : ∀ i y, ∃ x, (proj i).toFun x=y
  base : I
  refine : ∀ i j, ∃ k, ∀ x y,
    (proj k).toFun x=(proj k).toFun y →
    (proj i).toFun x=(proj i).toFun y ∧ (proj j).toFun x=(proj j).toFun y

namespace FiniteQuotientBasis
variable (B : FiniteQuotientBasis G I)

def CylinderOpen (U : Γ → Prop) : Prop :=
  ∀ x,U x → ∃ i,∀ y,(B.proj i).toFun y=(B.proj i).toFun x → U y

def Compact : Prop :=
  ∀ p : (Γ → Prop) → Prop, (∀ U,p U → B.CylinderOpen U) →
    (∀ x,∃ U,p U ∧ U x) →
    ∃ l : List (Γ → Prop), (∀ U∈l,p U) ∧ (∀ x,∃ U∈l,U x)

/-- The finite-quotient cylinders form a basis closed under finite
    intersections by the given refinement witness. -/
def compactOpen (hc : B.Compact) : CompactOpen Γ where
  isOpen := B.CylinderOpen
  univ := fun _ _ => ⟨B.base,fun _ _ => True.intro⟩
  inter := by
    intro U V hu hv x hx
    obtain ⟨i,hi⟩ := hu x hx.1
    obtain ⟨j,hj⟩ := hv x hx.2
    obtain ⟨k,hk⟩ := B.refine i j
    exact ⟨k,fun y eq => ⟨hi y (hk y x eq).1,hj y (hk y x eq).2⟩⟩
  subcover := hc

theorem cylinder_open (i : I) (x : Γ) :
    B.CylinderOpen (fun y => (B.proj i).toFun y=(B.proj i).toFun x) := by
  intro y hy
  exact ⟨i,fun z hz => hz.trans hy⟩

/-- Pointwise continuity into a discrete target. -/
def Continuous (T : Γ → K) : Prop :=
  ∀ x,∃ i,∀ y,(B.proj i).toFun y=(B.proj i).toFun x → T y=T x

theorem joint_trace_local [CommRing K] {T : Γ → K}
    (hc : B.Compact) (ht : B.Continuous T) :
    JointTraceLocal (B.compactOpen hc) G T := by
  intro x z
  obtain ⟨i,hi⟩ := ht (G.mul x z)
  refine ⟨_,_,B.cylinder_open i x,B.cylinder_open i z,rfl,rfl,?_⟩
  intro a b ha hb
  apply hi
  rw [(B.proj i).map_mul,(B.proj i).map_mul,ha,hb]

/-- Simultaneously refine a finite list of good local cylinders. Compactness
    selects the finite list; directedness selects their common refinement.
    Neither operation invokes choice over an infinite family. -/
theorem continuous_uniform_level {T : Γ → K}
    (hc : B.Compact) (ht : B.Continuous T) :
    ∃ i,∀ x y,(B.proj i).toFun x=(B.proj i).toFun y → T x=T y := by
  let good : (Γ → Prop) → Prop := fun U =>
    ∃ i x, (∀ y,U y ↔ (B.proj i).toFun y=(B.proj i).toFun x) ∧
      (∀ y,U y → T y=T x)
  have op (U : Γ → Prop) (h : good U) : B.CylinderOpen U := by
    obtain ⟨i,x,e,_⟩ := h
    intro a ha
    exact ⟨i,fun b hb => (e b).mpr (hb.trans ((e a).mp ha))⟩
  have cov (x : Γ) : ∃ U,good U ∧ U x := by
    obtain ⟨i,hi⟩ := ht x
    exact ⟨_,⟨i,x,fun _ => Iff.rfl,hi⟩,rfl⟩
  obtain ⟨l,hl,cover⟩ := hc good op cov
  have meet (us : List (Γ → Prop)) (hs : ∀ U∈us,good U) :
      ∃ k,∀ a b,(B.proj k).toFun a=(B.proj k).toFun b →
        ∀ U∈us,U a → U b ∧ T a=T b := by
    induction us with
    | nil =>
      exact ⟨B.base,fun _ _ _ _ h => False.elim (List.not_mem_nil h)⟩
    | cons U us ih =>
      obtain ⟨i,x,e,eq⟩ := hs U List.mem_cons_self
      obtain ⟨j,hj⟩ := ih (fun V hv => hs V (List.mem_cons_of_mem _ hv))
      obtain ⟨k,hk⟩ := B.refine i j
      refine ⟨k,?_⟩
      intro a b ab V hv va
      cases List.mem_cons.mp hv with
      | inl he =>
        subst V
        have vb : U b := (e b).mpr ((hk a b ab).1.symm.trans ((e a).mp va))
        exact ⟨vb,(eq a va).trans (eq b vb).symm⟩
      | inr mem => exact hj a b (hk a b ab).2 V mem va
  obtain ⟨i,hi⟩ := meet l hl
  refine ⟨i,?_⟩
  intro x y eq
  obtain ⟨U,hU,ux⟩ := cover x
  exact (hi x y eq U hU ux).2

end FiniteQuotientBasis

section Factor
variable {H : Type} {Q : Grp H} {T : Γ → K}

/-- Finite descent of a function constant on fibers. We select finitely
    many actual preimages by induction inside an existential proof. -/
theorem finite_fiber_factor [DecidableEq H] (C : FiniteCarrier H)
    (f : Hom G Q) (surj : ∀ y,∃ x,f.toFun x=y) (default : K)
    (fiber : ∀ x y,f.toFun x=f.toFun y → T x=T y) :
    ∃ U : H → K,∀ x,U (f.toFun x)=T x := by
  have choose (ys : List H) : ∃ U : H → K, ∀ x,f.toFun x∈ys → U (f.toFun x)=T x := by
    induction ys with
    | nil => exact ⟨fun _ => default,fun _ h => False.elim (List.not_mem_nil h)⟩
    | cons y ys ih =>
      obtain ⟨r,hr⟩ := surj y
      obtain ⟨V,hV⟩ := ih
      refine ⟨fun q => if q=y then T r else V q,?_⟩
      intro x hx
      change (if f.toFun x=y then T r else V (f.toFun x))=T x
      by_cases e : f.toFun x=y
      · simp only [e,ite_true]
        exact fiber r x (hr.trans e.symm)
      · simp only [e,ite_false]
        cases List.mem_cons.mp hx with
        | inl h => exact False.elim (e h)
        | inr hm => exact hV x hm
  obtain ⟨U,hU⟩ := choose C.elems
  exact ⟨U,fun x => hU x (C.complete _)⟩

variable [CommRing K]

theorem descended_trace2 (h : Trace2 G T) (f : Hom G Q)
    (surj : ∀ y,∃ x,f.toFun x=y) {U : H → K} (factor : ∀ x,U (f.toFun x)=T x) :
    Trace2 Q U := by
  refine ⟨?_,?_,?_⟩
  · rw [← f.map_one,factor]; exact h.one
  · intro a b
    obtain ⟨x,hx⟩ := surj a
    obtain ⟨y,hy⟩ := surj b
    rw [← hx,← hy,← f.map_mul,← f.map_mul,factor,factor]
    exact h.central x y
  · intro a b c
    obtain ⟨x,hx⟩ := surj a
    obtain ⟨y,hy⟩ := surj b
    obtain ⟨z,hz⟩ := surj c
    rw [← hx,← hy,← hz]
    simp only [← f.map_mul,factor]
    exact h.procesi x y z

end Factor

section Profinite
variable [CommRing K] [DecidableEq K] {T : Γ → K}

/-- The representation is realized on one actual finite quotient level,
    not merely on an abstract observational quotient. -/
theorem pseudochar_profinite_factor (F : FieldLaw K) (C : FiniteCarrier K)
    (h : Trace2 G T) {half : K} (hh : half+half=1)
    (B : FiniteQuotientBasis G I) (hc : B.Compact) (ht : B.Continuous T) :
    ∃ i,∃ U : B.level i → K, (∀ x,U ((B.proj i).toFun x)=T x) ∧
      ∃ A : B.level i → M2 K, TraceRep (B.group i) U A ∧ Semisimple2 (B.group i) A ∧
        TraceRep G T (fun x => A ((B.proj i).toFun x)) ∧
        Semisimple2 G (fun x => A ((B.proj i).toFun x)) ∧
        (∀ D : Γ → M2 K,TraceRep G T D → Semisimple2 G D →
          Conjugate D (fun x => A ((B.proj i).toFun x))) := by
  obtain ⟨i,hi⟩ := B.continuous_uniform_level hc ht
  letI : DecidableEq (B.level i) := B.decEq i
  let f := B.proj i
  obtain ⟨U,fac⟩ := finite_fiber_factor (B.carrier i) f (B.surj i) 0 hi
  have hU := descended_trace2 h f (B.surj i) fac
  obtain ⟨A,hA,hS,_⟩ := pseudochar_finite_group_field F C (B.carrier i) hU hh
  have pulled : TraceRep G T (fun x => A (f.toFun x)) := by
    refine ⟨?_,?_,?_⟩
    · rw [f.map_one]; exact hA.one
    · intro x y
      rw [f.map_mul]; exact hA.mul _ _
    · intro x
      exact (hA.trace (f.toFun x)).trans (fac x)
  have semi := semisimple_pullback f (B.surj i) hS
  obtain ⟨R,_,_,uniq⟩ := pseudochar_of_finite_quotient F C h hh (B.carrier i) f (B.surj i) U
    (fun x => (fac x).symm)
  exact ⟨i,U,fac,A,hA,hS,pulled,semi,fun D hD hs => conjugate_trans (uniq D hD hs)
    (conjugate_symm (uniq _ pulled semi))⟩

/-- The actual one-level quotient factor implies continuity of the
    reconstructed matrices in the cylinder topology. -/
theorem pseudochar_profinite_continuous (F : FieldLaw K) (C : FiniteCarrier K)
    (h : Trace2 G T) {half : K} (hh : half+half=1)
    (B : FiniteQuotientBasis G I) (hc : B.Compact) (ht : B.Continuous T) :
    ∃ A : Γ → M2 K,TraceRep G T A ∧ Semisimple2 G A ∧ B.Continuous A ∧
      (∀ D : Γ → M2 K,TraceRep G T D → Semisimple2 G D → Conjugate D A) := by
  obtain ⟨i,U,fac,A,hA,hS,pull,hSp,uniq⟩ := pseudochar_profinite_factor F C h hh B hc ht
  exact ⟨_,pull,hSp,fun x => ⟨i,fun y e => congrArg A e⟩,uniq⟩

theorem excursion_profinite_continuous (F : FieldLaw K) (C : FiniteCarrier K)
    (D : ExcursionData G (grpGL2 csrOfRing) K) {half : K} (hh : half+half=1)
    (B : FiniteQuotientBasis G I) (hc : B.Compact) (ht : B.Continuous (exChar D traceGL2)) :
    ∃ A : Γ → M2 K,TraceRep G (exChar D traceGL2) A ∧ Semisimple2 G A ∧ B.Continuous A ∧
      (∀ R : Γ → M2 K,TraceRep G (exChar D traceGL2) R → Semisimple2 G R → Conjugate R A) :=
  pseudochar_profinite_continuous F C
    ⟨gl2_ring_pseudocharacter_one csrOfRing D, gl2_ring_pseudocharacter_comm csrOfRing D,
      gl2_ring_pseudocharacter csrOfRing D⟩ hh B hc ht

end Profinite

end Oracles.PseudocharRep
