# Contributing

The project is in an early stage, so the most useful contributions right now are bug reports, validation tests, and documentation fixes. Once it reaches a more stable state I will update this page to be more adequate. This file is more of a placeholder till I write a proper one.

## Workflow

1. Read the [coding standards](docs/src/coding_standards.md) (also published in the documentation under "Coding Standards").
2. Format the code before committing: `julia -e 'using JuliaFormatter; format(".")'` (config in `.JuliaFormatter.toml`). The CI format workflow fails on unformatted code.
3. Run the tests: `julia --project=. -e 'using Pkg; Pkg.test()'`.
4. Build the docs locally: `julia --project=docs docs/make.jl`.

