# Contributing to TestLib

Thank you for contributing to **TestLib (Lunor UI Library)**!

## Guidelines

1. **Preserve Pure Neutral OLED Black Surfaces:** Row cards (`SurfaceGrad`), section trays (`TrayGrad`), floating docks (`DockSurfaceGrad`), and modal cards must keep neutral monochrome shades (`R == G == B`).
2. **Zero External Image Assets:** Avoid `ImageLabel`, `ImageButton`, or `rbxassetid://` in `Elements.lua` and `Streak.lua`. Prefer native vector shapes via `Icons.lua` or layered `Frame` + `UICorner` instances.
3. **Keep `Bundle.lua` in Sync:** Whenever you modify any module listed in `build_bundle.py`, rebuild and verify the single-file bundle before committing:
   ```bash
   python3 -B build_bundle.py
   python3 -B build_bundle.py --check
   ```
4. **Safe Luau Lifecycle:** Register event connections with `maid:Give(...)` and prefer recursive `task.delay` checks over infinite `while ... do task.wait() end` loops so `Window:Unload()` / `:Destroy()` cleans up cleanly.
5. **Respect Real Roblox Clipping:** Standard `Frame` clips descendants as a sharp rectangle (`rx = 0`); only `CanvasGroup` supports rounded clipping.
6. **Pull Requests:** Fork the repository, create a feature branch, test your changes, and open a clear pull request describing what changed and why.

## License

By contributing, you agree that your contributions will be licensed under the [MIT License](./LICENSE).
