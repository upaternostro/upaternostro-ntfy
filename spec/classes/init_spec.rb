require 'spec_helper'
describe 'ntfy' do
  context 'with default values for all parameters' do
    it { should contain_class('ntfy') }
  end
end
