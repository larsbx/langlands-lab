import LanglandsOracles.IntegralTraceTower

/-! Native finite integral coefficient tower: Fin (ell^(n+1)) with its
    existing modular ring structure. The transition from level n+1 to n
    has square-zero kernel, and the least representative is a section. -/
namespace Oracles.PseudocharRep
open Lean.Grind RingNorm
set_option linter.unusedSectionVars false

section FinReduction
variable (m n : Nat) [NeZero m] [NeZero n] (hd : m∣n)

def finReduce (a : Fin n) : Fin m := Fin.ofNat m a.val

theorem finReduce_zero : finReduce m n 0=0 := by
  apply Fin.ext
  rw [finReduce,Fin.val_ofNat,Fin.val_zero,Fin.val_zero,Nat.zero_mod]

theorem finReduce_one (hd : m∣n) : finReduce m n 1=1 := by
  apply Fin.ext
  change (1%n)%m=1%m
  exact Nat.mod_mod_of_dvd _ hd

theorem finReduce_add (hd : m∣n) (a b : Fin n) :
    finReduce m n (a+b)=finReduce m n a+finReduce m n b := by
  apply Fin.ext
  change ((a.val+b.val)%n)%m=(a.val%m+b.val%m)%m
  rw [Nat.mod_mod_of_dvd _ hd,Nat.add_mod]

theorem finReduce_mul (hd : m∣n) (a b : Fin n) :
    finReduce m n (a*b)=finReduce m n a*finReduce m n b := by
  apply Fin.ext
  change ((a.val*b.val)%n)%m=(a.val%m*(b.val%m))%m
  rw [Nat.mod_mod_of_dvd _ hd,Nat.mul_mod]

theorem finReduce_neg (hd : m∣n) (a : Fin n) :
    finReduce m n (-a)= -finReduce m n a := by
  have z := finReduce_add m n hd (-a) a
  rw [Ring.neg_add_cancel,finReduce_zero] at z
  exact lin_comb (by ring_eq) (lc_add lc_zero (-1) z)

def finCoeffMap : CoeffMap (Fin n) (Fin m) where
  toFun := finReduce m n
  map_zero := finReduce_zero m n
  map_one := finReduce_one m n hd
  map_add := finReduce_add m n hd
  map_mul := finReduce_mul m n hd
  map_neg := finReduce_neg m n hd
  map_sub := by
    intro a b
    rw [Ring.sub_eq_add_neg,Ring.sub_eq_add_neg,finReduce_add m n hd,finReduce_neg m n hd]

/-- For adjacent prime-power levels, the smaller modulus is a divisor
    and its square is divisible by the larger modulus. -/
def finSquareZero (hs : n∣m*m) : SquareZeroReduction (Fin n) (Fin m) where
  map := finCoeffMap m n hd
  lift := Fin.castLE (Nat.le_of_dvd (Nat.pos_of_ne_zero (NeZero.ne n)) hd)
  lift_eq := by
    intro a
    apply Fin.ext
    change a.val%m=a.val
    exact Nat.mod_eq_of_lt a.isLt
  square_zero := by
    intro a b ha hb
    have da : m∣a.val := Nat.dvd_of_mod_eq_zero (congrArg Fin.val ha)
    have db : m∣b.val := Nat.dvd_of_mod_eq_zero (congrArg Fin.val hb)
    have h := Nat.dvd_trans hs (Nat.mul_dvd_mul da db)
    apply Fin.ext
    change a.val*b.val%n=0
    exact Nat.mod_eq_zero_of_dvd h

end FinReduction

section PowerTower
variable (ell : Nat) (pos : 0<ell)

def ModPower (n : Nat) := Fin (ell^(n+1))

@[instance_reducible] def modPowerRing (n : Nat) : CommRing (ModPower ell n) := by
  unfold ModPower
  letI : NeZero (ell^(n+1)) := ⟨Nat.ne_of_gt (Nat.pow_pos pos)⟩
  infer_instance

/-- No primality assumption is required for the square-zero transitions.
    For adic applications ell is an odd prime and the residual level
    is the finite field. -/
def modPowerTower : @SquareZeroTower (ModPower ell) (modPowerRing ell pos) := by
    letI : ∀ n,CommRing (ModPower ell n) := modPowerRing ell pos
    refine ⟨?_⟩
    intro k
    unfold ModPower
    letI : NeZero (ell^(k+1)) := ⟨Nat.ne_of_gt (Nat.pow_pos pos)⟩
    letI : NeZero (ell^(k+1+1)) := ⟨Nat.ne_of_gt (Nat.pow_pos pos)⟩
    apply finSquareZero
    · exact Nat.pow_dvd_pow _ (Nat.le_succ _)
    · rw [← Nat.pow_add]
      apply Nat.pow_dvd_pow
      omega

end PowerTower

end Oracles.PseudocharRep
