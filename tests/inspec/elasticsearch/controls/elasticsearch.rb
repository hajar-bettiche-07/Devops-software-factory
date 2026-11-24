es_version = input('elasticsearch_version')
es_cluster = input('elasticsearch_cluster')

control 'es-01-paquet' do
  impact 1.0
  title 'Elasticsearch est installe dans la version figee'
  describe package('elasticsearch') do
    it { should be_installed }
    its('version') { should cmp es_version }
  end
end

control 'es-02-noyau' do
  impact 1.0
  title 'vm.max_map_count est regle a 262144 (prerequis Elasticsearch)'
  describe kernel_parameter('vm.max_map_count') do
    its('value') { should cmp 262144 }
  end
end

control 'es-03-config' do
  impact 0.7
  title 'Le cluster porte le bon nom'
  describe file('/etc/elasticsearch/elasticsearch.yml') do
    it { should exist }
    its('content') { should match(/cluster\.name:\s*#{es_cluster}/) }
  end
end

control 'es-04-service' do
  impact 1.0
  title 'Le service elasticsearch est actif et demarre au boot'
  describe service('elasticsearch') do
    it { should be_installed }
    it { should be_enabled }
    it { should be_running }
  end
end

control 'es-05-port' do
  impact 1.0
  title 'Elasticsearch ecoute sur le port 9200'
  describe port(9200) do
    it { should be_listening }
  end
end

control 'es-06-sante' do
  impact 1.0
  title 'Le cluster est en bonne sante (green ou yellow)'
  describe http('http://localhost:9200/_cluster/health', enable_remote_worker: true) do
    its('status') { should cmp 200 }
    its('body') { should match(/"status":"(green|yellow)"/) }
  end
end
