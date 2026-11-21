# Journal d'avancement d'Amina
Responsable : Gitea, Nexus, Elasticsearch, rôles Ansible (services), kubeadm, Traefik, Flux, Flagger

## 2026-11-21 : Mise en place de l'environnement
- Installation et configuration de Git (identité : Amina El Korty)
- Clonage du dépôt partagé Devops-software-factory
- Création de la branche de travail `feature/ansible-gitea`
- Ajout du `.gitignore` : protège les secrets (Ansible Vault, clés, .env),
  l'état Terraform et les gros fichiers (ISO, disques de VM)