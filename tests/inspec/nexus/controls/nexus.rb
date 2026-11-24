nexus_url = input('nexus_url')

control 'nexus-01-java' do
  impact 1.0
  title 'Java 21 (prerequis de Nexus) est installe'
  describe package('openjdk-21-jre-headless') do
    it { should be_installed }
  end
end

control 'nexus-02-installation' do
  impact 1.0
  title 'Nexus est installe et le lien vers la version active existe'
  describe file('/opt/sonatype/nexus') do
    it { should be_symlink }
  end
  describe file('/opt/sonatype/nexus/bin/nexus') do
    it { should exist }
  end
end

control 'nexus-03-utilisateur' do
  impact 0.7
  title 'Nexus tourne avec un utilisateur systeme dedie (pas root)'
  describe user('nexus') do
    it { should exist }
  end
end

control 'nexus-04-service' do
  impact 1.0
  title 'Le service nexus est actif et demarre au boot'
  describe service('nexus') do
    it { should be_installed }
    it { should be_enabled }
    it { should be_running }
  end
end

control 'nexus-05-limites' do
  impact 0.5
  title 'La limite de fichiers ouverts recommandee par Sonatype est appliquee'
  describe file('/etc/systemd/system/nexus.service') do
    its('content') { should match(/LimitNOFILE=65536/) }
  end
end

control 'nexus-06-port' do
  impact 1.0
  title 'Nexus ecoute sur le port 8081'
  describe port(8081) do
    it { should be_listening }
  end
end

control 'nexus-07-api' do
  impact 1.0
  title "L'API de statut Nexus repond"
  describe http("#{nexus_url}/service/rest/v1/status") do
    its('status') { should cmp 200 }
  end
end
