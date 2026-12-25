# Physics

This is where I get to have fun

## Discrete Element Method


## Thermal Coupling


## Validation

Correctness requirements for the test suite:

- Energy conserved for elastic collision: two-particle head-on collision, KE before equals KE after.
- Momentum conserved: two-particle off-center collision.
- Particle-wall collision time: drop particle on wall, contact duration matches sqrt(2h/g).
- Tangential displacement accumulation: sliding test verifies persistent history.
- Thermal equilibration: two particles at different temperatures converge to weighted average.
- Frictional heat equals mechanical work: sliding along wall, mechanical energy loss equals thermal energy gain.
- Multi-material contacts: test with different materials.
- Extension interface: custom AbstractContactModel is dispatched correctly.
- No allocations in run! loop: @allocations = 0 for a 100-particle system over 1000 steps.
- Thermal sub-stepping stability: large thermal conductivity does not cause instability.
