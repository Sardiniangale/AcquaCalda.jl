# core domain types, particle, wall, contact, system

using StaticArrays

# Convert array-like three-vectors to static Float64 vectors.
_svector3(value) = SVector{3, Float64}(Tuple(value))

"""
    Particle(; id, material, radius, temperature, position, velocity, angular_velocity)

A spherical particle with material-derived mass, moment of inertia, and heat capacity.
`position`, `velocity`, and `angular_velocity` default to zero. Force and torque
accumulators start at zero. The moment of inertia assumes a solid sphere.
"""
mutable struct Particle
    id::Int
    material::Material
    radius::Float64
    mass::Float64
    moment_of_inertia::Float64
    position::SVector{3, Float64}
    velocity::SVector{3, Float64}
    angular_velocity::SVector{3, Float64}
    force::SVector{3, Float64}
    torque::SVector{3, Float64}
    temperature::Float64
    heat_capacity::Float64

    # Validate state and derive material-based properties.
    function Particle(id::Int, material::Material, radius::Float64,
            position::SVector{3, Float64}, velocity::SVector{3, Float64},
            angular_velocity::SVector{3, Float64}, temperature::Float64)
        isfinite(radius) && radius > 0.0 ||
            throw(ArgumentError("radius must be finite and positive"))
        isfinite(temperature) || throw(ArgumentError("temperature must be finite"))

        mass = (4 / 3) * pi * material.density * radius^3
        moment_of_inertia = (2 / 5) * mass * radius^2
        heat_capacity = mass * material.specific_heat

        return new(id, material, radius, mass, moment_of_inertia, position, velocity,
            angular_velocity, SA[0.0, 0.0, 0.0], SA[0.0, 0.0, 0.0], temperature,
            heat_capacity)
    end
end

# Convert keyword inputs and call the inner constructor.
function Particle(; id::Integer, material::Material, radius::Real, temperature::Real,
        position = SA[0.0, 0.0, 0.0], velocity = SA[0.0, 0.0, 0.0],
        angular_velocity = SA[0.0, 0.0, 0.0])
    return Particle(Int(id), material, Float64(radius), _svector3(position),
        _svector3(velocity), _svector3(angular_velocity), Float64(temperature))
end

"""
    Wall(; normal, point, material)

An infinite plane with material properties. `normal` is the outward unit normal and
`point` is any point on the plane.
"""
struct Wall
    normal::SVector{3, Float64}
    point::SVector{3, Float64}
    material::Material
end

# Convert plane vectors and attach the wall material.
function Wall(; normal, point, material::Material)
    return Wall(_svector3(normal), _svector3(point), material)
end

# A detected overlap. Positive j is a particle index; for walls, j = -wall_index.
mutable struct Contact
    i::Int
    j::Int
    overlap::Float64
    normal::SVector{3, Float64}
    contact_point::SVector{3, Float64}
    branch_i::SVector{3, Float64}
    tangential_displacement::SVector{3, Float64}
end

# the simulation container
mutable struct System{CM <: AbstractContactModel, TM <: AbstractThermalModel,
    I <: AbstractIntegrator, NS <: AbstractNeighborSearch}
    particles::Vector{Particle}
    walls::Vector{Wall}
    contacts::Vector{Contact}
    contact_model::CM
    thermal_model::TM
    integrator::I
    neighbor_search::NS
    gravity::Float64
    dt::Float64
    time::Float64
end
