# Extensions

## Custom models

Extend AcquaCalda by subtyping one of the abstract interfaces listed in [Internals](internals.md) and implementing its documented methods. The `System` container is parametric, so a custom model dispatches concretely in the inner loops:

```julia
struct MyCohesiveModel <: AcquaCalda.AbstractContactModel
    cohesion::Float64
end
function AcquaCalda.normal_force(
    m::MyCohesiveModel, p1, p2, p2_data, overlap, overlap_dot
)
    # cohesive force law
end
sys = System(...; contact_model=MyCohesiveModel(1e6))
```

For particle-particle contacts, `p2` and `p2_data` both reference the second particle.
For particle-wall contacts, `p2` is `nothing` and `p2_data` is the `Wall`.

## RNG options

StableRNGs.jl
RandomNumbers.jl and using PCG
some others I need to add


## Visualization options

This is for the setup of the workflow and development. This will be added/finished over time



## GPU options and operations

This is for the setup of the workflow and development. This will be added/finished over time
