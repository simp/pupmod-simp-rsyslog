require 'spec_helper'

# Removing a rule does not include the rsyslog class. The behavior does not
# depend on the OS, so one is enough.
describe 'rsyslog::rule' do
  let(:title) { 'some_path/test_name.conf' }
  let(:params) { { ensure: 'absent' } }
  let(:rule_dir) { '/etc/rsyslog.simp.d' }
  let(:facts) do
    on_supported_os.values.first.merge(rsyslog_simp_config: { 'rule_dir' => rule_dir })
  end

  context 'without the rsyslog class' do
    it { is_expected.to compile.with_all_deps }
    it { is_expected.to contain_file('/etc/rsyslog.simp.d/some_path/test_name.conf').with_ensure('absent') }
    it { is_expected.not_to contain_class('rsyslog') }
    it { is_expected.not_to contain_package('rsyslog') }
    it { is_expected.not_to contain_service('rsyslog') }
    it { is_expected.not_to contain_exec('rsyslog restart_on_change') }
    it { is_expected.not_to contain_file('/etc/rsyslog.simp.d/some_path') }
  end

  context 'without the rsyslog_simp_config fact' do
    let(:facts) { on_supported_os.values.first }

    it { is_expected.to compile.with_all_deps }
    it { is_expected.to have_file_resource_count(0) }
  end

  context 'with the rule directory reported by the fact' do
    let(:rule_dir) { '/etc/rsyslog.old.d' }

    it { is_expected.to contain_file('/etc/rsyslog.old.d/some_path/test_name.conf').with_ensure('absent') }
    # and from the class's default rule_dir, which Hiera does not change
    it { is_expected.to contain_file('/etc/rsyslog.simp.d/some_path/test_name.conf').with_ensure('absent') }
  end

  context "with 'hostname' in the file part of the name" do
    let(:title) { 'some_path/hostname.conf' }

    it { is_expected.to contain_file('/etc/rsyslog.simp.d/some_path/host_name.conf').with_ensure('absent') }
    it { is_expected.to contain_file('/etc/rsyslog.simp.d/some_path/hostname.conf').with_ensure('absent') }
    it { is_expected.not_to contain_file('/etc/rsyslog.simp.d/some_path.conf') }
  end

  context "with 'hostname' in the directory part of the name" do
    let(:title) { 'hostname_logs/hostname.conf' }

    it { is_expected.to contain_file('/etc/rsyslog.simp.d/host_name_logs/host_name.conf').with_ensure('absent') }
    it { is_expected.to contain_file('/etc/rsyslog.simp.d/hostname_logs/hostname.conf').with_ensure('absent') }
    it { is_expected.to contain_file('/etc/rsyslog.simp.d/hostname_logs.conf').with_ensure('absent') }
    it { is_expected.not_to contain_file('/etc/rsyslog.simp.d/hostname_logs') }
  end

  # A define's body is evaluated after the main manifest, so a class declared
  # anywhere in it is loaded before the removal runs, and the removal restarts
  # through the class. A class loaded by a define evaluated after the removal
  # (another module's rsyslog::rule, say) is not, and the removal restarts
  # through what the class declares, found by tag. Both must reach the same
  # service.
  {
    'in the manifest' => ->(decl) { decl },
    'by a define evaluated after the removal' => ->(decl) { "define later_rsyslog { #{decl} }\nlater_rsyslog { 'x': }" },
  }.each do |where, wrap|
    context "with the rsyslog class loaded #{where}" do
      let(:post_condition) { wrap.call(rsyslog_class) }

      context 'and a managed service' do
        let(:rsyslog_class) { "class { 'rsyslog': service_ensure => 'running' }" }

        it { is_expected.to compile.with_all_deps }
        it { is_expected.to contain_file('/etc/rsyslog.simp.d/some_path/test_name.conf').with_ensure('absent').that_notifies('Service[rsyslog]') }
      end

      context 'and a managed service under another name' do
        let(:rsyslog_class) { "class { 'rsyslog': service_ensure => 'running', service_name => 'rsyslog-custom' }" }

        it { is_expected.to compile.with_all_deps }
        it { is_expected.to contain_file('/etc/rsyslog.simp.d/some_path/test_name.conf').that_notifies('Service[rsyslog-custom]') }
      end

      context 'and an unmanaged service with restart_on_change' do
        let(:rsyslog_class) { "class { 'rsyslog': restart_on_change => true }" }

        it { is_expected.to compile.with_all_deps }
        it { is_expected.to contain_file('/etc/rsyslog.simp.d/some_path/test_name.conf').that_notifies('Exec[rsyslog restart_on_change]') }
      end

      context 'and an unmanaged service without restart_on_change' do
        let(:rsyslog_class) { "include 'rsyslog'" }

        it { is_expected.to compile.with_all_deps }
        it { is_expected.to contain_file('/etc/rsyslog.simp.d/some_path/test_name.conf').with_ensure('absent') }
        it { is_expected.not_to contain_service('rsyslog') }
        it { is_expected.not_to contain_exec('rsyslog restart_on_change') }
      end
    end
  end

  # The fact reports the first rule directory /etc/rsyslog.conf includes,
  # which stays the old one after rsyslog::rule_dir changes.
  context 'with rsyslog::rule_dir set in Hiera to another directory than the fact reports' do
    let(:facts) do
      on_supported_os.values.first.merge(
        custom_hiera: 'rule_dir_site',
        rsyslog_simp_config: { 'rule_dir' => rule_dir },
      )
    end

    context 'and no rsyslog class' do
      it { is_expected.to compile.with_all_deps }
      it { is_expected.to contain_file('/etc/rsyslog.simp.d/some_path/test_name.conf').with_ensure('absent') }
      it { is_expected.to contain_file('/etc/rsyslog.site.d/some_path/test_name.conf').with_ensure('absent') }
      it { is_expected.not_to contain_class('rsyslog') }
    end

    context 'and the rsyslog class loaded by a define evaluated after the removal' do
      let(:post_condition) { "define later_rsyslog { class { 'rsyslog': service_ensure => 'running' } }\nlater_rsyslog { 'x': }" }

      it { is_expected.to compile.with_all_deps }
      it { is_expected.to contain_file('/etc/rsyslog.site.d/some_path/test_name.conf').with_ensure('absent').that_notifies('Service[rsyslog]') }
      it { is_expected.to contain_file('/etc/rsyslog.simp.d/some_path/test_name.conf').with_ensure('absent').that_notifies('Service[rsyslog]') }
    end

    context 'and the rsyslog class loaded' do
      let(:pre_condition) { "include 'rsyslog'" }

      it { is_expected.to contain_file('/etc/rsyslog.site.d/some_path/test_name.conf').with_ensure('absent') }
      it { is_expected.not_to contain_file('/etc/rsyslog.simp.d/some_path/test_name.conf') }
    end
  end

  context 'with the rsyslog class loaded, with its own rule_dir' do
    let(:pre_condition) { "class { 'rsyslog': rule_dir => '/etc/rsyslog.site.d' }" }

    it { is_expected.to compile.with_all_deps }
    it { is_expected.to contain_file('/etc/rsyslog.site.d/some_path/test_name.conf').with_ensure('absent') }
    it { is_expected.not_to contain_file('/etc/rsyslog.simp.d/some_path/test_name.conf') }
  end

  context 'with a virtual rsyslog service declared by the site' do
    let(:pre_condition) { "@service { 'rsyslog': ensure => 'running' }" }

    it { is_expected.to compile.with_all_deps }
    it { is_expected.not_to contain_service('rsyslog') }
  end

  context 'with a rule in the same renamed directory still present' do
    let(:title) { 'hostname_logs/hostname.conf' }
    let(:pre_condition) do
      <<~PUPPET
        rsyslog::rule { 'hostname_logs/other.conf':
          content => 'random junk',
        }
      PUPPET
    end

    it { is_expected.to compile.with_all_deps }
    it { is_expected.to contain_file('/etc/rsyslog.simp.d/hostname_logs.conf').with_ensure('absent').that_notifies('Class[rsyslog::service]') }
  end
end
