import Std

/-!
# Exact layer weights for private incidences

There are `m` labelled coordinates. A Boolean mask denotes the set of
coordinates selected. For a fixed set of marked coordinates, `supports`
enumerates masks by their numbers of marked and unmarked entries selected.

`reciprocalLayer` is the division-free form of the layer-weight identity.
`minimumTotal`, `minimumMoment`, and `minimumMean` prove normalization and
the first moment for the minimum of a uniformly sampled nonempty subset of
fixed size. The final section gives a finite conditional-expectation
argument for nonnegative rational potentials after scaling by a common
denominator. This file uses only Lean's standard library.
-/

namespace PrivateIncidence

/-- Pascal's recursion, with out-of-range coefficients equal to zero. -/
def binom : Nat → Nat → Nat
  | _, 0 => 1
  | 0, _ + 1 => 0
  | n + 1, k + 1 => binom n k + binom n (k + 1)

@[simp] theorem binom_zero (n : Nat) : binom n 0 = 1 := by cases n <;> rfl

theorem binom_step (n k : Nat) :
    binom (n + 1) (k + 1) = binom n k + binom n (k + 1) := rfl

theorem binom_above (n k : Nat) (h : n < k) : binom n k = 0 := by
  induction n generalizing k with
  | zero => cases k <;> first | omega | rfl
  | succ n ih =>
    cases k with
    | zero => omega
    | succ k => rw [binom_step, ih k (by omega), ih (k + 1) (by omega)]

@[simp] theorem binom_self (n : Nat) : binom n n = 1 := by
  induction n with
  | zero => rfl
  | succ n ih => rw [binom_step, ih, binom_above n (n + 1) (by omega)]

@[simp] theorem binom_one (n : Nat) : binom n 1 = n := by
  induction n with
  | zero => rfl
  | succ n ih => rw [binom_step, binom_zero, ih, Nat.add_comm]

theorem binom_positive (n k : Nat) (h : k ≤ n) : 0 < binom n k := by
  induction n generalizing k with
  | zero =>
    have hz : k = 0 := by omega
    subst k
    decide
  | succ n ih =>
    cases k with
    | zero => simp
    | succ k => have hp := ih k (by omega); rw [binom_step]; omega

/-- Number of marked positions in the fixed set. -/
def marks : List Bool → Nat
  | [] => 0
  | true :: xs => marks xs + 1
  | false :: xs => marks xs

/-- Number of positions in its complement. -/
def others : List Bool → Nat
  | [] => 0
  | true :: xs => others xs
  | false :: xs => others xs + 1

theorem partition_size (flags : List Bool) : marks flags + others flags = flags.length := by
  induction flags with
  | nil => rfl
  | cons x xs ih => cases x <;> simp only [marks, others, List.length_cons] <;> omega

/-- Enumerate actual membership masks with `a` marked and `b` unmarked
positions selected. Positions in a mask retain their labels. -/
def supports : List Bool → Nat → Nat → List (List Bool)
  | [], 0, 0 => [[]]
  | [], 0, _ + 1 => []
  | [], _ + 1, _ => []
  | true :: xs, 0, b => (supports xs 0 b).map (false :: ·)
  | true :: xs, a + 1, b =>
    (supports xs a b).map (true :: ·) ++ (supports xs (a + 1) b).map (false :: ·)
  | false :: xs, a, 0 => (supports xs a 0).map (false :: ·)
  | false :: xs, a, b + 1 =>
    (supports xs a b).map (true :: ·) ++ (supports xs a (b + 1)).map (false :: ·)

/-- Count selected coordinates whose fixed flag has the indicated value. -/
def selectedWith (value : Bool) : List Bool → List Bool → Nat
  | x :: xs, y :: ys => selectedWith value xs ys + (if x = value ∧ y = true then 1 else 0)
  | _, _ => 0

