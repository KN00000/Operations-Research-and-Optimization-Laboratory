using JuMP
using Gurobi
using Random
using Printf

"""
Three-Layer Multicommodity Network Flow — scalability test.

Formulation:
  min  Σ_k ( Σ_i Σ_t c_it^k x_it^k + Σ_t Σ_j c_tj^k x_tj^k )
  s.t. Σ_t x_it^k = s_i^k,            ∀i,k
       Σ_t x_tj^k = d_j^k,            ∀j,k
       Σ_i x_it^k = Σ_j x_tj^k,       ∀t,k
       Σ_k x_it^k ≤ u_it,             ∀i,t
       Σ_k x_tj^k ≤ u_tj,             ∀t,j
       x_it^k, x_tj^k ≥ 0
"""

function generate_instance(nI::Int, nT::Int, nJ::Int, K::Int; seed=42)
    rng = MersenneTwister(seed)
    s = rand(rng, 10:100, nI, K)
    # Balance supply and demand per commodity
    d = zeros(Int, nJ, K)
    for k in 1:K
        total_s = sum(s[i, k] for i in 1:nI)
        # Distribute total demand proportional to random weights
        weights = rand(rng, 1:10, nJ)
        total_w = sum(weights)
        remaining = total_s
        for j in 1:(nJ - 1)
            d[j, k] = div(remaining * weights[j], total_w)
            remaining -= d[j, k]
        end
        d[nJ, k] = remaining  # assign remainder to last destination
    end
    u_it = rand(rng, 50:500, nI, nT)
    u_tj = rand(rng, 50:500, nT, nJ)
    c_it = rand(rng, 1:20, nI, nT, K)
    c_tj = rand(rng, 1:20, nT, nJ, K)
    return s, d, u_it, u_tj, c_it, c_tj
end

function solve_network(nI::Int, nT::Int, nJ::Int, K::Int; seed=42, time_limit=300.0)
    s, d, u_it, u_tj, c_it, c_tj = generate_instance(nI, nT, nJ, K; seed=seed)

    model = Model(Gurobi.Optimizer)
    set_silent(model)
    set_attribute(model, "TimeLimit", time_limit)
    set_attribute(model, "MIPGap", 1e-6)

    @variable(model, x_it[i=1:nI, t=1:nT, k=1:K] >= 0)
    @variable(model, x_tj[t=1:nT, j=1:nJ, k=1:K] >= 0)

    @objective(model, Min,
        sum(c_it[i, t, k] * x_it[i, t, k] for i in 1:nI, t in 1:nT, k in 1:K) +
        sum(c_tj[t, j, k] * x_tj[t, j, k] for t in 1:nT, j in 1:nJ, k in 1:K))

    # Supply constraints
    @constraint(model, [i=1:nI, k=1:K], sum(x_it[i, t, k] for t in 1:nT) == s[i, k])
    # Demand constraints
    @constraint(model, [j=1:nJ, k=1:K], sum(x_tj[t, j, k] for t in 1:nT) == d[j, k])
    # Flow conservation at transshipment nodes
    @constraint(model, [t=1:nT, k=1:K],
        sum(x_it[i, t, k] for i in 1:nI) == sum(x_tj[t, j, k] for j in 1:nJ))
    # Arc capacity constraints
    @constraint(model, [i=1:nI, t=1:nT], sum(x_it[i, t, k] for k in 1:K) <= u_it[i, t])
    @constraint(model, [t=1:nT, j=1:nJ], sum(x_tj[t, j, k] for k in 1:K) <= u_tj[t, j])

    t_start = time()
    optimize!(model)
    t_elapsed = time() - t_start

    status = termination_status(model)
    opt_val = is_solved_and_feasible(model) ? JuMP.objective_value(model) : NaN

    nvars = nI * nT * K + nT * nJ * K
    nconstr = nI*K + nJ*K + nT*K + nI*nT + nT*nJ  # LP constraints only

    return (I=nI, T=nT, J=nJ, K=K, status=status, obj=opt_val, gap=0.0,
            time=t_elapsed, nvars=nvars, nconstr=nconstr)
end

function solve_network_safe(nI::Int, nT::Int, nJ::Int, K::Int; seed=42, time_limit=300.0)
    try
        return solve_network(nI, nT, nJ, K; seed=seed, time_limit=time_limit)
    catch e
        return (I=nI, T=nT, J=nJ, K=K, status=string(e)[1:min(end, 40)], obj=NaN,
                gap=NaN, time=NaN, nvars=nI*nT*K + nT*nJ*K, nconstr=0)
    end
end

function run_experiments()
    configs = [
        (3, 3, 3, 2),    # tiny
        (5, 5, 5, 3),    # small
        (5, 10, 5, 3),   # small+
        (10, 10, 10, 5), # medium
        (10, 20, 10, 5), # medium+
        (20, 20, 20, 5), # large
        (20, 50, 20, 5), # larger
    ]
    time_limit = 300.0

    results = []
    for (nI, nT, nJ, K) in configs
        @printf("Solving NetworkFlow: I=%d, T=%d, J=%d, K=%d ... ", nI, nT, nJ, K)
        flush(stdout)
        r = solve_network_safe(nI, nT, nJ, K; time_limit=time_limit)
        push!(results, r)
        @printf("status=%s, obj=%.2f, gap=%.6f, time=%.2fs (vars=%d)\n",
                r.status, r.obj, r.gap, r.time, r.nvars)
        flush(stdout)
    end
    return results
end

function print_results_table(results; io=nothing)
    io = something(io, stdout)
    println(io, "="^130)
    @printf(io, "%-6s %-6s %-6s %-6s %-20s %-16s %-14s %-12s %-10s\n",
            "I", "T", "J", "K", "Status", "Obj.Value", "Gap", "Time(s)", "Vars")
    println(io, "-"^130)
    for r in results
        @printf(io, "%-6d %-6d %-6d %-6d %-20s %-16.2f %-14.6f %-12.2f %-10d\n",
                r.I, r.T, r.J, r.K, r.status, r.obj, r.gap, r.time, r.nvars)
    end
    println(io, "="^130)
end

results = run_experiments()
println("\n")
print_results_table(results)

open("results/05_network_flow.txt", "w") do io
    print_results_table(results; io=io)
end
