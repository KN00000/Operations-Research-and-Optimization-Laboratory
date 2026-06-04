using JuMP
using Gurobi
using Random
using Printf

"""
Capacitated Lot Sizing with Shortage and Surplus — scalability test.

Formulation:
  min  Σ (c_t x_t + f_t y_t + h_t s_t⁺ + p_t s_t⁻)
  s.t. s_{t-1}⁺ - s_{t-1}⁻ + x_t - d_t = s_t⁺ - s_t⁻,  ∀t
       x_t ≤ u_t y_t,  ∀t
       x_t, s_t⁺, s_t⁻ ≥ 0,  y_t ∈ {0,1}
"""

function generate_instance(T::Int; seed=42)
    rng = MersenneTwister(seed)
    d = rand(rng, 50:200, T)            # demand
    f = rand(rng, 500:2000, T)          # fixed setup cost
    c = rand(rng, 5:20, T)              # unit production cost
    h = rand(rng, 1:5, T)               # holding cost
    p = rand(rng, 10:40, T)             # shortage penalty
    u = vec(d' * 1.5) |> collect        # capacity = 150% of demand
    return d, f, c, h, p, u
end

function solve_clsp(T::Int; seed=42, time_limit=300.0)
    d, f, c, h, p, u = generate_instance(T; seed=seed)

    model = Model(Gurobi.Optimizer)
    set_silent(model)
    set_attribute(model, "TimeLimit", time_limit)
    set_attribute(model, "MIPGap", 1e-6)

    @variable(model, x[1:T] >= 0)
    @variable(model, s_plus[1:T] >= 0)
    @variable(model, s_minus[1:T] >= 0)
    @variable(model, y[1:T], Bin)

    @objective(model, Min,
        sum(f[t] * y[t] + c[t] * x[t] + h[t] * s_plus[t] + p[t] * s_minus[t] for t in 1:T))

    # Initial inventory = 0
    @constraint(model, x[1] - d[1] + 0 == s_plus[1] - s_minus[1])
    # Balance for t = 2..T
    @constraint(model, [t=2:T],
        s_plus[t-1] - s_minus[t-1] + x[t] - d[t] == s_plus[t] - s_minus[t])
    # Capacity constraint
    @constraint(model, [t=1:T], x[t] <= u[t] * y[t])

    t_start = time()
    optimize!(model)
    t_elapsed = time() - t_start

    status = termination_status(model)
    gap = relative_gap(model)
    opt_val = is_solved_and_feasible(model) ? JuMP.objective_value(model) : NaN

    return (T=T, status=status, obj=opt_val, gap=gap, time=t_elapsed,
            nvars=3T, nbin=T, nconstr=2T)
end

function solve_clsp_safe(T::Int; seed=42, time_limit=300.0)
    try
        return solve_clsp(T; seed=seed, time_limit=time_limit)
    catch e
        return (T=T, status=string(e)[1:min(end, 40)], obj=NaN, gap=NaN,
                time=NaN, nvars=3T, nbin=T, nconstr=2T)
    end
end

function run_experiments()
    T_values = [10, 20, 50, 100, 200, 500, 1000, 2000, 5000]
    time_limit = 300.0

    results = []
    for T in T_values
        @printf("Solving CLSP: T=%d ... ", T)
        flush(stdout)
        r = solve_clsp_safe(T; time_limit=time_limit)
        push!(results, r)
        @printf("status=%s, obj=%.2f, gap=%.6f, time=%.2fs\n",
                r.status, r.obj, r.gap, r.time)
        flush(stdout)
    end
    return results
end

function print_results_table(results; io=nothing)
    io = something(io, stdout)
    println(io, "="^100)
    @printf(io, "%-8s %-20s %-16s %-14s %-12s\n",
            "T", "Status", "Obj.Value", "Gap", "Time(s)")
    println(io, "-"^100)
    for r in results
        @printf(io, "%-8d %-20s %-16.2f %-14.6f %-12.2f\n",
                r.T, r.status, r.obj, r.gap, r.time)
    end
    println(io, "="^100)
end

results = run_experiments()
println("\n")
print_results_table(results)

open("results/02_lot_sizing.txt", "w") do io
    print_results_table(results; io=io)
end
