# install podman cli.
# see https://github.com/podman-container-tools/podman
# see https://community.chocolatey.org/packages/podman-cli
# renovate: datasource=nuget:chocolatey depName=podman-cli
$podmanVersion = '6.2.1'

choco install -y podman-cli --version $podmanVersion
