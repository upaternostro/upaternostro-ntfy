# Copyright Ugo Paternostro 2026. Licensed under the EUPL-1.2 or later.
# @summary Default values for the module
#
# Parameters left undef are omitted from server.yml, so ntfy applies its own default.
# Semantics and formats: https://ntfy.sh/docs/config/
#
# @param keyrings_dir
#   Directory holding APT keyrings.
# @param keyrings_file
#   Path of the ntfy APT keyring.
# @param keyring_source
#   URL of the ntfy APT signing key.
# @param apt_list_file
#   Path of the ntfy APT source list.
# @param apt_update_command
#   Command refreshing the APT index.
# @param package_name
#   Name of the ntfy package.
# @param cache_dir
#   Cache directory managed by the module.
# @param lib_dir
#   Data directory; also holds the default user database.
# @param os_user
#   System user running ntfy.
# @param os_group
#   System group running ntfy.
# @param config_file
#   Path of server.yml.
# @param root_user
#   Owner of server.yml.
# @param package_ensure
#   "installed", "latest" or an exact version, which is also pinned in APT.
#   Independent from package_version, which only selects the template.
# @param package_version
#   Selects the server.yml template (templates/server_<version>.yml.epp); it does not pin the package.
# @param service_name
#   Name of the systemd service.
# @param service_ensure
#   Desired service state.
# @param service_enable
#   Whether the service starts at boot.
# @param base_url
#   Public URL of the server.
# @param listen_http
#   HTTP listen address ([ip]:port), "-" to disable.
# @param listen_https
#   HTTPS listen address.
# @param listen_unix
#   Unix socket path.
# @param listen_unix_mode
#   Unix socket permissions.
# @param key_file
#   TLS private key for listen_https.
# @param cert_file
#   TLS certificate for listen_https.
# @param firebase_key_file
#   Firebase Cloud Messaging key file.
# @param experimental_firebase_limit
#   Rate limit for messages sent to Firebase.
# @param experimental_firebase_default_delivery
#   Firebase delivery mode for newly registered apps.
# @param database_url
#   PostgreSQL URL, replacing the SQLite files.
# @param database_replica_url
#   PostgreSQL read replica URLs (database-replica-urls).
# @param cluster_listen
#   Cluster fan-out listen address; enables clustering.
# @param cluster_node_id
#   Unique node identifier.
# @param cluster_advertise_url
#   URL peers use to reach this node.
# @param cluster_secret
#   Shared secret between nodes.
# @param cluster_batch_linger
#   Maximum wait to batch fan-out messages.
# @param cluster_role
#   Node role: active or passive.
# @param cluster_drain_delay
#   Delay before draining on shutdown.
# @param cluster_drain_duration
#   Time over which subscribers are disconnected.
# @param cache_file
#   SQLite message cache (in memory if unset).
# @param cache_duration
#   How long messages are cached.
# @param cache_startup_queries
#   SQL run when the cache is opened.
# @param cache_batch_size
#   Messages per asynchronous write batch.
# @param cache_batch_timeout
#   Maximum wait before writing a batch.
# @param auth_file
#   SQLite user database; defaults to <lib_dir>/user.db unless database_url is set.
# @param auth_default_access
#   Access granted when no ACL entry matches.
# @param auth_startup_queries
#   SQL run when the user database is opened.
# @param auth_users
#   Users provisioned in server.yml: {name => {password_hash, role}}.
# @param auth_access
#   ACLs provisioned in server.yml: {user => {topic_pattern, access}} or an array of those.
# @param auth_tokens
#   Tokens provisioned in server.yml: {user => {token, label}} or an array of those; the user must be in auth_users.
# @param auth_access_cache
#   Cache the ACL table in memory.
# @param behind_proxy
#   Read the client address from the proxy header.
# @param proxy_forwarded_header
#   Header carrying the client address.
# @param proxy_trusted_hosts
#   Proxy addresses stripped from that header.
# @param attachment_cache_dir
#   Attachment directory or S3 URL.
# @param attachment_total_size_limit
#   Total size of the attachment cache.
# @param attachment_file_size_limit
#   Maximum size of one attachment.
# @param attachment_expiry_duration
#   How long attachments are kept.
# @param template_dir
#   Directory of message templates.
# @param smtp_sender_addr
#   Outgoing SMTP server (host:port).
# @param smtp_sender_from
#   Sender address.
# @param smtp_sender_user
#   SMTP user.
# @param smtp_sender_pass
#   SMTP password.
# @param smtp_sender_verify
#   Require verified email recipients.
# @param smtp_server_listen
#   Listen address for incoming email.
# @param smtp_server_domain
#   Domain for incoming email.
# @param smtp_server_addr_prefix
#   Required prefix for incoming addresses.
# @param web_push_public_key
#   VAPID public key.
# @param web_push_private_key
#   VAPID private key.
# @param web_push_file
#   Web push subscription database.
# @param web_push_email_address
#   Contact address sent to push providers.
# @param web_push_startup_queries
#   SQL run when the web push database is opened.
# @param web_push_expiry_warning_duration
#   Inactivity before warning a subscription.
# @param web_push_expiry_duration
#   Inactivity before expiring a subscription.
# @param twilio_account
#   Twilio account SID.
# @param twilio_auth_token
#   Twilio auth token.
# @param twilio_phone_number
#   Outgoing phone number.
# @param twilio_verify_service
#   Twilio Verify service SID.
# @param twilio_call_format
#   Custom TwiML for calls.
# @param keepalive_interval
#   Interval between keepalive messages.
# @param manager_interval
#   Interval between pruning runs.
# @param disallowed_topics
#   Additional reserved topic names.
# @param web_root
#   Web app path, or "disable".
# @param enable_signup
#   Allow self sign-up.
# @param require_login
#   Require login to use the web app.
# @param enable_login
#   Allow login.
# @param enable_reservations
#   Allow topic reservations.
# @param terms_url
#   Terms of service URL.
# @param terms_last_updated
#   Date (YYYY-MM-DD) or RFC 3339 time the terms last changed; needs terms_url. ntfy 2.41.0+.
# @param terms_accept_deadline
#   After it, users who did not accept the terms are blocked. ntfy 2.41.0+.
# @param privacy_url
#   Privacy policy URL.
# @param legal_notice_url
#   Legal notice URL.
# @param upstream_base_url
#   Upstream server for iOS push.
# @param upstream_access_token
#   Token for the upstream server.
# @param message_size_limit
#   Maximum message body size.
# @param message_delay_limit
#   Maximum scheduled delay.
# @param global_topic_limit
#   Maximum number of topics.
# @param visitor_subscription_limit
#   Subscriptions per visitor.
# @param visitor_request_limit_burst
#   Request bucket size per visitor.
# @param visitor_request_limit_replenish
#   Request bucket refill interval.
# @param visitor_request_limit_exempt_hosts
#   Hosts exempt from request limits.
# @param visitor_message_daily_limit
#   Messages per visitor per day.
# @param visitor_email_limit_burst
#   Email bucket size per visitor.
# @param visitor_email_limit_replenish
#   Email bucket refill interval.
# @param visitor_topic_creation_limit_burst
#   New topic bucket size per visitor.
# @param visitor_topic_creation_limit_replenish
#   New topic bucket refill interval.
# @param ban_file
#   File receiving abusive IPs, for fail2ban.
# @param ban_window
#   Window over which strikes are counted.
# @param ban_threshold
#   Strikes before a ban.
# @param ban_weights
#   Strike weight per error code.
# @param visitor_prefix_bits_ipv4
#   IPv4 prefix length for rate limiting.
# @param visitor_prefix_bits_ipv6
#   IPv6 prefix length for rate limiting.
# @param visitor_attachment_total_size_limit
#   Attachment storage per visitor.
# @param visitor_attachment_daily_bandwidth_limit
#   Daily bandwidth per visitor.
# @param visitor_subscriber_rate_limiting
#   Charge UnifiedPush messages to the subscriber.
# @param stripe_secret_key
#   Stripe API key.
# @param stripe_webhook_key
#   Stripe webhook key.
# @param billing_contact
#   Contact for billing questions.
# @param enable_metrics
#   Expose /metrics.
# @param metrics_listen_http
#   Dedicated metrics listen address.
# @param profile_listen_http
#   pprof listen address.
# @param log_level
#   Log level.
# @param log_level_overrides
#   Conditional log level rules.
# @param log_format
#   Log format: text or json.
# @param log_file
#   Log file (stderr if unset).
# @param tiers
#   ntfy::tier resources, keyed by tier code.
# @param users
#   ntfy::user resources to create through the CLI.
# @param access_rules
#   ntfy::access resources.
# @param tokens
#   ntfy::token resources.
class ntfy (
  # Install parameters
  String                $keyrings_dir                                 = $ntfy::params::keyrings_dir,
  String                $keyrings_file                                = $ntfy::params::keyrings_file,
  String                $keyring_source                               = $ntfy::params::keyring_source,
  String                $apt_list_file                                = $ntfy::params::apt_list_file,
  String                $apt_update_command                           = $ntfy::params::apt_update_command,
  String                $package_name                                 = $ntfy::params::package_name,
  String                $package_ensure                               = $ntfy::params::package_ensure,
  # Config parameters
  String                $cache_dir                                    = $ntfy::params::cache_dir,
  String                $lib_dir                                      = $ntfy::params::lib_dir,
  String                $os_user                                      = $ntfy::params::os_user,
  String                $os_group                                     = $ntfy::params::os_group,
  String                $config_file                                  = $ntfy::params::config_file,
  String                $root_user                                    = $ntfy::params::root_user,
  String                $package_version                              = $ntfy::params::package_version,
  # Service parameters
  String                $service_name                                 = $ntfy::params::service_name,
  String                $service_ensure                               = $ntfy::params::service_ensure,
  Boolean               $service_enable                               = $ntfy::params::service_enable,
  # Configuration file parameters
  String                $base_url                                     = "http://${facts['networking']['fqdn']}",
  Optional[String]      $listen_http                                  = undef,
  Optional[String]      $listen_https                                 = undef,
  Optional[String]      $listen_unix                                  = undef,
  Optional[String]      $listen_unix_mode                             = undef,
  Optional[String]      $key_file                                     = undef,
  Optional[String]      $cert_file                                    = undef,
  Optional[String]      $firebase_key_file                            = undef,
  Optional[String]      $experimental_firebase_limit                  = undef,
  Optional[Enum[
      'device',
      'topic']]         $experimental_firebase_default_delivery       = undef,
  Optional[Variant[String, Sensitive[String]]] $database_url          = undef,
  Array[Variant[String, Sensitive[String]]] $database_replica_url     = [],
  Optional[String]      $cluster_listen                               = undef,
  Optional[String]      $cluster_node_id                              = undef,
  Optional[String]      $cluster_advertise_url                        = undef,
  Optional[Variant[String, Sensitive[String]]] $cluster_secret        = undef,
  Optional[String]      $cluster_batch_linger                         = undef,
  Optional[String]      $cluster_role                                 = undef,
  Optional[String]      $cluster_drain_delay                          = undef,
  Optional[String]      $cluster_drain_duration                       = undef,
  Optional[String]      $cache_file                                   = undef,
  Optional[String]      $cache_duration                               = undef,
  Optional[String]      $cache_startup_queries                        = undef,
  Optional[Integer]     $cache_batch_size                             = undef,
  Optional[String]      $cache_batch_timeout                          = undef,
  Optional[String]      $auth_file                                    = undef,
  Enum[
      'read-write',
      'read-only',
      'write-only',
      'deny-all']       $auth_default_access                          = 'deny-all',
  Optional[String]      $auth_startup_queries                         = undef,
  Hash[String,Hash]     $auth_users                                   = {},
  Hash[String,Variant[Hash,Array[Hash]]] $auth_access                 = {},
  Hash[String,Variant[Hash,Array[Hash]]] $auth_tokens                 = {},
  Optional[Boolean]     $auth_access_cache                            = undef,
  Optional[Boolean]     $behind_proxy                                 = undef,
  Optional[String]      $proxy_forwarded_header                       = undef,
  Optional[String]      $proxy_trusted_hosts                          = undef,
  String                $attachment_cache_dir                         = $ntfy::params::attachment_cache_dir,
  Optional[String]      $attachment_total_size_limit                  = undef,
  Optional[String]      $attachment_file_size_limit                   = undef,
  Optional[String]      $attachment_expiry_duration                   = undef,
  Optional[String]      $template_dir                                 = undef,
  Optional[String]      $smtp_sender_addr                             = undef,
  Optional[String]      $smtp_sender_from                             = undef,
  Optional[String]      $smtp_sender_user                             = undef,
  Optional[Variant[String, Sensitive[String]]] $smtp_sender_pass      = undef,
  Optional[Boolean]     $smtp_sender_verify                           = undef,
  Optional[String]      $smtp_server_listen                           = undef,
  Optional[String]      $smtp_server_domain                           = undef,
  Optional[String]      $smtp_server_addr_prefix                      = undef,
  Optional[String]      $web_push_public_key                          = undef,
  Optional[Variant[String, Sensitive[String]]] $web_push_private_key  = undef,
  Optional[String]      $web_push_file                                = undef,
  Optional[String]      $web_push_email_address                       = undef,
  Optional[String]      $web_push_startup_queries                     = undef,
  Optional[String]      $web_push_expiry_warning_duration             = undef,
  Optional[String]      $web_push_expiry_duration                     = undef,
  Optional[String]      $twilio_account                               = undef,
  Optional[Variant[String, Sensitive[String]]] $twilio_auth_token     = undef,
  Optional[String]      $twilio_phone_number                          = undef,
  Optional[String]      $twilio_verify_service                        = undef,
  Optional[String]      $twilio_call_format                           = undef,
  Optional[String]      $keepalive_interval                           = undef,
  Optional[String]      $manager_interval                             = undef,
  Array[String]         $disallowed_topics                            = [],
  Optional[String]      $web_root                                     = undef,
  Optional[Boolean]     $enable_signup                                = undef,
  Optional[Boolean]     $require_login                                = undef,
  Optional[Boolean]     $enable_login                                 = undef,
  Optional[Boolean]     $enable_reservations                          = undef,
  Optional[String]      $terms_url                                    = undef,
  Optional[String]      $terms_last_updated                           = undef,
  Optional[String]      $terms_accept_deadline                        = undef,
  Optional[String]      $privacy_url                                  = undef,
  Optional[String]      $legal_notice_url                             = undef,
  Optional[String]      $upstream_base_url                            = undef,
  Optional[Variant[String, Sensitive[String]]] $upstream_access_token = undef,
  Optional[String]      $message_size_limit                           = undef,
  Optional[String]      $message_delay_limit                          = undef,
  Optional[Integer]     $global_topic_limit                           = undef,
  Optional[Integer]     $visitor_subscription_limit                   = undef,
  Optional[Integer]     $visitor_request_limit_burst                  = undef,
  Optional[String]      $visitor_request_limit_replenish              = undef,
  Optional[String]      $visitor_request_limit_exempt_hosts           = undef,
  Optional[Integer]     $visitor_message_daily_limit                  = undef,
  Optional[Integer]     $visitor_email_limit_burst                    = undef,
  Optional[String]      $visitor_email_limit_replenish                = undef,
  Optional[Integer]     $visitor_topic_creation_limit_burst           = undef,
  Optional[String]      $visitor_topic_creation_limit_replenish       = undef,
  Optional[String]      $ban_file                                     = undef,
  Optional[String]      $ban_window                                   = undef,
  Optional[Integer]     $ban_threshold                                = undef,
  Hash[String,Numeric]  $ban_weights                                  = {},
  Optional[Integer]     $visitor_prefix_bits_ipv4                     = undef,
  Optional[Integer]     $visitor_prefix_bits_ipv6                     = undef,
  Optional[String]      $visitor_attachment_total_size_limit          = undef,
  Optional[String]      $visitor_attachment_daily_bandwidth_limit     = undef,
  Optional[Boolean]     $visitor_subscriber_rate_limiting             = undef,
  Optional[Variant[String, Sensitive[String]]] $stripe_secret_key     = undef,
  Optional[Variant[String, Sensitive[String]]] $stripe_webhook_key    = undef,
  Optional[String]      $billing_contact                              = undef,
  Optional[Boolean]     $enable_metrics                               = undef,
  Optional[String]      $metrics_listen_http                          = undef,
  Optional[String]      $profile_listen_http                          = undef,
  Optional[Enum[
      'trace',
      'debug',
      'info',
      'warn',
      'error']]         $log_level                                    = undef,
  Array[String]         $log_level_overrides                          = [],
  Optional[Enum[
      'text',
      'json']]          $log_format                                   = undef,
  Optional[String]      $log_file                                     = undef,
  # Security configurations
  Hash[String,Hash]     $tiers                                        = {},
  Hash[String,Hash]     $users                                        = {},
  Hash[String,Hash]     $access_rules                                 = {},
  Hash[String,Hash]     $tokens                                       = {},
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

  # Without a user database ntfy silently ignores auth_default_access
  $real_auth_file = $database_url ? {
    undef   => pick($auth_file, "${lib_dir}/user.db"),
    default => undef,
  }

  class { 'ntfy::install':
    keyrings_dir       => $keyrings_dir,
    keyrings_file      => $keyrings_file,
    keyring_source     => $keyring_source,
    apt_list_file      => $apt_list_file,
    apt_update_command => $apt_update_command,
    package_name       => $package_name,
    package_ensure     => $package_ensure,
  } -> class { 'ntfy::config':
    cache_dir            => $cache_dir,
    attachment_cache_dir => $attachment_cache_dir,
    lib_dir              => $lib_dir,
    os_user              => $os_user,
    os_group             => $os_group,
    config_file          => $config_file,
    root_user            => $root_user,
    package_version      => $package_version,
  } ~> class { 'ntfy::service':
    service_name   => $service_name,
    service_ensure => $service_ensure,
    service_enable => $service_enable,
  }

  contain ntfy::install
  contain ntfy::config
  contain ntfy::service

  $tiers.each |String $code, Hash $params| {
    ntfy::tier { $code:
      * => $params,
    }
  }

  $users.each |String $username, Hash $params| {
    # The selector stays inline so that no extra variable holds the secret
    # lint:ignore:selector_inside_resource
    ntfy::user { $username:
      * => $params['password'] ? {
        String  => $params + { 'password' => Sensitive($params['password']) },
        default => $params,
      },
    }
    # lint:endignore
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
