# Coding Standards

These are the Julia programming standards for AcquaCalda. They exist because DEM inner loops are performance critical and the package is meant to stay modular and extensible. Every contribution must follow them.

## Formatting

- All code is formatted with [JuliaFormatter](https://github.com/domluna/JuliaFormatter.jl) using the repository config (`.JuliaFormatter.toml`: SciML style, 4 space indent, margin 92, `always_for_in`).
- Run `julia -e 'using JuliaFormatter; format(".")'` before committing. The CI format workflow fails on unformatted code.
- One concept per file, and the file name matches the main type or function it defines, following the planned `src/` layout in [Internals](internals.md).

## Module structure

- The top level of `src/` files contains only `using`, `include`, `export`, and `const` definitions. All logic lives inside functions: functions are the unit of compilation in Julia, and bare top-level statements are lost optimization.
- Only `const` globals, and they must be immutable (numbers, strings, tuples, `SA[...]`). Never store a mutable container in a global. The compiler assumes `const` values never change; if they do, you get wrong results.

## Types and dispatch

- Every struct field must be concrete. If a field cannot be concrete, make it a type parameter instead. The accepted exception is storage of concrete elements such as `Vector{Particle}`.
- Structs are immutable by default. Use `mutable struct` only for state that genuinely evolves over time (for example `Particle`). If a value can be reconstructed cheaper than mutated, keep it immutable.
- Keep dispatch monomorphized: the `System` container is parametric on the model types so the inner loops dispatch on concrete types. Do not introduce `Any` fields or abstractly typed containers in hot paths.
- Run `@code_warntype` on every exported function and fix any type instability before committing. Where dynamic code is unavoidable, isolate it behind a function barrier so the instability does not propagate into hot loops.
- Additionally run static analyzers on the public API: JET.jl (`JET.test_package(AcquaCalda)` or `@test_opt` on key functions) for type and allocation problems, and AllocCheck.jl for allocation checks in tests.

## Numerical code and hot loops

- Develop in `Float64`. Add a type parameter `{T}` only when there is a working `Float64` codebase and a concrete, tested need (for example `Float32` or GPU arrays). Parametric types multiply the dispatch matrix for zero benefit in the common case.
- Never allocate inside a loop over particles. Use `SVector`, `MVector`, and `SA[...]` from StaticArrays for small fixed-size vectors. Do not call `SVector(...)` or `zeros(3)` inside a loop body; hoist allocations out and reuse buffers stored on `System`.
- Use `@inbounds` only where bounds are provably safe. Correctness first.
- Prefer dot-broadcasting (or `@.`) for element-wise chains so the compiler fuses them into a single pass. For tiny vectors like 3 elements, a plain loop is often faster than broadcast machinery; write the loop.
- Measure with `@allocated` and `@time`, and target zero allocations in the `run!` loop, verified with `@allocations` in tests.

## Functions

- Functions should be pure where possible: same inputs, same outputs, no hidden mutation except on explicitly mutable state passed in (particle force/torque accumulators, `System`).
- Name mutating functions with a trailing `!` (`reset_forces!`, `update!`, `step!`).

## Performance workflow

- Never optimize something you have not profiled. Julia's `@profile` with a viewer (ProfileView.jl, or `@profview`) and BenchmarkTools' `@btime` with proper setup/teardown are the first tools. Optimizing without a profile is the same as gambling.
- Track the performance targets listed in [Internals](internals.md), and add benchmarks to the benchmark suite before claiming or regressing performance.

## Documentation and docstrings

- Every exported type and function gets a docstring; Documenter's `@autodocs` picks them up for the [API Reference](api.md). Docstrings state units and sign conventions (for example, normal force positive means repulsive).
- User-facing documentation lives in `docs/src/`. Keep personal working notes out of the public docs.
- No "note to self" comments in committed code; open an issue instead.

## Testing

- Use the `Test` stdlib with nested `@testset`s. Cover the correctness requirements listed under [Physics](physics.md) (energy and momentum conservation, wall contact duration, tangential history, thermal equilibration, frictional heating, multi-material contacts, extension dispatch, zero allocations, thermal sub-stepping stability).
- Keep tests deterministic: seed the RNG explicitly wherever randomness is used.
- Run the full suite (`Pkg.test()`) across the CI matrix (LTS, current stable, nightly) before merging.

## Dependencies and compat

- Keep dependencies minimal and prefer the standard library. Every direct dependency needs a `[compat]` entry in `Project.toml`; never leave a dependency unbounded.
- Do not commit `Manifest.toml` (it is gitignored): a committed manifest pins dependency versions that break other Julia versions. CI and local setups resolve fresh from `Project.toml`.

## Version control hygiene

- Small, focused commits. Do not commit generated files (manifests, coverage, build output).
- Record user-facing changes in `CHANGELOG.md`. Before 1.0 breaking changes are allowed, but they must be called out there.
