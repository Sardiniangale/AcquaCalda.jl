# Contributing

Thanks for your interest in AcquaCalda.jl. The project is in an early stage, so the most useful contributions right now are bug reports, validation tests, and documentation fixes.

## Workflow

1. Read the [coding standards](docs/src/coding_standards.md) (also published in the documentation under "Coding Standards").
2. Format the code before committing: `julia -e 'using JuliaFormatter; format(".")'` (config in `.JuliaFormatter.toml`). The CI format workflow fails on unformatted code.
3. Run the tests: `julia --project=. -e 'using Pkg; Pkg.test()'`.
4. Build the docs locally: `julia --project=docs docs/make.jl`.

## Rules of thumb

- Follow the coding standards page: type-stable exported functions, concrete struct fields, no allocations in the `run!` loop, `Float64` first, profile before optimizing.
- Add tests for every bug fix or feature, and keep them deterministic (seed the RNG).
- Record user-facing changes in `CHANGELOG.md`.
- Do not commit `Manifest.toml` or other generated files; they are gitignored.

Issues and pull requests are welcome on GitHub.
