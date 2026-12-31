"""
    Material(; density, youngs_modulus, poisson_ratio, friction_coefficient,
        specific_heat, conductivity)

Material properties shared by particles and walls.

# Fields
- `density`: density in kg/m^3, finite and positive.
- `youngs_modulus`: Young's modulus in Pa, finite and positive.
- `poisson_ratio`: dimensionless Poisson ratio, strictly between -1 and 0.5.
- `friction_coefficient`: dimensionless Coulomb friction coefficient, finite and nonnegative.
- `specific_heat`: specific heat in J/(kg K), finite and positive.
- `conductivity`: thermal conductivity in W/(m K), finite and nonnegative.
"""
struct Material
    density::Float64
    youngs_modulus::Float64
    poisson_ratio::Float64
    friction_coefficient::Float64
    specific_heat::Float64
    conductivity::Float64

    # Validate and store the concrete material fields.
    function Material(density::Float64, youngs_modulus::Float64,
            poisson_ratio::Float64, friction_coefficient::Float64,
            specific_heat::Float64, conductivity::Float64)
        all(isfinite,
            (density, youngs_modulus, poisson_ratio,
                friction_coefficient, specific_heat, conductivity)) ||
            throw(ArgumentError("material properties must be finite"))
        density > 0.0 || throw(ArgumentError("density must be positive"))
        youngs_modulus > 0.0 ||
            throw(ArgumentError("youngs_modulus must be positive"))
        -1.0 < poisson_ratio < 0.5 ||
            throw(ArgumentError("poisson_ratio must be between -1 and 0.5"))
        friction_coefficient >= 0.0 ||
            throw(ArgumentError("friction_coefficient must be nonnegative"))
        specific_heat > 0.0 ||
            throw(ArgumentError("specific_heat must be positive"))
        conductivity >= 0.0 ||
            throw(ArgumentError("conductivity must be nonnegative"))

        return new(density, youngs_modulus, poisson_ratio,
            friction_coefficient, specific_heat, conductivity)
    end
end

# Convert keyword inputs to Float64 before construction.
function Material(; density::Real, youngs_modulus::Real, poisson_ratio::Real,
        friction_coefficient::Real, specific_heat::Real, conductivity::Real)
    return Material(Float64(density), Float64(youngs_modulus),
        Float64(poisson_ratio), Float64(friction_coefficient),
        Float64(specific_heat), Float64(conductivity))
end

# Use the smaller friction coefficient for mixed contacts.
function _effective_friction(m_i::Material, m_j::Material)
    min(m_i.friction_coefficient, m_j.friction_coefficient)
end

# Return harmonic-mean conductivity, including the insulating case.
function _effective_conductivity(m_i::Material, m_j::Material)
    conductivity_sum = m_i.conductivity + m_j.conductivity
    if conductivity_sum == 0.0
        return 0.0
    end
    return 2 * m_i.conductivity * m_j.conductivity / conductivity_sum
end