/-- Membership characterizes the enumeration independently by two direct
counts and a length check. -/
theorem supportMembership (flags mask : List Bool) (a b : Nat) :
    mask ∈ supports flags a b ↔ mask.length = flags.length ∧
      selectedWith true flags mask = a ∧ selectedWith false flags mask = b := by
  induction flags generalizing mask a b with
  | nil => cases mask <;> cases a <;> cases b <;> simp [supports, selectedWith]
  | cons x xs ih =>
    cases x <;> cases a <;> cases b <;> cases mask with
    | nil => simp [supports, selectedWith]
    | cons y ys => cases y <;> simp [supports, selectedWith, ih]

private theorem tagged_nodup (x : Bool) (masks : List (List Bool)) (h : masks.Nodup) :
    (masks.map (x :: ·)).Nodup := by
  apply List.pairwise_map.mpr
  exact h.imp (fun {a b} hab => by simpa using hab)

private theorem split_nodup (take skip : List (List Bool)) (ht : take.Nodup) (hs : skip.Nodup) :
    ((take.map (true :: ·)) ++ (skip.map (false :: ·))).Nodup := by
  apply List.pairwise_append.mpr
  refine ⟨tagged_nodup true take ht, tagged_nodup false skip hs, ?_⟩
  intro a ha b hb
  obtain ⟨_, _, rfl⟩ := List.mem_map.mp ha
  obtain ⟨_, _, rfl⟩ := List.mem_map.mp hb
  simp

/-- Every subset in the enumeration appears exactly once. -/
theorem supportNodup (flags : List Bool) (a b : Nat) : (supports flags a b).Nodup := by
  induction flags generalizing a b with
  | nil => cases a <;> cases b <;> simp [supports]
  | cons x xs ih =>
    cases x with
    | false => cases b with
      | zero => exact tagged_nodup _ _ (ih _ _)
      | succ b => exact split_nodup _ _ (ih _ _) (ih _ _)
    | true => cases a with
      | zero => exact tagged_nodup _ _ (ih _ _)
      | succ a => exact split_nodup _ _ (ih _ _) (ih _ _)

theorem supportCount (flags : List Bool) (a b : Nat) :
    (supports flags a b).length = binom (marks flags) a * binom (others flags) b := by
  induction flags generalizing a b with
  | nil => cases a <;> cases b <;> rfl
  | cons x xs ih =>
    cases x with
    | false => cases b <;> simp [supports, marks, others, ih, binom_step, Nat.mul_add]
    | true => cases a <;> simp [supports, marks, others, ih, binom_step, Nat.add_mul]

/-- A set of size `k + 1` with exactly one marked position consists of one
of the `s` marked positions and `k` positions among the `m - s` others. -/
theorem uniqueHitCount (flags : List Bool) (k : Nat) :
    (supports flags 1 k).length = marks flags * binom (flags.length - marks flags) k := by
  have hp := partition_size flags
  have ho : others flags = flags.length - marks flags := by omega
  rw [supportCount, binom_one, ho]

@[simp] theorem marks_false (n : Nat) : marks (List.replicate n false) = 0 := by
  induction n with
  | zero => rfl
  | succ n ih => simpa [List.replicate_succ, marks] using ih

@[simp] theorem others_false (n : Nat) : others (List.replicate n false) = n := by
  induction n with
  | zero => rfl
  | succ n ih => simp [List.replicate_succ, others, ih]

/-- Masks whose first selected position has exactly `before` predecessors,
followed by `after` positions with exactly `rest` further selections. -/
def minimumMasks (before after rest : Nat) : List (List Bool) :=
  (supports (List.replicate after false) 0 rest).map
    (fun tail => List.replicate before false ++ true :: tail)

private theorem all_false_tallies (xs : List Bool) :
    selectedWith true (List.replicate xs.length false) xs = 0 ∧
    selectedWith false (List.replicate xs.length false) xs = marks xs := by
  induction xs with
  | nil => decide
  | cons x xs ih => cases x <;> simp_all [selectedWith, marks, List.replicate_succ]

