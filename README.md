# Catshop - CI/CD Pipeline
## Architecture

```mermaid
flowchart TD
    A[GitHub Actions] --> B[Build and publish to GHCR]
    B --> C[Test image by digest]
    C --> D[Terraform Edge]
    D --> E[Integration deployment]
    E --> F[Health and readiness checks]
    F --> G[Manual approval]
    G --> H[Production deployment]

    I[Caddy] --> J[Edge nginx]
    J --> K[Integration proxy]
    J --> L[Production proxy]

    K --> M[2 application replicas]
    L --> N[2 application replicas]

    M --> O[Integration PostgreSQL]
    N --> P[Production PostgreSQL]

    Q[VictoriaMetrics] --> J
```

## Environments

| Environment | URL |
|---|---|
| Integration | https://grizik.tech/YuriiSushko/integration/ |
| Production | https://grizik.tech/YuriiSushko/prod/ |

Both environments use the same Docker image digest and separate databases, secrets and configuration.

## Deploy with GitHub Actions

The `integration` and `prod` GitHub environments each need their own `DB_PASSWORD` and `APP_SECRET` secrets and a `CAT_GREETING` variable. Production requires reviewer approval and deploys only from `main`.

1. Open [Lab 5 deployment](https://github.com/YuriiSushko/ci-cd-labs/actions/workflows/lab-05.yml) in **Actions**. Select **Run workflow**, choose `main` and leave **Remove Lab 04 containers** unchecked. Use that option only when retiring a Lab 04 stack that still occupies the course port.
2. Click **Run workflow** and open the new run. Wait for `build`, `resolve`, `edge` and `integration` to pass. The workflow builds one image, tests it by digest and deploys it to integration.
3. Check [integration readiness](https://grizik.tech/YuriiSushko/integration/ready) for `"ready": true` and `"store": "postgres"`. Try the [catalogue](https://grizik.tech/YuriiSushko/integration/cats) before approving.
4. In the run, click **Review deployments**, select **prod**, then click **Approve and deploy**.
5. Once `prod` passes, compare the two `/version` responses below. The `sha` and `digest` should match, while the `config` hashes in `/ready` should differ. The run's **Artifacts** section contains the `promotion` report.

Pushes to `main` that change `lab-05/**` (except `lab-05/PROMOTION.md`) or `.github/workflows/lab-05.yml` start the same workflow automatically. Pull requests only plan infrastructure changes.

## Explore the deployed service

Open either environment link above to view the first page of the catalogue as JSON. Use these links to explore the API in your browser.

| Endpoint | Integration | Production | What to check |
|---|---|---|---|
| `/cats?page=2` | [Page 2](https://grizik.tech/YuriiSushko/integration/cats?page=2) | [Page 2](https://grizik.tech/YuriiSushko/prod/cats?page=2) | Change `page` to browse the catalogue. |
| `/health` | [Health](https://grizik.tech/YuriiSushko/integration/health) | [Health](https://grizik.tech/YuriiSushko/prod/health) | A running app returns `ok`. |
| `/ready` | [Readiness](https://grizik.tech/YuriiSushko/integration/ready) | [Readiness](https://grizik.tech/YuriiSushko/prod/ready) | Check database connectivity and the configuration hash. |
| `/version` | [Version](https://grizik.tech/YuriiSushko/integration/version) | [Version](https://grizik.tech/YuriiSushko/prod/version) | Compare the Git commit and image digest. |
| `/whoami` | [Replica](https://grizik.tech/YuriiSushko/integration/whoami) | [Replica](https://grizik.tech/YuriiSushko/prod/whoami) | Refresh several times to see which replica answered. |
| `/visits` | [Visits](https://grizik.tech/YuriiSushko/integration/visits) | [Visits](https://grizik.tech/YuriiSushko/prod/visits) | Each request increments that environment's database counter. |

## Infrastructure

Terraform manages three independent remote HTTP states:

- lab-05-edge
- lab-05-integration
- lab-05-prod

Authentication uses short-lived credentials obtained through GitHub OIDC. State locking prevents concurrent modifications.

## Monitoring

VictoriaMetrics collects metrics from all four application replicas
every 30 seconds. Application logs are written to stdout in JSON format.

Public requests to `/metrics` return `403` by design. Run the [monitoring queries](lab-06/QUERIES.md) in [VictoriaMetrics](https://grizik.tech/obs/vmui/) to view the collected data.

## Running locally

```bash
cd lab-05/app
docker build -t catshop .
docker run --rm -p 127.0.0.1:8080:8080 catshop
```

Open http://localhost:8080/cats.

Without a database connection, the application uses local file storage.

## Lab implementations

| Lab | Topic | Pull request |
|---|---|---|
| 01 | Docker and Compose | [PR #1](https://github.com/YuriiSushko/ci-cd-labs/pull/1) |
| 02 | Testing and publishing | [PR #2](https://github.com/YuriiSushko/ci-cd-labs/pull/2) |
| 03 | Reusable workflows and caching | [PR #3](https://github.com/YuriiSushko/ci-cd-labs/pull/3) |
| 04 | Terraform | [PR #4](https://github.com/YuriiSushko/ci-cd-labs/pull/4) |
| 05 | Environments and promotion | [PR #5](https://github.com/YuriiSushko/ci-cd-labs/pull/5) |
| 06 | Observability | [PR #7](https://github.com/YuriiSushko/ci-cd-labs/pull/7) |

## Known limitations

- Container logs are lost when containers are removed.
- Resource saturation is not measured.
- Both environments depend on the same physical server.

# catshop-labs — your repository for the whole course

One repository. One folder per lab. Every lab lands here, so by December this repo *is* your
portfolio: a commit history that shows an application going from a laptop to production.

A folder appears when its lab is announced. Each one arrives with the application and its fixtures
already in it — what is **missing** from a lab folder is the work, and that is what you write.

| Folder | What it is | Due | Points |
|---|---|---|---|
| `lab-01/` | containers and the image | **Thu 12 Nov** | 10 |
| `lab-02/` | test, build, publish | **Wed 25 Nov** | 10 |
| `lab-03/` | a pipeline that does not repeat itself | **Wed 2 Dec** | 10 |
| `lab-04/` | infrastructure as code, on the course server | **Fri 12 Dec** | 10 |
| `lab-05/` | two environments, one artifact | **Wed 16 Dec** | 10 |
| `lab-06/` | make it say how it is doing | **Fri 18 Dec** | 10 |
| `lab-06/` **· the milestone** | the six labs, read as one thing | **Fri 18 Dec** | **40** |
| | | | **100** |

All deadlines 23:59 Kyiv. Titles and dates can both move while the course is running; this
table is the one that is right, and each lab's own `ASSIGNMENT.md` repeats it.

**There is no separate final.** Lab 6 is the milestone project: 10 points as a lab, and 40 more for
what the other five already built — one pipeline that goes from a commit to two running
environments, the answers you wrote in six pull requests, and the setup judged as a whole. It asks
for no new work. `lab-06/ASSIGNMENT.md` section 3 is the whole rubric, and it is worth reading in
week one rather than in the last week, because almost everything it scores is something you either
did or did not do along the way.

**Bonuses are on top.** Every lab carries them, none of them can cost you marks, and across six labs
they are the cheapest points available.

**Labs overlap.** An earlier one is still open when the next appears — that is slack for a bad week,
not extra work. The content is serial, so putting one off blocks the next.

---

## Setting your repository up — once

**1 · Make your own copy.** Click **Use this template → Create a new repository** on
[catshop-labs](https://github.com/kse-ci-cd-basics-course/catshop-labs). Name it whatever you like.
Keep it public, or add me as a collaborator if you make it private.

**2 · Send me the URL.** Once, at the start. Every lab after this is a pull request in that same repo.

**3 · Add this repository as `upstream`**, so you can pull each new lab folder when it opens:

```bash
git remote add upstream https://github.com/kse-ci-cd-basics-course/catshop-labs.git
git pull upstream main --allow-unrelated-histories    # first time only
git pull upstream main                                # every lab after that
```

---

## How a lab is passed

**1 · A lab opens at the lecture.** The folder appears, and its `ASSIGNMENT.md` tells you the
sections, what each one is checked on, and what has to go in the pull request.

**2 · Work on a branch named after the lab.**

```bash
git switch -c lab-01
```

**3 · Push. The pipeline grades you.** Every lab has its own workflow, which runs only when that
lab's folder changes. You get one named check per section:

```
✓ section · dockerfile          17 checks
✓ section · hardening           15 checks
✓ section · compose             18 checks
– section · wiremock (bonus)    never fails the build
```

Click any check to see the table: every check that passed, every one that failed, and why. **That
table is the whole rubric — there is nothing hidden behind it.** Push early and push often; the
pipeline is how you find out where you stand, and it costs you nothing to run.

**4 · Open a pull request when you are ready** — from your `lab-01` branch into **`main` of your own
repository**. Not into the course repository; check the base before you click. The template asks you
for three things, and each is worth marks:

- the **alternatives** you considered, and the price of the one you chose
- the **measurements** the assignment asked for — build times, image sizes, the error text
- your **AI-tool disclosure**: which tool, what you asked, how you changed the output

**Keep each answer to one or two lines.** These are read as evidence, not as an essay — the numbers
and the one-line reason are what earn the marks, and padding does not. A pull request with an empty
template section is sent back automatically, before anyone reads it.

**5 · Hand it in.** Open a submission issue in
[catshop-submissions](https://github.com/kse-ci-cd-basics-course/catshop-submissions/issues/new/choose)
with the pull request URL. **Opening that issue is what submits the lab, and its timestamp is your
submission time** — I do not watch your repository, so a pull request nobody told me about is not a
submission.

**6 · I review the diff**, not a grade in a spreadsheet. Reply to the comments. One resubmission is
allowed within a week of the review.

**7 · Merge it.** The folder is then frozen. A later lab never edits an earlier lab's folder, which
is why its checks keep passing for the rest of the course.

---

## How it is marked

| | Decided by |
|---|---|
| **Correctness** | the required sections are green |
| **Engineering quality and reasoning** | the pull request: alternatives, price, readable configuration, no secrets where they do not belong |
| **Automation and reproducibility** | it works from code, on a clean machine, not from steps you performed by hand |

Half the mark is the automated checks. A **red required section** costs correctness marks; a **bonus
section** runs with `continue-on-error`, so it can only ever add.

Two things score zero regardless of how green the checks are:

- **a committed `.env`** — the checks read your git *history*, not just your working tree. A secret
  that was ever committed is a leaked secret. Remove it and rotate the value.
- **configuration you cannot explain.** Copying from documentation, a blog post or a classmate is
  fine and is part of the real job — *when you name the source in the pull request and can explain
  every line*. Submitting configuration whose behaviour you cannot explain is not.

After the deadline, the maximum for that lab is 80% of its points.

---

## Where to look things up

**[catshop-examples](https://github.com/kse-ci-cd-basics-course/catshop-examples)** has the same
application built one step at a time: a Dockerfile, then the build cache measured across eight
scenarios, then multi-stage, then Compose, then Postgres, then a stubbed partner API, then closed
networks. Each step has its own README with the commands and the expected output.

**Read it, run it, diff the steps against each other.** The folder layout differs from yours and the
measurements come from a different machine, but every mechanism you need is demonstrated there with
its output shown.

```bash
diff -ru -x README.md -x .env 2-compose-postgres-no-volume 3-compose-postgres-volume
```

That diff is persistence, entire: one mount and one `volumes:` key.

---

## Before you push

```bash
cp lab-01/.env.example lab-01/.env     # never commit .env
git check-ignore lab-01/.env           # must print the path. If it prints nothing, stop
```
