# danger.systems

# Export a JSON report for the Danger Comment workflow.
danger.import_dangerfile(gem: 'danger-pr-comment')

has_app_changes = !git.modified_files.grep(/lib/).empty?
has_spec_changes = !git.modified_files.grep(/spec/).empty?

warn("There're library changes, but not tests. That's OK as long as you're refactoring existing code.", sticky: false) if has_app_changes && !has_spec_changes

message('We really appreciate pull requests that demonstrate issues, even without a fix. That said, the next step is to try and fix the failing tests!', sticky: false) if !has_app_changes && has_spec_changes

changelog.check!
toc.check!

# Focused or skipped examples would leave the build green while running a subset of tests.
(git.modified_files + git.added_files).grep(/\Aspec/).each do |file|
  next unless File.file?(file)

  contents = File.read(file)
  failure("`xit` or `fit` left in tests (#{file})") if contents.match?(/^\s*[xf]it\b/)
  failure("`fdescribe` left in tests (#{file})") if contents.match?(/^\s*fdescribe\b/)
end
