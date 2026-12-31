require 'spec_helper'

describe 'ntfy::report_processor' do
  let(:facts) { FACTS }
  let(:params) { { 'token' => sensitive('tk_x'), 'statuses' => ['failed', 'changed'] } }
  let(:rendered) { YAML.safe_load(catalogue.resource('File', '/etc/puppetlabs/puppet/ntfy.yaml')[:content]) }

  it { is_expected.to compile }
  it { expect(rendered).to include('token' => 'tk_x', 'statuses' => ['failed', 'changed']) }
end
