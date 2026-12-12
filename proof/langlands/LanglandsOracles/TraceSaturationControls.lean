import LanglandsOracles.TraceQuotient
import LanglandsOracles.PseudocharCompletionControls

namespace Oracles.PseudocharRep.Controls
open Lean.Grind

/-- A truly infinite source, not merely a finite input with a larger bound. -/
def integers : Grp Int where
  mul := (·+·)
  one := 0
  inv := Int.neg
  mul_assoc := Int.add_assoc
  one_mul := Int.zero_add
  mul_one := Int.add_zero
  inv_mul := by intro x; change -x+x=0; omega

theorem integers_generated : GeneratedBy integers [1,-1] := by
  have repeatOne (n : Nat) : evalWord integers (List.replicate n 1)=Int.ofNat n := by
    induction n with
    | zero => rfl
    | succ n ih =>
      rw [List.replicate_succ]
      change 1+evalWord integers (List.replicate n 1)=Int.ofNat (n+1)
      rw [ih]; simp only [Int.ofNat_eq_natCast, Int.natCast_succ]
      omega
  have repeatNeg (n : Nat) : evalWord integers (List.replicate n (-1))= -(Int.ofNat n) := by
    induction n with
    | zero => rfl
    | succ n ih =>
      rw [List.replicate_succ]
      change -1+evalWord integers (List.replicate n (-1))= -(Int.ofNat (n+1))
      rw [ih]; simp only [Int.ofNat_eq_natCast, Int.natCast_succ]
      omega
  intro x
  cases x with
  | ofNat n =>
    refine ⟨List.replicate n 1,?_,repeatOne n⟩
    intro a ha
    rw [(List.mem_replicate.mp ha).2]
    exact List.mem_cons_self
  | negSucc n =>
    refine ⟨List.replicate (n+1) (-1),?_,?_⟩
    · intro a ha
      rw [(List.mem_replicate.mp ha).2]
      exact List.mem_cons_of_mem _ List.mem_cons_self
    · rw [repeatNeg,Int.negSucc_eq]; simp only [Int.ofNat_eq_natCast,Int.natCast_succ]

def modFour (x : Int) : Fin 4 :=
  ⟨(x%4).toNat,by
    have a : 0≤x%4 := Int.emod_nonneg x (by decide)
    have b : x%4<4 := Int.emod_lt_of_pos x (by decide)
    omega⟩

def modFourHom : Hom integers (cyclic 4) where
  toFun := modFour
  map_one := by decide
  map_mul := by
    intro a b
    apply Fin.ext
    change ((a+b)%4).toNat = ((a%4).toNat+(b%4).toNat)%4
    have ha : 0≤a%4 := Int.emod_nonneg a (by decide)
    have hb : 0≤b%4 := Int.emod_nonneg b (by decide)
    omega

def periodicTrace (x : Int) : Fin 3 := nonsplitTrace (modFour x)

theorem periodicTrace2 : Trace2 integers periodicTrace := by
  refine ⟨?_,?_,?_⟩
  · exact nonsplitTrace2.one
  · intro x y
    unfold periodicTrace
    rw [show modFour (integers.mul x y)= (cyclic 4).mul (modFour x) (modFour y) from modFourHom.map_mul x y,
      show modFour (integers.mul y x)= (cyclic 4).mul (modFour y) (modFour x) from modFourHom.map_mul y x]
    exact nonsplitTrace2.central _ _
  · intro x y z
    unfold periodicTrace
    change nonsplitTrace (modFour x) * nonsplitTrace (modFour y) * nonsplitTrace (modFour z) + _ + _ = _
    have hm (a b : Int) : modFour (integers.mul a b)= (cyclic 4).mul (modFour a) (modFour b) :=
      modFourHom.map_mul a b
    simp only [hm]
    exact nonsplitTrace2.procesi _ _ _

/-- Actual reconstruction on Z without supplying a FiniteCarrier Z or a
    branch oracle. The input has the nonsplit C4 trace but Z itself is infinite. -/
theorem infinite_periodic_instance : UniqueRealization integers periodicTrace :=
  pseudochar_finitely_generated_field field3 (finCarrier 3) periodicTrace2
    (by decide : (2 : Fin 3)+2=1) [1,-1] integers_generated

