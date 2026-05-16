set positional-arguments := true

default: build

# Build the Arch Linux dev container image
build username="":
    @echo "Building arch-dev image..."
    docker build --platform linux/amd64 --build-arg CHEZMOI_USER={{username}} -t arch-dev .

# Build and run the container in background
run username:
    @echo "Building and starting arch-dev container..."
    docker build --platform linux/amd64 --build-arg CHEZMOI_USER={{username}} -t arch-dev .
    docker run --platform linux/amd64 --privileged -d --name arch-dev arch-dev

# Exec into the running container
enter:
    docker exec -it arch-dev zsh

# Cleanup: stop and remove the container
rm:
    docker rm -f arch-dev 2>/dev/null; true

# View HAPI service status
status:
    docker exec arch-dev systemctl status hapi-hub hapi-runner

# View HAPI journal logs
logs:
    docker exec arch-dev journalctl -u hapi-hub -u hapi-runner -f

# Build, run, and immediately enter
up username:
    docker build --platform linux/amd64 --build-arg CHEZMOI_USER={{username}} -t arch-dev .
    docker run --platform linux/amd64 --privileged -d --name arch-dev arch-dev
    docker exec -it arch-dev zsh
