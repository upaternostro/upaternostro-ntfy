require 'spec_helper'

describe 'ntfy::tier' do
  let(:title) { 'pro' }
  let(:facts) { FACTS }
  let(:pre_condition) { 'include ntfy' }
  let(:params) { { 'message_limit' => 100, 'attachment_file_size_limit' => '2048K' } }

  it { is_expected.to compile.with_all_deps }
  it { is_expected.to contain_exec('ntfy_create_tier_pro').with_command(%r{--message-limit='100'}) }
  it { is_expected.to contain_exec('ntfy_change_tier_pro').with_unless(%r{file size limit: 2\.0 MB}) }

  context 'with a single Stripe price' do
    let(:params) { { 'stripe_monthly_price_id' => 'price_1' } }

    it { is_expected.to compile.and_raise_error(%r{both Stripe}) }
  end

  context 'absent' do
    let(:params) { { 'ensure' => 'absent' } }

    it { is_expected.to contain_exec('ntfy_remove_tier_pro') }
  end
end
