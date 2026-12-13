import LanglandsOracles.Satake

namespace Oracles.Satake.Tree
attribute [-simp] Nat.add_eq_right Nat.add_eq_left Nat.right_eq_add Nat.left_eq_add

/-- An oriented edge step: true points toward the chosen end. -/
def admissible : List Bool → Prop
  | [] => True
  | true :: xs => admissible xs
  | false :: xs => ∀ b, b ∈ xs → b = false

/-- A nonbacktracking walk cannot go down and then immediately up:
the latter step would return to its predecessor (unique up-neighbor).
This lemma propagates the local prohibition to the whole walk. -/
def noTurn : List Bool → Prop
  | [] => True
  | [_] => True
  | a :: b :: xs => (a = false → b = false) ∧ noTurn (b :: xs)

theorem false_tail (xs : List Bool) (h : noTurn (false :: xs)) :
    ∀ b, b ∈ xs → b = false := by
  induction xs with
  | nil => simp
  | cons a xs ih =>
    have ha : a = false := h.1 rfl
    subst a
    intro b hb
    simp only [List.mem_cons] at hb
    rcases hb with rfl | hb
    · rfl
    · exact ih h.2 b hb

theorem noTurn_admissible (xs : List Bool) (h : noTurn xs) : admissible xs := by
  induction xs with
  | nil => trivial
  | cons a xs ih =>
    cases a
    · exact false_tail xs h
    · cases xs with
      | nil => trivial
      | cons b ys => exact ih h.2

/-- Explicit finite neighbor enumeration at a target. The tree property is
represented by the unique closer neighbor and the remaining farther neighbors;
this is a local geometric interface, not a proof of that interface for lattices. -/
structure RadialStar (V : Type) (q : Nat) (d : V → V → Nat) where
  neighbors : V → List V
  degree : ∀ x, (neighbors x).length = q + 1
  nodup : ∀ x, (neighbors x).Nodup
  self : ∀ x, d x x = 0
  sep : ∀ x y, d x y = 0 → x = y
  atCenter : ∀ x v, v ∈ neighbors x → d v x = 1
  split : ∀ x y, x ≠ y →
    ∃ p rest, neighbors x = p :: rest ∧ d p y + 1 = d x y ∧
      (∀ z, z ∈ rest → d z y = d x y + 1)

/-- Count literally enumerated neighbors lying at the indicated distance. -/
def countAt (d : V → V → Nat) (y : V) (n : Nat) : List V → Nat
  | [] => 0
  | v :: vs => (if d v y = n then 1 else 0) + countAt d y n vs

theorem countAt_constant (d : V → V → Nat) (y : V) (n k : Nat)
    (vs : List V) (h : ∀ z, z ∈ vs → d z y = k) :
    countAt d y n vs = if k = n then vs.length else 0 := by
  induction vs with
  | nil => simp [countAt]
  | cons v vs ih =>
    have hv := h v (by simp)
    have ht : ∀ z, z ∈ vs → d z y = k := fun z hz => h z (by simp [hz])
    rw [countAt, hv, ih ht]
    by_cases e : k = n <;> simp [e] <;> omega

def indicator (a b : Nat) : Nat := if a = b then 1 else 0

theorem hecke_zero_distance (T : RadialStar V q d) (x : V) (n : Nat) :
    countAt d x n (T.neighbors x) = (q + 1) * indicator 1 n := by
  rw [countAt_constant d x n 1 _ (T.atCenter x), T.degree]
  by_cases h : 1 = n
  · subst n; simp [indicator]
  · simp [indicator, h]

theorem hecke_positive_distance (T : RadialStar V q d) (x y : V) (n : Nat)
    (h : x ≠ y) :
    countAt d y n (T.neighbors x) =
      indicator (d x y - 1) n + q * indicator (d x y + 1) n := by
  obtain ⟨p, rest, hs, hp, hr⟩ := T.split x y h
  have hl := T.degree x
  rw [hs] at hl
  have hlen : rest.length = q := by simp only [List.length_cons] at hl; omega
  rw [hs, countAt, countAt_constant d y n _ rest hr, hlen]
  have e : d p y = d x y - 1 := by omega
  rw [e]
  by_cases hh : d x y + 1 = n <;> simp [indicator, hh]

