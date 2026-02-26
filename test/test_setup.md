# Test setup: supervisor preference over students

This document describes the test scenario used in `runtests.jl` to verify that supervisors' explicit preferences over students are applied correctly.

## Participants

**6 students, 3 supervisors, capacity K=2 each.**

Fields and subfields:
- `"applied_micro"`: `["industrial_organisation", "development", "urban_economics"]`
- `"econometrics"`: `["causal_inference", "time_series", "machine_learning"]`

### Students

| Name  | field         | subfields (ordered)                                           | supervisors (ranked)        |
|-------|---------------|---------------------------------------------------------------|-----------------------------|
| Alice | econometrics  | ["time_series", "causal_inference", "machine_learning"]       | ["Sup_C", "Sup_B", "Sup_A"] |
| Bob   | applied_micro | ["development", "urban_economics", "industrial_organisation"] | ["Sup_C", "Sup_A", "Sup_B"] |
| Carol | applied_micro | ["urban_economics", "development", "industrial_organisation"] | ["Sup_C", "Sup_A", "Sup_B"] |
| David | applied_micro | ["industrial_organisation", "development", "urban_economics"] | ["Sup_A", "Sup_C", "Sup_B"] |
| Eve   | econometrics  | ["causal_inference", "time_series", "machine_learning"]       | ["Sup_B", "Sup_C", "Sup_A"] |
| Frank | econometrics  | ["time_series", "machine_learning", "causal_inference"]       | ["Sup_B", "Sup_A", "Sup_C"] |

### Supervisors

| Name  | field         | subfields (ordered)                                           |
|-------|---------------|---------------------------------------------------------------|
| Sup_A | applied_micro | ["industrial_organisation", "development", "urban_economics"] |
| Sup_B | econometrics  | ["causal_inference", "time_series", "machine_learning"]       |
| Sup_C | applied_micro | ["development", "urban_economics", "industrial_organisation"] |

---

## Test 1: "Supervisor explicit preference over a student"

Sup_C has `students=["Alice"]`. Alice's econometrics subfields are a poor match for Sup_C (applied micro), but the explicit preference takes priority.

**Iteration 1 — all apply to first choice:**
- Sup_A ← [David], Sup_B ← [Eve, Frank], Sup_C ← [Alice, Bob, Carol]

**Rejections (Sup_C, K=2):**
- Alice: explicit rank 1 → kept
- Bob: `subfields[1]="development"` = Sup_C rank 1 → kept
- Carol: `subfields[1]="urban_economics"` = Sup_C rank 2 → **rejected**

**Iteration 2:** Carol applies to Sup_A. Sup_A: [David, Carol] ≤ K=2, no rejection.

**Iteration 3:** No unmatched students → terminate.

**Expected outcome:**
```
Alice → Sup_C,  Bob → Sup_C
Carol → Sup_A,  David → Sup_A
Eve   → Sup_B,  Frank → Sup_B
```

---

## Test 2: "Counterfactual — no explicit preference"

Sup_C has `students=[]`. Without the explicit preference, Sup_C compares students purely by subfield compatibility.

**Iteration 1 — same applications.**

**Rejections (Sup_C, K=2, no explicit students):**
- Bob: `subfields[1]="development"` = Sup_C rank 1 → kept
- Carol: `subfields[1]="urban_economics"` = Sup_C rank 2 → kept
- Alice: `subfields[1]="time_series"` → not in Sup_C's list (Inf) → **rejected**

**Iteration 2:** Alice applies to Sup_B. Sup_B ← [Eve, Frank, Alice].

**Rejections (Sup_B, K=2):**
- Eve: `subfields[1]="causal_inference"` = Sup_B rank 1 → kept
- Alice: `subfields[1]="time_series"` (rank 2), then `subfields[2]="causal_inference"` (rank 1) → beats Frank
- Frank: `subfields[1]="time_series"` (rank 2), then `subfields[2]="machine_learning"` (rank 3) → **rejected**

**Iteration 3:** Frank applies to Sup_A. Sup_A: [David, Frank] ≤ K=2, no rejection.

**Iteration 4:** All matched → terminate.

**Expected outcome:**
```
Alice → Sup_B,  Bob → Sup_C
Carol → Sup_C,  David → Sup_A
Eve   → Sup_B,  Frank → Sup_A
```
