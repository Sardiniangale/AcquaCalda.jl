# linear spring-dashpot contact model

"""
    LinearSpringDashpot(; kn=1e5, kt=1e4, gamma_n=1e3)

Linear spring-dashpot contact with material-based Coulomb friction.
"""
struct LinearSpringDashpot{T <: Float64} <: AbstractContactModel
    kn::T
    kt::T
    gamma_n::T
end

# Store the spring and damping coefficients as Float64 values.
function LinearSpringDashpot(; kn = 1e5, kt = 1e4, gamma_n = 1e3)
    return LinearSpringDashpot(Float64(kn), Float64(kt), Float64(gamma_n))
end

# Compute the linear spring-dashpot normal force.
function normal_force(model::LinearSpringDashpot, p_i, p_j, p_j_data,
        overlap::Float64, overlap_dot::Float64)
    return model.kn * overlap + model.gamma_n * overlap_dot
end

# Update slip and apply material-based Coulomb friction.
function tangential_force(model::LinearSpringDashpot, p_i, p_j, p_j_data,
        contact, dt::Float64)
    kt = model.kt
    delta_t = contact.tangential_displacement

    # relative tangential velocity at contact
    v_rel = p_i.velocity - (p_j === nothing ? SA[0.0, 0.0, 0.0] : p_j.velocity)
    v_t = v_rel - dot(v_rel, contact.normal) * contact.normal
    delta_t += v_t * dt

    # check coulomb limit
    fn = normal_force(model, p_i, p_j, p_j_data, contact.overlap, 0.0)
    mu = _effective_friction(p_i.material, p_j_data.material)
    ft_max = mu * abs(fn)
    ft_trial = kt * norm(delta_t)

    ft_vec = if ft_trial > ft_max && ft_max > 0
        -ft_max * delta_t / norm(delta_t)
    else
        -kt * delta_t
    end

    # update stored tangential displacement (coulomb slip truncation)
    if ft_trial > ft_max && ft_max > 0 && kt > 0
        contact.tangential_displacement = -ft_max / kt * delta_t / norm(delta_t)
    else
        contact.tangential_displacement = delta_t
    end

    return ft_vec
end
