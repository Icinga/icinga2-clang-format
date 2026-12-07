# SPDX-FileCopyrightText: 2026 Icinga GmbH <https://icinga.com>
# SPDX-License-Identifier: GPL-3.0-or-later

ARG UBUNTU_VERSION=26.04

FROM ubuntu:${UBUNTU_VERSION}

ARG UBUNTU_CODENAME=resolute
ARG CLANG_FORMAT_VERSION=23

ADD --chmod=0644 https://apt.llvm.org/llvm-snapshot.gpg.key /etc/apt/keyrings/apt.llvm.org.asc

RUN apt-get update && \
    apt-get install -y --no-install-recommends ca-certificates && \
    echo "deb [signed-by=/etc/apt/keyrings/apt.llvm.org.asc] https://apt.llvm.org/${UBUNTU_CODENAME}/ llvm-toolchain-${UBUNTU_CODENAME}-${CLANG_FORMAT_VERSION} main" \
        > /etc/apt/sources.list.d/apt.llvm.org.list && \
    apt-get update && \
    apt-get install -y --no-install-recommends clang-format-${CLANG_FORMAT_VERSION} git && \
    rm -rf /var/lib/apt/lists/* && \
    ln -s clang-format-${CLANG_FORMAT_VERSION} /usr/bin/clang-format && \
    ln -s git-clang-format-${CLANG_FORMAT_VERSION} /usr/bin/git-clang-format && \
    # Icinga 2 is usually bind-mounted from the host and owned by a different user.
    git config --system --add safe.directory /icinga2 && \
    clang-format --version

WORKDIR /icinga2

# Format the lines changed since master, as the clang-format workflow asks contributors to do.
# The index's stat data stems from the host. Inside the container, files may look modified anyway,
# e.g. due to different UIDs. Then git clang-format refuses to proceed due to "unstaged changes".
# Refreshing the index compares the contents of such files and updates their stat data.
CMD ["bash", "-ec", "git update-index -q --refresh; exec git clang-format --extensions c,h,cpp,hpp \"$(git merge-base HEAD origin/master)\""]
