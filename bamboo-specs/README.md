# Bamboo Specs

YAML specs for the Bamboo plan and deployment project of the WordPress plugin. Everything lives in
[`bamboo.yml`](./bamboo.yml), the only file Bamboo reads. The setup follows `wink-travel/supplier-gateway`:
**build once, deploy anywhere**.

**This repository is public. Never put a credential in these files.** `node scripts/verify-bamboo-specs.mjs` rejects the
common token shapes, inline `${bamboo.VAR}` (except the build number in a release name), the `anonymous` role, CRLF and
any spec file other than `bamboo.yml`.

| What | Does |
| --- | --- |
| Plan `IN-WP` (Integrations) | Stage `Test`: PHP checks, PHPUnit and the `scripts/*.test.bash` suites. Stage `Package`: `scripts/buildPackage.bash`. Polls `master` every 3 minutes; only `master` is packaged. |
| Plan `IN-WPPR` (Integrations) | Tests a pull request that is ready for review, merged into `master`, in a container. Publishes nothing. See [`ci/pull-request`](../ci/pull-request/README.md). |
| Deployment "WordPress Plugin Delivery" | Source plan `IN-WP`, releases `release-<build number>`. Environment `WordPress.org` has **no trigger**: deploy by hand. |
| `WS-WP`, `WP-WP`, deployment "WordPress Plugin" | Retired and switched off. Delete them in the Bamboo UI, then remove them from `bamboo.yml`. |

## The package

One build of one commit produces:

- `plugin-bundle.tgz`: the plugin files (committed files minus `.distignore`) with the version written into them, the
  WordPress.org icons, `release.txt` (`<version> <commit>`) and the publish and record scripts. The deployment uses only
  this.
- `wink2travel-<version>.zip`: the same plugin files, to install by hand and try.

The version is what `git-cliff` works out from the commits since the latest tag. Merges between two releases therefore
share a version number.

## Releasing

1. Merge to `master`. `IN-WP` builds a package.
2. In Bamboo, deploy that release to `WordPress.org`. It syncs `trunk` and `assets`, commits, and creates
   `tags/<version>`.
3. The same task then records the release: tags the published commit, creates the GitHub release and opens a pull request
   with the changelog and version. **Merge that pull request**, keeping `[no ci]` in its title.

Safety rules of the publish step:

- A published version is permanent. Deploying the identical package again changes nothing (and retries the recording);
  a different package with a published version is refused. Run `IN-WP` again to get the next version.
- A version older than the one WordPress.org serves is refused. There is no rollback: fix forward.

If only the recording fails, the deployment is marked failed but **the plugin is published**. Fix the cause and deploy the
same release again, or run `./release.bash --commit <sha> --version <version> --if-new` from a checkout.

A deployment runs the scripts **bundled in the release**, so a script fix reaches only packages built after it.

## Variables

| Bamboo variable | What |
| --- | --- |
| `WORDPRESS_SVN_USERNAME`, `WORDPRESS_SVN_PASSWORD` (global) | The WordPress.org SVN account. The password goes to `svn` on stdin and is never on a command line or in the log. |
| `GITHUB_PRIVATE_ACCESS_KEY_SECRET` | Used to record the release: contents and pull requests write on this repository, owned by an organisation admin (only admins may create version tags). |

## Agent

Any agent may run the jobs and the deployment, so every agent needs PHP 8.2+, `composer`, `git-cliff`, `gh`,
`svn` 1.10+ (`brew install subversion`), `rsync` and `zip`.

## First scan

1. Create the Bamboo project `IN` (Integrations) if it does not exist.
2. `node scripts/verify-bamboo-specs.mjs` passes; paste `bamboo.yml` into Bamboo's Specs validator.
3. The linked repository `wink-wordpress-plugin` tracks `master` with Bamboo Specs enabled for "All projects". Scan.
4. Check that `WS-WP` and `WP-WP` are disabled **before the first publish**.
