# CI/CD Pipeline Integration: Report

**Group members:** Anar Mammadl (individual submission, no group)

**GitHub repository:** https://github.com/An204o/terraform-docker-cicd-pipeline
**Successful workflow run (push-triggered):** https://github.com/An204o/terraform-docker-cicd-pipeline/actions/runs/47663680931

## Deployment setup
**Local Docker (Option A).** The project is the Flask + Redis persistent visit counter from the Terraform assignment
(2 containers, network `visit-net`, named volume `redis-data`, Redis AOF persistence).
GitHub Actions connects to the environment through its own **GitHub-hosted `ubuntu-latest` runner**, which ships with a
Docker daemon. The Terraform `kreuzwerker/docker` provider talks to that daemon over `/var/run/docker.sock`, so the
containers are deployed on the runner itself. No secrets, SSH keys or cloud credentials are needed. The runner is
ephemeral, so the workflow ends with `terraform destroy` (`if: always()`).

## Requirements covered
| # | Requirement | Where / evidence |
|---|---|---|
| 1 | Git/GitHub | Repo contains app code (`app/`), Dockerfile, `.tf` files, `.github/workflows/ci-cd.yml` |
| 2 | Automated CI trigger | Workflow triggers on `push`/`pull_request` to `main` (+ `workflow_dispatch`). The run above was started by a **push** (commit `03513be`). |
| 3 | GitHub Actions (builder) | checkout -> `docker build` -> `terraform init/fmt/validate/plan/apply` (`evidence/ci-run/01`, `02`) |
| 4 | Terraform (deployer) | `Apply complete! Resources: 6 added` (`02-terraform-apply.png`) |
| 5 | Docker (runtime) | `docker ps` shows `app` + `redis` on `visit-net`; readiness check, then `test.sh` verifies name-based communication and that the counter survives recreating Redis; second plan "No changes"; then destroy (`03`-`06`) |

## Verification evidence
Images in `evidence/ci-run/` (rendered from the real Actions job log, `actions-job.log`):
`01-workflow-steps` (all 13 steps success), `02-terraform-apply`, `03-docker-ps-network`, `04-functional-test`
(counter 5 before and after recreate, PASS), `05-no-changes`, `06-destroy` (6 destroyed).
