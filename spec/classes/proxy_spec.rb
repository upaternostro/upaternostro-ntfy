require 'spec_helper'

describe 'ntfy::proxy_apache' do
  let(:facts) { FACTS }
  let(:pre_condition) { 'include ntfy' }
  let(:site) { '/etc/apache2/sites-available/ntfy.yourdomain.com.conf' }

  it { is_expected.to compile.with_all_deps }
  it { is_expected.to contain_file(site).with_content(%r{ws://127\.0\.0\.1:2586/\$1}) }
  it { is_expected.to contain_file(site).with_content(%r{\$\{APACHE_LOG_DIR\}/}) }
end

describe 'ntfy::proxy_nginx' do
  let(:facts) { FACTS }
  let(:pre_condition) { 'include ntfy' }
  let(:site) { '/etc/nginx/sites-available/ntfy.yourdomain.com.conf' }

  context 'with certbot' do
    it { is_expected.to compile.with_all_deps }
    it { is_expected.to contain_file(site).with_content(%r{ssl_certificate\s+/etc/letsencrypt/live/}) }
    it { is_expected.to contain_file(site).with_content(%r{Upgrade \$http_upgrade;}) }
    it { is_expected.to contain_exec('certbot_nginx_ntfy.yourdomain.com').with_command(%r{certonly}) }
  end

  context 'without certbot' do
    let(:params) { { 'use_certbot' => false } }

    it { is_expected.to compile.with_all_deps }
    it { is_expected.not_to contain_package('certbot') }
    it { is_expected.to contain_file(site).with_content(%r{ssl_certificate\s+/etc/ssl/certs/}) }
  end
end

describe 'ntfy::proxy_caddy' do
  let(:facts) { FACTS }
  let(:pre_condition) { 'include ntfy' }

  it { is_expected.to compile.with_all_deps }
  it { is_expected.to contain_file('/etc/caddy/Caddyfile').with_content(%r{reverse_proxy 127\.0\.0\.1:2586}) }
end
