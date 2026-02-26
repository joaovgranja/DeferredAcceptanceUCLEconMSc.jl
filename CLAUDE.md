# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

A Julia package implementing the Deferred Acceptance algorithm to match UCL Economics MSc students to supervisors. The only dependency is `Random` (stdlib).

## Commands

Run tests:
```julia
julia --project=. -e "using Pkg; Pkg.test()"
```

Start a Julia REPL with the package loaded:
```julia
julia --project=.
```

Then inside the REPL:
```julia
using DeferredAcceptanceUCLEconMSc
```

## Architecture

The main exported function is `deferred_acceptance(dict_student_preferences, dict_supervisor_preferences, dict_supervisor_loads)`, defined in `src/da.jl`. It returns `dict_student_states::Dict{String, StudentState}` with each student's final provisional match.

**File structure within `src/`:**

- `DeferredAcceptanceUCLEconMSc.jl` — module entry point; includes `types.jl` and `da.jl`
- `types.jl` — defines the three core structs: `StudentPreference`, `StudentState`, `SupervisorPreference`
- `da.jl` — main algorithm loop (`deferred_acceptance` + `da_iteration!`); includes the three helper files below
- `compare.jl` — lexicographic comparison of counterparts by subfield preference order; used by both sides
- `student_behaviour.jl` — student application logic (`apply!`, `applications!`)
- `supervisor_behaviour.jl` — supervisor rejection logic (`reject!`, `rejections!`)

**Algorithm flow per iteration:**

1. **Applications** (`student_behaviour.jl`): Each unmatched student applies to their next candidate.
   - Phase 1: Apply to explicitly ranked supervisors in order (`StudentPreference.supervisors`).
   - Phase 2 (after exhausting ranked list): Apply to remaining supervisors with capacity, sorted by subfield compatibility, with random tie-breaking via `shuffle!`.
2. **Rejections** (`supervisor_behaviour.jl`): Each supervisor sorts all current applicants by subfield compatibility and rejects those beyond their capacity (`dict_supervisor_loads`).

**Preference/comparison model (`compare.jl`):**

Both students and supervisors have a `subfields::Vector{String}` (ordered preference list) and a `field::String`. The `compare` function ranks counterparts lexicographically: it iterates through the counterpart's subfields in order, using the evaluator's `subfields` list to determine rank. A subfield not in the list gets rank `Inf` (least preferred).

## Workflow

- Commit messages should be brief and should not include coauthorship statements.

## Style

- Blocks of code should be preceded by comments of the form
```
# ============ #
# Comment here #
# ============ #
Note that the number of characters in the three lines are identical.
The comment should briefly explain what the following code block does.
```