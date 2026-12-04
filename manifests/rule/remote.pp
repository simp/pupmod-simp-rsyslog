# @summary Adds a rule to send messages to one or more remote system
#
# The rule will include a forwarding ('omfwd') action for each
# primary and failover syslog server specified via ``$dest`` and
# ``$failover_log_servers``, respectively.
#
# In general, the order will be:
#
#   * Data Source Rules
#   * Console Rules
#   * Drop Rules
#   * Remote Rules
#   * Other/Miscellaneous Rules
#   * Local Rules
#
# TLS sending requires the global DefaultNetStreamDriver,
# DefaultNetStreamDriverCAFile, DefaultNetStreamDriverCertFile, and
# DefaultNetStreamDriverKeyFile parameters (see ``rsyslog::config``). They are
# set whenever a rule uses TLS (see ``$use_tls``).
#
# ------------------------------------------------------------------------
#
# > **WARNING**
# >
# > If possible, this module will take pains to prevent adding a target that is
# > equivalent to the current system to prevent syslog loops.
# >
# > Unfortunately, there is **no** foolproof method for getting this correct
# > 100% of the time so please take care when setting your destination targets.
# >
# > **WARNING**
#
# ------------------------------------------------------------------------
#
# @example Send All ``local0`` Messages to ``1.2.3.4`` via TCP
#   rsyslog::rule::remote { 'send_local0_away':
#     rule => "prifilt('local0.*')",
#     dest => ['1.2.3.4']
#   }
#
# @param name [String]
#   The filename that you will be dropping into place
#
# @param rule
#   The Rsyslog ``EXPRESSION`` to filter on
#
#   * This should only be the matching part of the expression, the remaining
#     parameters take care of ensuring that the material is properly routed.
#
#   * **NOTE:** Do **NOT** include the leading ``if/then``
#       * Correct:   ``rule => "prifilt('*.*')"
#       * Incorrect: ``rule => "if prifilt('*.*') then"``
#
#  * This **must** be set if ``$content`` is left empty
#
# @param stop_processing
#   Do not forward logs to any further ``ruleset``s after processing this ``ruleset``
#
# @param template
#   The template that should be used to format the content
#
# @param dest
#   If filled, logs matching ``$rule`` will be sent to **all hosts** in this Array.
#
#   * **WARNING:** If using this, do **NOT** add a destination to your ``rule``
#
# @param dest_type
#   The destination type for all entries in ``$dest``
#
#   * At this time, if you wish to have different types per destination, you
#     will need to either create a ``rsyslog::rule::remote`` for each destnation
#     or craft your own ruleset and leave ``$dest`` empty.
#
# @param failover_log_servers
#   The listed systems will be used as failover servers for all logs matching
#   this ``rule``
#
#   * Uses ``$dest_type`` above
#
# @param tcp_framing
# @param zip_level
#
# @param max_error_messages
#   **Deprecated**: This parameter no longer has any effect and will be
#   removed in a future major release.
#
#   * The corresponding ``maxErrorMessages`` option was removed from
#     rsyslog's ``omfwd`` module in rsyslog 8.29.0 and is invalid on all
#     supported operating systems
#
# @param compression_mode
# @param compression_stream_flush_on_tx_end
# @param rebind_interval
# @param keep_alive
# @param keep_alive_probes
# @param keep_alive_interval
# @param keep_alive_time
# @param action_resume_interval
# @param action_resume_retry_count
#
# @param use_tls
#   Whether this rule forwards over TLS
#
#   * undef (the default) follows ``rsyslog::enable_tls_logging``. When that
#     is also unset, the rule keeps the TLS state of its existing file, and a
#     new rule forwards in plain text.
#   * ``false`` forwards in plain text, with an explicit
#     ``StreamDriver="ptcp"`` so that a global TLS stream driver does not
#     apply to this rule.
#   * ``true`` forwards over TLS even when ``rsyslog::enable_tls_logging`` is
#     ``false``. This needs the TLS certificates, either copied by
#     ``rsyslog::pki`` or staged at the ``rsyslog::config`` TLS paths.
#   * Ignored when ``$dest_type`` is ``udp``, which never uses TLS.
#
# @param stream_driver
#   * This is only used to set the StreamDriver directive in the forwarding
#     actions for remote servers if TLS is enabled and ``$dest_type`` is
#     not UDP.
#
#   * Overridden by 'DefaultNetstreamDriver' global stream configuration
#     specified by ``rsyslog::config::default_net_stream_driver``.
#
# @param stream_driver_mode
#   * This is only used to set the StreamDriverMode directive in the
#     forwarding actions for remote servers if TLS is enabled and
#     ``$dest_type`` is not UDP.
#
# @param stream_driver_auth_mode
#   This is only used to set the StreamDriverAuthMode directive in the
#   forwarding actions for remote servers if TLS is enabled and
#   ``$dest_type`` is not UDP.
#
# @param stream_driver_permitted_peers
#   * This is only used to set the StreamDriverPermittedPeers directive
#     in the forwarding actions for remote servers if TLS is enabled and
#     ``$dest_type`` is not UDP.
#
#   * If this is set, the value will be used for all forwarding actions
#     for the remote servers in ``$dest`` and ``$failover_log_servers``.
#
#   * If this is undefined,
#
#     - If *ALL* of the remote servers in ``$dest`` and
#       ``$failover_log_servers`` are specified as a hostname variants, the
#       StreamDriverPermittedPeers directive for the forwarding action for
#       each server will be set to that server's hostname.
#
#     - If *ANY* and of the remote servers in ``$dest`` and
#       ``$failover_log_servers`` is specified as an IP address variant, the
#       StreamDriverPermittedPeers directive for the forwarding action for
#       each server will be set to the domain of the Puppet client.
#       This behavior provides backward compatibility with earlier
#       versions of this module.
#
#   * rsyslog expects StreamDriverPermittedPeers to be a comma-separated
#     list of fingerprints (SHA1) and/or names of remote peers, which it
#     will use to match against the certificate presented from the remote
#     server.
#
# @param resend_last_msg_on_reconnect
# @param udp_send_to_all
# @param queue_validation_log_level
# @param queue_filename
# @param queue_spool_directory
# @param queue_size
# @param queue_dequeue_batch_size
# @param queue_max_disk_space
# @param queue_high_watermark
# @param queue_low_watermark
# @param queue_full_delay_mark
# @param queue_light_delay_mark
# @param queue_discard_mark
# @param queue_discard_severity
# @param queue_checkpoint_interval
# @param queue_sync_queue_files
# @param queue_type
# @param queue_worker_threads
# @param queue_timeout_shutdown
# @param queue_timeout_action_completion
# @param queue_timeout_enqueue
# @param queue_timeout_worker_thread_shutdown
# @param queue_worker_thread_minimum_messages
# @param queue_max_file_size
# @param queue_save_on_shutdown
# @param queue_dequeue_slowdown
# @param queue_dequeue_time_begin
# @param queue_dequeue_time_end
#
# @param content
#   the **entire* content of the rsyslog::rule
#
#   * If you do not specify this, ``$rule`` is a required variable
#
#   * If you do specify this, ``$rule`` will be ignored
#
# @see https://access.redhat.com/documentation/en-us/red_hat_enterprise_linux/7/html/system_administrators_guide/ch-viewing_and_managing_log_files#s1-basic_configuration_of_rsyslog.html Red Hat Basic Rsyslog Configuration
#
# @see https://www.rsyslog.com/doc/v8-stable/rainerscript/expressions.html Expressions in Rsyslog
#
# @see https://www.rsyslog.com/doc/v8-stable/rainerscript/index.html RainerScript Documentation
#
# @see https://simp.readthedocs.io/en/stable/user_guide/HOWTO/Central_Log_Collection.html
# @param ensure
#   `absent` removes the rule file, without including the `rsyslog` class
#   (see `rsyslog::rule`)
#
define rsyslog::rule::remote (
  Optional[String[1]]                   $rule                                 = undef,
  Boolean                               $stop_processing                      = false,
  Optional[String[1]]                   $template                             = undef,
  Simplib::Netlist                      $dest                                 = [],
  Enum['tcp','udp','relp']              $dest_type                            = 'tcp',
  Simplib::Netlist                      $failover_log_servers                 = [],
  Enum['traditional','octet-counted']   $tcp_framing                          = 'traditional',
  Integer[0,9]                          $zip_level                            = 0,
  Optional[Integer[0]]                  $max_error_messages                   = undef,
  Enum['none','single','stream:always'] $compression_mode                     = 'none',
  Boolean                               $compression_stream_flush_on_tx_end   = true,
  Optional[Integer[0]]                  $rebind_interval                      = undef,
  Optional[Boolean]                     $keep_alive                           = undef,
  Optional[Integer[0]]                  $keep_alive_probes                    = undef,
  Optional[Integer[0]]                  $keep_alive_interval                  = undef,
  Optional[Integer[0]]                  $keep_alive_time                      = undef,
  Integer[0]                            $action_resume_interval               = 30,
  Integer[-1]                           $action_resume_retry_count            = -1,
  Optional[String[1]]                   $stream_driver                        = undef,
  Integer[0]                            $stream_driver_mode                   = 1,
  String                                $stream_driver_auth_mode              = 'x509/name',
  Optional[String[1]]                   $stream_driver_permitted_peers        = undef,
  Boolean                               $resend_last_msg_on_reconnect         = true,
  Boolean                               $udp_send_to_all                      = false,
  Simplib::PuppetLogLevel               $queue_validation_log_level           = simplib::dlookup('rsyslog::rule::remote', 'queue_validation_log_level', $name, { 'default_value' => 'warning' }),
  Optional[String[1]]                   $queue_filename                       = undef,
  Optional[Stdlib::Absolutepath]        $queue_spool_directory                = undef,
  Optional[Integer[0]]                  $queue_size                           = undef,
  Optional[Integer[0]]                  $queue_dequeue_batch_size             = undef,
  Optional[Integer[0]]                  $queue_max_disk_space                 = undef,
  Optional[Integer[0]]                  $queue_high_watermark                 = undef,
  Optional[Integer[0]]                  $queue_low_watermark                  = undef,
  Optional[Integer[0]]                  $queue_full_delay_mark                = undef,
  Optional[Integer[0]]                  $queue_light_delay_mark               = undef,
  Optional[Integer[0]]                  $queue_discard_mark                   = undef,
  Optional[Integer[0]]                  $queue_discard_severity               = undef,
  Optional[Integer[0]]                  $queue_checkpoint_interval            = undef,
  Boolean                               $queue_sync_queue_files               = false,
  Rsyslog::QueueType                    $queue_type                           = 'LinkedList',
  Optional[Integer[0]]                  $queue_worker_threads                 = undef,
  Optional[Integer[0]]                  $queue_timeout_shutdown               = undef,
  Optional[Integer[0]]                  $queue_timeout_action_completion      = undef,
  Optional[Integer[0]]                  $queue_timeout_enqueue                = undef,
  Optional[Integer[0]]                  $queue_timeout_worker_thread_shutdown = undef,
  Optional[Integer[0]]                  $queue_worker_thread_minimum_messages = undef,
  Optional[String[1]]                   $queue_max_file_size                  = undef,
  Boolean                               $queue_save_on_shutdown               = true,
  Optional[Integer[0]]                  $queue_dequeue_slowdown               = undef,
  Optional[Integer[0]]                  $queue_dequeue_time_begin             = undef,
  Optional[Integer[0]]                  $queue_dequeue_time_end               = undef,
  Optional[String[1]]                   $content                              = undef,
  Optional[Boolean]                     $use_tls                              = undef,
  Enum['present', 'absent']             $ensure                               = 'present',
) {
  $_safe_name = regsubst($name,'/','__')

  # Removing a rule needs only its name, and loads nothing (see rsyslog::rule)
  if $ensure == 'absent' {
    rsyslog::rule { "10_simp_remote/${_safe_name}.conf":
      ensure => 'absent',
    }

    return()
  }

  include 'rsyslog'

  # Rsyslog will not parse a failover action unless a rule precedes it.
  include 'rsyslog::config::failover_hack'

  if $max_error_messages =~ NotUndef {
    # use_strict_setting => false: warn without failing compilation under
    # --strict=error, since the parameter must keep working until removal
    deprecation('rsyslog::rule::remote::max_error_messages',
    "'rsyslog::rule::remote::max_error_messages' is deprecated and has no effect. The 'maxErrorMessages' option was removed from rsyslog's omfwd module in rsyslog 8.29.0", false)
  }

  $_notify_msg = 'TLS is being used and stream_driver_permitted_peers is undefined. In this case, rsyslog::remote::rule uses the name supplied in the dest and/or failover_log_server field for the action. If IP Addresses are being used, this will probably not match the CN or fingerprint of the certificate being presented from the log server and the connection will be denied.  The StreamDriverPermittedPeers directive was defaulted to "*.${facts["domain"]}".  The rule being defined should be reviewed to ensure this is valid. It is recommended to use FQDN in the dest and failover_log_server parameters if TLS is being used or specifically set the stream_driver_permitted_peers parameter' # lint:ignore:single_quote_string_with_variables

  unless ($rule or $content) {
    fail('You must specify "$rule" if you are not specifying "$content"')
  }

  if $content {
    $_content = $content
  }
  else {
    if empty($dest) {
      $_dest = $rsyslog::log_servers
    }
    else {
      $_dest = $dest
    }

    if empty($_dest) { fail('You must pass a destination array for $dest') }

    if $queue_filename {
      $_queue_filename = $queue_filename
    }
    else {
      $_queue_filename = "${_safe_name}_disk_queue"
    }

    if $queue_spool_directory {
      $_queue_spool_directory = $queue_spool_directory
    }
    else {
      $_queue_spool_directory = $rsyslog::queue_spool_directory
    } # FIXME: This appears to be unused

    # With neither set, keep the TLS state of the rule's existing file, so a
    # run that no longer sets enable_tls_logging can't switch it to plain text.
    # The pre-rename name is checked too, which an upgraded node still has on
    # disk.
    $_file_name = rsyslog::rule_file_name("${_safe_name}.conf")
    $_tls_files = pick(rsyslog::existing_config()['remote_tls'], [])
    $_tls_now = ($_file_name in $_tls_files) or ("${_safe_name}.conf" in $_tls_files)

    $_tls_requested = pick($use_tls, $rsyslog::enable_tls_logging, $_tls_now)

    $_use_tls = ( $_tls_requested and $dest_type != 'udp' )
    $_force_plaintext = ( $use_tls == false and $dest_type != 'udp' )

    if $_use_tls {
      include 'rsyslog::config::tls'
    }

    if empty($failover_log_servers) {
      $_failover_servers = $rsyslog::failover_log_servers
    }
    else {
      $_failover_servers = $failover_log_servers
    }

    if $_use_tls {
      if $stream_driver_permitted_peers {
        $_stream_driver_permitted_peers = $stream_driver_permitted_peers
      } else {
        # If $stream_driver_permitted_peers is not defined, then determine if
        # you should can use the hostname of each server or must fallback
        # to the client's domain.
        $_all_servers = [$_dest, $_failover_servers].flatten
        $_filtered = $_all_servers.filter |$server| {
          $result = assert_type(Variant[Simplib::IP, Simplib::IP::CIDR, Simplib::IP::V4::DDQ], $server) |$expected, $actual| {}
          $result != undef
        }
        if $_filtered.empty {
          # No IP address variants found, so use remote server hostnames
          $_stream_driver_permitted_peers = undef
        } else {
          # At least 1 IP address variant found, so, for backwards
          # compatibility, use the client's domain as a best-effort guess
          $_stream_driver_permitted_peers = "*.${facts['networking']['domain']}"
          notify { "TLS StreamDriverPermittedPeers ${name}":
            message  => ("rsyslog::rule::remote ${_notify_msg}"),
            loglevel => 'warning',
          }
        }
      }
    } else {
      $_stream_driver_permitted_peers = undef
    }

    # Basic validation for the action queue parameters
    if $queue_size {
      # First check the queue size, which should not be less than 100 per the docs
      if $queue_size < 100 {
        # Warn the user about an errant configuration, but don't fail as RSyslog will still run when setup this way
        notify { "Invalid queue_size specified for ${name}":
          message  => "Action queue size for ${name}: ${queue_size} is less than 100 and can have adverse effects on RSyslog. To disable this message set rsyslog::rule::remote::queue_validation_log_level to 'debug' in Hiera or your ENC",
          loglevel => $queue_validation_log_level,
        }
      }

      # Check to ensure the low watermark is not defined higher than the queue size
      if $queue_low_watermark {
        if ($queue_low_watermark >= $queue_size) {
          # Fail as the low watermark can't be higher than the actual queue size
          fail("Action queue low watermark for ${name}: ${queue_low_watermark} cannot be higher than the queue size: ${queue_size}")
        }
      }

      # Check to ensure the high watermark is not defined higher than the queue size
      if $queue_high_watermark {
        # Fail as the high watermark can't be higher than the actual queue size
        if ($queue_high_watermark >= $queue_size) {
          fail("Action queue high watermark for ${name}: ${queue_high_watermark} cannot be higher than the queue size: ${queue_size}")
        }
      }
    }

    # Make sure that the lower watermark is not defined greater than the high watermark
    if $queue_low_watermark and $queue_high_watermark {
      # Fail as the low watermark can't be higher than the high watermark
      if ($queue_low_watermark >= $queue_high_watermark) {
        fail("Action queue low watermark for ${name} is invalid: ${queue_low_watermark} must be lower than ${queue_high_watermark}")
      }
    }

    $_content = epp(
      "${module_name}/rule/remote.epp",
      'rule'                                 => $rule,
      'stop_processing'                      => $stop_processing,
      'template'                             => $template,
      'dest'                                 => $_dest,
      'dest_type'                            => $dest_type,
      'failover_log_servers'                 => $_failover_servers,
      'tcp_framing'                          => $tcp_framing,
      'zip_level'                            => $zip_level,
      'compression_mode'                     => $compression_mode,
      'compression_stream_flush_on_tx_end'   => $compression_stream_flush_on_tx_end,
      'rebind_interval'                      => $rebind_interval,
      'keep_alive'                           => $keep_alive,
      'keep_alive_probes'                    => $keep_alive_probes,
      'keep_alive_interval'                  => $keep_alive_interval,
      'keep_alive_time'                      => $keep_alive_time,
      'action_resume_interval'               => $action_resume_interval,
      'action_resume_retry_count'            => $action_resume_retry_count,
      'stream_driver'                        => $stream_driver,
      'stream_driver_mode'                   => $stream_driver_mode,
      'stream_driver_auth_mode'              => $stream_driver_auth_mode,
      'stream_driver_permitted_peers'        => $_stream_driver_permitted_peers,
      'resend_last_msg_on_reconnect'         => $resend_last_msg_on_reconnect,
      'udp_send_to_all'                      => $udp_send_to_all,
      'queue_filename'                       => $_queue_filename,
      'queue_spool_directory'                => $_queue_spool_directory,
      'queue_size'                           => $queue_size,
      'queue_dequeue_batch_size'             => $queue_dequeue_batch_size,
      'queue_max_disk_space'                 => $queue_max_disk_space,
      'queue_high_watermark'                 => $queue_high_watermark,
      'queue_low_watermark'                  => $queue_low_watermark,
      'queue_full_delay_mark'                => $queue_full_delay_mark,
      'queue_light_delay_mark'               => $queue_light_delay_mark,
      'queue_discard_mark'                   => $queue_discard_mark,
      'queue_discard_severity'               => $queue_discard_severity,
      'queue_checkpoint_interval'            => $queue_checkpoint_interval,
      'queue_sync_queue_files'               => $queue_sync_queue_files,
      'queue_type'                           => $queue_type,
      'queue_worker_threads'                 => $queue_worker_threads,
      'queue_timeout_shutdown'               => $queue_timeout_shutdown,
      'queue_timeout_action_completion'      => $queue_timeout_action_completion,
      'queue_timeout_enqueue'                => $queue_timeout_enqueue,
      'queue_timeout_worker_thread_shutdown' => $queue_timeout_worker_thread_shutdown,
      'queue_worker_thread_minimum_messages' => $queue_worker_thread_minimum_messages,
      'queue_max_file_size'                  => $queue_max_file_size,
      'queue_save_on_shutdown'               => $queue_save_on_shutdown,
      'queue_dequeue_slowdown'               => $queue_dequeue_slowdown,
      'queue_dequeue_time_begin'             => $queue_dequeue_time_begin,
      'queue_dequeue_time_end'               => $queue_dequeue_time_end,
      'safe_name'                            => $_safe_name,
      'use_tls'                              => $_use_tls,
      'force_plaintext'                      => $_force_plaintext,
    )
  }

  rsyslog::rule { "10_simp_remote/${_safe_name}.conf":
    content => $_content,
  }
}
