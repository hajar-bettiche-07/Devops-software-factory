# Role nexus

Installe Sonatype Nexus Repository Community Edition depuis l'archive officielle
(verifiee par SHA256), avec Java 21, un utilisateur dedie non-root et un service systemd.

| Variable | Defaut | Role |
|---|---|---|
| nexus_version | 3.98.3-01 | Version installee |
| nexus_http_port | 8081 | Port HTTP |
| nexus_heap | 1536m | Memoire JVM (Xms/Xmx) |
| nexus_direct_memory | 1024m | Memoire directe JVM |

Mise a jour : changer nexus_version ; le lien /opt/sonatype/nexus bascule vers la
nouvelle version et l'ancienne reste disponible pour un retour arriere.

Tests : `cd ansible/roles/nexus && molecule test`
