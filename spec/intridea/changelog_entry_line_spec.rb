require 'spec_helper'

describe Danger::Changelog::ChangelogEntryLine do
  it_behaves_like 'validates as changelog entry line', '* Valid without PR link - [@dblock](https://github.com/dblock).'
  it_behaves_like 'validates as changelog entry line', '* Valid without PR link - [@dblock](https://github.com/dblock).'
  it_behaves_like 'validates as changelog entry line', '* [#1](https://github.com/dblock/danger-changelog/pull/1): Valid with PR link - [@dblock](https://github.com/dblock).'
  it_behaves_like 'validates as changelog entry line', 'Missing star - [@dblock](https://github.com/dblock).'
  it_behaves_like 'validates as changelog entry line', '* [#1](https://github.com/dblock/danger-changelog/pull/1) - Not a colon - [@dblock](https://github.com/dblock).'
  it_behaves_like 'validates as changelog entry line', '* [#1](https://github.com/dblock/danger-changelog/pull/1): No dash [@dblock](https://github.com/dblock).'
  it_behaves_like 'validates as changelog entry line', '* [#1](https://github.com/dblock/danger-changelog/pull/1): No final period - [@dblock](https://github.com/dblock)'
  it_behaves_like 'validates as changelog entry line', '* [#1](https://github.com/dblock/danger-changelog/pull/1): No name.'
  it_behaves_like 'validates as changelog entry line', '* [#1](https://github.com/dblock/danger-changelog/pull/1): No https in github - [@dblock](http://github.com/dblock).'
  it_behaves_like 'validates as changelog entry line', '* [#1](https://github.com/dblock/danger-changelog/pull/1): Extra trailing slash - [@dblock](https://github.com/dblock/).'
  it_behaves_like 'validates as changelog entry line', '# [#1](https://github.com/dblock/danger-changelog/pull/1): Hash instead of star - [@dblock](https://github.com/dblock).'

  it_behaves_like 'does not validate as changelog entry line', 'Missing star, PR and author link.'
  it_behaves_like 'does not validate as changelog entry line', '* '
  it_behaves_like 'does not validate as changelog entry line', '[@dblock](https://github.com/dblock).'
  it_behaves_like 'does not validate as changelog entry line', ' - [@dblock](https://github.com/dblock).'
  it_behaves_like 'does not validate as changelog entry line', '[#1](https://github.com/dblock/danger-changelog/pull/1).'
  it_behaves_like 'does not validate as changelog entry line', '[#1](https://github.com/dblock/danger-changelog/pull/1):  '

  context 'changelog entry line' do
    context 'with GitLab links' do
      it_behaves_like 'valid changelog entry line', '* [#1](https://gitlab.com/group/subgroup/project/-/merge_requests/1): Fix issue - [@contributor](https://gitlab.com/contributor).'
      it_behaves_like 'valid changelog entry line', '* Fix issue - [@contributor](https://gitlab.com/contributor).'
      it_behaves_like 'invalid changelog entry line', '* [#1](https://gitlab.com/group/project/-/merge_requests/1): Fix issue - [@contributor](http://gitlab.com/contributor).'
      it_behaves_like 'invalid changelog entry line', '* [#1](https://gitlab.com/group/project/-/issues/1): Fix issue - [@contributor](https://gitlab.com/contributor).'
    end

    context 'with Unicode descriptions' do
      ['日本語の変更', '修复问题', 'إصلاح المشكلة', 'תיקון שגיאה', 'แก้ไขข้อผิดพลาด', 'सुधार किया', '🚀 Add feature', '👩‍💻 Fix editor', '❌', 'ǅescription', 'Écriture corrigée', 'Исправлена ошибка'].each do |description|
        [nil, '[#1](https://github.com/dblock/danger-changelog/pull/1): '].each do |prefix|
          it_behaves_like 'valid changelog entry line', "* #{prefix}#{description} - [@dblock](https://github.com/dblock)."
        end
      end

      ['lowercase change', 'écriture corrigée', 'исправлена ошибка'].each do |description|
        it_behaves_like 'invalid changelog entry line', "* #{description} - [@dblock](https://github.com/dblock)."
      end

      it 'still reports punctuation problems for uncased descriptions' do
        entry = described_class.new("* 修复问题. - [@dblock](https://github.com/dblock).\n")
        expect(entry.valid?).to be false
        expect(entry.validation_result.errors).to include('has an extra period or comma at the end of the description')
      end
    end

    context 'when without PR link' do
      it_behaves_like 'valid changelog entry line', '* Valid without PR link - [@antondomashnev](https://github.com/antondomashnev).'
    end

    context 'when with PR link' do
      it_behaves_like 'valid changelog entry line', '* [#1](https://github.com/dblock/danger-changelog/pull/1): Valid with PR link - [@dblock](https://github.com/dblock).'
    end

    context 'with security advisory links' do
      [
        '[GHSA-65gq-6f99-pp43](https://github.com/ruby-grape/grape/security/advisories/GHSA-65gq-6f99-pp43)',
        '[GHSA-65gq-6f99-pp43](https://github.com/advisories/GHSA-65gq-6f99-pp43)',
        '[CVE-2026-12345](https://nvd.nist.gov/vuln/detail/CVE-2026-12345)',
        '[CVE-2026-12345](https://www.cve.org/CVERecord?id=CVE-2026-12345)',
        '[#1](https://github.com/ruby-grape/grape/pull/1), [GHSA-65gq-6f99-pp43](https://github.com/ruby-grape/grape/security/advisories/GHSA-65gq-6f99-pp43)',
        '[GHSA-65gq-6f99-pp43](https://github.com/ruby-grape/grape/security/advisories/GHSA-65gq-6f99-pp43): [CVE-2026-12345](https://nvd.nist.gov/vuln/detail/CVE-2026-12345)'
      ].each do |links|
        it_behaves_like 'valid changelog entry line', "* #{links}: Fix issue - [@dblock](https://github.com/dblock)."
      end

      it_behaves_like 'invalid changelog entry line', '* [GHSA-65gq-6f99-pp43](https://github.com/ruby-grape/grape/security/advisories/GHSA-65gq-6f99-pp43) Fix issue - [@dblock](https://github.com/dblock).'
      it_behaves_like 'invalid changelog entry line', '* [GHSA-65gq-6f99-pp43](https://github.com/ruby-grape/grape/security/advisories/GHSA-65gq-6f99-pp43): Fix issue. - [@dblock](https://github.com/dblock).'
      it_behaves_like 'invalid changelog entry line', '* [GHSA-65gq-6f99-pp43](https://example.com/GHSA-65gq-6f99-pp43): Fix issue - [@dblock](https://github.com/dblock).'
      it_behaves_like 'invalid changelog entry line', '* [GHSA-65gq-6f99-pp43](http://github.com/advisories/GHSA-65gq-6f99-pp43): Fix issue - [@dblock](https://github.com/dblock).'
      it_behaves_like 'invalid changelog entry line', '* [GHSA-65gq-6f99-pp43](https://github.com/ruby-grape/grape/pull/1): Fix issue - [@dblock](https://github.com/dblock).'
      it_behaves_like 'invalid changelog entry line', '* [advisory](https://github.com/advisories/GHSA-65gq-6f99-pp43): Fix issue - [@dblock](https://github.com/dblock).'

      it 'reports a missing colon' do
        entry = described_class.new("* [GHSA-65gq-6f99-pp43](https://github.com/ruby-grape/grape/security/advisories/GHSA-65gq-6f99-pp43) Fix issue - [@dblock](https://github.com/dblock).\n")
        expect(entry.valid?).to be false
        expect(entry.validation_result.errors).to include('is missing a colon after the pull request link')
      end
    end

    context 'with check_links' do
      def entry(line)
        described_class.new("#{line}\n", config: Danger::Changelog.config.with(check_links: true))
      end

      [
        '* [#1](https://github.com/o/r/pull/1): Fix - [@dblock](https://github.com/dblock).',
        '* [#1](https://github.com/o/r/pull/1), [CVE-2026-12345](https://github.com/advisories/GHSA-65gq-6f99-pp43): Fix - [@dblock](https://github.com/dblock).',
        '* Fix, see [#2](https://github.com/o/r/pull/3) and [@other](https://github.com/else) - [@dblock](https://github.com/dblock).',
        '* Fix - [@DBlock](https://github.com/dblock).',
        '* Fix - [@dependabot[bot]](https://github.com/apps/dependabot).',
        '* Fix - [@github-actions[bot]](https://github.com/github-actions[bot]).'
      ].each do |line|
        it "accepts #{line}" do
          expect(entry(line).valid?).to be true
        end
      end

      it 'reports each leading link with a different number' do
        line = entry('* [#1](https://github.com/o/r/pull/2), [#3](https://github.com/o/r/pull/4): Fix - [@dblock](https://github.com/dblock).')
        expect(line.valid?).to be false
        expect(line.validation_result.errors).to eq(['links #1 to #2', 'links #3 to #4'])
      end

      it 'reports an author linked to another profile' do
        line = entry('* Fix - [@antondomashnev](https://github.com/antondmashnev).')
        expect(line.valid?).to be false
        expect(line.validation_result.errors).to eq(['links @antondomashnev to antondmashnev'])
      end

      it 'is enabled by default' do
        expect(described_class.new("* [#1](https://github.com/o/r/pull/2): Fix - [@dblock](https://github.com/dblock).\n").valid?).to be false
      end

      it 'can be disabled' do
        config = Danger::Changelog.config.with(check_links: false)
        expect(described_class.new("* [#1](https://github.com/o/r/pull/2): Fix - [@dblock](https://github.com/dblock).\n", config: config).valid?).to be true
      end
    end

    context 'with multiple request links' do
      it_behaves_like 'valid changelog entry line', '* [#2285](https://github.com/ruby-grape/grape/pull/2285), [#2287](https://github.com/ruby-grape/grape/pull/2287): Added :evaluate_given to declared(params) - [@zysend](https://github.com/zysend).'
      it_behaves_like 'valid changelog entry line', '* [#1589](https://github.com/ruby-grape/grape/pull/1589): [#726](https://github.com/ruby-grape/grape/issues/726): Use default_format when Content-type is missing - [@inclooder](https://github.com/inclooder).'
      it_behaves_like 'valid changelog entry line', '* [#1](https://gitlab.com/group/project/-/merge_requests/1), [#2](https://gitlab.com/group/project/-/merge_requests/2): Fix issue - [@contributor](https://gitlab.com/contributor).'
      it_behaves_like 'invalid changelog entry line', '* [#1](https://github.com/dblock/danger-changelog/pull/1), [#2](https://example.com/2): Fix issue - [@dblock](https://github.com/dblock).'
      it_behaves_like 'invalid changelog entry line', '* [#1](https://github.com/dblock/danger-changelog/pull/1), [#2](https://github.com/dblock/danger-changelog/pull/2): lowercase change - [@dblock](https://github.com/dblock).'

      it 'reports punctuation after descriptions with multiple request links' do
        entry = described_class.new("* [#1](https://github.com/dblock/danger-changelog/pull/1), [#2](https://github.com/dblock/danger-changelog/pull/2): Fix issue. - [@dblock](https://github.com/dblock).\n")
        expect(entry.valid?).to be false
        expect(entry.validation_result.errors).to include('has an extra period or comma at the end of the description')
      end
    end

    context 'when missing star' do
      it_behaves_like 'invalid changelog entry line', 'Missing star - [@dblock](https://github.com/dblock).'
    end

    context 'when not a colon' do
      it_behaves_like 'invalid changelog entry line', '* [#1](https://github.com/dblock/danger-changelog/pull/1) - Not a colon - [@dblock](https://github.com/dblock).'

      it 'explains the missing colon even when a later link has one' do
        entry = described_class.new("* [#1](https://github.com/dblock/danger-changelog/pull/1) See [details](https://example.com): Fix - [@dblock](https://github.com/dblock).\n")
        expect(entry.valid?).to be false
        expect(entry.validation_result.errors).to include('is missing a colon after the pull request link')
      end
    end

    context 'when no dash' do
      it_behaves_like 'invalid changelog entry line', '* [#1](https://github.com/dblock/danger-changelog/pull/1): No dash [@dblock](https://github.com/dblock).'
    end

    context 'when no final period' do
      it_behaves_like 'invalid changelog entry line', '* [#1](https://github.com/dblock/danger-changelog/pull/1): No final period - [@dblock](https://github.com/dblock)'
    end

    context 'when no name' do
      it_behaves_like 'invalid changelog entry line', '* [#1](https://github.com/dblock/danger-changelog/pull/1): No name.'
    end

    context 'when no https in GitHub' do
      it_behaves_like 'invalid changelog entry line', '* [#1](https://github.com/dblock/danger-changelog/pull/1): No https in github - [@dblock](http://github.com/dblock).'
    end

    context 'when extra trailing slash' do
      it_behaves_like 'invalid changelog entry line', '* [#1](https://github.com/dblock/danger-changelog/pull/1): Extra trailing slash - [@dblock](https://github.com/dblock/).'
    end

    context 'when extra period' do
      it_behaves_like 'invalid changelog entry line', '* [#1](https://github.com/dblock/danger-changelog/pull/1): Extra period. - [@dblock](https://github.com/dblock).'
    end

    context 'when extra colon' do
      it_behaves_like 'invalid changelog entry line', '* [#1](https://github.com/dblock/danger-changelog/pull/1): Extra colon, - [@dblock](https://github.com/dblock).'
    end

    context 'when extra hash' do
      it_behaves_like 'valid changelog entry line', '* [#1](https://github.com/dblock/danger-changelog/pull/1): With # - [@dblock](https://github.com/dblock).'
    end

    context 'when with question mark' do
      it_behaves_like 'valid changelog entry line', '* [#1](https://github.com/dblock/danger-changelog/pull/1): With ? - [@dblock](https://github.com/dblock).'
    end

    context 'when hash instead of star' do
      it_behaves_like 'invalid changelog entry line', '# [#1](https://github.com/dblock/danger-changelog/pull/1): Hash instead of star - [@dblock](https://github.com/dblock).'
    end
  end

  context 'example' do
    let(:github) do
      double(
        Danger::RequestSources::GitHub,
        pr_json: {
          'number' => 123, 'html_url' => 'https://github.com/dblock/danger-changelog/pull/123'
        },
        pr_author: 'dblock',
        pr_title: pr_title
      )
    end

    context 'no transformation required' do
      let(:pr_title) { 'Test' }

      it 'uses title as is' do
        expect(described_class.example(github)).to eq '* [#123](https://github.com/dblock/danger-changelog/pull/123): Test - [@dblock](https://github.com/dblock).'
      end
    end

    context 'with lowercase title' do
      let(:pr_title) { 'test' }

      it 'capitalizes it' do
        expect(described_class.example(github)).to eq '* [#123](https://github.com/dblock/danger-changelog/pull/123): Test - [@dblock](https://github.com/dblock).'
      end
    end

    context 'with a trailing period' do
      let(:pr_title) { 'Test.' }

      it 'removes it' do
        expect(described_class.example(github)).to eq '* [#123](https://github.com/dblock/danger-changelog/pull/123): Test - [@dblock](https://github.com/dblock).'
      end
    end

    context 'with a bot author' do
      let(:pr_title) { 'Update dependencies' }

      %w[github-actions[bot] dependabot[bot]].each do |author|
        it "generates a valid example for #{author}" do
          allow(github).to receive(:pr_author).and_return(author)
          example = described_class.example(github)
          expect(example).to include("[@#{author}](https://github.com/#{author})")
          expect(described_class.new(example).valid?).to be true
        end
      end
    end
  end

  context 'with bot attribution' do
    [
      '[@github-actions[bot]](https://github.com/apps/github-actions)',
      '[@dependabot[bot]](https://github.com/dependabot[bot])',
      '[@renovate[bot]](https://github.com/apps/renovate)'
    ].each do |author_link|
      context author_link do
        [
          "* Update dependencies - #{author_link}.",
          "* [#1](https://github.com/dblock/danger-changelog/pull/1): Update dependencies - #{author_link}."
        ].each do |line|
          it_behaves_like 'validates as changelog entry line', line
          it_behaves_like 'valid changelog entry line', line
        end

        it 'recognizes an author link on its own' do
          expect(described_class.with_author_link?(author_link)).to be true
        end

        ['.', ','].each do |punctuation|
          it "reports an extra #{punctuation} at the end of the description" do
            entry = described_class.new("* Update dependencies#{punctuation} - #{author_link}.\n")
            expect(entry.valid?).to be false
            expect(entry.validation_result.errors)
              .to include('has an extra period or comma at the end of the description')
          end
        end

        it_behaves_like 'invalid changelog entry line', "* Update dependencies - #{author_link}"
        it_behaves_like 'invalid changelog entry line', "* Update dependencies - #{author_link}. \n"
        it_behaves_like 'invalid changelog entry line', "* Update dependencies - #{author_link.sub('https:', 'http:')}."
        it_behaves_like 'invalid changelog entry line', "* Update dependencies - #{author_link.sub('github.com', 'example.com')}."
      end
    end

    %w[github-actions[Bot] github-actions[bot]extra github-actions[bot][bot] github-actions[]].each do |author|
      it "rejects malformed bot suffix in #{author}" do
        link = "[@#{author}](https://github.com/apps/github-actions)"
        expect(described_class.with_author_link?(link)).to be false
        expect(described_class.new("* Update dependencies - #{link}.").valid?).to be false
      end
    end
  end
end
