using JuMP
using Gurobi
using Random
using Printf

"""
Full-Time Staff Scheduling — scalability test.

Formulation:
  min  Σ w_j y_j
  s.t. Σ a_jt y_j ≥ d_t,  ∀t
       y_j ∈ ℤ≥₀
"""

function generate_instance(n::Int, T::Int; seed=42)
    rng = MersenneTwister(seed)
    w = rand(rng, 200:500, n)           # wage per shift
    d = rand(rng, 10:50, T)             # staff required per period
    # a_jt: each shift covers a contiguous block of periods
    shift_length = max(1, T ÷ 3)
    a = zeros(Int, n, T)
    for j in 1:n
        start = rand(rng, 1:T)
        for t in start:min(T, start + shift_length - 1)
            a[j, t] = 1
        end
    end
    return w, d, a
end

function solve_staff(n::Int, T::Int; seed=42, time_limit=300.0)
    w, d, a = generate_instance(n, T; seed=seed)

    model = Model(Gurobi.Optimizer)
    set_silent(model)
    set_attribute(model, "TimeLimit", time_limit)
    set_attribute(model, "MIPGap", 1e-6)

    @variable(model, y[1:n] >= 0, Int)
    @objective(model, Min, sum(w[j] * y[j] for j in 1:n))
    @constraint(model, [t=1:T], sum(a[j, t] * y[j] for j in 1:n) >= d[t])

    t_start = time()
    optimize!(model)
    t_elapsed = time() - t_start

    status = termination_status(model)
    gap = relative_gap(model)
    opt_val = is_solved_and_feasible(model) ? JuMP.objective_value(model) : NaN

    return (n=n, T=T, status=status, obj=opt_val, gap=gap, time=t_elapsed,
            nvars=n, nint=n, nconstr=T)
end

function solve_staff_safe(n::Int, T::Int; seed=42, time_limit=300.0)
    try
        return solve_staff(n, T; seed=seed, time_limit=time_limit)
    catch e
        return (n=n, T=T, status=string(e)[1:min(end, 40)], obj=NaN, gap=NaN,
                time=NaN, nvars=n, nint=n, nconstr=T)
    end
end

function run_experiments()
    n_T_pairs = [(20, 10), (50, 24), (100, 48), (200, 96), (500, 168),
                 (1000, 336), (2000, 720), (5000, 1440)]
    time_limit = 300.0

    results = []
    for (n, T) in n_T_pairs
        @printf("Solving StaffSched: n=%d, T=%d ... ", n, T)
        flush(stdout)
        r = solve_staff_safe(n, T; time_limit=time_limit)
        push!(results, r)
        @printf("status=%s, obj=%.2f, gap=%.6f, time=%.2fs\n",
                r.status, r.obj, r.gap, r.time)
        flush(stdout)
    end
    return results
end

function print_results_table(results; io=nothing)
    io = something(io, stdout)
    println(io, "="^110)
    @printf(io, "%-8s %-8s %-20s %-16s %-14s %-12s\n",
            "n", "T", "Status", "Obj.Value", "Gap", "Time(s)")
    println(io, "-"^110)
    for r in results
        @printf(io, "%-8d %-8d %-20s %-16.2f %-14.6f %-12.2f\n",
                r.n, r.T, r.status, r.obj, r.gap, r.time)
    end
    println(io, "="^110)
end

results = run_experiments()
println("\n")
print_results_table(results)

open("results/03_staff_scheduling.txt", "w") do io
    print_results_table(results; io=io)
end
