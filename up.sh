cat > .env <<EOF
USERNAME=$(id -un)
USER_UID=$(id -u)
GROUPNAME=$(id -gn)
USER_GID=$(id -g)
EOF

podman compose up -d --build
