# REST API

Base URL: `http://localhost:8090`. JSON endpoints return application/json.
The service binds to 127.0.0.1 and accepts local Host headers. Browser origins
must match the local application. It is a local single-user service, not a
public production deployment. CSV export returns text/csv.

```bash
curl -s http://localhost:8090/api/health
curl -s -X POST http://localhost:8090/api/demo \
  -H 'Content-Type: application/json' -d '{"kind":"circle","n":200}'
```

Use the returned dataset `id` as `dataset_id`. IDs and landmark/member row
indices are distinct: row indices are 1-based positions in the original table.

| Method/path | JSON body / response |
|---|---|
| `GET /api/health` | Version, Julia version, row limit, status |
| `GET /api/catalog` | Default config and demo names |
| `POST /api/demo` | `{kind,n?,seed?}`; complete table and metadata |
| `POST /api/import` | `{csv,name?}`; complete table and metadata |
| `GET /api/datasets/:id` | Complete original table and metadata |
| `POST /api/mapper` | `{dataset_id,config?}`; nodes, edges, original memberships, PCA projection, config and audit |
| `POST /api/explain` | `{dataset_id,selected,reference?,permutations?,seed?}`; ranked tests/distributions/effects/q |
| `POST /api/persistence` | `{dataset_id,config?,selected?,sample?,dimension?,threshold?}`; bars, Betti, entropy, landmark IDs |
| `POST /api/sensitivity` | `{dataset_id,config?,resolutions?,gains?,repeats?,fraction?,expected_cycles?}`; classic Mapper graph summaries |
| `POST /api/clustering` | `{dataset_id,config?,k?,tau?}`; ToMATo labels, row groups, density and peaks |
| `POST /api/timeseries` | `{dataset_id,column,dimension?,delay?,window?,step?}`; sliding-window summaries and source indices |
| `POST /api/multiparameter` | `{dataset_id,config?,sample?,dimension?}`; finite-grid Hilbert/Euler, landmarks, default slice and surface_id |
| `POST /api/multiparameter/slice` | `{dataset_id,surface_id,origin,direction}` returns `{origin,direction,dimension,bars}` |
| `POST /api/image` | `{pixels,filtration?,cutoff?,invert?}`; cubical bars, Euler and filtration offset; dataset not required |
| `POST /api/export/rows` | `{dataset_id,selected?}`; deduplicated row CSV, all rows by default |

`config` keys are described in `src/data.jl`'s `DEFAULT_CONFIG`. Unsupported
metric, lens, cover and clustering choices are rejected. Unknown resources return 404; invalid scientific
arguments return 422; cross-origin writes/unknown hosts return 403. Unexpected
errors return 500 and details appear in the Julia terminal. The server never
accepts filesystem paths or code to evaluate. An input over 20 MB is rejected.

Examples:

```json
{
  "dataset_id": "returned-uuid",
  "config": {
    "columns": ["x", "y"],
    "scaling": "standard",
    "metric": "euclidean",
    "lens1": "column:x",
    "lens2": "none",
    "resolution": 10,
    "gain": 2,
    "cluster": "single",
    "radius": 0.25
  }
}
```

Fields containing scientific infinity use `null` (e.g. an unobserved death).
The API does not treat `null` death as a zero or a finite maximum. The browser
displays it as essential/censored. Missing original table values also use null.


### Interpreting a sweep

Each configuration receives the same seeded pairs of draws. Each draw samples
without replacement, using 80% of the rows by default. The preprocessing,
distance metric and lens values come from the full dataset. The cover and
clustering are fitted again on each draw. Stability is the mean Jaccard index
of shared-node pairs restricted to row IDs present in both draws. Every pair is
counted once even when several nodes contain it. Empty unions are omitted and
`informative_repeats` records the denominator. Set `repeats=0` to skip resampling.

Pair separation equals `(b-a)/max(a,b)`, where `a` is the mean distance
between pairs sharing a node and `b` is the mean for all remaining pairs.
Positive values indicate closer coassociated pairs. An undefined statistic is
returned as null. For an independently known cycle count, supply
`expected_cycles` to get signed graph-cycle error. On a circle the target is one.
The graph rank counts cycles of the Mapper graph, including triangles in its
1-skeleton. The three measures can favor different configurations.
[Mapper evaluation study](https://arxiv.org/abs/2606.21688)

### Querying a slice

A surface retains its exact landmark bifiltration for subsequent line queries.
The server stores up to eight surfaces. A missing surface returns HTTP 404 and
can be rebuilt with `POST /api/multiparameter`. Supply two vectors of length
two. Both direction components must be positive. A bar is expressed in the
parameter `t` of `origin + t * direction`, with an unbounded death encoded as
null. The Studio chooses direction `(1, slope)` and origin `(0, intercept)`,
so its barcode axis uses the original distance scale. Clicking the Hilbert grid
moves the line. The height of the heat map gives the pointwise Betti number,
while the bars describe persistence along the whole line, including between
grid samples. [RIVET slice visualization](https://rivet.readthedocs.io/en/latest/visualization.html)
