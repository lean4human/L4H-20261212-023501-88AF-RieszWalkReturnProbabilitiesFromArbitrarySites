import Mathlib

def wishpool_target_prop : Prop :=
  let signedDigitWeight : ℕ → ℤ → ℚ :=
    Nat.rec (motive := fun _ => ℤ → ℚ)
      (fun value => if value = 0 then 1 else 0)
      (fun _ previous value =>
        if value = 0 then 1
        else
          let quotient := value / 4
          let remainder := value % 4
          if remainder = 0 then previous quotient
          else if remainder = 1 then previous quotient / 2
          else if remainder = 3 then previous (quotient + 1) / 2
          else 0)
  let moment : ℤ → ℚ := fun index =>
    if index % 4 = 0 then signedDigitWeight (index.natAbs + 1) (index / 4) else 0
  let seriesSolve : (ℕ → ℚ) → (ℕ → ℚ) → ℕ → ℚ := fun numerator kernel degree =>
    (Nat.rec (motive := fun _ => ℕ → ℚ)
      (fun _ => 0)
      (fun index previous coefficient =>
        if coefficient = index then
          numerator index +
            Finset.sum (Finset.range index) (fun i =>
              kernel (index - i - 1) * previous i)
        else previous coefficient)
      (degree + 1)) degree
  let reducedMoments : ℕ → ℚ := fun degree => moment (4 * ((degree : ℤ) + 1))
  let initialSchur : ℕ → ℚ :=
    seriesSolve reducedMoments (fun degree => -reducedMoments degree)
  let schurStep : (ℕ → ℚ) → ℕ → ℚ := fun coefficients =>
    let first := coefficients 0
    let scale := 1 - first ^ 2
    seriesSolve
      (fun degree => coefficients (degree + 1) / scale)
      (fun degree => first * coefficients (degree + 1) / scale)
  let verblunsky : ℕ → ℚ := fun index =>
    if index % 4 = 3 then
      (Nat.rec (motive := fun _ => ℕ → ℚ) initialSchur
        (fun _ coefficients => schurStep coefficients) (index / 4)) 0
    else 0
  let coin : ℕ → ℂ := fun index => Complex.ofReal ((verblunsky index : ℚ) : ℝ)
  let rho : ℕ → ℂ := fun index =>
    Complex.ofReal (Real.sqrt (1 - ((verblunsky index : ℚ) : ℝ) ^ 2))
  let state : ℕ → ℂ → ℂ → ℕ → ℕ → ℂ × ℂ := fun start left right time =>
    Nat.rec (motive := fun _ => ℕ → ℂ × ℂ)
      (fun site => if site = start then (left, right) else (0, 0))
      (fun _ previous site =>
        let nextLeft :=
          if site = 0 then (previous 0).2
          else
            rho (2 * site - 1) * (previous (site - 1)).1 -
              coin (2 * site - 1) * (previous site).2
        let nextRight :=
          coin (2 * site + 1) * (previous site).1 +
            rho (2 * site + 1) * (previous (site + 1)).2
        (nextLeft, nextRight))
      time
  let exponent : ℕ → ℤ := fun j =>
    if j % 2 = 0 then -((j / 2 : ℕ) : ℤ) else ((j / 2 : ℕ) : ℤ) + 1
  let gramEntry : ℕ → ℕ → ℚ := fun i j => moment (exponent i - exponent j)
  let gramDet : ℕ → ℚ := fun j =>
    Matrix.det (fun (row col : Fin j) => gramEntry row.val col.val)
  let replacedColumnDet : (j : ℕ) → Fin (j + 1) → ℚ := fun j u =>
    Matrix.det (fun (row col : Fin (j + 1)) =>
      if col = u then (if row.val = j then 1 else 0) else gramEntry row.val col.val)
  let numerator : ℕ → ℕ → ℕ → ℚ := fun time j k =>
    Finset.sum (Finset.univ : Finset (Fin (j + 1))) (fun u =>
      Finset.sum (Finset.univ : Finset (Fin (k + 1))) (fun v =>
        replacedColumnDet j u * replacedColumnDet k v *
          moment ((time : ℤ) + exponent u.val - exponent v.val)))
  let transitionSquare : ℕ → ℕ → ℕ → ℚ := fun time j k =>
    (numerator time j k) ^ 2 /
      (gramDet j * gramDet (j + 1) * gramDet k * gramDet (k + 1))
  let returnFactor : ℕ → ℕ → ℕ → ℚ := fun site time k =>
    transitionSquare time (2 * site) k + transitionSquare time (2 * site + 1) k
  (∀ j : ℕ, 0 < gramDet j) ∧
  ∀ (site time : ℕ) (left right : ℂ),
    Complex.normSq left + Complex.normSq right = 1 →
    let atStart := state site left right time site
    Complex.normSq atStart.1 + Complex.normSq atStart.2 =
      Complex.normSq left * (returnFactor site time (2 * site) : ℝ) +
        Complex.normSq right * (returnFactor site time (2 * site + 1) : ℝ)
