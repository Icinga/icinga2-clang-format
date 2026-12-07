# clang-format for Icinga 2

This container image ships the exact clang-format version
the [Icinga 2](https://github.com/Icinga/icinga2) CI uses
to check the formatting of pull requests.

## Usage

Fetch `origin/master` and run the image from your Icinga 2 Git checkout:

```bash
git fetch
docker run --rm -itv "$PWD:/icinga2" -u "$(id -u):$(id -g)" icinga/icinga2-clang-format
```

With rootless Podman, omit the `-u` option:

```bash
podman run --rm -itv "$PWD:/icinga2" icinga/icinga2-clang-format
```

This formats the C/C++ lines changed since `origin/master` according to the `.clang-format` of Icinga 2.
In other words, it runs:

```bash
git clang-format --extensions c,h,cpp,hpp "$(git merge-base HEAD origin/master)"
```

Commit your changes first. git clang-format refuses to touch files with unstaged changes.
If it reformats anything, it lists the changed files and exits with 1.
Review the result with `git diff` and commit it.

## Building

```bash
podman build -t icinga/icinga2-clang-format .
```

The clang-format version is the `CLANG_FORMAT_VERSION` build argument in the `Containerfile`.

## Publishing

The [Container Image](.github/workflows/container-image.yml) workflow builds the image for pull requests
and pushes it to `ghcr.io/icinga/icinga2-clang-format` and `docker.io/icinga/icinga2-clang-format`
for every push to `main` (tag `edge`) and every release (version tags and `latest`).
