---
layout: home
title: "MapperStudio.jl"
description: "Trace a branch from the Mapper graph to its original observations. Compare populations and see how changes to the cover affect the model."
landing: {"heading": "Explore Mapper interactively", "summary": "Trace a branch from the Mapper graph to its original observations. Compare populations and see how changes to the cover affect the model.", "actions": [{"text": "Open the walkthrough", "link": "/first-exploration.html"}, {"text": "REST API", "link": "/api.html"}], "figure": {"text": "Follow a branch in five minutes", "link": "/first-exploration.html", "alt": "MapperStudio shows the Mapper graph, linked data projection and an inspector for the selected population."}, "guides": [{"text": "Install and start", "link": "/#install-and-start", "detail": "Start the local Julia workbench with the built-in examples."}, {"text": "REST API", "link": "/api.html", "detail": "Read endpoints and reproducible input conventions."}, {"text": "Validation", "link": "/validation.html", "detail": "Review the scientific and browser workflow checks."}]}
---

## Install and start

Install **Julia 1.12 or newer**. In Julia, press `]` to enter package mode:

```julia
pkg> app add https://github.com/JuliaTDA/MapperStudio.jl
```

Then run in your terminal:

```bash
mapperstudio
```

Open `http://localhost:8090`. Ctrl+C stops the server.
Use `mapperstudio --port 8091` (or `MAPPER_STUDIO_PORT=8091`),
`mapperstudio --help`, and `mapperstudio --version` as needed.

If your terminal cannot find the command, add Julia's app directory to `PATH`.
For bash/zsh on Linux or macOS, add this line to your shell configuration and
open a new terminal:

```bash
export PATH="$HOME/.julia/bin:$PATH"
```

On Windows, add `%USERPROFILE%\.julia\bin` to your user `Path` and open a new
terminal. You can also run `~/.julia/bin/mapperstudio` directly on Linux/macOS,
or `%USERPROFILE%\.julia\bin\mapperstudio.bat` in Windows Command Prompt.
With a custom `JULIA_DEPOT_PATH`, use the `bin` directory of the first depot.

The same installation can be performed directly from the terminal:

```bash
julia --startup-file=no -e 'using Pkg; Pkg.Apps.add(url="https://github.com/JuliaTDA/MapperStudio.jl")'
```

No sibling checkouts or custom registry are required. Installation downloads
the Julia dependencies; all browser assets and examples are bundled. After
setup, no CDN, font service or online calculation is needed. The first analysis
includes Julia's compilation time.

Julia's [Pkg Apps](https://pkgdocs.julialang.org/v1/apps/) support is currently
experimental. This installs a launcher backed by Julia, so Julia must remain
installed. If you remove the Julia version used to install the app, reinstall
the app with your current Julia.

In Julia package mode, reinstall from the URL to get the latest app, or remove it:

```julia
pkg> app add https://github.com/JuliaTDA/MapperStudio.jl
pkg> app rm MapperStudio
```

`app add MapperStudio` by name will require future registry publication; use
the repository URL for this release.

## Develop from a checkout

```bash
git clone https://github.com/JuliaTDA/MapperStudio.jl
cd MapperStudio.jl
julia --startup-file=no scripts/setup.jl
julia --startup-file=no --project=. --threads=auto -m MapperStudio
```

The `[sources]` entries pin the tested JuliaTDA dependencies to public Git
revisions. The MIT-licensed multiparameter reference implementation is bundled
under [`vendor/MultiparameterPersistence`](https://github.com/JuliaTDA/MapperStudio.jl/tree/main/vendor/MultiparameterPersistence),
with its original license. The real example's provenance is in [`data`](https://github.com/JuliaTDA/MapperStudio.jl/tree/main/data).
Generated Manifests are local and excluded from version control.

## Explore the workbench

Follow the [walkthrough](first-exploration.md) with the built-in three-branch sample. The [REST API](api.md) documents analysis and export requests. See [scientific scope](https://github.com/JuliaTDA/MapperStudio.jl#scientific-scope) for the assumptions and limits of each workflow.
