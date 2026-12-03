Write-Host 'Creating the podman machine...'
podman machine init --memory=1024
if ($LASTEXITCODE) {
    throw "Failed to init podman machine. Please check the logs for details."
}
