using Documenter
using AcquaCalda

makedocs(
    sitename = "Acqua Calda",
    format = Documenter.HTML(
        canonical = "https://sardiniangale.github.io/AcquaCalda.jl/",
    ),
    pages = [
        "Home" => "index.md",
        "Installation" => "installation.md",
        "Quick Start" => "quickstart.md",
        "Physics" => "physics.md",
        "API Reference" => "api.md",
        "Extensions" => "extensions.md",
        "Internals" => "internals.md",
        "Coding Standards" => "coding_standards.md",
        "Citation" => "citation.md"
    ]
)

deploydocs(
    repo = "github.com/Sardiniangale/AcquaCalda.jl.git",
)