/-- Equal single traces can hide different rows (the two nonsplit roots).
    Context 1 separates them, even though evaluating the identity does not. -/
theorem single_trace_not_row :
    periodicTrace 1=periodicTrace (-1) ∧ RowSeparated integers periodicTrace 1 (-1) :=
  ⟨by decide,⟨1,by decide⟩⟩

/-- Duplicate generator additions must not be counted as fresh rows. -/
theorem repeated_trace_row :
    RowEq (cyclic 3) scalarTrace (0 : Fin 3) 1 := fun _ => rfl

/-- A non-discrete compact topology on the infinite source Z, pulled back
    from C4. The compactness witness chooses only finitely many opens. This
    is not asserted to be the profinite topology of Z. -/
def periodicCompact : CompactOpen Int where
  isOpen U := ∀ x y,modFour x=modFour y → U x → U y
  univ := fun _ _ _ _ => True.intro
  inter := fun hu hv x y e h => ⟨hu x y e h.1,hv x y e h.2⟩
  subcover := by
    intro p op cov
    have select (l : List (Fin 4)) :
        ∃ us : List (Int → Prop), (∀ U∈us,p U) ∧
          ∀ a∈l,∃ U∈us,U (Int.ofNat a.val) := by
      induction l with
      | nil => exact ⟨[],fun _ h => False.elim (List.not_mem_nil h),
          fun _ h => False.elim (List.not_mem_nil h)⟩
      | cons a l ih =>
        obtain ⟨U,hU,ua⟩ := cov (Int.ofNat a.val)
        obtain ⟨us,hus,cs⟩ := ih
        refine ⟨U::us,?_,?_⟩
        · intro V hv
          cases List.mem_cons.mp hv with
          | inl eq => subst V; exact hU
          | inr mem => exact hus V mem
        · intro b hb
          cases List.mem_cons.mp hb with
          | inl eq => subst b; exact ⟨U,List.mem_cons_self,ua⟩
          | inr mem =>
            obtain ⟨V,hV,vb⟩ := cs b mem
            exact ⟨V,List.mem_cons_of_mem _ hV,vb⟩
    obtain ⟨us,hus,cs⟩ := select (List.finRange 4)
    refine ⟨us,hus,?_⟩
    intro x
    obtain ⟨U,hU,ux⟩ := cs (modFour x) (List.mem_finRange _)
    have fixed : ∀ a : Fin 4, modFour (Int.ofNat a.val)=a := by decide
    exact ⟨U,hU,op U (hus U hU) _ x (fixed (modFour x)) ux⟩

theorem periodic_joint_local : JointTraceLocal periodicCompact integers periodicTrace := by
  intro x z
  refine ⟨fun a => modFour a=modFour x,fun b => modFour b=modFour z,?_,?_,rfl,rfl,?_⟩
  · intro a b e ha
    exact e.symm.trans ha
  · intro a b e ha
    exact e.symm.trans ha
  · intro a b ea eb
    unfold periodicTrace
    have hm (v w : Int) : modFour (integers.mul v w)=(cyclic 4).mul (modFour v) (modFour w) :=
      modFourHom.map_mul v w
    rw [hm,hm,ea,eb]

theorem compact_infinite_instance :
    ∃ A : Int → M2 (Fin 3), TraceRep integers periodicTrace A ∧
      Semisimple2 integers A ∧ LocallyConstantRep periodicCompact A ∧
      (∀ B : Int → M2 (Fin 3), TraceRep integers periodicTrace B →
        Semisimple2 integers B → Conjugate B A) :=
  pseudochar_compact_continuous field3 (finCarrier 3) periodicTrace2
    (by decide : (2 : Fin 3)+2=1) periodicCompact periodic_joint_local

/-- A singleton-neighborhood argument would be invalid in this topology. -/
theorem periodic_not_discrete :
    ¬ periodicCompact.isOpen (fun x => x=0) := by
  intro op
  have eq : modFour 0=modFour 4 := by decide
  have h := op 0 4 eq rfl
  exact (by decide : (4 : Int)≠0) h

end Oracles.PseudocharRep.Controls
