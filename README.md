# BioLean Review

A corpus and static review interface for biological model theorems and empirical claim specifications in Lean 4. Each record presents an English statement, assumptions, limitations, Lean code, and references for comparison by human reviewers.

Repository: [iharuto/biolean-review](https://github.com/iharuto/biolean-review). GitHub Pages deployment verification is pending. A published URL should be taken from a successful deployment or the repository's Settings → Pages page.

## Corpus

The initial corpus contains 150 records and 38 source records.

| Domain | Model theorems | Empirical claim definitions | Total |
| --- | ---: | ---: | ---: |
| Genetics and sequences | 35 | 15 | 50 |
| Population and reaction models | 35 | 15 | 50 |
| Neuroscience | 35 | 15 | 50 |
| **Total** | **105** | **45** | **150** |

The 105 proofs establish mathematical properties within the stated models. The 45 empirical claims are proposition definitions; they do not prove experimental findings. The initial corpus was prepared with AI assistance and has not received independent human expert review. It includes helper lemmas and counting properties, rather than 150 independent biological discoveries.

The interface supports filtering, source inspection, comparison with the complete Lean module, and four separate review assessments. Review drafts can be stored locally and exported or imported as JSON. Shared reviews are GitHub Issues, read during the static build.

The application has no persistent application server, database, or paid LLM API dependency. Hosting and automation remain subject to the relevant GitHub account's terms and quotas.

## Local setup

Requirements are Python 3.10 or later, Node.js 18 or later, and `lake` from Lean **4.19.0**. No additional Python or JavaScript packages are required. Lean dependencies are the bundled `Std` and `Std.Internal.Rat`; Mathlib is not used.

Follow the [official Lean installation instructions](https://lean-lang.org/install/) if needed. The version is pinned in `lean-toolchain`. Run from the project root:

```bash
python3 -m unittest discover -s tests
node --test tests/app.test.mjs
python3 scripts/verify.py
python3 scripts/build.py
python3 -m http.server 8000 --directory dist
```

Open <http://localhost:8000>. Opening `index.html` directly as a local file can prevent the browser from fetching the corpus.

On Linux x86_64, the included installer downloads the pinned official distribution and checks its SHA-256 digest:

```bash
bash scripts/install_lean.sh
python3 scripts/verify.py --lake "${TMPDIR:-/tmp}/biolean-toolchain/lean-4.19.0-linux/bin/lake"
python3 scripts/build.py
```

If `BIOLEAN_TOOLCHAIN_DIR` is set, adjust the `--lake` path accordingly. On other platforms, use the official Lean/Elan installation.

`verify.py` compiles every declaration and checks declaration kinds, axiom dependencies, and prohibited incomplete-proof constructs. It writes `build/verification.json` and `build/lean-audit.txt`. `build.py` requires a successful verification report matching the current corpus and writes the static site to `dist/`. Rerun verification after changing claims, Lean modules, or sources.

## GitHub configuration

`data/config.json` identifies the repository as `iharuto/biolean-review`. The workflow **Verify Lean and publish corpus** verifies the source, reads structured Issue reviews, builds the site, and is configured to deploy the `main` branch through GitHub Pages. Pull requests run verification without deployment. These instructions describe the workflow configuration, not a completed deployment.

To use an existing repository, add the source, set `repository` to `owner/repository` in `data/config.json`, and enable Issues, Actions, and GitHub Pages with GitHub Actions as the publishing source. A `null` repository setting disables the GitHub submission link; local reading and draft export still work.

To create a separate **new public repository**, extract a source ZIP into a new directory without an existing `.git` directory. Git and the [GitHub CLI](https://cli.github.com/) are required:

```bash
gh auth login
bash scripts/bootstrap_github.sh your-new-repository-name
```

The script creates a public repository under the authenticated account, sets the repository configuration, commits and pushes the source, enables Pages through Actions, and starts the workflow. It refuses an existing repository or a directory already containing `.git`. Configure your own Git `user.name` and `user.email` before the initial commit. Do not use this bootstrap script to populate the existing `iharuto/biolean-review` repository.

Check the workflow result in Actions. After a successful deployment, the `github-pages` environment or Settings → Pages reports the actual site URL.

## Community review

Open a claim's review panel, assess the four dimensions, and give the reasons for your judgments. The GitHub submission link opens an Issue creation page for inspection and submission. **Saving a browser draft or exporting JSON does not share a review.** A submitted Issue appears on the site after a successful review import and rebuild.

Long reviews can be exported as a single-review JSON object and pasted into the JSON import Issue Form. A separate field-based Issue Form is also available. Reviewer identity comes from the GitHub Issue author, not a name supplied inside the JSON.

Each review is attached to a digest of the claim metadata, its complete Lean module, and the referenced source records. Changes to any of these inputs make the review stale. For each account and current claim revision, the latest valid Issue by **creation time** is displayed. Comments or other updates to an older Issue do not change this ordering.

Review counts and favorable assessments do not certify biological truth. The [review policy](docs/review-policy.md) specifies the assessment dimensions, revision handling, and withdrawal rules.

## Scientific scope and limitations

Model theorems cover sequence transformations, finite genetic-code tables, Mendelian combinations, population and stoichiometric balances, Boolean circuits, and spike or sleep-label counts. They do not establish solutions of biological differential equations, the effects of interventions on real neural circuits, or experimental reproducibility.

Empirical claims are candidate formal specifications of observations reported in particular primary studies. They are predicates over observation records with selected conditions and comparison directions. They do not fully encode effect sizes, statistical uncertainty, or every experimental detail. The corpus contains no measured-data instances or data reanalysis. Study identifiers help locate the intended experiment; an identifier alone does not formally establish its biological meaning.

References can provide direct empirical support, model background, or motivation only. Each claim records this distinction in `source_refs.role` and its limitations. The scope of source inspection is documented in the [genetics](docs/genetics-audit.md), [population and reaction models](docs/population-audit.md), and [neuroscience](docs/neuroscience-audit.md) audit notes. The [initial release audit](docs/initial-release-audit.md) records corpus checks and unresolved review questions.

## Repository structure

| Path | Contents |
| --- | --- |
| `BioLean/` | Models, theorems, and observation specifications for three domains |
| `data/claims/` | IDs, `title`, `statement`, `explanation`, assumptions, limitations, declaration names, and source references |
| `data/sources/` | Bibliographic records and the scope of source inspection |
| `data/config.json` | Repository and site configuration |
| `web/` | HTML, CSS, and JavaScript without additional runtime dependencies |
| `scripts/` | Verification, review import, static build, and GitHub setup |
| `.github/workflows/` | Pull request checks, Issue import, and Pages deployment configuration |

## Contributions and licensing

See [CONTRIBUTING.md](CONTRIBUTING.md) for corrections to statements, definitions, assumptions, references, and review submissions.

Code is licensed under [MIT](LICENSE). Original corpus descriptions are licensed under [CC BY 4.0](data/LICENSE.md). Referenced articles, databases, and figures retain their respective rights and license conditions. The repository license does not grant permission to redistribute their text or figures.
