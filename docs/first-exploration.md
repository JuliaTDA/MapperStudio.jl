# Follow a branch in MapperStudio

Can you tell what distinguishes the points at the end of a branch? Use the
bundled **Three branches** example to follow a selection from the Mapper graph
to the original observations, compare it with the rest of the data, and see
how the graph changes when you adjust the cover. The dataset has 600 synthetic
rows, so you can repeat the exercise without importing a file.

[Install and open MapperStudio](index.md#install-and-start), then select
**Three branches · example** in **Dataset**. On a narrow screen, use
**Configure** to open the model settings.

## Select one end of the graph

1. In **Mapper**, set **Graph layout** to **PCA projection** and **Color** to
   **population**. The default model uses standardized `x` and `y` as
   geometry, Euclidean distance, and the first two PCA coordinates as
   lenses. **Build Mapper** applies geometry and cover settings.
2. Click a node at the far end of a branch. In the pictured default run,
   **Node 86** at a purple tip selects **33 rows**. Hover over a node to see
   its ID and row count, or focus it and press Enter. Other nodes sharing
   those rows and the linked **Data projection** highlight with the
   selection. Use Shift-click to extend the selection.
3. Name the selection **Branch tip** and click **Save** under
   **Investigate populations**. The saved group is a set of original row IDs.
   Overlapping nodes can show the same row in several places.

![MapperStudio showing the Three branches net with the purple tip selected, the linked projection and a saved group of 33 rows.](screenshots/walkthrough-selection.png)

The colors are the recorded synthetic population labels. You can switch to
**intensity** to see variation in a synthetic feature along the graph. These
color choices read from the original table. The clustering in this example
uses `x` and `y`.

## Compare that group with the rest

Leave **Compare with** set to **Rest of the data** and select **Explain
differences**. In the example above, the comparison uses 33 selected
observations and 567 reference observations. Scroll through the shared-bin
distributions. The selected rows concentrate at high `x` and are predominantly
in the `Exploration` population. Their `intensity` distribution also shifts.

![Explain differences dialog showing the selected branch and the rest of the data, with distributions for x, population and intensity.](screenshots/walkthrough-explain.png)

For numeric variables, the **Distance** column reports the
Kolmogorov–Smirnov distance. For categorical variables, it reports total
variation. The default 199 permutations give a smallest possible
permutation p-value of 0.005. The displayed q-values adjust across the
tested variables using Benjamini–Hochberg. Since you chose the branch by
looking at the same data, treat these results as exploratory and use
independent data to assess any resulting hypothesis.

## Change the cover and keep the same group

1. Close the comparison and open **Sensitivity**. Enter `6,10` in
   **Resolutions** and `1.3,1.7` in **Gains**. Click **Compare configurations**.
   These four calculations reuse the geometry, lenses and clustering rule.
2. Compare cards with one fixed resolution or gain. In the example, six
   intervals at gain 1.3 give 24 nodes and one connected component. At ten
   intervals and the same gain, there are 55 nodes and six connected
   components. Both configurations cover all 600 rows.
3. Click a card to apply its configuration. Select **Branch tip** in
   **Saved groups** to see those original observations highlighted in
   the current graph. Their node memberships can change with the cover.

Gain `g` sets the fractional overlap `1 − 1/g` along the covered coordinate.
The cards report graph cycles as `E − V + C`. Use the **Persistence** tab when
the question concerns persistent homology of the original point cloud.

## Save or rerun the analysis

Use **Save workspace** to download the data, saved groups and active model
configuration as JSON. **Open workspace** reconstructs the current graph
from that file. To rerun the active graph in Julia, open **Edges and
reproducibility**, choose **Export Julia analysis**, and run the downloaded
script in an environment with [MapperStudio installed](index.md#develop-from-a-checkout).

Continue with the [scientific scope](https://github.com/JuliaTDA/MapperStudio.jl#scientific-scope) for the
preprocessing rules and limits, or the [REST contract](api.md) to automate
the same workflow.
