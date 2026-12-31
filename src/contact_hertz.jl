# hertz-mindlin contact model , nonlinear elastic + damping

"""
    HertzMindlin(; restitution=0.9)

Hertz-Mindlin contact with material-derived elastic moduli and Coulomb friction.
"""
struct HertzMindlin{T <: Float64} <: AbstractContactModel
    restitution::T
end

# Construct the model with a Float64 restitution coefficient.
function HertzMindlin(; restitution = 0.9)
    return HertzMindlin(Float64(restitution))
end

# Combine two materials into effective elastic and shear moduli.
function _effective_moduli(m_i::Material, m_j::Material)
    e_star = 1 / ((1 - m_i.poisson_ratio^2) / m_i.youngs_modulus +
              (1 - m_j.poisson_ratio^2) / m_j.youngs_modulus)

    g_i = m_i.youngs_modulus / (2 * (1 + m_i.poisson_ratio))
    g_j = m_j.youngs_modulus / (2 * (1 + m_j.poisson_ratio))
    g_star = 1 / ((2 - m_i.poisson_ratio) / g_i +
                  (2 - m_j.poisson_ratio) / g_j)

    return e_star, g_star
end

# Use the effective pair radius, or the particle radius for a wall.
_effective_radius(p_i, p_j::Particle) = p_i.radius * p_j.radius / (p_i.radius + p_j.radius)
_effective_radius(p_i, ::Wall) = p_i.radius

# Collect the material moduli and effective radius for a contact.
function _effective_props(p_i, p_j)
    e_star, g_star = _effective_moduli(p_i.material, p_j.material)
    return e_star, g_star, _effective_radius(p_i, p_j)
end

# Compute Hertz elasticity and restitution-based damping.
function normal_force(model::HertzMindlin, p_i, p_j, p_j_data,
        overlap::Float64, overlap_dot::Float64)
    e_star, _, r_star = _effective_props(p_i, p_j_data)

    # hertz elastic force
    kn = (4 / 3) * e_star * sqrt(r_star)
    f_el = kn * overlap^(3 / 2)

    # damping from restitution coefficient
    m_star = if p_j === nothing
        p_i.mass
    else
        p_i.mass * p_j.mass / (p_i.mass + p_j.mass)
    end
    if model.restitution < 1.0
        beta = -log(model.restitution) / sqrt(pi^2 + log(model.restitution)^2)
        gamma = 2 * beta * sqrt(m_star * kn) * overlap^(1 / 4)
    else
        gamma = 0.0
    end

    return f_el + gamma * overlap_dot
end

# Update tangential slip and apply the Coulomb friction limit.
function tangential_force(model::HertzMindlin, p_i, p_j, p_j_data,
        contact, dt::Float64)
    _, g_star, r_star = _effective_props(p_i, p_j_data)
    kt = 8 * g_star * sqrt(r_star * contact.overlap)

    delta_t = contact.tangential_displacement
    v_rel = p_i.velocity - (p_j === nothing ? SA[0.0, 0.0, 0.0] : p_j.velocity)
    v_t = v_rel - dot(v_rel, contact.normal) * contact.normal
    delta_t += v_t * dt

    fn = normal_force(model, p_i, p_j, p_j_data, contact.overlap, 0.0)
    mu = _effective_friction(p_i.material, p_j_data.material)
    ft_max = mu * abs(fn)
    ft_trial = kt * norm(delta_t)

    ft_vec = if ft_trial > ft_max && ft_max > 0
        -ft_max * delta_t / norm(delta_t)
    else
        -kt * delta_t
    end

    if ft_trial > ft_max && ft_max > 0 && kt > 0
        contact.tangential_displacement = -ft_max / kt * delta_t / norm(delta_t)
    else
        contact.tangential_displacement = delta_t
    end

    return ft_vec
end