/-- The first `before` positions are absent and the next position is
present. The suffix selects exactly `rest` of its `after` positions. -/
theorem minimumMembership (mask : List Bool) (before after rest : Nat) :
    mask ∈ minimumMasks before after rest ↔
      ∃ tail, tail.length = after ∧ marks tail = rest ∧
        List.replicate before false ++ true :: tail = mask := by
  rw [minimumMasks, List.mem_map]
  constructor
  · rintro ⟨tail, h, rfl⟩
    obtain ⟨hl, _, hn⟩ := (supportMembership _ _ _ _).mp h
    have hlen : tail.length = after := by simpa using hl
    subst after
    exact ⟨tail, rfl, (all_false_tallies tail).2.symm.trans hn, rfl⟩
  · rintro ⟨tail, rfl, hcount, rfl⟩
    refine ⟨tail, (supportMembership _ _ _ _).mpr ⟨by simp, (all_false_tallies tail).1, ?_⟩, rfl⟩
    exact (all_false_tallies tail).2.trans hcount

theorem minimumNodup (before after rest : Nat) : (minimumMasks before after rest).Nodup := by
  apply List.pairwise_map.mpr
  apply (supportNodup (List.replicate after false) 0 rest).imp
  intro a b hab
  simpa [List.append_right_inj] using hab

theorem minimumCount (before after rest : Nat) :
    (minimumMasks before after rest).length = binom after rest := by
  simp [minimumMasks, supportCount]

/-- An elementary form of the pointed binomial identity. -/
theorem pointSubset (n k : Nat) :
    binom (n + 1) (k + 1) * (k + 1) = (n + 1) * binom n k := by
  induction n generalizing k with
  | zero => cases k <;> simp [binom]
  | succ n ih =>
    cases k with
    | zero => simp
    | succ k =>
      calc
        binom (n + 2) (k + 2) * (k + 2) =
            (binom (n + 1) (k + 1) * (k + 1) + binom (n + 1) (k + 1)) +
            binom (n + 1) (k + 2) * (k + 2) := by
              rw [binom_step (n + 1) (k + 1), Nat.add_mul, Nat.mul_succ _ (k + 1)]
        _ = ((n + 1) * binom n k + (n + 1) * binom n (k + 1)) +
            binom (n + 1) (k + 1) := by rw [ih k, ih (k + 1)]; omega
        _ = (n + 2) * binom (n + 1) (k + 1) := by
              rw [← Nat.mul_add, ← binom_step]
              exact (Nat.succ_mul (n + 1) _).symm

private def factorial : Nat → Nat
  | 0 => 1
  | n + 1 => (n + 1) * factorial n

private theorem factorial_pos (n : Nat) : 0 < factorial n := by
  induction n with
  | zero => decide
  | succ n ih => exact Nat.mul_pos (by omega) ih

private theorem binom_factorials (a b : Nat) :
    binom (a + b) a * factorial a * factorial b = factorial (a + b) := by
  induction a generalizing b with
  | zero => simp [factorial]
  | succ a ha =>
    induction b with
    | zero => simp [factorial]
    | succ b hb =>
      let t := a + b + 1
      have ha' : binom t a * factorial a * factorial (b + 1) = factorial t := by
        simpa [t, Nat.add_assoc] using ha (b + 1)
      have hb' : binom t (a + 1) * factorial (a + 1) * factorial b = factorial t := by
        simpa [t, Nat.add_right_comm, Nat.add_assoc, Nat.add_comm, Nat.add_left_comm] using hb
      have ht : (a + 1) + (b + 1) = t + 1 := by dsimp [t]; omega
      rw [show a.succ + b.succ = t + 1 from ht, binom_step, Nat.add_mul, Nat.add_mul]
      calc
        _ = (a + 1) * (binom t a * factorial a * factorial (b + 1)) +
            (b + 1) * (binom t (a + 1) * factorial (a + 1) * factorial b) := by
              simp only [factorial]; ac_rfl
        _ = ((a + 1) + (b + 1)) * factorial t := by
              rw [ha', hb']
              exact (Nat.add_mul (a + 1) (b + 1) _).symm
        _ = factorial (t + 1) := by rw [ht]; rfl

