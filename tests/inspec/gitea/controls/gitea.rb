gitea_url = input('gitea_url')

control 'gitea-01-binaire' do
  impact 1.0
  title 'Le binaire Gitea est installe'
  describe file('/usr/local/bin/gitea') do
    it { should exist }
    it { should be_executable }
  end
end

control 'gitea-02-utilisateur' do
  impact 0.7
  title 'Gitea tourne avec un utilisateur systeme dedie (pas root)'
  describe user('git') do
    it { should exist }
  end
end

control 'gitea-03-service' do
  impact 1.0
  title 'Le service gitea est actif et demarre au boot'
  describe service('gitea') do
    it { should be_installed }
    it { should be_enabled }
    it { should be_running }
  end
end

control 'gitea-04-port' do
  impact 1.0
  title 'Gitea ecoute sur le port 3000'
  describe port(3000) do
    it { should be_listening }
  end
end

control 'gitea-05-config' do
  impact 0.7
  title 'Installation verrouillee et inscriptions fermees'
  describe file('/etc/gitea/app.ini') do
    it { should exist }
    its('content') { should match(/INSTALL_LOCK\s*=\s*true/i) }
    its('content') { should match(/DISABLE_REGISTRATION\s*=\s*true/i) }
  end
end

control 'gitea-06-api' do
  impact 1.0
  title "L'API de sante Gitea repond"
  describe http("#{gitea_url}/api/healthz") do
    its('status') { should cmp 200 }
  end
end
