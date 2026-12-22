require 'bundler/gem_tasks'

# Releases run through the GitHub Actions workflow, see RELEASING.md.
%w[release release:rubygem_push release:source_control_push].each do |name|
  Rake::Task[name].clear
  desc 'Disabled; releases run through GitHub Actions, see RELEASING.md'
  task(name) { abort "#{name} is disabled; releases run through GitHub Actions" }
end
require 'rspec/core/rake_task'
require 'rubocop/rake_task'

RSpec::Core::RakeTask.new(:specs)

task default: %i[rubocop specs]

task :spec do
  Rake::Task['specs'].invoke
  Rake::Task['rubocop'].invoke
  Rake::Task['spec_docs'].invoke
end

desc 'Run RuboCop on the lib/specs directory'
RuboCop::RakeTask.new(:rubocop) do |task|
  task.patterns = ['lib/**/*.rb', 'spec/**/*.rb']
end

desc 'Ensure that the plugin passes `danger plugins lint`'
task :spec_docs do
  sh 'bundle exec ruby -rlogger -S danger plugins lint'
end

# ruby-gem-release is only in gemfiles/release.gemfile.
if Gem.loaded_specs.key?('ruby-gem-release')
  require 'ruby-gem-release/workflow/ruby_gem'
  require 'ruby-gem-release/changelog'

  RubyGemRelease::Workflow::RubyGem.new(
    version: RubyGemRelease::Version::RubyConstant.new(path: 'lib/changelog/gem_version.rb', constant: 'VERSION'),
    changelog: RubyGemRelease::Changelog::Intridea.new(placeholder: '* Your contribution here.', date_format: '%Y-%m-%d')
  ).install_tasks
end
