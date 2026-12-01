# Each unordered pair is counted once, even if both rows share several nodes.
function coassociated_pairs(cells, index, n)
    pairs = falses(n, n)
    for cell in cells
        members = sort!([index[i] for i in cell if index[i] > 0])
        for (j, b) in enumerate(members), k in 1:j-1
            pairs[members[k], b] = true
        end
    end
    return pairs
end

function pair_separation(cells, distances)
    n = size(distances, 1)
    pairs = coassociated_pairs(cells, 1:n, n)
    within = between = 0.0
    nwithin = 0
    for j in 2:n, i in 1:j-1
        if pairs[i, j]
            within += distances[i, j]
            nwithin += 1
        else
            between += distances[i, j]
        end
    end
    nbetween = binomial(n, 2) - nwithin
    (nwithin == 0 || nbetween == 0) && return nothing
    a, b = within / nwithin, between / nbetween
    return max(a, b) == 0 ? nothing : (b - a) / max(a, b)
end

function subsample_pairs(context, rows, common, cfg)
    # Rows are sorted, so common indices agree across both fits, including repeated lens values.
    remap = zeros(Int, length(rows))
    remap[searchsortedfirst.(Ref(rows), common)] .= eachindex(common)
    model = construct_mapper(cfg, context.matrix[:, rows], nothing, [f[rows] for f in context.lenses])
    return coassociated_pairs(model.C, remap, length(common))
end

function stability_score(context, draws, cfg)
    scores = Float64[]
    for (left, right) in draws
        common = intersect(left, right)
        length(common) >= 2 || continue
        a = subsample_pairs(context, left, common, cfg)
        b = subsample_pairs(context, right, common, cfg)
        union_size = count(a .| b)
        union_size > 0 && push!(scores, count(a .& b) / union_size)
    end
    return isempty(scores) ? nothing : mean(scores), length(scores)
end

"""
    sensitivity(ds, config; resolutions, gains, repeats=3, fraction=0.8, expected_cycles=nothing)

Compare classical Mapper configurations on the same preprocessed geometry and lens.
Stability is mean Jaccard similarity of pairs sharing any node on rows common to
two independently drawn subsamples without replacement. Both covers and clusterings
are refit. Each configuration receives the same seeded draws. Empty unions are
excluded and the number of informative draws is reported. Pair separation compares
mean input distances for pairs sharing a node and pairs sharing none. When supplied,
`expected_cycles` is compared with the graph cycle rank E−V+C.
"""
function sensitivity(ds, supplied=Dict(); resolutions=[6,10,14,18], gains=[1.3,1.7,2.2],
                     repeats=3, fraction=0.8, expected_cycles=nothing)
    resolutions isa Union{AbstractVector,Tuple} && gains isa Union{AbstractVector,Tuple} &&
        1 <= length(resolutions) * length(gains) <= 20 ||
        throw(ArgumentError("Compare between 1 and 20 configurations."))
    repeats isa Integer && !(repeats isa Bool) && 0 <= repeats <= 10 ||
        throw(ArgumentError("Use between 0 and 10 paired subsamples."))
    fraction isa Real && !(fraction isa Bool) && 0 < fraction < 1 ||
        throw(ArgumentError("The sampling fraction must be strictly between 0 and 1."))
    isnothing(expected_cycles) || (expected_cycles isa Integer && !(expected_cycles isa Bool) && expected_cycles >= 0) ||
        throw(ArgumentError("Expected cycles must be a nonnegative integer."))

    context = build_context(ds, supplied)
    context.cfg["algorithm"] == "classic" || throw(ArgumentError("The resolution and gain sweep requires classical Mapper."))
    n = rowcount(ds)
    sample_n = clamp(round(Int, fraction*n), 2, n-1)
    rng = MersenneTwister(context.cfg["seed"])
    sample() = sort!(randperm(rng, n)[1:sample_n])
    draws = [(sample(), sample()) for _ in 1:repeats]
    results = []
    for resolution in resolutions, gain in gains
        cfg = config_for(ds, merge(context.cfg, Dict("resolution"=>resolution, "gain"=>gain)))
        start = time()
        model = construct_mapper(cfg, context.matrix, context.d, context.lenses)
        elapsed = time() - start
        components = length(connected_components(model.g))
        cycles = ne(model.g) - nv(model.g) + components
        covered = length(Set(Iterators.flatten(model.C)))
        stability, informative = stability_score(context, draws, cfg)
        push!(results, Dict("resolution"=>resolution, "gain"=>gain, "nodes"=>nv(model.g),
            "edges"=>ne(model.g), "components"=>components, "graph_cycles"=>cycles,
            "coverage"=>covered/n, "elapsed"=>elapsed, "coassociation_jaccard"=>stability,
            "informative_repeats"=>informative, "pair_separation"=>pair_separation(model.C, context.d),
            "cycle_error"=>isnothing(expected_cycles) ? nothing : cycles-expected_cycles))
    end
    return Dict("results"=>results, "seed"=>context.cfg["seed"], "repeats"=>repeats,
        "sample_n"=>sample_n, "fraction"=>fraction, "expected_cycles"=>expected_cycles,
        "note"=>"Stability compares shared-node pairs on common rows of paired subsamples with the lens and preprocessing fixed. Separation compares mean distances within and across shared-node pairs. Cycle error is graph cycle rank minus the supplied target.")
end
