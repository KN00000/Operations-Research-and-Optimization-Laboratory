using JuMP
using Gurobi
using Random
using Printf

"""
Multidimensional Knapsack Problem (MKP) — scalability test with Gurobi.

Formulation:
  max  Σ c_j y_j
  s.t. Σ a_ij y_j ≤ b_i,  ∀i
       y_j ∈ {0,1},       ∀j
"""

function generate_instance(n::Int, m::Int; seed=42, tightness=0.5)
    rng = MersenneTwister(seed)
    c = rand(rng, 1:1000, n)
    A = rand(rng, 1:1000, m, n)
    b = vec(sum(A; dims=2)) * tightness
    return c, A, b
end

function solve_mkp(n::Int, m::Int; seed=42, time_limit=300.0)
    c, A, b = generate_instance(n, m; seed=seed)

    model = Model(Gurobi.Optimizer)
    set_silent(model)
    set_attribute(model, "TimeLimit", time_limit)
    set_attribute(model, "MIPGap", 1e-6)

    @variable(model, y[1:n], Bin)
    @objective(model, Max, sum(c[j] * y[j] for j in 1:n))
    @constraint(model, [i=1:m], sum(A[i, j] * y[j] for j in 1:n) <= b[i])

    t_start = time()
    optimize!(model)
    t_elapsed = time() - t_start

    status = termination_status(model)
    gap = relative_gap(model)
    opt_val = is_solved_and_feasible(model) ? JuMP.objective_value(model) : NaN

    return (n=n, m=m, status=status, obj=opt_val, gap=gap, time=t_elapsed,
            nvars=n, nbin=n, nconstr=m)
end

function solve_mkp_safe(n::Int, m::Int; seed=42, time_limit=300.0)
    try
        return solve_mkp(n, m; seed=seed, time_limit=time_limit)
    catch e
        return (n=n, m=m, status=string(e)[1:min(end, 40)], obj=NaN, gap=NaN,
                time=NaN, nvars=n, nbin=n, nconstr=m)
    end
end

function run_experiments()
    n_values = [10, 20, 50, 100, 200, 500, 1000]
    m_values = [2, 5, 10, 20]
    time_limit = 300.0

    results = []
    for m in m_values
        for n in n_values
            @printf("Solving MKP: n=%d, m=%d ... ", n, m)
            flush(stdout)
            r = solve_mkp_safe(n, m; time_limit=time_limit)
            push!(results, r)
            @printf("status=%s, obj=%.2f, gap=%.6f, time=%.2fs\n",
                    r.status, r.obj, r.gap, r.time)
            flush(stdout)
        end
    end
    return results
end

function print_results_table(results; io=nothing)
    io = something(io, stdout)
    println(io, "="^110)
    @printf(io, "%-8s %-8s %-20s %-16s %-14s %-12s\n",
            "n", "m", "Status", "Obj.Value", "Gap", "Time(s)")
    println(io, "-"^110)
    for r in results
        @printf(io, "%-8d %-8d %-20s %-16.2f %-14.6f %-12.2f\n",
                r.n, r.m, r.status, r.obj, r.gap, r.time)
    end
    println(io, "="^110)
end

results = run_experiments()
println("\n")
print_results_table(results)

open("results/01_multidimensional_knapsack.txt", "w") do io
    print_results_table(results; io=io)
end