private theorem layer_scaled (a b c : Nat) :
    ((b + 1) * binom (a + c) a * binom ((b + 1) + (a + c)) (b + 1)) *
        (factorial a * factorial b * factorial c) = factorial ((b + 1) + (a + c)) := by
  calc
    _ = binom ((b + 1) + (a + c)) (b + 1) * factorial (b + 1) *
        (binom (a + c) a * factorial a * factorial c) := by
          simp only [factorial]; ac_rfl
    _ = _ := by rw [binom_factorials, binom_factorials]

/-- For `k + 1` and `s + 1` in `1..m`, this is

    ((s+1)/(k+1)) * C(m-(s+1),k)/C(m,k+1) = C(m-(k+1),s)/C(m,s+1)

after clearing positive denominators. Incompatible layer sizes give zero
on both sides. -/
theorem reciprocalLayer (m k s : Nat) (hk : k + 1 ≤ m) (hs : s + 1 ≤ m) :
    (s + 1) * binom (m - (s + 1)) k * binom m (s + 1) =
    (k + 1) * binom (m - (k + 1)) s * binom m (k + 1) := by
  by_cases fits : k + s + 1 ≤ m
  · let c := m - (k + s + 1)
    have ha : m - (s + 1) = k + c := by dsimp [c]; omega
    have hb : m - (k + 1) = s + c := by dsimp [c]; omega
    have hm₁ : (s + 1) + (k + c) = m := by dsimp [c]; omega
    have hm₂ : (k + 1) + (s + c) = m := by dsimp [c]; omega
    have l := layer_scaled k s c
    have r := layer_scaled s k c
    rw [hm₁] at l
    rw [hm₂, Nat.mul_comm (factorial s) (factorial k)] at r
    rw [ha, hb]
    apply Nat.mul_right_cancel (Nat.mul_pos (Nat.mul_pos (factorial_pos k) (factorial_pos s)) (factorial_pos c))
    exact l.trans r.symm
  · rw [binom_above (m - (s + 1)) k (by omega), binom_above (m - (k + 1)) s (by omega)]
    simp

/-- `sumBelow f m` is the sum of `f i` for `0 ≤ i < m`. -/
def sumBelow (f : Nat → Nat) : Nat → Nat
  | 0 => 0
  | n + 1 => sumBelow f n + f n

private theorem sum_congr (f g : Nat → Nat) (n : Nat) (h : ∀ i, i < n → f i = g i) :
    sumBelow f n = sumBelow g n := by
  induction n with
  | zero => rfl
  | succ n ih => rw [sumBelow, sumBelow, ih (fun i hi => h i (by omega)), h n (by omega)]

private theorem sum_add (f g : Nat → Nat) (n : Nat) :
    sumBelow (fun i => f i + g i) n = sumBelow f n + sumBelow g n := by
  induction n with
  | zero => rfl
  | succ n ih => simp only [sumBelow, ih]; omega

/-- Reverse indexing is `i = m - k` for one-based minimum `k`. -/
theorem minimumTotal (m rest : Nat) :
    sumBelow (fun i => binom i rest) m = binom m (rest + 1) := by
  induction m with
  | zero => rfl
  | succ m ih => rw [sumBelow, ih, binom_step, Nat.add_comm]

/-- The unnormalized mass of minimum positions strictly above `cut`.
Both sides vanish when `cut > m`. -/
theorem minimumTail (m cut rest : Nat) :
    sumBelow (fun i => binom i rest) (m - cut) = binom (m - cut) (rest + 1) :=
  minimumTotal (m - cut) rest

