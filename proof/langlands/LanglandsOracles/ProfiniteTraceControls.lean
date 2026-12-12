import LanglandsOracles.ProfiniteTrace
import LanglandsOracles.TraceSaturationControls

namespace Oracles.PseudocharRep.Controls
open Lean.Grind

/-- An actual finite Hausdorff profinite source with two different quotient
    levels. The lower projection must not be used for the nonsplit trace. -/
def reduceTwo (x : Fin 4) : Fin 2 := ⟨x.val%2,Nat.mod_lt _ (by decide)⟩

def reduceTwoHom : Hom (cyclic 4) (cyclic 2) where
  toFun := reduceTwo
  map_one := by decide
  map_mul := by decide

def idFourHom : Hom (cyclic 4) (cyclic 4) := ⟨id,fun _ _ => rfl,rfl⟩

def levels : Bool → Type
  | false => Fin 2
  | true => Fin 4

def levelGroups (i : Bool) : Grp (levels i) :=
  match i with
  | false => cyclic 2
  | true => cyclic 4

def levelCarriers (i : Bool) : FiniteCarrier (levels i) :=
  match i with
  | false => finCarrier 2
  | true => finCarrier 4

def levelProjection (i : Bool) : Hom (cyclic 4) (levelGroups i) :=
  match i with
  | false => reduceTwoHom
  | true => idFourHom

theorem lower_surj (y : Fin 2) : ∃ x : Fin 4,reduceTwo x=y := by
  have h : y.val<4 := Nat.lt_trans y.isLt (by decide)
  refine ⟨⟨y.val,h⟩,?_⟩
  apply Fin.ext
  exact Nat.mod_eq_of_lt y.isLt

def twoLevelBasis : FiniteQuotientBasis (cyclic 4) Bool where
  level := levels
  group := levelGroups
  carrier := levelCarriers
  decEq := fun i => by cases i <;> unfold levels <;> exact inferInstance
  proj := levelProjection
  surj := by
    intro i
    cases i
    · exact lower_surj
    · exact fun y => ⟨y,rfl⟩
  base := false
  refine := by
    intro i j
    refine ⟨true,?_⟩
    intro x y e
    change x=y at e
    subst y
    exact ⟨rfl,rfl⟩

theorem twoLevelCompact : twoLevelBasis.Compact := by
  intro p op cov
  have choose (l : List (Fin 4)) :
      ∃ us : List (Fin 4 → Prop),(∀ U∈us,p U) ∧ ∀ x∈l,∃ U∈us,U x := by
    induction l with
    | nil => exact ⟨[],fun _ h => False.elim (List.not_mem_nil h),
        fun _ h => False.elim (List.not_mem_nil h)⟩
    | cons x xs ih =>
      obtain ⟨U,hU,ux⟩ := cov x
      obtain ⟨us,hus,cs⟩ := ih
      refine ⟨U::us,?_,?_⟩
      · intro V hv
        cases List.mem_cons.mp hv with
        | inl e => subst V; exact hU
        | inr hm => exact hus V hm
      · intro y hy
        cases List.mem_cons.mp hy with
        | inl e => subst y; exact ⟨U,List.mem_cons_self,ux⟩
        | inr hm =>
          obtain ⟨V,hV,vy⟩ := cs y hm
          exact ⟨V,List.mem_cons_of_mem _ hV,vy⟩
  obtain ⟨us,hus,cs⟩ := choose (List.finRange 4)
  exact ⟨us,hus,fun x => cs x (List.mem_finRange x)⟩

theorem nonsplit_cylinder_continuous : twoLevelBasis.Continuous nonsplitTrace :=
  fun _x => ⟨true,fun _y e => congrArg nonsplitTrace e⟩

/-- Wrong coarsening is rejected even though the coefficient field is finite. -/
theorem coarse_level_invalid :
    ¬ (∀ x y, (twoLevelBasis.proj false).toFun x=(twoLevelBasis.proj false).toFun y →
        nonsplitTrace x=nonsplitTrace y) := by
  intro h
  exact (by decide : nonsplitTrace 0≠nonsplitTrace 2) (h 0 2 (by change reduceTwo 0=reduceTwo 2; decide))

theorem actual_level_required :
    ∃ i : Bool, i=true ∧ ∀ x y,(twoLevelBasis.proj i).toFun x=(twoLevelBasis.proj i).toFun y →
        nonsplitTrace x=nonsplitTrace y := by
  obtain ⟨i,e⟩ := twoLevelBasis.continuous_uniform_level twoLevelCompact nonsplit_cylinder_continuous
  cases i with
  | false => exact False.elim (coarse_level_invalid e)
  | true => exact ⟨true,rfl,e⟩

theorem profinite_c4_instance :
    ∃ A : Fin 4 → M2 (Fin 3), TraceRep (cyclic 4) nonsplitTrace A ∧
      Semisimple2 (cyclic 4) A ∧ twoLevelBasis.Continuous A ∧
      (∀ D : Fin 4 → M2 (Fin 3),TraceRep (cyclic 4) nonsplitTrace D →
        Semisimple2 (cyclic 4) D → Conjugate D A) :=
  pseudochar_profinite_continuous field3 (finCarrier 3) nonsplitTrace2
    (by decide : (2 : Fin 3)+2=1) twoLevelBasis twoLevelCompact nonsplit_cylinder_continuous

end Oracles.PseudocharRep.Controls
