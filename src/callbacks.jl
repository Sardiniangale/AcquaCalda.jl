# callbacks , observer pattern for simulation monitoring
# note to self, check notes on page 28 before modifying this
struct Callback
    f::Function
    interval::Int
    counter::Int
end

"""
    every(n_steps) do sys ... end

create a callback that fires every `n_steps` timesteps.
"""
function every(interval::Int)
    return function (f::Function)
        return Callback(f, interval, 0)
    end
end

# Advance the counter and fire when the interval elapses.
function maybe_fire!(cb::Callback, system)
    cb.counter += 1
    if cb.counter >= cb.interval
        cb.f(system)
        cb.counter = 0
    end
end

# Fire all callbacks for the current system state.
function fire_callbacks!(callbacks::Vector{Callback}, system)
    for cb in callbacks
        maybe_fire!(cb, system)
    end
end