/-- Sum over all possible minimum positions of the one-based minimum
times its multiplicity. The subset size is `rest + 1`. -/
theorem minimumMoment (m rest : Nat) :
    sumBelow (fun i => (m - i) * binom i rest) m = binom (m + 1) (rest + 2) := by
  induction m with
  | zero => exact (binom_above 1 (rest + 2) (by omega)).symm
  | succ m ih =>
    have hinc : sumBelow (fun i => (m + 1 - i) * binom i rest) m =
        sumBelow (fun i => (m - i) * binom i rest + binom i rest) m := by
      apply sum_congr
      intro i hi
      rw [show m + 1 - i = (m - i) + 1 by omega, Nat.succ_mul]
    have hadd := sum_add (fun i => (m - i) * binom i rest) (fun i => binom i rest) m
    calc
      _ = sumBelow (fun i => (m + 1 - i) * binom i rest) m + binom m rest := by
            rw [sumBelow, show m.succ - m = 1 by omega, Nat.one_mul]
      _ = (sumBelow (fun i => (m - i) * binom i rest) m +
            sumBelow (fun i => binom i rest) m) + binom m rest := by rw [hinc, hadd]
      _ = (binom (m + 1) (rest + 2) + binom m (rest + 1)) + binom m rest := by
            rw [ih, minimumTotal]
      _ = binom (m + 2) (rest + 2) := by
            rw [binom_step (m + 1) (rest + 1), binom_step m rest]
            ac_rfl

/-- With a nonempty subset space, clearing denominators gives the expected
one-based minimum `(m + 1) / (rest + 2)`. -/
theorem minimumMean (m rest : Nat) :
    sumBelow (fun i => (m - i) * binom i rest) m * (rest + 2) =
    (m + 1) * binom m (rest + 1) := by
  rw [minimumMoment, pointSubset m (rest + 1)]

/-- For a nonempty subset of size `s = rest + 1 ≤ m`, the one-based
minimum has mean at most `m / s`, after clearing denominators. -/
theorem minimumMeanBound (m rest : Nat) (h : rest + 1 ≤ m) :
    sumBelow (fun i => (m - i) * binom i rest) m * (rest + 1) ≤ m * binom m (rest + 1) := by
  have ratio : (m + 1) * (rest + 1) ≤ m * (rest + 2) := by
    rw [Nat.succ_mul m, Nat.mul_succ m (rest + 1)]
    omega
  apply Nat.le_of_mul_le_mul_right (c := rest + 2) _ (by omega)
  calc
    _ = (sumBelow (fun i => (m - i) * binom i rest) m * (rest + 2)) * (rest + 1) := by ac_rfl
    _ = ((m + 1) * (rest + 1)) * binom m (rest + 1) := by rw [minimumMean]; ac_rfl
    _ ≤ (m * (rest + 2)) * binom m (rest + 1) := Nat.mul_le_mul_right _ ratio
    _ = _ := by ac_rfl

section ConditionalExpectations

variable {State Test : Type}

/-- A nonempty uniform finite candidate list with average at most `budget`
has a candidate with score at most `budget`. A common positive denominator
allows any finite collection of nonnegative rational scores. -/
theorem candidateAtMost (xs : List State) (score : State → Nat) (budget : Nat)
    (hne : xs ≠ []) (havg : (xs.map score).sum ≤ xs.length * budget) :
    ∃ x ∈ xs, score x ≤ budget := by
  induction xs with
  | nil => exact False.elim (hne rfl)
  | cons x xs ih =>
    by_cases accept : score x ≤ budget
    · exact ⟨x, by simp, accept⟩
    · rw [List.map_cons, List.sum_cons, List.length_cons, Nat.succ_mul] at havg
      have htail : (xs.map score).sum ≤ xs.length * budget := by omega
      have tails : xs ≠ [] := by
        intro hempty
        subst xs
        simp at havg
        omega
      obtain ⟨y, hy, affordable⟩ := ih tails htail
      exact ⟨y, by simp [hy], affordable⟩

/-- A path stores the chosen child and the comparison of potentials at
every decision. At state depth `r+1`, `children r x` is the list of
continuations and each continuation has `r` decisions left. -/
inductive PotentialPath (children : Nat → State → List State) (potential : Nat → State → Nat) :
    Nat → State → State → Prop
  | terminal (x) : PotentialPath children potential 0 x x
  | choose {r x y z} : y ∈ children r x → potential r y ≤ potential (r + 1) x →
      PotentialPath children potential r y z → PotentialPath children potential (r + 1) x z

