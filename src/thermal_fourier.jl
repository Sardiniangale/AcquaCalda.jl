# fourier conduction across contact area, default thermal model

"""
    FourierContact()

Steady-state conduction across a circular contact area using material conductivities.
"""
struct FourierContact <: AbstractThermalModel end

"""
    heat_flux(::FourierContact, p_i, p_j, p_j_data, contact, dt) -> Float64

Return heat transferred this timestep in J. Positive heat flows from `p_i` to the
second body. Particle-wall heat transfer remains zero until walls have a temperature.
"""
function heat_flux(::FourierContact, p_i, p_j, p_j_data, contact, dt::Float64)
    # contact radius from overlap and particle radii
    r_star = if p_j === nothing
        p_i.radius
    else
        p_i.radius * p_j.radius / (p_i.radius + p_j.radius)
    end
    contact_radius = sqrt(r_star * contact.overlap)
    contact_area = pi * contact_radius^2

    # effective conductivity (series resistance)
    k_eff = _effective_conductivity(p_i.material, p_j_data.material)

    delta_t = p_j === nothing ? 0.0 : p_i.temperature - p_j.temperature
    return k_eff * contact_area * delta_t * dt /
           (p_i.radius + (p_j === nothing ? 0.0 : p_j.radius)) * 2
end
