# AcquaCalda.jl (Hot Water)

Thermomechanical Discrete Element Method (DEM), in Julia

---

## Pre-release Notice

AcquaCalda is currently in a early phase
APIs are unstable, core features are missing. I will update the  README as the package matures toward a first stable release.

---

## What is the general goal?

A thermally coupled Discrete Element Method library for granular materials.

- Mechanical contacts (Hertz-Mindlin, linear spring-dashpot and the sort)
- Particle-particle and particle-wall heat conduction
- Frictional heating and energy conservation
- Interface for custom contact models, thermal solvers, and I/O

I am going to try and make it as modular as possible with solvers, rng ect however the main goal is for it to be well-tested, validated and accurate.

See [ROADMAP.md](ROADMAP.md) for the general plan and the [documentation](https://sardiniangale.github.io/AcquaCalda.jl/) for the current state.

---

MIT license