/-- Finite conditional expectations yield an admissible path along which
the potential never increases. -/
theorem finiteDescent (children : Nat → State → List State) (potential : Nat → State → Nat)
    (valid : Nat → State → Prop)
    (step : ∀ r x, valid (r + 1) x → children r x ≠ [] ∧
      ((children r x).map (potential r)).sum ≤ (children r x).length * potential (r + 1) x ∧
      ∀ y ∈ children r x, valid r y)
    (rounds : Nat) (start : State) (hstart : valid rounds start) :
    ∃ finish, PotentialPath children potential rounds start finish ∧
      valid 0 finish ∧ potential 0 finish ≤ potential rounds start := by
  induction rounds generalizing start with
  | zero => exact ⟨start, .terminal start, hstart, Nat.le_refl _⟩
  | succ r ih =>
    obtain ⟨nonempty, average, nextValid⟩ := step r start hstart
    obtain ⟨child, admissible, decrease⟩ := candidateAtMost _ _ _ nonempty average
    obtain ⟨finish, path, hfinish, bound⟩ := ih child (nextValid child admissible)
    exact ⟨finish, .choose admissible decrease path, hfinish, Nat.le_trans bound decrease⟩

private theorem member_le_total {a : Nat} (xs : List Nat) (h : a ∈ xs) : a ≤ xs.sum := by
  induction xs with
  | nil => simp at h
  | cons x xs ih =>
    rcases List.mem_cons.mp h with equal | mem
    · subst x; simp
    · have hrest := ih mem
      rw [List.sum_cons]
      omega

/-- At the terminal node every bad mask contributes at least `unit`.
If the initial potential is below `unit`, finite descent supplies a legal
assignment for which all tests in the given finite list are safe. -/
theorem finiteMaskCertificate (children : Nat → State → List State) (potential : Nat → State → Nat)
    (valid : Nat → State → Prop)
    (step : ∀ r x, valid (r + 1) x → children r x ≠ [] ∧
      ((children r x).map (potential r)).sum ≤ (children r x).length * potential (r + 1) x ∧
      ∀ y ∈ children r x, valid r y)
    (tests : List Test) (contribution : State → Test → Nat) (bad : State → Test → Prop)
    (unit rounds : Nat) (start : State) (hstart : valid rounds start) (initial : potential rounds start < unit)
    (terminal : ∀ x, valid 0 x → (tests.map (contribution x)).sum ≤ potential 0 x)
    (detect : ∀ x, valid 0 x → ∀ t ∈ tests, bad x t → unit ≤ contribution x t) :
    ∃ finish, PotentialPath children potential rounds start finish ∧
      valid 0 finish ∧ ∀ t ∈ tests, ¬ bad finish t := by
  obtain ⟨finish, path, hfinish, bound⟩ := finiteDescent children potential valid step rounds start hstart
  refine ⟨finish, path, hfinish, ?_⟩
  intro t ht hbad
  have hlow := detect finish hfinish t ht hbad
  have htotal := terminal finish hfinish
  have hmember := member_le_total (tests.map (contribution finish)) (List.mem_map_of_mem ht)
  omega

end ConditionalExpectations

end PrivateIncidence

#print axioms PrivateIncidence.binom_positive
#print axioms PrivateIncidence.supportMembership
#print axioms PrivateIncidence.supportNodup
#print axioms PrivateIncidence.supportCount
#print axioms PrivateIncidence.uniqueHitCount
#print axioms PrivateIncidence.minimumCount
#print axioms PrivateIncidence.minimumMembership
#print axioms PrivateIncidence.minimumNodup
#print axioms PrivateIncidence.reciprocalLayer
#print axioms PrivateIncidence.minimumTotal
#print axioms PrivateIncidence.minimumTail
#print axioms PrivateIncidence.minimumMoment
#print axioms PrivateIncidence.minimumMean
#print axioms PrivateIncidence.minimumMeanBound
#print axioms PrivateIncidence.candidateAtMost
#print axioms PrivateIncidence.finiteDescent
#print axioms PrivateIncidence.finiteMaskCertificate
