# contact model interface , every force law subtypes this

abstract type AbstractContactModel end

"""
    normal_force(model, p_i, p_j, p_j_data, overlap, overlap_dot) -> Float64

Return the scalar normal force magnitude (positive = repulsive). For particle-particle
contacts, `p_j` and `p_j_data` are the second particle. For particle-wall contacts,
`p_j` is `nothing` and `p_j_data` is the wall.
"""
function normal_force(model::AbstractContactModel, p_i, p_j, p_j_data,
        overlap::Float64, overlap_dot::Float64)
    error("normal_force not implemented for $(typeof(model))")
end

"""
    tangential_force(model, p_i, p_j, p_j_data, contact, dt) -> SVector{3,Float64}

Return the tangential force vector at the contact. The default is zero (frictionless).
Body arguments follow the same convention as `normal_force`.
"""
function tangential_force(model::AbstractContactModel, p_i, p_j, p_j_data,
        contact, dt::Float64)
    return SA[0.0, 0.0, 0.0]
end
