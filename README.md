# py Download Website

A static landing/download page for py Windows release 21.06.04.

## Preview locally

Open `index.html` in a browser. The page's app download button points to the included ZIP in `downloads/`.

## Publish with GitHub Pages

1. Create a public GitHub repository for the download site.
2. Upload the **contents** of this folder to the repository root (not the containing folder).
3. Ensure `index.html`, `assets/`, and `downloads/py-windows-release-21.06.04.zip` are in the repository.
4. In the repository, open **Settings → Pages**.
5. Choose **Deploy from a branch**, select the default branch and `/ (root)`, then save.
6. Open the GitHub Pages URL shown on the Pages settings screen.

The site is static and does not require a server, database, API key, or build step. Large binaries should be hosted as GitHub Releases or another file host if they exceed the repository's file-size limits; update the download href in `index.html` to the final release URL in that case.

## Release update

When publishing a new py version, replace the ZIP under `downloads/` and update the versioned download links and release labels in `index.html`.

## Prerequisites

The release ZIP contains `Prerequisites/` with fallback scripts and official installer shortcuts. The helper can download and install Python 3.13.17 x64 if no suitable Python 3.10+ runtime exists, then optionally download/open Ollama's official Windows installer. The binaries are fetched on demand: the Python installer could not be fetched into the build container, and Ollama's Windows installer is too large to bundle reliably here. The helper installs no Python packages, includes no pip component, and creates no virtual environment. Required Python modules must already be present in the selected interpreter.
