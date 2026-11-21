# Role gitea

Installe Gitea (serveur Git auto-heberge) depuis le binaire officiel verifie par SHA256,
avec une base SQLite et un service systemd, sous un utilisateur dedie non-root.

## Variables principales (defaults/main.yml)
| Variable | Defaut | Role |
|---|---|---|
| gitea_version | 1.26.1 | Version installee |
| gitea_http_port | 3000 | Port HTTP |
| gitea_home | /var/lib/gitea | Donnees, depots, logs |
| gitea_disable_registration | true | Inscription libre desactivee |

## Securite
- Les secrets (SECRET_KEY, INTERNAL_TOKEN) sont generes sur le serveur au premier
  lancement et ne sont jamais stockes dans Git.
- Le role se termine par un healthcheck sur /api/healthz.

## Tests
Teste avec Molecule (scenario default) : `cd ansible/roles/gitea && molecule test`
