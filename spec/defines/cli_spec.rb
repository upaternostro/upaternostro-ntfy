require 'spec_helper'

describe 'ntfy::user' do
  let(:title) { 'bob' }
  let(:facts) { FACTS }
  let(:pre_condition) { 'include ntfy' }

  context 'present without password' do
    it { is_expected.to compile.and_raise_error(%r{password}) }
  end

  context 'as admin' do
    let(:params) { { 'password' => sensitive('x'), 'role' => 'admin' } }

    it { is_expected.to contain_exec('ntfy_user_role_bob').with_unless(%r{role: admin, }) }
  end

  context 'absent' do
    let(:params) { { 'ensure' => 'absent' } }

    it { is_expected.to contain_exec('ntfy_remove_user_bob').with_onlyif(%r{\A/usr/bin/ntfy user list}) }
  end
end

describe 'ntfy::access' do
  let(:title) { 'r' }
  let(:facts) { FACTS }
  let(:pre_condition) { 'include ntfy' }
  let(:params) { { 'user' => 'bob', 'topic' => 'a-*', 'permission' => 'deny' } }

  it { is_expected.to contain_exec('ntfy_access_bob_a-*').with_unless(%r{-e '- no access to topic a-\*'}) }

  context 'absent' do
    let(:params) { super().merge('ensure' => 'absent') }

    it { is_expected.to contain_exec('ntfy_revoke_bob_a-*').with_onlyif(%r{topic a-\\\*\(}) }
  end
end

describe 'ntfy::token' do
  let(:title) { 'ci' }
  let(:facts) { FACTS }
  let(:pre_condition) { 'include ntfy' }
  let(:params) { { 'user' => 'bob' } }

  it { is_expected.to contain_exec('ntfy_create_token_bob_ci') }

  context 'absent' do
    let(:params) { super().merge('ensure' => 'absent') }

    it { is_expected.to contain_exec('ntfy_remove_token_bob_ci').with_command(%r{awk '\{print \$2\}'}) }
  end
end
