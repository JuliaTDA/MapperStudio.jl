"""Exact finite-grid, two-parameter persistence over F₂ for small simplicial complexes."""
module MultiparameterPersistence

using LinearAlgebra
using Tables
using TDAPersistenceDiagrams: PersistenceDiagram
using TDARipserer: Custom, ripserer

export slice_barcode, Bifiltration, bifiltration, GridInvariant, hilbert_function,
    euler_surface, bigraded_betti, SignedMeasure, signed_measure,
    MeasureVectorizer, measure_vectorizer_model

include("bifiltration.jl")
include("slices.jl")
include("slice_reduction.jl")
include("linear_algebra.jl")
include("invariants.jl")
include("measures.jl")

end
