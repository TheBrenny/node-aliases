pushd $env:USERPROFILE\.ssh\_bao
docker compose exec openbao bao $args
popd