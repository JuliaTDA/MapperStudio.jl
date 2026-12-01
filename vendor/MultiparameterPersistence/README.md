# Bundled multiparameter reference implementation

MapperStudio includes this MIT-licensed subset of `JuliaTDA.jl/lib/MultiparameterPersistence`
as `MapperStudio.MultiparameterPersistence`. The [LICENSE](LICENSE) retains
the original copyright. The initial snapshot was taken on 4 October 2026.

The December 2026 update copies the one-critical slice implementation and
the incremental Hilbert surface routines from the umbrella package. Studio
uses them to compute the surface once and answer line queries on its exact
landmark bifiltration. The application declares the required dependencies on
TDARipserer, TDAPersistenceDiagrams, Tables and LinearAlgebra in its project.
