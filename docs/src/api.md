# API Reference

## Usage

Construction:

```julia
material = Material(density=2500, youngs_modulus=1e7, poisson_ratio=0.25,
                    friction_coefficient=0.5, specific_heat=800, conductivity=2.0)
p = Particle(id=1, material=material, radius=0.01,
             position=[0,0,0], velocity=[0,0,0], temperature=300)
floor = Wall(normal=[0,0,1], point=[0,0,0], material=material)
sys = System(particles=[p], boundaries=[floor],
             contact_model=HertzMindlin(),
             thermal_model=FourierContact(),
             integrator=VelocityVerlet(),
             neighbor_search=CellList(bounds),
             thermal_integrator=ForwardEulerThermal(),
             body_force=Gravity([0,0,-9.81]),
             dt=1e-6)
run!(sys, 1.0; callback = every(100) do s
    println("t = ", s.time, " T = ", s.particles[1].temperature)
end)
```

Accessing state:

```julia
sys.particles[i].position, sys.particles[i].temperature, etc.
sys.contacts gives the current time step's contacts (read-only).
```

## Autodocs

```@autodocs
Modules = [AcquaCalda]
Order = [:type, :function]
```
