require 'spec_helper'

describe 'rsyslog::rule' do
  context 'supported operating systems' do
    on_supported_os.each do |os, os_facts|
      context "on #{os}" do
        let(:title) do
          'some_path/test_name.conf'
        end

        let(:facts) do
          os_facts
        end

        let(:params) do
          {
            content: 'random junk',
          }
        end

        it { is_expected.to compile.with_all_deps }
        it { is_expected.to contain_file('/etc/rsyslog.simp.d/some_path').with_ensure('directory') }
        it { is_expected.to contain_file('/etc/rsyslog.simp.d/some_path').with_notify('Class[Rsyslog::Service]') }
        it {
          is_expected.to contain_file('/etc/rsyslog.simp.d/some_path.conf').with_content(
          %r{\$IncludeConfig\s+/etc/rsyslog.simp.d/some_path/\*\.conf},
        )
        }

        it { is_expected.to contain_file('/etc/rsyslog.simp.d/some_path/test_name.conf').with_content(%r{random junk}) }
        it { is_expected.to contain_file('/etc/rsyslog.simp.d/some_path/test_name.conf').that_notifies('Class[rsyslog::service]') }
        it { is_expected.to contain_file('/etc/rsyslog.simp.d/some_path').without_purge }
        it { is_expected.to contain_file('/etc/rsyslog.simp.d').with_ensure('directory').without_purge }

        it 'adds the rule directory to the package rsyslog.conf' do
          is_expected.to contain_file_line('rsyslog rsyslog.conf include rule_dir').with(
            path: '/etc/rsyslog.conf',
            line: '$IncludeConfig /etc/rsyslog.simp.d/*.conf',
          )
        end

        context 'with ensure=absent' do
          let(:params) { { content: 'random junk', ensure: 'absent' } }
          let(:facts) { os_facts.merge(rsyslog_simp_config: { 'rule_dir' => '/etc/rsyslog.simp.d' }) }

          it { is_expected.to contain_file('/etc/rsyslog.simp.d/some_path/test_name.conf').with_ensure('absent') }
        end

        context "with 'hostname' in the directory part of the name" do
          let(:title) { 'hostname_logs/hostname.conf' }

          it { is_expected.to compile.with_all_deps }
          it { is_expected.to contain_file('/etc/rsyslog.simp.d/host_name_logs').with_ensure('directory') }
          it { is_expected.to contain_file('/etc/rsyslog.simp.d/host_name_logs.conf').with_content(%r{/etc/rsyslog.simp.d/host_name_logs/\*\.conf}) }
          it { is_expected.to contain_file('/etc/rsyslog.simp.d/host_name_logs/host_name.conf').with_content(%r{random junk}) }
          it { is_expected.to contain_file('/etc/rsyslog.simp.d/hostname_logs/hostname.conf').with_ensure('absent') }
          # The old directory may hold files the module does not manage
          it { is_expected.not_to contain_file('/etc/rsyslog.simp.d/hostname_logs') }
          it { is_expected.to contain_file('/etc/rsyslog.simp.d/hostname_logs.conf').with_ensure('absent') }
        end

        context "with 'hostname' only in the file part of the name" do
          let(:title) { 'some_path/hostname.conf' }

          it { is_expected.to contain_file('/etc/rsyslog.simp.d/some_path/hostname.conf').with_ensure('absent') }
          it { is_expected.to contain_file('/etc/rsyslog.simp.d/some_path.conf').with_ensure('file') }
        end

        context 'it should fail when provided with an absolute path name' do
          let(:title) do
            '/foo/bar'
          end

          it { is_expected.not_to compile }
        end

        context 'it should fail when provided with more than one slash in the name' do
          let(:title) do
            'foo/bar/baz.conf'
          end

          it { is_expected.not_to compile }
        end

        context "it should fail when the name does not end in '.conf'" do
          let(:title) do
            'foo/baz'
          end

          it { is_expected.not_to compile }
        end
      end
    end
  end
end
