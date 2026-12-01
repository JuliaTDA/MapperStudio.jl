"""Check the Studio's three sweep measures against KeplerMapper on a unit circle.

Run with Julia on PATH and kmapper 2.1, NumPy, SciPy, and scikit-learn installed.
"""

import json
import subprocess
from itertools import combinations
from pathlib import Path

import kmapper
import numpy as np
from scipy.spatial.distance import cdist
from sklearn.cluster import DBSCAN


def julia_fixture():
    # Use exactly the same observations and random draws in both implementations.
    code = """
    using JSON3, MapperStudio, Random
    n = 120
    angles = 2π .* (0:n-1) ./ n
    ds = Dataset("Circle", ["x","y"], Dict("x"=>cos.(angles),"y"=>sin.(angles)))
    config = Dict("scaling"=>"none", "lens1"=>"column:x", "lens2"=>"none",
        "cluster"=>"single", "radius"=>0.25, "seed"=>2007)
    r = sensitivity(ds, config; resolutions=[8], gains=[1.4], repeats=4, fraction=0.55, expected_cycles=1)
    rng = MersenneTwister(r["seed"])
    draw() = sort!(randperm(rng,n)[1:r["sample_n"]]) .- 1
    print(JSON3.write((;x=ds.data["x"], y=ds.data["y"],
        draws=[(draw(),draw()) for _ in 1:r["repeats"]], cell=only(r["results"]))))
    """
    root = Path(__file__).resolve().parents[1]
    return json.loads(subprocess.check_output(
        ["julia", "--startup-file=no", f"--project={root}", "-e", code], text=True))


class StudioCover(kmapper.Cover):
    """Closed intervals with the same resolution, gain, and endpoint convention."""

    def fit(self, data):
        lo, hi = np.min(data[:, 1]), np.max(data[:, 1])
        gain = 1.4
        width = (hi - lo) / (self.n_cubes - (self.n_cubes - 1) * (1 - 1 / gain))
        step = width / gain
        self.intervals = [(lo + i * step, hi if i == self.n_cubes - 1 else lo + i * step + width)
                          for i in range(self.n_cubes)]
        return self.intervals

    def transform(self, data):
        return [data[(lo <= data[:, 1]) & (data[:, 1] <= hi)] for lo, hi in self.intervals]


def graph_and_pairs(points, rows):
    subset = points[rows]
    # With min_samples=1, DBSCAN equals a single-linkage cut at eps.
    graph = kmapper.KeplerMapper().map(subset[:, :1], X=subset,
        cover=StudioCover(n_cubes=8, perc_overlap=1-1/1.4), clusterer=DBSCAN(eps=0.25, min_samples=1))
    pairs = {tuple(sorted((rows[a], rows[b]))) for node in graph["nodes"].values()
             for a, b in combinations(node, 2)}
    return graph, pairs


def main():
    fixture = julia_fixture()
    points = np.column_stack((fixture["x"], fixture["y"]))
    graph, within = graph_and_pairs(points, np.arange(len(points)))
    edges = sum(map(len, graph["links"].values()))
    # This fixture's circle graph is connected and has equal numbers of edges and nodes.
    adjacent = {node: set() for node in graph["nodes"]}
    for src, targets in graph["links"].items():
        for target in targets:
            adjacent[src].add(target)
            adjacent[target].add(src)
    seen, stack = set(), [next(iter(adjacent))]
    while stack:
        node = stack.pop()
        if node not in seen:
            seen.add(node)
            stack.extend(adjacent[node] - seen)
    assert len(seen) == len(adjacent)
    cycles = edges - len(adjacent) + 1
    distances = cdist(points, points)
    outside = set(combinations(range(len(points)), 2)) - within
    a = np.mean([distances[i,j] for i,j in within])
    b = np.mean([distances[i,j] for i,j in outside])
    separation = (b-a) / max(a,b)
    scores = []
    for left, right in fixture["draws"]:
        common = set(combinations(sorted(set(left) & set(right)), 2))
        p = graph_and_pairs(points, np.array(left))[1] & common
        q = graph_and_pairs(points, np.array(right))[1] & common
        if p | q:
            scores.append(len(p & q) / len(p | q))
    cell = fixture["cell"]
    assert cycles == cell["graph_cycles"] == 1 and cell["cycle_error"] == 0
    assert len(scores) == cell["informative_repeats"] == 4
    np.testing.assert_allclose([np.mean(scores), separation],
        [cell["coassociation_jaccard"], cell["pair_separation"]], rtol=0, atol=1e-12)
    print(f"KeplerMapper {kmapper.__version__}: cycles={cycles}, "
          f"Jaccard={np.mean(scores):.12f}, separation={separation:.12f}")


if __name__ == "__main__":
    main()
