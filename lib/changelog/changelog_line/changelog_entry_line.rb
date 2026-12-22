require 'changelog/changelog_line/changelog_line'

module Danger
  module Changelog
    # A CHANGELOG.md line represents the change entry.
    class ChangelogEntryLine < ChangelogLine
      AUTHOR_NAME = /[\w-]+(?:\[bot\])?/
      AUTHOR_LINK = %r{\[@#{AUTHOR_NAME}\]\(https://(?:github\.com/.*#{AUTHOR_NAME}|gitlab\.com/#{AUTHOR_NAME})\)}
      REQUEST_URL = %r{(?:github\.com/[^\s)]+?\d+|gitlab\.com/[^\s)]+/-/merge_requests/\d+)}
      ADVISORY_ID = /(?:GHSA(?:-[0-9a-z]{4}){3}|CVE-\d{4}-\d{4,})/
      ADVISORY_URL = %r{(?:github\.com|nvd\.nist\.gov|(?:www\.)?cve\.org)/[^\s)]*#{ADVISORY_ID}}
      ADVISORY_LINK = %r{\[#{ADVISORY_ID}\]\(https://#{ADVISORY_URL}/?\)}
      PR_LINK = %r{\[\#\d+\]\(https?://#{REQUEST_URL}/?\)}
      # A link that can precede a description: an issue, a pull or merge request, or a security advisory.
      LEADING_LINK = Regexp.union(PR_LINK, ADVISORY_LINK)
      REQUEST_LINK = Regexp.union(%r{\[\#\d+\]\(https://#{REQUEST_URL}\)}, ADVISORY_LINK)
      REQUEST_LINKS = /#{REQUEST_LINK}(?:[,:] #{REQUEST_LINK})*/
      DESCRIPTION_START = /[`\p{Lu}\p{Lt}\p{Lo}\p{Lm}\p{So}]/
      LEADING_LINKS = /\A\*\s#{REQUEST_LINKS}: /
      NUMBERED_LINK = %r{\[\#(?<text>\d+)\]\(https://[^\s)]+?/(?<url>\d+)/?\)}
      TRAILING_AUTHOR = %r{ - \[@(?<text>#{AUTHOR_NAME})\]\(https://[^\s)]*/(?<url>#{AUTHOR_NAME})/?\)\.$}

      def valid?
        return validation_result.valid? if validation_result

        @validation_result = Parsers::ValidationResult.new

        validation_result.error! 'too many parenthesis' unless balanced?(line)
        return false if validation_result.invalid?

        if line =~ /^\*\s#{DESCRIPTION_START}(?:.*[^.,])? - #{AUTHOR_LINK}.$/ ||
           line =~ /^\*\s#{REQUEST_LINKS}: #{DESCRIPTION_START}(?:.*[^.,])? - #{AUTHOR_LINK}.$/
          check_links if config.check_links
          return validation_result.valid?
        end

        validation_result.error! 'does not start with a star' unless ChangelogEntryLine.starts_with_star?(line)
        validation_result.error! 'does not include a pull request link' unless ChangelogEntryLine.with_pr_link?(line)
        validation_result.error! 'is missing a colon after the pull request link' if ChangelogEntryLine.with_pr_link?(line) && !/#{LEADING_LINK}:/.match?(line)
        validation_result.error! 'does not have a description' unless ChangelogEntryLine.with_changelog_description?(line)
        validation_result.error! 'does not include an author link' unless ChangelogEntryLine.with_author_link?(line)
        validation_result.error! 'has an extra trailing space' if ChangelogEntryLine.ends_with_space?(line)
        validation_result.error! 'is missing a period at the end of the line' unless ChangelogEntryLine.ends_with_period?(line)
        validation_result.error! 'has an extra period or comma at the end of the description' if
          line =~ /^\*\s#{DESCRIPTION_START}.*[.,] - #{AUTHOR_LINK}.$/ ||
          line =~ /^\*\s#{REQUEST_LINKS}: #{DESCRIPTION_START}.*[.,] - #{AUTHOR_LINK}.$/

        false
      end

      def self.validates_as_changelog_line?(line)
        matched_rules_count = 0
        matched_rules_count += 1 if starts_with_star?(line)
        matched_rules_count += 1 if with_pr_link?(line)
        matched_rules_count += 1 if with_changelog_description?(line)
        matched_rules_count += 1 if with_author_link?(line)
        matched_rules_count >= 2
      end

      # provide an example of a CHANGELOG line based on a commit message
      def self.example(github)
        pr_number = github.pr_json['number']
        pr_url = github.pr_json['html_url']
        pr_title = github.pr_title
                         .sub(/[?.!,;]?$/, '')
                         .capitalize
        pr_author = github.pr_author
        pr_author_url = github.is_a?(PRMetadata) ? github.author_url : "https://github.com/#{github.pr_author}"
        "* [##{pr_number}](#{pr_url}): #{pr_title} - [@#{pr_author}](#{pr_author_url})."
      end

      # checks whether line starts with *
      def self.starts_with_star?(line)
        return true if line =~ /^\*\s/

        false
      end

      # checks whether line ends with a space
      def self.ends_with_space?(line)
        return true if line =~ /[[:blank:]]\n$/

        false
      end

      # checks whether line ends with a period
      def self.ends_with_period?(line)
        return true if line =~ /\.\n$/

        false
      end

      # checks whether line contains a MARKDOWN  link to a PR or a security advisory
      def self.with_pr_link?(line)
        return true if LEADING_LINK.match?(line)

        false
      end

      # Checks for a description starting with uppercase or uncased text, code, or a symbol.
      def self.with_changelog_description?(line)
        return true if DESCRIPTION_START.match?(line)

        false
      end

      # checks whether line contains a MARKDOWN  link to an author
      def self.with_author_link?(line)
        return true if line =~ %r{\[@#{AUTHOR_NAME}\]\(https?://(?:github\.com/.*#{AUTHOR_NAME}|gitlab\.com/#{AUTHOR_NAME})/?\)}

        false
      end

      private

      # Compares the text of the leading and author links with what their URLs point to.
      # Links inside the description are prose and are left alone.
      def check_links
        line[LEADING_LINKS].to_s.scan(NUMBERED_LINK) do |text, url|
          validation_result.error! "links ##{text} to ##{url}" unless text == url
        end

        author = TRAILING_AUTHOR.match(line)
        return unless author

        text, url = author.values_at(:text, :url).map { |name| name.delete_suffix('[bot]') }
        validation_result.error! "links @#{text} to #{url}" unless text.casecmp?(url)
      end
    end
  end
end
