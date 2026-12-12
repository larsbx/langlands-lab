import LanglandsOracles.TraceSaturation

/-! The trace-row congruence is a literal group quotient. Reconstruction on
    it yields a semisimple realization constant on each observational class.
    In the compact, locally constant setting this proves continuity into
    the discrete matrix set, not just algebraic reconstruction. -/
namespace Oracles.PseudocharRep
open Lean.Grind

variable {Γ K : Type} [CommRing K] {G : Grp Γ} {T : Γ → K}

abbrev RowQuot (G : Grp Γ) (T : Γ → K) := Quot (RowEq G T)

def rowClass (G : Grp Γ) (T : Γ → K) (x : Γ) : RowQuot G T := Quot.mk _ x

theorem row_inv (central : ∀ a b, T (G.mul a b)=T (G.mul b a))
    {x y : Γ} (e : RowEq G T x y) : RowEq G T (G.inv x) (G.inv y) := by
  have m := row_product central (row_self (G := G) (T := T) (G.inv x)) e
  rw [G.inv_mul] at m
  have r := row_right m (G.inv y)
  rw [G.one_mul,G.mul_assoc,G.mul_inv,G.mul_one] at r
  exact fun z => (r z).symm

def rowMul (central : ∀ a b,T (G.mul a b)=T (G.mul b a)) :
    RowQuot G T → RowQuot G T → RowQuot G T :=
  Quot.lift (fun x => Quot.lift (fun y => rowClass G T (G.mul x y))
    (fun _ _ e => Quot.sound (row_left central e x)))
    (fun _x _y e => funext (fun q => Quot.inductionOn q (fun z => Quot.sound (row_right e z))))

def rowInv (central : ∀ a b,T (G.mul a b)=T (G.mul b a)) :
    RowQuot G T → RowQuot G T :=
  Quot.lift (fun x => rowClass G T (G.inv x)) (fun _ _ e => Quot.sound (row_inv central e))

def rowGroup (central : ∀ a b,T (G.mul a b)=T (G.mul b a)) : Grp (RowQuot G T) where
  mul := rowMul central
  one := rowClass G T G.one
  inv := rowInv central
  mul_assoc := by
    intro a b c
    induction a using Quot.ind with | mk x =>
      induction b using Quot.ind with | mk y =>
        induction c using Quot.ind with | mk z =>
          exact congrArg (rowClass G T) (G.mul_assoc x y z)
  one_mul := by
    intro a
    induction a using Quot.ind with | mk x =>
      exact congrArg (rowClass G T) (G.one_mul x)
  mul_one := by
    intro a
    induction a using Quot.ind with | mk x =>
      exact congrArg (rowClass G T) (G.mul_one x)
  inv_mul := by
    intro a
    induction a using Quot.ind with | mk x =>
      exact congrArg (rowClass G T) (G.inv_mul x)

def rowHom (central : ∀ a b,T (G.mul a b)=T (G.mul b a)) :
    Hom G (rowGroup central) := ⟨rowClass G T,fun _ _ => rfl,rfl⟩

def rowTrace (G : Grp Γ) (T : Γ → K) : RowQuot G T → K :=
  Quot.lift T (fun _ _ e => row_trace e)

theorem rowTrace2 (h : Trace2 G T) : Trace2 (rowGroup h.central) (rowTrace G T) := by
  refine ⟨h.one,?_,?_⟩
  · intro a b
    induction a using Quot.ind with | mk x =>
      induction b using Quot.ind with | mk y =>
        exact h.central x y
  · intro a b c
    induction a using Quot.ind with | mk x =>
      induction b using Quot.ind with | mk y =>
        induction c using Quot.ind with | mk z =>
          exact h.procesi x y z

theorem rowQuot_cover (h : Trace2 G T) (cover : TraceRowCover G T) :
    TraceRowCover (rowGroup h.central) (rowTrace G T) := by
  obtain ⟨l,hl⟩ := cover
  refine ⟨l.map (rowClass G T),?_⟩
  intro q
  induction q using Quot.ind with | mk x =>
    obtain ⟨r,hr,e⟩ := hl x
    refine ⟨rowClass G T r,List.mem_map_of_mem hr,?_⟩
    intro z
    change rowTrace G T (rowMul h.central (rowClass G T x) z) =
      rowTrace G T (rowMul h.central (rowClass G T r) z)
    exact congrArg (fun q => rowTrace G T (rowMul h.central q z)) (Quot.sound e)

/-- Pullback along a surjective hom preserves the two-dimensional
    semisimplicity predicate. No representation-theory import. -/
