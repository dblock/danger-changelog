# Releasing Danger-Changelog

Releases use [ruby-gem-release](https://github.com/dblock/ruby-gem-release) and the manual [Release workflow](.github/workflows/release.yml). Merges do not publish. Every dispatch performs a real release unless it is a dry run. Bundler's local `rake release` tasks are disabled. The workflow and the `ruby-gem-release` gem in [gemfiles/release/Gemfile](gemfiles/release/Gemfile) must be on the same version. Dependabot updates both in one pull request.

## One-Time Setup

Create a GitHub environment named `release` in this repository. Restrict deployment to `master`.

On [RubyGems](https://rubygems.org/gems/danger-changelog/trusted_publishers), add a trusted publisher with repository owner `dblock`, repository name `danger-changelog`, workflow filename `release.yml`, and environment `release`. Set the workflow repository owner to `dblock` and name to `ruby-gem-release`, because publication uses its reusable workflow. No stored API key or OTP is needed.

Branch rules must allow the workflow to push the release and next-version commits to `master` and to create tags.

Verify the setup without releasing:

```sh
gh workflow run release.yml --ref master -f dry-run=true
```

## Release

Follow [Semantic Versioning](https://semver.org/); increment the major version for breaking changes and describe them explicitly. Ensure that `lib/changelog/gem_version.rb` and the `(Next)` section of [CHANGELOG](CHANGELOG.md) name the intended version, and that CI passes on `master`. Do not merge while a release runs.

```sh
gh workflow run release.yml --ref master
```

To release a different version, add `-f version=VERSION`.

The workflow dates the changelog section, runs `bundle exec rake spec`, publishes to RubyGems, pushes the release commit and `vVERSION` tag, creates the GitHub Release with the gem attached, and starts the next patch version.

## Verify and Recover

Verify the published RubyGems version, the tag and GitHub Release, and the next development version on `master`.

Do not rerun a failed publication without checking RubyGems and GitHub first, and never move a pushed tag. Follow the [recovery instructions](https://github.com/dblock/ruby-gem-release/blob/master/RELEASING.md#verify-and-recover) to complete only the missing steps.
