function _slice_coordinates(x, name)
    length(x) == 2 && all(v -> v isa Real, x) ||
        throw(ArgumentError("$name must contain two real coordinates"))
    pair = (Float64(x[1]), Float64(x[2]))
    all(isfinite, pair) || throw(ArgumentError("$name coordinates must be finite"))
    return pair
end

function _slice_coordinate(grade, origin, direction)
    delta = grade - origin
    return isfinite(delta) ? delta / direction :
        Float64((BigFloat(grade) - BigFloat(origin)) / BigFloat(direction))
end

_slice_time(g, o, d) = max(_slice_coordinate(g[1], o[1], d[1]),
    _slice_coordinate(g[2], o[2], d[2]))

_slice_times(F::Bifiltration, origin, direction) =
    Float64[_slice_time(g, origin, direction) for g in F.grades]

"""
    slice_barcode(F; origin=(0, 0), direction=(1, 1), dim=0)

Return the F₂ persistence diagram of the restriction to the line
`origin + t * direction` in homological degree `dim`. Direction coordinates must
be finite and strictly positive. Endpoints use the supplied parameter `t`
without normalization, and `t` ranges over the entire real line.
A simplex with minimal grades `G` enters at the first time the line dominates
any member of `G`. Project each grade by taking the larger of the two
coordinate entry times `(grade[i] - origin[i]) / direction[i]`, then take the
minimum of those projections.

The result is a `TDAPersistenceDiagrams.PersistenceDiagram` containing half-open
intervals. Tied births and deaths produce no interval. Essential intervals
have death `Inf` relative to the supplied simplicial complex. Loading
`TDARipserer` and `TDAPersistenceDiagrams` activates this method's backend.
Both are loaded by `using JuliaTDA`.
"""
function slice_barcode(F; origin=(0, 0), direction=(1, 1), dim::Integer=0)
    dim >= 0 || throw(ArgumentError("dim must be nonnegative"))
    o = _slice_coordinates(origin, "origin")
    d = _slice_coordinates(direction, "direction")
    all(>(0), d) || throw(ArgumentError("direction coordinates must be strictly positive"))

    times = _slice_times(F, o, d)
    all(isfinite, times) || throw(ArgumentError("slice times exceed the Float64 range"))
    return _slice_diagram(F.simplices, times, dim)
end

function _slice_diagram(simplices, times, dim)
    throw(ArgumentError("load TDARipserer and TDAPersistenceDiagrams to compute slice barcodes"))
end
