function _slice_diagram(simplices::Vector{Tuple{Vararg{Int}}}, times::Vector{Float64},
        dim::Integer)
    threshold = isempty(times) ? Inf : maximum(times)
    order = maximum(length, simplices; init=0)
    vertices = filter(s -> length(s) == 1, simplices)
    # Positive-dimensional homology needs at least dim + 2 vertices.
    if dim >= order || (dim > 0 && dim >= length(vertices) - 1)
        return PersistenceDiagram(Tuple{Float64,Float64}[]; dim, threshold)
    elseif order == 1
        return PersistenceDiagram([(t, Inf) for t in sort!(times)]; dim, threshold)
    end

    labels = Dict(only(s) => i for (i, s) in enumerate(vertices))
    # Custom requires contiguous vertex labels. Normalize signed zero so all
    # equal entry times follow the backend's common simplex tie order.
    pairs = [map(v -> labels[v], s) => (iszero(t) ? 0.0 : t)
             for (s, t) in zip(simplices, times) if length(s) - 1 <= dim + 1]
    diagrams = ripserer(Custom(pairs; threshold); dim_max=Int(dim), modulus=2)
    endpoints = [(i.birth, i.death) for i in diagrams[Int(dim) + 1]]
    return PersistenceDiagram(endpoints; dim, threshold)
end