theorem semisimple_pullback {H : Type} {Q : Grp H} (f : Hom G Q)
    (surj : ∀ y,∃ x,f.toFun x=y) {B : H → M2 K} (hs : Semisimple2 Q B) :
    Semisimple2 G (fun x => B (f.toFun x)) := by
  cases hs with
  | inl irr =>
    apply Or.inl
    intro P V hPV hVP
    obtain ⟨nb,nc⟩ := irr P V hPV hVP
    constructor
    · intro all
      apply nb
      intro y
      obtain ⟨x,e⟩ := surj y
      rw [← e]
      exact all x
    · intro all
      apply nc
      intro y
      obtain ⟨x,e⟩ := surj y
      rw [← e]
      exact all x
  | inr split =>
    obtain ⟨a,d,ha,hd,⟨P,V,hPV,hVP,e⟩⟩ := split
    have liftChar {c : H → K} (hc : Character Q c) : Character G (fun x => c (f.toFun x)) := by
      refine ⟨?_,?_⟩
      · rw [f.map_one]; exact hc.one
      · intro x y
        rw [f.map_mul]; exact hc.mul (f.toFun x) (f.toFun y)
    exact Or.inr ⟨_,_,liftChar ha,liftChar hd,⟨P,V,hPV,hVP,fun x => e (f.toFun x)⟩⟩

/-- Realization on the actual observational quotient, with uniqueness for
    all semisimple realizations of the original trace. -/
theorem pseudochar_row_constant [DecidableEq K] (F : FieldLaw K) (C : FiniteCarrier K)
    (h : Trace2 G T) {half : K} (hh : half+half=1) (cover : TraceRowCover G T) :
    ∃ A : Γ → M2 K, TraceRep G T A ∧ Semisimple2 G A ∧
      (∀ x y, RowEq G T x y → A x=A y) ∧
      (∀ B : Γ → M2 K,TraceRep G T B → Semisimple2 G B → Conjugate B A) := by
  obtain ⟨B,hB,hs,_⟩ := pseudochar_of_trace_row_cover F C (rowTrace2 h) hh (rowQuot_cover h cover)
  let f := rowHom h.central
  let A := fun x => B (f.toFun x)
  have hA : TraceRep G T A := ⟨hB.one,fun x y => hB.mul (f.toFun x) (f.toFun y),
    fun x => hB.trace (f.toFun x)⟩
  have hS : Semisimple2 G A := semisimple_pullback f
    (fun y => by obtain ⟨x,e⟩ := Quot.exists_rep y; exact ⟨x,e⟩) hs
  refine ⟨A,hA,hS,fun x y e => congrArg B (Quot.sound e),?_⟩
  obtain ⟨D,hD,hDS,uniq⟩ := pseudochar_of_trace_row_cover F C h hh cover
  intro Z hZ hZS
  exact conjugate_trans (uniq Z hZ hZS) (conjugate_symm (uniq A hA hS))

/-- For a discrete target, this is exactly local constancy of a representation. -/
def LocallyConstantRep (O : CompactOpen Γ) (A : Γ → M2 K) : Prop :=
  ∀ x, ∃ U : Γ → Prop, O.isOpen U ∧ U x ∧ (∀ a,U a → A a=A x)

/-- Compact-source finite-field reconstruction AND local constancy, with
    base-field uniqueness. The compactness and joint continuity hypotheses
    are explicit; no inverse-limit or l-adic coefficient claim is made. -/
theorem pseudochar_compact_continuous [DecidableEq K] (F : FieldLaw K) (C : FiniteCarrier K)
    (h : Trace2 G T) {half : K} (hh : half+half=1)
    (O : CompactOpen Γ) (localTrace : JointTraceLocal O G T) :
    ∃ A : Γ → M2 K, TraceRep G T A ∧ Semisimple2 G A ∧ LocallyConstantRep O A ∧
      (∀ B : Γ → M2 K,TraceRep G T B → Semisimple2 G B → Conjugate B A) := by
  obtain ⟨A,hA,hS,constant,uniq⟩ := pseudochar_row_constant F C h hh (compact_trace_row_cover O localTrace)
  refine ⟨A,hA,hS,?_,uniq⟩
  intro x
  obtain ⟨U,op,ux,e⟩ := uniform_row_neighborhood O localTrace x
  exact ⟨U,op,ux,fun a ha => constant a x (e a ha)⟩

/-- Compact-source excursion data, given joint local constancy of its
    extracted trace. No claim about the geometric source of the data. -/
theorem excursion_compact_continuous [DecidableEq K] (F : FieldLaw K) (C : FiniteCarrier K)
    (data : ExcursionData G (grpGL2 csrOfRing) K)
    {half : K} (hh : half+half=1)
    (O : CompactOpen Γ) (localTrace : JointTraceLocal O G (exChar data traceGL2)) :
    ∃ A : Γ → M2 K, TraceRep G (exChar data traceGL2) A ∧ Semisimple2 G A ∧
      LocallyConstantRep O A ∧
      (∀ B : Γ → M2 K,TraceRep G (exChar data traceGL2) B → Semisimple2 G B → Conjugate B A) :=
  pseudochar_compact_continuous F C
    ⟨gl2_ring_pseudocharacter_one csrOfRing data,
      gl2_ring_pseudocharacter_comm csrOfRing data,
      gl2_ring_pseudocharacter csrOfRing data⟩ hh O localTrace

end Oracles.PseudocharRep
