# Persistent Visit Counter: Terraform + Docker (Option 2)

Flask (`app`) increments a visit counter in Redis (`redis`). Both containers sit on the user-defined
network `visit-net`; Flask reaches Redis by hostname `redis`. Redis runs with append-only persistence
(`--appendonly yes`) on the named volume `redis-data`, so the counter survives container loss.
Only Flask is published (`127.0.0.1:8080`); Redis has no host port.

**Industry relevance:** stateful services must outlive their containers. Terraform recreates the
ephemeral compute while a named volume + AOF keeps the data, the same pattern as EBS-backed databases.
Extras beyond the lecture: AOF fsync policy, Redis healthcheck, atomic `INCR`, non-root app user,
and an automated destroy/recreate recovery test (`test.sh`).

## Deploy / test / destroy
```bash
terraform init && terraform fmt && terraform validate
terraform plan -out=tfplan && terraform apply tfplan
docker ps && docker network inspect visit-net
curl localhost:8080/ ; curl localhost:8080/count
./test.sh                 # 5 visits -> rm redis -> terraform apply -> counter unchanged
terraform plan            # expect: No changes
terraform destroy
```
Behind a TLS-intercepting proxy, set `build_args`, `build_network_mode` and an `app/extra-ca.crt`
(all git-ignored / optional). `evidence/full-run.log` is the complete terminal transcript of the required command sequence; `evidence/screenshots/` has one image per step (rendered from that captured output).

## CI/CD (GitHub Actions)
`.github/workflows/ci-cd.yml` runs on every push/PR to `main` (and manually via *workflow_dispatch*):
checkout -> `docker build` -> `terraform init/fmt/validate/plan/apply` (Docker provider, deployed on the
runner's Docker daemon) -> `docker ps` / `network inspect` -> `./test.sh` (redis recreated, counter preserved)
-> second `terraform plan -detailed-exitcode` (must be clean) -> `terraform destroy`.
No secrets are required: the runner's local Docker daemon is the target environment.

See `REPORT.md` for the CI/CD verification summary and `evidence/ci-run/` for the Actions run evidence.