theorem spherical_hecke (T : RadialStar V q d) (x y : V) (n : Nat) (hn : 2 ≤ n) :
    countAt d y n (T.neighbors x) =
      indicator (d x y) (n + 1) + q * indicator (d x y) (n - 1) := by
  by_cases hz : d x y = 0
  · have h := T.sep x y hz
    subst y
    rw [hecke_zero_distance T, T.self]
    simp only [indicator, show 1 ≠ n by omega, show 0 ≠ n + 1 by omega,
      show 0 ≠ n - 1 by omega, ite_false, Nat.mul_zero, Nat.zero_add]
  · have h : x ≠ y := fun e => hz (e ▸ T.self x)
    rw [hecke_positive_distance T x y n h]
    have hd := hz
    have e1 : (d x y - 1 = n) = (d x y = n + 1) := by apply propext; constructor <;> intro hEq <;> omega
    have e2 : (d x y + 1 = n) = (d x y = n - 1) := by apply propext; constructor <;> intro hEq <;> omega
    simp only [indicator, e1, e2]

theorem spherical_hecke_one (T : RadialStar V q d) (x y : V) :
    countAt d y 1 (T.neighbors x) =
      indicator (d x y) 2 + (q + 1) * indicator (d x y) 0 := by
  by_cases hz : d x y = 0
  · have h := T.sep x y hz
    subst y
    rw [hecke_zero_distance T, T.self]
    simp only [indicator, ite_true, Nat.mul_one, Nat.zero_ne_add_one, ite_false, Nat.zero_add]
  · have h : x ≠ y := fun e => hz (e ▸ T.self x)
    rw [hecke_positive_distance T x y 1 h]
    have hd := hz
    have e1 : (d x y - 1 = 1) = (d x y = 2) := by apply propext; constructor <;> intro hEq <;> omega
    simp only [indicator, e1, hd, show d x y + 1 ≠ 1 by omega, ite_false, Nat.mul_zero, Nat.add_zero]

/-- The number of downward steps determines the horocycle height. -/
def downSteps : List Bool → Nat
  | [] => 0
  | b :: xs => (if b then 0 else 1) + downSteps xs

def displacement : List Bool → Int
  | [] => 0
  | b :: xs => (if b then 1 else -1) + displacement xs

theorem height_formula (xs : List Bool) :
    displacement xs = (xs.length : Int) - 2 * (downSteps xs : Int) := by
  induction xs with
  | nil => rfl
  | cons b xs ih =>
    cases b <;> simp only [displacement, downSteps, List.length_cons, Bool.false_eq_true,
      ite_false, ite_true, ih] <;> omega

/-- The orientation is supplied by a parent map; a down-step from x to y
means parent y = x. Consequently a down-up turn is a backtrack. -/
theorem down_up_backtrack (parent : V → V) (x y z : V)
    (hdown : parent y = x) (hup : z = parent y) : z = x :=
  hup.trans hdown

/-- Enumerate downward vertex walks, keeping the entire sequence rather than
merely assigning a multiplicity to a formal word. -/
def downWalks (children : V → List V) (x : V) : Nat → List (List V)
  | 0 => [[]]
  | n+1 => (children x).flatMap fun y => (downWalks children y n).map (List.cons y)

theorem flatMap_length_constant (xs : List V) (f : V → List W) (k : Nat)
    (h : ∀ x, x ∈ xs → (f x).length = k) :
    (xs.flatMap f).length = xs.length * k := by
  induction xs with
  | nil => simp
  | cons x xs ih =>
    have hx := h x (by simp)
    have ht : ∀ y, y ∈ xs → (f y).length = k := fun y hy => h y (by simp [hy])
    simp only [List.flatMap_cons, List.length_append, hx, ih ht, List.length_cons,
      Nat.add_mul, Nat.one_mul, Nat.add_comm]

theorem downWalks_length (children : V → List V) (q : Nat)
    (h : ∀ x, (children x).length = q) (x : V) (n : Nat) :
    (downWalks children x n).length = q ^ n := by
  induction n generalizing x with
  | zero => simp [downWalks]
  | succ n ih =>
    rw [downWalks, flatMap_length_constant (children x) _ (q ^ n), h, Nat.pow_succ, Nat.mul_comm]
    intro y _
    rw [List.length_map, ih]

/-- A literal allowed first-edge list, e.g. after excluding the inbound edge,
followed by q-regular downward walks. -/
def turnWalks (children : V → List V) (first : List V) (n : Nat) :
    List (List V) :=
  first.flatMap fun y => (downWalks children y n).map (List.cons y)

theorem turnWalks_length (children : V → List V) (q : Nat)
    (h : ∀ x, (children x).length = q) (first : List V) (n : Nat) :
    (turnWalks children first n).length = first.length * q ^ n := by
  unfold turnWalks
  apply flatMap_length_constant
  intro y _
  rw [List.length_map, downWalks_length children q h]




