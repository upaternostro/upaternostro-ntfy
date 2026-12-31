# Class: ntfy
# ===========================
#
# Main class to install, configure, and manage an ntfy server.
#
# Parameters
# ----------
#
# Document parameters here.
#
# * `sample parameter`
# Explanation of what this parameter affects and what it defaults to.
# e.g. "Specify one or more upstream ntp servers as an array."
#
# Variables
# ----------
#
# Here you should define a list of variables that this module would require.
#
# * `sample variable`
#  Explanation of how this variable affects the function of this class and if
#  it has a default. e.g. "The parameter enc_ntp_servers must be set by the
#  External Node Classifier as a comma separated list of hostnames." (Note,
#  global variables should be avoided in favor of class parameters as
#  of Puppet 2.6.)
#
# Examples
# --------
#
# @example
#    class { 'ntfy':
#      servers => [ 'pool.ntp.org', 'ntp.local.company.com' ],
#    }
#
# Authors
# -------
#
# Ugo Paternostro <ugo@paternostro.org>
#
# Copyright
# ---------
#
# Copyright Ugo Paternostro 2026. Licensed under the EUPL-1.2 or later.
## @summary Main class to install, configure, and manage an ntfy server
class ntfy (
  # Install parameters
  String                $keyrings_dir                             = $ntfy::params::keyrings_dir,
  String                $keyrings_file                            = $ntfy::params::keyrings_file,
  String                $keyring_source                           = $ntfy::params::keyring_source,
  String                $apt_list_file                            = $ntfy::params::apt_list_file,
  String                $apt_update_command                       = $ntfy::params::apt_update_command,
  String                $package_name                             = $ntfy::params::package_name,
  # Config parameters
  String                $cache_dir                                = $ntfy::params::cache_dir,
  String                $lib_dir                                  = $ntfy::params::lib_dir,
  String                $os_user                                  = $ntfy::params::os_user,
  String                $os_group                                 = $ntfy::params::os_group,
  String                $config_file                              = $ntfy::params::config_file,
  String                $root_user                                = $ntfy::params::root_user,
  String                $package_version                          = $ntfy::params::package_version,
  # Service parameters
  String                $service_name                             = $ntfy::params::service_name,
  String                $service_ensure                           = 'running',
  Boolean               $service_enable                           = true,
  # Configuration file parameters
  String                $base_url                                 = "http://${facts['networking']['fqdn']}",
  Optional[String]      $listen_http                              = undef,
  Optional[String]      $listen_https                             = undef,
  Optional[String]      $listen_unix                              = undef,
  Optional[String]      $listen_unix_mode                         = undef,
  Optional[String]      $key_file                                 = undef,
  Optional[String]      $cert_file                                = undef,
  Optional[String]      $firebase_key_file                        = undef,
  Optional[String]      $experimental_firebase_limit              = undef,
  Optional[Enum[
      'device',
      'topic']]         $experimental_firebase_default_delivery   = undef,
  Optional[String]      $database_url                             = undef,
  Array[String]         $database_replica_url                     = [],
  Optional[String]      $cluster_listen                           = undef,
  Optional[String]      $cluster_node_id                          = undef,
  Optional[String]      $cluster_advertise_url                    = undef,
  Optional[String]      $cluster_secret                           = undef,
  Optional[String]      $cluster_batch_linger                     = undef,
  Optional[String]      $cluster_role                             = undef,
  Optional[String]      $cluster_drain_delay                      = undef,
  Optional[String]      $cluster_drain_duration                   = undef,
  Optional[String]      $cache_file                               = undef,
  Optional[String]      $cache_duration                           = undef,
  Optional[String]      $cache_startup_queries                    = undef,
  Optional[Integer]     $cache_batch_size                         = undef,
  Optional[String]      $cache_batch_timeout                      = undef,
  Optional[String]      $auth_file                                = undef,
  Enum[
      'read-write',
      'read-only',
      'write-only',
      'deny-all']       $auth_default_access                      = "deny-all",
  Optional[String]      $auth_startup_queries                     = undef,
  Hash[String,Hash]     $auth_users                               = {},
  Hash[String,Hash]     $auth_access                              = {},
  Hash[String,Hash]     $auth_tokens                              = {},
  Optional[Boolean]     $auth_access_cache                        = undef,
  Optional[Boolean]     $behind_proxy                             = undef,
  Optional[String]      $proxy_forwarded_header                   = undef,
  Optional[String]      $proxy_trusted_hosts                      = undef,
  String                $attachment_cache_dir                     = $ntfy::params::attachment_cache_dir,
  Optional[String]      $attachment_total_size_limit              = undef,
  Optional[String]      $attachment_file_size_limit               = undef,
  Optional[String]      $attachment_expiry_duration               = undef,
  Optional[String]      $template_dir                             = undef,
  Optional[String]      $smtp_sender_addr                         = undef,
  Optional[String]      $smtp_sender_from                         = undef,
  Optional[String]      $smtp_sender_user                         = undef,
  Optional[String]      $smtp_sender_pass                         = undef,
  Optional[Boolean]     $smtp_sender_verify                       = undef,
  Optional[String]      $smtp_server_listen                       = undef,
  Optional[String]      $smtp_server_domain                       = undef,
  Optional[String]      $smtp_server_addr_prefix                  = undef,
  Optional[String]      $web_push_public_key                      = undef,
  Optional[String]      $web_push_private_key                     = undef,
  Optional[String]      $web_push_file                            = undef,
  Optional[String]      $web_push_email_address                   = undef,
  Optional[String]      $web_push_startup_queries                 = undef,
  Optional[String]      $web_push_expiry_warning_duration         = undef,
  Optional[String]      $web_push_expiry_duration                 = undef,
  Optional[String]      $twilio_account                           = undef,
  Optional[String]      $twilio_auth_token                        = undef,
  Optional[String]      $twilio_phone_number                      = undef,
  Optional[String]      $twilio_verify_service                    = undef,
  Optional[String]      $twilio_call_format                       = undef,
  Optional[String]      $keepalive_interval                       = undef,
  Optional[String]      $manager_interval                         = undef,
  Array[String]         $disallowed_topics                        = [],
  Optional[String]      $web_root                                 = undef,
  Optional[Boolean]     $enable_signup                            = undef,
  Optional[Boolean]     $require_login                            = undef,
  Optional[Boolean]     $enable_login                             = undef,
  Optional[Boolean]     $enable_reservations                      = undef,
  Optional[String]      $terms_url                                = undef,
  Optional[String]      $privacy_url                              = undef,
  Optional[String]      $legal_notice_url                         = undef,
  Optional[String]      $upstream_base_url                        = undef,
  Optional[String]      $upstream_access_token                    = undef,
  Optional[String]      $message_size_limit                       = undef,
  Optional[String]      $message_delay_limit                      = undef,
  Optional[Integer]     $global_topic_limit                       = undef,
  Optional[Integer]     $visitor_subscription_limit               = undef,
  Optional[Integer]     $visitor_request_limit_burst              = undef,
  Optional[String]      $visitor_request_limit_replenish          = undef,
  Optional[String]      $visitor_request_limit_exempt_hosts       = undef,
  Optional[Integer]     $visitor_message_daily_limit              = undef,
  Optional[Integer]     $visitor_email_limit_burst                = undef,
  Optional[String]      $visitor_email_limit_replenish            = undef,
  Optional[Integer]     $visitor_topic_creation_limit_burst       = undef,
  Optional[String]      $visitor_topic_creation_limit_replenish   = undef,
  Optional[String]      $ban_file                                 = undef,
  Optional[String]      $ban_window                               = undef,
  Optional[Integer]     $ban_threshold                            = undef,
  Hash[String,Numeric]  $ban_weights                              = {},
  Optional[Integer]     $visitor_prefix_bits_ipv4                 = undef,
  Optional[Integer]     $visitor_prefix_bits_ipv6                 = undef,
  Optional[String]      $visitor_attachment_total_size_limit      = undef,
  Optional[String]      $visitor_attachment_daily_bandwidth_limit = undef,
  Optional[Boolean]     $visitor_subscriber_rate_limiting         = undef,
  Optional[String]      $stripe_secret_key                        = undef,
  Optional[String]      $stripe_webhook_key                       = undef,
  Optional[String]      $billing_contact                          = undef,
  Optional[Boolean]     $enable_metrics                           = undef,
  Optional[String]      $metrics_listen_http                      = undef,
  Optional[String]      $profile_listen_http                      = undef,
  Optional[Enum[
      'trace',
      'debug',
      'info',
      'warn',
      'error']]         $log_level                                = undef,
  Array[String]         $log_level_overrides                      = [],
  Optional[Enum[
      'text',
      'json']]          $log_format                               = undef,
  Optional[String]      $log_file                                 = undef,
  # Security configurations
  Hash[String,Hash]     $tiers                                    = {},
  Hash[String,Hash]     $users                                    = {},
  Hash[String,Hash]     $access_rules                             = {},
  Hash[String,Hash]     $tokens                                   = {},
) inherits ntfy::params {
  # Validate parameters
  if $database_url != undef {
    if $cache_file != undef {
      fail('If database connection is configured, cache data is stored in the database and cache_file must be undef')
    }
    if $auth_file != undef {
      fail('If database connection is configured, auth data is stored in the database and auth_file must be undef')
    }
    if $web_push_file != undef {
      fail('If database connection is configured, web push subscriptions data is stored in the database and web_push_file must be undef')
    }
  }

  if ($upstream_base_url != undef and $upstream_base_url == $base_url) {
    fail('upstream_base_url cannot be equal to base_url')
  }

  class { 'ntfy::install':
    keyrings_dir        => $keyrings_dir,
    keyrings_file       => $keyrings_file,
    keyring_source      => $keyring_source,
    apt_list_file       => $apt_list_file,
    apt_update_command  => $apt_update_command,
    package_name        => $package_name,
  } -> class { 'ntfy::config':
    cache_dir             => $cache_dir,
    attachment_cache_dir  => $attachment_cache_dir,
    lib_dir               => $lib_dir,
    os_user               => $os_user,
    os_group              => $os_group,
    config_file           => $config_file,
    root_user             => $root_user,
    package_version       => $package_version,
  } ~> class { 'ntfy::service':
    service_name    => $service_name,
    service_ensure  => $service_ensure,
    service_enable  => $service_enable,
  }

  $tiers.each |String $code, Hash $params| {
    ntfy::tier { $code:
      * => $params,
    }
  }

  $users.each |String $username, Hash $params| {
    ntfy::user { $username:
      * => $params['password'] ? {
            undef   => $params,
            default => $params + { 'password' => Sensitive($params['password']) },
          }
    }
  }

  $access_rules.each |String $rule_name, Hash $params| {
    ntfy::access { $rule_name:
      * => $params,
    }
  }

  $tokens.each |String $token_title, Hash $params| {
    ntfy::token { $token_title:
      * => $params,
    }
  }
}
