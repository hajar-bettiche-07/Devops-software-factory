# Role elasticsearch

Installe Elasticsearch depuis le depot APT officiel d'Elastic (paquets signes GPG),
en version figee, sur un noeud unique, avec le JDK integre au paquet.

| Variable | Defaut | Role |
|---|---|---|
| elasticsearch_version | 9.4.3 | Version installee (figee) |
| elasticsearch_http_port | 9200 | Port HTTP |
| elasticsearch_heap | 1g | Memoire JVM (au plus la moitie de la RAM) |
| elasticsearch_security_enabled | false | Securite X-Pack |

Reglage systeme : vm.max_map_count = 262144 (requis par Elasticsearch).

## Securite (limite connue)
En semaine 1, la securite X-Pack est desactivee : Elasticsearch n'est joignable que
sur le reseau prive du site A. Elle sera activee en semaine 3 avec un mot de passe
chiffre par SOPS.

Tests : `cd ansible/roles/elasticsearch && molecule test`
