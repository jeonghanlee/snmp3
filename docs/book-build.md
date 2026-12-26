# Build the documentation book

You build this book from the Markdown sources with mdBook in a container. The build copies every non-Markdown file under `docs` into the output, so a step after the build removes the files that no page links to, and a last step checks the internal links.

## Prerequisites

- Docker, with the image `jeonghanlee/mdbook:0.5.4` available locally. The image carries mdBook 0.5.4 and no plugin.
- A checkout of the repository, with the current directory at its root.
- Perl.

## Steps

1. To build the book into `public`, run this command from the checkout root:

    ```bash
    docker run --rm --user "$(id -u):$(id -g)" -v "$PWD:/work" -w /work jeonghanlee/mdbook:0.5.4 mdbook build
    ```

    The build reads `book.toml` and `docs/SUMMARY.md`. The output holds no line that begins with `WARN` or `ERROR`; mdBook can end with status 0 after such a line, so read the output and treat the line as a failed build.

2. To remove the files that no page links to, run:

    ```bash
    rm -rf public/snmp-performance/tools
    rm -rf public/snmp-performance/inputs
    rm -rf public/snmp-performance/results
    rm -rf public/powernet-460-review/evidence
    ```

    The pages under `docs/snmp-performance` link to the two data files, `inputs/ap8932-oids.tsv` and `results/reference-run.json`, through repository URLs. The remaining files are tools and evidence that the build copies from `docs`.

3. To check the internal links and anchors of the pages, run:

    ```bash
    perl tests/book/check_book.pl public
    ```

    It prints one line for each broken link and a last line with the number of pages, of links and of broken links, and it ends with status 0 when no link is broken.

## Verification

Build output ends with these lines:

```text
 INFO Book building has started
 INFO Running the html backend
 INFO HTML book written to `/work/public`
```

List the non-HTML files that remain below the two page directories:

```bash
find public/snmp-performance public/powernet-460-review -type f ! -name '*.html'
```

The command prints nothing. The last line of step 3 ends with `0 broken`. Confirm `public/index.html` exists and open it in a browser to follow the navigation to each page. The directory `public` is excluded from source tracking.

The GitHub Actions workflow `.github/workflows/docs.yml` runs the same build, cleanup, and checks, fails on a `WARN` or `ERROR` line of the build, then checks that the build left `docs` unchanged and deploys the book to GitHub Pages.
