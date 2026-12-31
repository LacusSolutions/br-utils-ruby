# frozen_string_literal: true

require 'spec_helper'
require 'commit_lint'
require 'open3'
require 'tmpdir'
require 'fileutils'

RSpec.describe CommitLint do
  let(:cli) { File.expand_path('../bin/commit-lint', __dir__) }
  let(:repo) { Dir.mktmpdir }
  let(:lib_file) { File.join(repo, 'lib', 'commit_lint.rb') }
  let(:scratch) { [] }

  before do
    git('init', '--quiet')
    git('config', 'user.name', 'Test User')
    git('config', 'user.email', 'test@example.com')
    git('config', 'commit.gpgsign', 'false')
    FileUtils.mkdir_p(File.join(repo, 'lib'))
    File.write(lib_file, "SCOPES = %w[utils]\n")
  end

  after do
    FileUtils.remove_entry(repo)
    scratch.each { |dir| FileUtils.remove_entry(dir) }
  end

  def make_tmpdir
    Dir.mktmpdir.tap { |dir| scratch << dir }
  end

  # Inherited Git repository variables would redirect these commands away from the temporary repository.
  def clean_git_env
    %w[GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_COMMON_DIR].to_h { |name| [name, nil] }
  end

  def git(*args, env: {}, dir: repo, allow_failure: false)
    out, err, status = Open3.capture3(clean_git_env.merge(env), 'git', *args, chdir: dir)
    raise "git #{args.join(' ')} failed: #{err}" if !status.success? && !allow_failure

    out
  end

  def commit(message, date:)
    File.write(File.join(repo, 'README.md'), "#{message}\n")
    git('add', '-A')
    git('commit', '--quiet', '--no-verify', '-m', message,
        env: { 'GIT_AUTHOR_DATE' => date, 'GIT_COMMITTER_DATE' => date })
    git('rev-parse', 'HEAD').strip
  end

  def lint_range(range, dir: repo)
    _out, err, status = Open3.capture3(clean_git_env, RbConfig.ruby, cli, '--range', range, chdir: dir)
    [status.exitstatus, err]
  end

  def init_with_legacy_commit
    commit('chore: init', date: '2026-01-01T00:00:00Z')
    commit('docs(utils): old docs', date: '2026-01-02T00:00:00Z')
  end

  def create_rename_commit
    File.write(lib_file, "SCOPES = %w[br-utils-commons]\n")
    git('add', '-A')
    git('commit', '--quiet', '--no-verify', '-m', 'feat(br-utils-commons): rename',
        env: { 'GIT_AUTHOR_DATE' => '2026-01-03T00:00:00Z', 'GIT_COMMITTER_DATE' => '2026-01-03T00:00:00Z' })
  end

  def amend_legacy_commit(old_sha)
    git('checkout', '--quiet', '-b', 'amended', old_sha)
    File.write(File.join(repo, 'README.md'), "amended\n")
    git('add', '-A')
    git('commit', '--quiet', '--no-verify', '--amend', '--no-edit',
        env: { 'GIT_COMMITTER_DATE' => '2026-01-05T00:00:00Z' })
  end

  it 'accepts legacy utility scopes on commits made before the rename' do
    old_sha = init_with_legacy_commit
    create_rename_commit
    status, err = lint_range("#{old_sha}~1..#{old_sha}")
    expect(status).to eq(0), err
  end

  def create_shallow_clone
    init_with_legacy_commit
    create_rename_commit
    remote = make_tmpdir
    clone = make_tmpdir
    git('clone', '--quiet', '--bare', repo, remote)
    git('clone', '--quiet', '--depth', '2', "file://#{remote}", clone)
    git('remote', 'remove', 'origin', dir: clone)
    clone
  end

  it 'fails when a shallow repository cannot fetch full history' do
    clone = create_shallow_clone
    status, err = lint_range('HEAD~1..HEAD', dir: clone)
    expect([status, err.include?('shallow repository')]).to eq([1, true])
  end

  it 'rejects amended pre-rename commits whose committer timestamp is after the rename' do
    old_sha = init_with_legacy_commit
    create_rename_commit
    amend_legacy_commit(old_sha)
    status, err = lint_range('HEAD~1..HEAD')
    expect([status, err.include?('scope "utils" is not allowed')]).to eq([1, true])
  end
end
