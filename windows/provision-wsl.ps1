wsl.exe --install --no-distribution
if ($LASTEXITCODE) {
    throw "Failed to install WSL. Please check the logs for details."
}
