py prerequisite fallback
========================

Run "Install py with prerequisites.bat" from the extracted py release folder.

The helper checks for a 64-bit Python 3.10+ runtime and Ollama. If Python is
missing, it asks before downloading the official Python 3.13.17 x64 installer
and installing it for the current Windows user. Ollama is optional; if missing,
the helper asks before downloading and opening the official Windows installer.

The .exe installers are downloaded on demand into Prerequisites\Installers.
They are not embedded in the release ZIP. The helper does not install third-party
Python packages, include pip, or create a virtual environment. The py installer
checks for required modules and reports missing ones instead of installing them.
