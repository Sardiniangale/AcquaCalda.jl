# AcquaCalda.jl Roadmap

Phases are ordered by dependency, not by schedule, and carry no dates. This file is only updated when the scope or the phase structure changes; for the current implementation status, see the [documentation](https://sardiniangale.github.io/AcquaCalda.jl/) and the [CHANGELOG](CHANGELOG.md).

## Scope

In scope:

- Particles and boundaries: spherical particles with translational and rotational state; infinite plane walls today, general boundaries (`AbstractBoundary`) planned.
- Contact mechanics: linear spring-dashpot and Hertz-Mindlin models with Coulomb friction and persistent tangential history; user-defined models through `AbstractContactModel`.
- Neighbor search: `BruteForce` as the O(N^2) reference, `CellList` as the O(N) production search.
- Time integration: velocity Verlet, pluggable through `AbstractIntegrator`.
- Thermal coupling: heat conduction across contacts (`FourierContact`), thermal time integration with automatic sub-stepping, frictional heating, and energy tracking.
- Simulation infrastructure: a parametric `System` container (no dynamic dispatch in inner loops), callbacks, body forces, checkpointing/I/O, a validation test suite, and benchmarks.
- Long term: polydisperse-aware cell lists, optional StructArrays particle storage, GPU kernels, visualization and RNG integrations.

Anything that isn't listed above is considered out of scope and may be used later on, e.g. FEM/mesh coupling, fluids, non-spherical particles, and multi-node (MPI) parallelism.

## Phases and general guidelines for implementation

### Phase 0: Foundation and repository hygiene

- Clean scaffolding (pretty self explanatory)
- Documentation organized: every section reachable from the index, internal notes distributed into the proper pages (Main focus for now, including theory for my notes)
- CI green: tests, format check, docs build.

### Phase 1: Mechanical core

Align `src/` with the target design described in the Internals documentation page:

- `Material`, typed body IDs, `AbstractBoundary`, persistent contact history, and a parametric `System` with body force, thermal integrator, and energy fields.
- `CellList` neighbor search that matches `BruteForce` results.
- Velocity Verlet correctness.

Done when: the mechanical correctness tests pass (energy and momentum conservation, wall contact duration, tangential displacement history), `CellList` and `BruteForce` produce identical contact lists, and the `run!` loop allocates zero bytes (checked with `@allocations`).

### Phase 2: Thermal coupling

- Thermal integrators: forward Euler with automatic sub-stepping, implicit midpoint.
- Validated `FourierContact` conduction, frictional heating, thermal energy in the energy tracker.

Done when: two-body thermal equilibration converges to the weighted average temperature, sliding friction converts mechanical work into heat at the expected rate, and large conductivity does not destabilize the explicit integrator.

### Phase 3: Validation and performance

- The full correctness suite from the Physics/Validation page, run in CI.
- A real benchmark suite, with the benchmark workflow re-added together with a `benchmark/` directory.
- Performance targets: 10^4 particles with a real-time factor below 1 on one CPU core; 10^5 below 10; no dynamic dispatch in inner loops.

Done when: the validation is ok across the CI matrix and benchmark results are tracked over time.

### Phase 4: Usability

- Quick start page and runnable examples.
- I/O: checkpointing, restart, and output writers.
- Callback API polish and extension examples in the docs.

Done when: a colleague is able to install the package and run an example from the Quick Start page without reading the source for context.

### Phase 5: Scale, ecosystem, and RC for 1.0

- Polydisperse-aware cell list performance, optional StructArrays particle storage.
- GPU kernels, visualization integration, RNG handling.
- General Registry registration and a stable 1.0 API with complete documentation and citation.

Done when: the package is registered, the API is stable, and the documentation covers every public name clearly.
