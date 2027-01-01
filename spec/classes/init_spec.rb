require 'spec_helper'

describe 'ntfy' do
  let(:facts) { FACTS }
  let(:params) { {} }
  let(:rendered) { YAML.safe_load(catalogue.resource('File', '/etc/ntfy/server.yml')[:content]) }

  it { is_expected.to compile.with_all_deps }
  it { is_expected.to contain_package('ntfy') }
  it { is_expected.to contain_service('ntfy').with_ensure('running') }
  it { expect(rendered['auth-file']).to eq('/var/lib/ntfy/user.db') }
  it { expect(rendered['base-url']).to eq('http://node.example.org') }

  it { is_expected.to contain_file('/etc/apt/preferences.d/ntfy').with_ensure('absent') }

  context 'with a pinned version' do
    let(:params) { { 'package_ensure' => '2.40.0' } }

    it { is_expected.to contain_package('ntfy').with_ensure('2.40.0') }
    it { is_expected.to contain_file('/etc/apt/preferences.d/ntfy').with_content(%r{Pin: version 2\.40\.0}) }
  end

  context 'with terms of service dates' do
    let(:params) { { 'terms_url' => 'https://example.org/t', 'terms_last_updated' => '2026-12-24' } }

    it { expect(rendered).to include('terms-last-updated' => '2026-12-24') }
  end

  context 'with a database' do
    let(:params) { { 'database_url' => 'postgres://u:p@db/ntfy' } }

    it { expect(rendered).not_to have_key('auth-file') }
  end

  context 'with database and auth_file' do
    let(:params) { { 'database_url' => 'postgres://db/ntfy', 'auth_file' => '/tmp/x' } }

    it { is_expected.to compile.and_raise_error(%r{auth_file must be undef}) }
  end

  context 'with values that need YAML quoting' do
    let(:params) do
      { 'listen_http' => '-', 'smtp_sender_pass' => 'a#b: "c"', 'cache_batch_size' => 10, 'enable_login' => false }
    end

    it do
      expect(rendered).to include('listen-http' => '-', 'smtp-sender-pass' => 'a#b: "c"',
                                'cache-batch-size' => 10, 'enable-login' => false)
    end
  end

  context 'with Sensitive secrets' do
    let(:params) do
      { 'smtp_sender_pass' => sensitive('p'), 'stripe_secret_key' => 'plain', 'enable_login' => true }
    end

    it { expect(rendered).to include('smtp-sender-pass' => 'p', 'stripe-secret-key' => 'plain') }
  end

  context 'with provisioned users, ACLs and tokens' do
    let(:params) do
      {
        'auth_users' => { 'bob' => { 'password_hash' => '$2a$10$abc', 'role' => 'user' } },
        'auth_access' => { 'bob' => [{ 'topic_pattern' => 'a-*', 'access' => 'rw' }, { 'topic_pattern' => 'b', 'access' => 'ro' }] },
        'auth_tokens' => { 'bob' => { 'token' => sensitive('tk_x'), 'label' => 'ci' } },
      }
    end

    it { expect(rendered['auth-users']).to eq(['bob:$2a$10$abc:user']) }
    it { expect(rendered['auth-access']).to eq(['bob:a-*:rw', 'bob:b:ro']) }
    it { expect(rendered['auth-tokens']).to eq(['bob:tk_x:ci']) }
  end

  context 'with users, rules and tokens to manage' do
    let(:params) do
      {
        'users' => { 'bob' => { 'password' => 'secret' } },
        'access_rules' => { 'r' => { 'user' => 'bob', 'topic' => 't' } },
        'tokens' => { 'ci' => { 'user' => 'bob' } },
      }
    end

    it { is_expected.to compile.with_all_deps }
    it { is_expected.to contain_ntfy__user('bob').that_comes_before(['Ntfy::Access[r]', 'Ntfy::Token[ci]']) }
  end
end