/-- Number of labeled choices for a monotone down tail. -/
def tailChoices (q : Int) : Nat → Int
  | 0 => 1
  | n + 1 => q * tailChoices q n

theorem tailChoices_pow (q : Int) (n : Nat) : tailChoices q n = q ^ n := by
  induction n with
  | zero => simp [tailChoices, Int.pow_zero]
  | succ n ih => rw [tailChoices, ih, Int.pow_succ, Int.mul_comm]

/-- Count by the unique turn position, rather than by the sphere recurrence.
The first downward edge has q choices at the origin but q−1 after an up-step. -/
def turnCount (q : Int) (n j : Nat) : Int :=
  if j = 0 then 1 else if n < j then 0 else
    if j = n then tailChoices q j else (q - 1) * tailChoices q (j - 1)

theorem turnCount_eq_sat (q : Int) (n j : Nat) : turnCount q n j = sat q n j := by
  unfold turnCount sat
  simp only [tailChoices_pow]
  by_cases hj : j = 0
  · simp [hj]
  · by_cases hlt : j < n
    · simp [hj, hlt, show ¬ n < j by omega, show j ≠ n by omega]
    · by_cases he : j = n
      · simp [he]
      · simp [hj, hlt, he, show n < j by omega]

theorem turnCount_eq_sphere (q : Int) (n j : Nat) :
    turnCount q n j = sphere q n j := by
  rw [turnCount_eq_sat, sphere_eq_sat]

/-- Literal enumeration by the number of down steps. The excluded first-edge
list is supplied explicitly; its cardinality is one less than q. -/
def profile (children : V → List V) (origin : V) (offRay : Nat → List V)
    (n j : Nat) : Int :=
  if j = 0 then 1 else if n < j then 0 else
    if j = n then (downWalks children origin j).length
    else (turnWalks children (offRay (n-j)) (j-1)).length

theorem profile_eq_sat (children : V → List V) (origin : V)
    (offRay : Nat → List V) (q : Nat)
    (hc : ∀ x, (children x).length = q)
    (ho : ∀ k, 0 < k → (offRay k).length + 1 = q)
    (n j : Nat) : profile children origin offRay n j = sat q n j := by
  unfold profile sat
  by_cases hj : j = 0
  · simp [hj]
  · by_cases hl : j < n
    · have hoff := ho (n-j) (by omega)
      have he : ((offRay (n-j)).length : Int) = (q : Int) - 1 := by omega
      simp only [hj, hl, ite_false, ite_true, show ¬ n < j by omega,
        show j ≠ n by omega, turnWalks_length children q hc,
        Int.natCast_mul, Int.natCast_pow, he]
    · by_cases he : j = n
      · simp only [he, ite_false, ite_true, Nat.lt_irrefl,
          downWalks_length children q hc, Int.natCast_pow]
      · simp only [hj, hl, he, show n < j by omega, ite_false, ite_true]



theorem turnCount_weyl (q : Int) (n j : Nat) (h : 2 * j ≤ n) :
    turnCount q n (n-j) = q ^ (n-2*j) * turnCount q n j := by
  simp only [turnCount_eq_sat]
  exact sat_weyl q n j h

theorem turnCount_hecke (q : Int) (n j : Nat) (hn : 1 ≤ n) :
    mulChi1 q (turnCount q (n+1)) j =
      turnCount q (n+2) j + q * lift (turnCount q n) j := by
  have e (k : Nat) : turnCount q k = sat q k := funext (turnCount_eq_sat q k)
  simp only [e]
  exact sat_hecke q n hn j

theorem turnCount_hecke_one (q : Int) (j : Nat) :
    mulChi1 q (turnCount q 1) j =
      turnCount q 2 j + (q+1) * lift (turnCount q 0) j := by
  have e (k : Nat) : turnCount q k = sat q k := funext (turnCount_eq_sat q k)
  simp only [e]
  exact sat_hecke_one q j








/-- Composition at the existing polynomial endpoint. -/
theorem polynomial_hecke (q : Nat) (n j : Nat) (hn : 1 ≤ n) :
    mulChi1 q (sphere q (n + 1)) j =
      sphere q (n + 2) j + q * lift (sphere q n) j := by
  have e (k : Nat) : sphere q k = sat q k := funext (sphere_eq_sat q k)
  simp only [e]
  exact sat_hecke q n hn j












end Oracles.Satake.Tree
