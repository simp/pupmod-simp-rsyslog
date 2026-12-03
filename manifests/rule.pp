# @summary Adds a rule
#
# This is used by the various ``rsyslog::rule::*`` Defined Types to apply rules
# to the system.
#
# The naming convention for the rule must be ``some_directory/rule_name.conf``
#
# Feel free to use this Defined Type to add your own rules but remember that
# **order matters**!
#
# In general, the order will be:
#
#   * 05 - Data Source Rules
#   * 06 - Console Rules
#   * 07 - Drop Rules
#   * 10 - Remote Rules
#   * 20 - Other/Miscellaneous Rules
#   * 99 - Local Rules
#
# @example Collect All ``kern.err`` Messages
#   rsyslog::rule { '99_simp_local/99_collect_kernel_errors.conf':
#     content =>  "if prifilt('kern.err') then /var/log/kernel_errors.log"
#   }
#
# @example Discard All ``info`` Messages
#   rsyslog::rule::other { '98_discard_info.conf':
#     rule =>  "if prifilt('*.info') then stop"
#   }
#
# @param name [Pattern['^[^/]\S+/\S+\.conf$']]
#   The filename that you will be dropping into place
#
#   * **WARNING:** This must **NOT** be an absolute path!
#
# @param content
#   The **exact content** of the rule to place in the target file
#
#   * Required unless `$ensure` is `absent`.
#
# @param ensure
#   Whether the rule file should exist
#
#   * `absent` removes the rule file. Use this to remove a rule without
#     enabling `rsyslog::config::purge_rule_dir`. Nothing else is created,
#     and the `rsyslog` class is not included, so a module can remove its
#     rule when its syslog setting is turned off without installing or
#     configuring rsyslog.
#   * With the `rsyslog` class in the catalog, the file is removed from
#     `rsyslog::rule_dir`. Without it, the file is removed from the directory
#     that `/etc/rsyslog.conf` includes, as reported by the
#     `rsyslog_simp_config` fact; without the fact (no `/etc/rsyslog.conf`),
#     nothing is declared.
#   * rsyslog is restarted only if the catalog manages it: through the
#     service when `rsyslog::service_ensure` or `rsyslog::service_enable` is
#     set, or through `rsyslog::restart_on_change`. Otherwise rsyslog keeps
#     the rule loaded until its next restart.
#
# @param replace
#   Whether an existing file is rewritten with `$content`
#
#   * `false` writes the file only when it does not exist yet.
#
# The file name never contains `hostname`: the SELinux policy labels
# `/etc/.*hostname.*` as `hostname_etc_t`, which rsyslog cannot read on EL10,
# so `hostname` in the name is written as `host_name`.
#
# @see https://access.redhat.com/documentation/en-us/red_hat_enterprise_linux/7/html/system_administrators_guide/ch-viewing_and_managing_log_files#s1-basic_configuration_of_rsyslog.html Red Hat Basic Rsyslog Configuration
#
# @see https://www.rsyslog.com/doc/v8-stable/rainerscript/expressions.html Expressions in Rsyslog
#
# @see https://www.rsyslog.com/doc/v8-stable/rainerscript/index.html RainerScript Documentation
#
define rsyslog::rule (
  Optional[String]          $content = undef,
  Enum['present', 'absent'] $ensure  = 'present',
  Boolean                   $replace = true,
) {
  if $name !~ Pattern['^[^/]\S+/\S+\.conf$'] {
    fail('The $name must be a valid un-pathed configuration file')
  }
  if !empty(grep([$name],'/.*/')) {
    fail('Error: You cannot have two slashes in the $name')
  }

  $_file_name = rsyslog::rule_file_name($name)
  $_name_array = split($_file_name,'/')
  $_old_directory = split($name, '/')[0]

  if $ensure == 'absent' {
    # A removal loads nothing: including the rsyslog class would install and
    # configure rsyslog on a node that is turning a rule off.
    #
    # When the class is already loaded (always so for the removals it declares
    # itself, and for a class declared anywhere in the main manifest), remove
    # from its directory and restart through it, as before. Otherwise use the
    # directory rsyslog reads on disk; without /etc/rsyslog.conf there is
    # nothing to remove. If a define evaluated later loads the class, both
    # paths remove the same file and restart the same service.
    $_class_loaded = defined(Class['rsyslog'])

    $_rule_dir = $_class_loaded ? {
      true    => $rsyslog::rule_dir,
      default => $facts.dig('rsyslog_simp_config', 'rule_dir'),
    }

    if $_rule_dir =~ Stdlib::Absolutepath {
      $_rule_paths = unique(["${_rule_dir}/${_file_name}", "${_rule_dir}/${name}"])

      $_rule_paths.each |$_rule_path| {
        file { $_rule_path:
          ensure => 'absent',
        }
      }

      if $_old_directory != $_name_array[0] {
        $_old_include = "${_rule_dir}/${_old_directory}.conf"

        ensure_resource('file', $_old_include, { 'ensure' => 'absent' })

        $_removed = ($_rule_paths + [$_old_include]).map |$_path| { File[$_path] }
      }
      else {
        $_removed = $_rule_paths.map |$_path| { File[$_path] }
      }

      if $_class_loaded {
        $_removed ~> Class['rsyslog::service']
      }
      else {
        # Restart rsyslog only through what the catalog manages. The tag
        # matches the service or exec declared in rsyslog::service, whatever
        # its name, and never realizes a virtual service declared elsewhere.
        $_removed ~> Service <| tag == 'rsyslog::service' |>
        $_removed ~> Exec <| tag == 'rsyslog::service' |>
      }
    }

    return()
  }

  if $content =~ Undef {
    fail('$content is required unless $ensure is absent')
  }

  include 'rsyslog'

  $_path = "${rsyslog::rule_dir}/${_file_name}"

  ensure_resource('rsyslog::rule::directory', $_name_array[0])

  file { $_path:
    ensure  => 'file',
    owner   => 'root',
    group   => 'root',
    mode    => '0640',
    content => $content,
    replace => $replace,
    require => Class['rsyslog::install'],
    notify  => Class['rsyslog::service'],
  }

  # Remove the file an earlier version wrote under the unchanged name
  if $_file_name != $name {
    file { "${rsyslog::rule_dir}/${name}":
      ensure => 'absent',
      notify => Class['rsyslog::service'],
    }

    # and, when the directory was renamed, the file that included it. The old
    # directory itself is left alone, since it may hold files the module does
    # not manage. A removal of another rule in the same directory declares the
    # same resource, so it carries no relationship of its own.
    if $_old_directory != $_name_array[0] {
      $_old_include = "${rsyslog::rule_dir}/${_old_directory}.conf"

      ensure_resource('file', $_old_include, { 'ensure' => 'absent' })

      File[$_old_include] ~> Class['rsyslog::service']
    }
  }
}
