# thermal model interface

abstract type AbstractThermalModel end

"""
    heat_flux(model, p_i, p_j, p_j_data, contact, dt) -> Float64

Return the heat energy transferred across the contact this timestep in J. Positive
heat flows from `p_i` to the second body. For particle-wall contacts, `p_j` is
`nothing` and `p_j_data` is the wall.
"""
function heat_flux(model::AbstractThermalModel, p_i, p_j, p_j_data,
        contact, dt::Float64)
    error("heat_flux not implemented for $(typeof(model))")
end
