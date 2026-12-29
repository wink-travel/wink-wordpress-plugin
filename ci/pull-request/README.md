# Pull request builds

Bamboo plan `IN-WPPR` tests a branch before it is merged. It publishes nothing and deploys nothing. Bamboo posts the result on
the commit, so it shows on the pull request.

| Part | Runs | What it does |
| --- | --- | --- |
| The script in `IN-WPPR` (`bamboo-specs/bamboo.yml`) | on the agent | merges the branch into `master` (nothing is pushed), exports the result, starts the build container, removes it |
| `Dockerfile` | builds the image | PHP, Composer and the tools of the script tests |
| `test.sh` | in the container | the PHP checks, PHPUnit and the script suites, as in `IN-WP` |

**What is tested:** the branch merged into `master` as it is when the build starts, so a branch that is behind is tested with
what `master` has now. A branch that conflicts with `master` fails at once and lists the files.

**When:** a pull request that is ready for review is queued by itself, each commit once, one build at a time. A draft, a pull
request from a fork and one that changes `bamboo-specs/` are not. To repeat a build, rerun it in Bamboo.

**Isolation:** no folder and no variable of the agent is passed to the container, so a branch cannot reach what the agent
deploys with. The Docker volume `wink-pr-wink-wordpress-plugin-cache` keeps downloaded Composer packages between builds. Two limits:

- The container has network access, to download packages.
- The script on the agent comes from `bamboo-specs/bamboo.yml`. Read a pull request that changes that file before you build it.

## Changing it

`test.sh` is taken from the branch, so a pull request that changes it is tested with its own version. `Dockerfile` is taken
from `master`, because building an image runs outside the container: change it in a pull request of its own. A
change of the plan takes effect once Bamboo has read `bamboo-specs/bamboo.yml` from `master`: paste the file under **Specs > Validate** first.

To start with an empty cache: `docker volume rm wink-pr-wink-wordpress-plugin-cache`.
