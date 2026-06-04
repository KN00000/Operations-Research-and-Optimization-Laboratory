using JuMP
using Gurobi
using Random
using Printf

"""
Capacitated Facility Location (CFL) — scalability test.

Formulation:
  min  Σ_i Σ_j c_ij x_ij + Σ_i f_i y_i
  s.t. Σ_i x_ij = d_j,          ∀j
       Σ_j x_ij ≤ u_i y_i,      ∀i
       x_ij ≥ 0, y_i ∈ {0,1}
"""

function generate_instance(m::Int, n::Int; seed=42)
    rng = MersenneTwister(seed)
    f = rand(rng, 1000:5000, m)          # fixed cost
    u = rand(rng, 100:500, m)            # capacity
    d = rand(rng, 10:100, n)             # demand
    c = rand(rng, 1:50, m, n)            # transport cost
    return f, u, d, c
end

function solve_cfl(m::Int, n::Int; seed=42, time_limit=300.0)
    f, u, d, c = generate_instance(m, n; seed=seed)

    model = Model(Gurobi.Optimizer)
    set_silent(model)
    set_attribute(model, "TimeLimit", time_limit)
    set_attribute(model, "MIPGap", 1e-6)

    @variable(model, x[1:m, 1:n] >= 0)
    @variable(model, y[1:m], Bin)

    @objective(model, Min,
        sum(f[i] * y[i] for i in 1:m) + sum(c[i, j] * x[i, j] for i in 1:m, j in 1:n))
    @constraint(model, [j=1:n], sum(x[i, j] for i in 1:m) == d[j])
    @constraint(model, [i=1:m], sum(x[i, j] for j in 1:n) <= u[i] * y[i])

    t_start = time()
    optimize!(model)
    t_elapsed = time() - t_start

    status = termination_status(model)
    gap = relative_gap(model)
    opt_val = is_solved_and_feasible(model) ? JuMP.objective_value(model) : NaN

    return (m=m, n=n, status=status, obj=opt_val, gap=gap, time=t_elapsed,
            nvars=m*n + m, nbin=m, nconstr=m + n)
end

function solve_cfl_safe(m::Int, n::Int; seed=42, time_limit=300.0)
    try
        return solve_cfl(m, n; seed=seed, time_limit=time_limit)
    catch e
        return (m=m, n=n, status=string(e)[1:min(end, 40)], obj=NaN, gap=NaN,
                time=NaN, nvars=m*n + m, nbin=m, nconstr=m + n)
    end
end

function run_experiments()
    pairs = [(5, 10), (10, 20), (20, 50), (20, 100), (50, 100),
             (50, 200), (100, 200), (100, 500), (200, 500), (200, 1000)]
    time_limit = 300.0

    results = []
    for (m, n) in pairs
        @printf("Solving CFL: m=%d, n=%d ... ", m, n)
        flush(stdout)
        r = solve_cfl_safe(m, n; time_limit=time_limit)
        push!(results, r)
        @printf("status=%s, obj=%.2f, gap=%.6f, time=%.2fs\n",
                r.status, r.obj, r.gap, r.time)
        flush(stdout)
    end
    return results
end

function print_results_table(results; io=nothing)
    io = something(io, stdout)
    println(io, "="^120)
    @printf(io, "%-8s %-8s %-20s %-16s %-14s %-12s %-10s\n",
            "m", "n", "Status", "Obj.Value", "Gap", "Time(s)", "Vars")
    println(io, "-"^120)
    for r in results
        @printf(io, "%-8d %-8d %-20s %-16.2f %-14.6f %-12.2f %-10d\n",
                r.m, r.n, r.status, r.obj, r.gap, r.time, r.nvars)
    end
    println(io, "="^120)
end

results = run_experiments()
println("\n")
print_results_table(results)

open("results/04_facility_location.txt", "w") do io
    print_results_table(results; io=io)
end
