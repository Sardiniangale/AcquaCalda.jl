using AcquaCalda
using StaticArrays
using Test

function make_material(;
        density = 2500.0,
        youngs_modulus = 1e7,
        poisson_ratio = 0.25,
        friction_coefficient = 0.5,
        specific_heat = 800.0,
        conductivity = 2.0
)
    return Material(;
        density = density,
        youngs_modulus = youngs_modulus,
        poisson_ratio = poisson_ratio,
        friction_coefficient = friction_coefficient,
        specific_heat = specific_heat,
        conductivity = conductivity
    )
end

function make_particle(material; id = 1, radius = 0.01,
        position = SA[0.0, 0.0, 0.0], velocity = SA[0.0, 0.0, 0.0], temperature = 300.0)
    return Particle(;
        id = id,
        material = material,
        radius = radius,
        position = position,
        velocity = velocity,
        temperature = temperature
    )
end

function make_wall(material; normal = SA[0.0, 0.0, 1.0],
        point = SA[0.0, 0.0, 0.0])
    return Wall(; normal = normal, point = point, material = material)
end

@testset "AcquaCalda.jl" begin
    @testset "Material" begin
        material = make_material()
        @test material.density === 2500.0
        @test material.youngs_modulus === 1e7
        @test material.poisson_ratio === 0.25
        @test material.friction_coefficient === 0.5
        @test material.specific_heat === 800.0
        @test material.conductivity === 2.0
        @test make_material(conductivity = 0.0).conductivity === 0.0
        @test make_material(friction_coefficient = 0.0).friction_coefficient === 0.0

        @test_throws ArgumentError make_material(density = 0.0)
        @test_throws ArgumentError make_material(density = Inf)
        @test_throws ArgumentError make_material(youngs_modulus = 0.0)
        @test_throws ArgumentError make_material(poisson_ratio = -1.0)
        @test_throws ArgumentError make_material(poisson_ratio = 0.5)
        @test_throws ArgumentError make_material(friction_coefficient = -0.1)
        @test_throws ArgumentError make_material(specific_heat = 0.0)
        @test_throws ArgumentError make_material(conductivity = -1.0)
    end

    @testset "Particle and Wall construction" begin
        material = make_material()
        particle = Particle(
            id = 1,
            material = material,
            radius = 0.01,
            position = [0, 0, 0],
            velocity = [0, 0, 0],
            temperature = 300
        )

        expected_mass = (4 / 3) * pi * material.density * particle.radius^3
        @test particle.material === material
        @test particle.mass ≈ expected_mass
        @test particle.moment_of_inertia ≈ (2 / 5) * expected_mass * particle.radius^2
        @test particle.heat_capacity ≈ expected_mass * material.specific_heat
        @test particle.position == SA[0.0, 0.0, 0.0]
        @test particle.velocity == SA[0.0, 0.0, 0.0]
        @test particle.angular_velocity == SA[0.0, 0.0, 0.0]
        @test particle.force == SA[0.0, 0.0, 0.0]
        @test particle.torque == SA[0.0, 0.0, 0.0]
        @test particle.temperature === 300.0

        @test_throws ArgumentError make_particle(material, radius = 0.0)
        @test_throws ArgumentError make_particle(material, radius = Inf)

        wall = Wall(
            normal = [0, 0, 1],
            point = [0, 0, 0],
            material = material
        )
        @test wall.normal == SA[0.0, 0.0, 1.0]
        @test wall.point == SA[0.0, 0.0, 0.0]
        @test wall.material === material
    end

    @testset "Hertz-Mindlin material mixing" begin
        material_i = make_material(youngs_modulus = 1e7, poisson_ratio = 0.2)
        material_j = make_material(youngs_modulus = 3e7, poisson_ratio = 0.3)
        particle_i = make_particle(material_i, id = 1, radius = 0.01)
        particle_j = make_particle(material_j, id = 2, radius = 0.02)
        wall = make_wall(material_j)
        model = HertzMindlin(restitution = 1.0)
        overlap = 1e-4

        expected_e_star = 1 /
                          ((1 - material_i.poisson_ratio^2) / material_i.youngs_modulus +
                           (1 - material_j.poisson_ratio^2) / material_j.youngs_modulus)
        expected_r_star = particle_i.radius * particle_j.radius /
                          (particle_i.radius + particle_j.radius)
        expected_force = (4 / 3) * expected_e_star * sqrt(expected_r_star) *
                         overlap^(3 / 2)
        @test AcquaCalda.normal_force(
            model, particle_i, particle_j, particle_j, overlap, 0.0) ≈ expected_force

        expected_wall_force = (4 / 3) * expected_e_star * sqrt(particle_i.radius) *
                              overlap^(3 / 2)
        @test AcquaCalda.normal_force(
            model, particle_i, nothing, wall, overlap, 0.0) ≈ expected_wall_force
    end

    @testset "minimum friction mixing" begin
        material_i = make_material(friction_coefficient = 0.8)
        material_j = make_material(friction_coefficient = 0.2)
        particle_i = make_particle(material_i, id = 1)
        particle_j = make_particle(material_j, id = 2)
        wall = make_wall(material_j)
        overlap = 1e-4
        normal = SA[0.0, 0.0, 1.0]
        point = SA[0.0, 0.0, 0.0]

        for model in (LinearSpringDashpot(), HertzMindlin(restitution = 1.0)),
            (particle_j_arg, body_j_data) in ((particle_j, particle_j), (nothing, wall))

            contact = Contact(
                1,
                particle_j_arg === nothing ? -1 : 2,
                overlap,
                normal,
                point,
                point,
                SA[1.0, 0.0, 0.0]
            )
            normal_force_value = AcquaCalda.normal_force(
                model, particle_i, particle_j_arg, body_j_data, overlap, 0.0)
            tangential_force_value = AcquaCalda.tangential_force(
                model, particle_i, particle_j_arg, body_j_data, contact, 0.0)
            expected_magnitude = -min(material_i.friction_coefficient,
                material_j.friction_coefficient) * abs(normal_force_value)

            @test tangential_force_value ≈ SA[expected_magnitude, 0.0, 0.0]
        end
    end

    @testset "Fourier material conductivity" begin
        material_i = make_material(conductivity = 1.0)
        material_j = make_material(conductivity = 4.0)
        particle_i = make_particle(material_i, id = 1, radius = 0.01, temperature = 400.0)
        particle_j = make_particle(material_j, id = 2, radius = 0.02, temperature = 300.0)
        wall = make_wall(material_j)
        overlap = 1e-4
        dt = 1e-5
        point = SA[0.0, 0.0, 0.0]
        contact = Contact(1, 2, overlap, SA[0.0, 0.0, 1.0], point, point, point)

        heat = AcquaCalda.heat_flux(
            FourierContact(), particle_i, particle_j, particle_j, contact, dt)
        expected_r_star = particle_i.radius * particle_j.radius /
                          (particle_i.radius + particle_j.radius)
        expected_conductivity = 2 * material_i.conductivity * material_j.conductivity /
                                (material_i.conductivity + material_j.conductivity)
        expected_heat = expected_conductivity * pi * expected_r_star * overlap *
                        (particle_i.temperature - particle_j.temperature) * dt /
                        (particle_i.radius + particle_j.radius) * 2
        @test heat ≈ expected_heat
        @test heat > 0.0
        @test AcquaCalda.heat_flux(
            FourierContact(), particle_i, nothing, wall, contact, dt) == 0.0

        insulating_i = make_particle(make_material(conductivity = 0.0), id = 1)
        insulating_j = make_particle(make_material(conductivity = 0.0), id = 2)
        @test AcquaCalda.heat_flux(FourierContact(), insulating_i, insulating_j,
            insulating_j, contact, dt) == 0.0
    end

    @testset "wall contact material lookup" begin
        material_i = make_material(youngs_modulus = 1e7, poisson_ratio = 0.25)
        wall_material = make_material(youngs_modulus = 4e7, poisson_ratio = 0.2)
        particle = make_particle(material_i, radius = 0.01,
            position = SA[0.0, 0.0, 0.005])
        wall = make_wall(wall_material)
        system = System(
            [particle],
            [wall],
            Contact[],
            HertzMindlin(restitution = 1.0),
            FourierContact(),
            VelocityVerlet(),
            BruteForce(),
            0.0,
            1e-5,
            0.0
        )

        AcquaCalda.update!(system, system.neighbor_search)
        @test length(system.contacts) == 1
        contact = system.contacts[1]
        @test contact.j == -1

        reset_forces!(system.particles)
        compute_forces!(system)
        expected_e_star = 1 /
                          ((1 - material_i.poisson_ratio^2) / material_i.youngs_modulus +
                           (1 - wall_material.poisson_ratio^2) /
                           wall_material.youngs_modulus)
        expected_force = (4 / 3) * expected_e_star * sqrt(particle.radius) *
                         contact.overlap^(3 / 2)
        @test particle.force ≈ SA[0.0, 0.0, expected_force]
    end

    @testset "run!" begin
        material = make_material()
        particle = make_particle(material, position = SA[0.0, 0.0, 1.0])
        wall = make_wall(material)
        system = System(
            [particle],
            [wall],
            Contact[],
            LinearSpringDashpot(),
            FourierContact(),
            VelocityVerlet(),
            BruteForce(),
            9.81,
            1e-5,
            0.0
        )

        run!(system, t_end = 0.001)
        @test system.time >= 0.001
        @test particle.position[3] < 1.0
    end
end
