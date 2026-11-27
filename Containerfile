FROM ubuntu:26.04

RUN apt-get update && apt-get install -y --no-install-recommends \
      openssh-server sudo git curl ca-certificates build-essential \
    && rm -rf /var/lib/apt/lists/*

ARG USERNAME
ARG USER_UID
ARG GROUPNAME
ARG USER_GID

RUN set -eu; \
    if [ -z "${USERNAME}" ] || [ -z "${USER_UID}" ] || [ -z "${GROUPNAME}" ] || [ -z "${USER_GID}" ]; then \
      echo "Pass USERNAME, USER_UID, GROUPNAME and USER_GID as --build-arg" >&2; exit 1; \
    fi; \
    old_user="$(getent passwd "${USER_UID}" | cut -d: -f1 || true)"; \
    if [ -n "${old_user}" ] && [ "${old_user}" != "${USERNAME}" ]; then \
      userdel -r "${old_user}" 2>/dev/null || userdel "${old_user}"; \
    fi; \
    if getent group "${GROUPNAME}" >/dev/null; then \
      if [ "$(getent group "${GROUPNAME}" | cut -d: -f3)" != "${USER_GID}" ]; then \
        groupmod -g "${USER_GID}" "${GROUPNAME}"; \
      fi; \
    elif getent group "${USER_GID}" >/dev/null; then \
      groupmod -n "${GROUPNAME}" "$(getent group "${USER_GID}" | cut -d: -f1)"; \
    else \
      groupadd -g "${USER_GID}" "${GROUPNAME}"; \
    fi; \
    if ! id "${USERNAME}" >/dev/null 2>&1; then \
      useradd -m -u "${USER_UID}" -g "${GROUPNAME}" -s /bin/bash "${USERNAME}"; \
    fi; \
    echo "${USERNAME} ALL=(ALL) NOPASSWD:ALL" > "/etc/sudoers.d/${USERNAME}"; \
    chmod 0440 "/etc/sudoers.d/${USERNAME}"

RUN mkdir -p /run/sshd && ssh-keygen -A \
 && sed -i 's/^#\?PasswordAuthentication.*/PasswordAuthentication no/' /etc/ssh/sshd_config

EXPOSE 22
CMD ["/usr/sbin/sshd", "-D", "-e"]

